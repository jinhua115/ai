VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsJsonParser"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsJsonParser
' 说  明：递归下降 JSON 解析器
'============================================================
Option Explicit

Private mText As String
Private mPos As Long
Private mLen As Long

Public Sub ParseInto(ByVal text As String, ByRef result As Variant)
    mText = text
    mPos = 1
    mLen = Len(text)

    ' 去掉 UTF-8 BOM 残留
    If mLen > 0 Then
        If AscW(Left$(mText, 1)) = &HFEFF Then
            mText = Mid$(mText, 2)
            mLen = mLen - 1
        End If
    End If

    SkipWs
    ParseValue result
    SkipWs

    If mPos <= mLen Then
        Fail "解析结束后仍有残留字符，位置 " & mPos
    End If
End Sub

'==================== 核心递归 ====================

Private Sub ParseValue(ByRef result As Variant)
    Dim c As String

    SkipWs
    c = PeekChar()

    Select Case c
        Case "{"
            Set result = ParseObject()
        Case "["
            Set result = ParseArray()
        Case """"
            result = ParseString()
        Case "t", "f"
            result = ParseBool()
        Case "n"
            ParseNull
            result = Empty
        Case Else
            result = ParseNumber()
    End Select
End Sub

Private Function ParseObject() As Object
    Dim d As Object
    Dim key As String
    Dim v As Variant
    Dim c As String

    Set d = CreateObject("Scripting.Dictionary")
    d.CompareMode = 0                       ' BinaryCompare，JSON 键区分大小写

    Consume "{"
    SkipWs
    If PeekChar() = "}" Then
        Consume "}"
        Set ParseObject = d
        Exit Function
    End If

    Do
        SkipWs
        key = ParseString()
        SkipWs
        Consume ":"

        ParseValue v
        If IsObject(v) Then
            Set d(key) = v
        Else
            d(key) = v
        End If

        SkipWs
        c = PeekChar()
        If c = "," Then
            Consume ","
        ElseIf c = "}" Then
            Consume "}"
            Exit Do
        Else
            Fail "对象期待 , 或 }，实际 " & c
        End If
    Loop

    Set ParseObject = d
End Function

Private Function ParseArray() As Collection
    Dim col As Collection
    Dim v As Variant
    Dim c As String

    Set col = New Collection

    Consume "["
    SkipWs
    If PeekChar() = "]" Then
        Consume "]"
        Set ParseArray = col
        Exit Function
    End If

    Do
        ParseValue v
        If IsObject(v) Then
            col.Add v
        Else
            col.Add v
        End If

        SkipWs
        c = PeekChar()
        If c = "," Then
            Consume ","
        ElseIf c = "]" Then
            Consume "]"
            Exit Do
        Else
            Fail "数组期待 , 或 ]，实际 " & c
        End If
    Loop

    Set ParseArray = col
End Function

Private Function ParseString() As String
    Dim sb As String
    Dim c As String
    Dim e As String
    Dim hex4 As String

    Consume """"

    Do While mPos <= mLen
        c = Mid$(mText, mPos, 1)

        If c = """" Then
            mPos = mPos + 1
            ParseString = sb
            Exit Function
        ElseIf c = "\" Then
            mPos = mPos + 1
            e = Mid$(mText, mPos, 1)
            Select Case e
                Case """":  sb = sb & """"
                Case "\":  sb = sb & "\"
                Case "/":  sb = sb & "/"
                Case "b":  sb = sb & ChrW$(8)
                Case "f":  sb = sb & ChrW$(12)
                Case "n":  sb = sb & vbLf
                Case "r":  sb = sb & vbCr
                Case "t":  sb = sb & vbTab
                Case "u"
                    hex4 = Mid$(mText, mPos + 1, 4)
                    If Len(hex4) < 4 Then Fail "Unicode 转义不完整"
                    sb = sb & ChrW$(CLng("&H" & hex4))
                    mPos = mPos + 4
                Case Else
                    Fail "非法转义 \" & e
            End Select
            mPos = mPos + 1
        Else
            sb = sb & c
            mPos = mPos + 1
        End If
    Loop

    Fail "字符串未闭合"
End Function

Private Function ParseNumber() As Double
    Dim startPos As Long
    Dim c As String
    Dim token As String

    startPos = mPos
    Do While mPos <= mLen
        c = Mid$(mText, mPos, 1)
        Select Case c
            Case "0" To "9", "-", "+", ".", "e", "E"
                mPos = mPos + 1
            Case Else
                Exit Do
        End Select
    Loop

    token = Mid$(mText, startPos, mPos - startPos)
    If Len(token) = 0 Then Fail "数字格式错误，位置 " & startPos
    If Not IsNumeric(token) Then Fail "数字格式错误：" & token

    ParseNumber = CDbl(token)
End Function

Private Function ParseBool() As Boolean
    If StrComp(Mid$(mText, mPos, 4), "true", vbTextCompare) = 0 Then
        mPos = mPos + 4
        ParseBool = True
    ElseIf StrComp(Mid$(mText, mPos, 5), "false", vbTextCompare) = 0 Then
        mPos = mPos + 5
        ParseBool = False
    Else
        Fail "非法字面量，位置 " & mPos
    End If
End Function

Private Sub ParseNull()
    If StrComp(Mid$(mText, mPos, 4), "null", vbTextCompare) <> 0 Then
        Fail "非法字面量，位置 " & mPos
    End If
    mPos = mPos + 4
End Sub

'==================== 词法辅助 ====================

Private Sub SkipWs()
    Dim c As String
    Do While mPos <= mLen
        c = Mid$(mText, mPos, 1)
        If c = " " Or c = vbTab Or c = vbCr Or c = vbLf Then
            mPos = mPos + 1
        Else
            Exit Do
        End If
    Loop
End Sub

Private Function PeekChar() As String
    If mPos > mLen Then
        Fail "意外的文本结尾"
    End If
    PeekChar = Mid$(mText, mPos, 1)
End Function

Private Sub Consume(ByVal expected As String)
    SkipWs
    If Mid$(mText, mPos, Len(expected)) <> expected Then
        Fail "期待 " & expected & "，位置 " & mPos
    End If
    mPos = mPos + Len(expected)
End Sub

Private Sub Fail(ByVal msg As String)
    Err.Raise vbObjectError + 6001, "clsJsonParser", msg
End Sub
