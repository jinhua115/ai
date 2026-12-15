Attribute VB_Name = "modJson"
'============================================================
' 模块名：modJson
' 说  明：JSON 门面 + 序列化
'============================================================
Option Explicit

'--- 解析：顶层是数组时返回 Collection，是对象时返回 Dictionary ---
Public Function JsonParse(ByVal text As String) As Variant
    Dim p As clsJsonParser
    Dim v As Variant

    Set p = New clsJsonParser
    p.ParseInto text, v

    If IsObject(v) Then
        Set JsonParse = v
    Else
        JsonParse = v
    End If
End Function

'--- 安全取值：路径用 a.b.0.c 形式，任意层级缺失都返回默认值 ---
Public Function JsonGet(ByVal root As Variant, ByVal path As String, _
                        Optional ByVal defaultValue As Variant = Empty) As Variant
    Dim parts() As String
    Dim cur As Variant
    Dim i As Long
    Dim key As String
    Dim idx As Long

    parts = Split(path, ".")
    cur = root

    For i = LBound(parts) To UBound(parts)
        key = parts(i)

        If Not IsObject(cur) Then
            JsonGet = defaultValue
            Exit Function
        End If

        If TypeName(cur) = "Dictionary" Then
            If Not cur.Exists(key) Then
                JsonGet = defaultValue
                Exit Function
            End If
            If IsObject(cur(key)) Then
                Set cur = cur(key)
            Else
                cur = cur(key)
            End If

        ElseIf TypeName(cur) = "Collection" Then
            If Not IsNumeric(key) Then
                JsonGet = defaultValue
                Exit Function
            End If
            idx = CLng(key) + 1                 ' JSON 数组 0 基 -> Collection 1 基
            If idx < 1 Or idx > cur.Count Then
                JsonGet = defaultValue
                Exit Function
            End If
            If IsObject(cur(idx)) Then
                Set cur = cur(idx)
            Else
                cur = cur(idx)
            End If

        Else
            JsonGet = defaultValue
            Exit Function
        End If
    Next i

    If IsObject(cur) Then
        Set JsonGet = cur
    Else
        JsonGet = cur
    End If
End Function

'============================================================
' 序列化
'============================================================
Public Function JsonStringify(ByVal v As Variant, _
                              Optional ByVal indent As Long = 0) As String
    JsonStringify = Serialize(v, indent, 0)
End Function

Private Function Serialize(ByVal v As Variant, ByVal indent As Long, _
                           ByVal depth As Long) As String
    Dim sb As clsStringBuilder
    Dim pad As String, padIn As String
    Dim i As Long
    Dim k As Variant

    Set sb = New clsStringBuilder
    pad = String$(indent * depth, " ")
    padIn = String$(indent * (depth + 1), " ")

    If IsObject(v) Then
        If TypeName(v) = "Dictionary" Then
            If v.Count = 0 Then
                Serialize = "{}"
                Exit Function
            End If
            sb.Append "{"
            If indent > 0 Then sb.Append vbCrLf
            i = 0
            For Each k In v.Keys
                sb.Append padIn
                sb.Append Quote(CStr(k))
                sb.Append IIf(indent > 0, ": ", ":")
                sb.Append Serialize(v(k), indent, depth + 1)
                i = i + 1
                If i < v.Count Then sb.Append ","
                If indent > 0 Then sb.Append vbCrLf
            Next k
            sb.Append pad
            sb.Append "}"
            Serialize = sb.ToString
        ElseIf TypeName(v) = "Collection" Then
            If v.Count = 0 Then
                Serialize = "[]"
                Exit Function
            End If
            sb.Append "["
            If indent > 0 Then sb.Append vbCrLf
            For i = 1 To v.Count
                sb.Append padIn
                sb.Append Serialize(v(i), indent, depth + 1)
                If i < v.Count Then sb.Append ","
                If indent > 0 Then sb.Append vbCrLf
            Next i
            sb.Append pad
            sb.Append "]"
            Serialize = sb.ToString
        Else
            Serialize = "null"
        End If
        Exit Function
    End If

    If IsEmpty(v) Then
        Serialize = "null"
    ElseIf VarType(v) = vbNull Then
        Serialize = "null"
    ElseIf VarType(v) = vbBoolean Then
        Serialize = IIf(CBool(v), "true", "false")
    ElseIf IsNumeric(v) Then
        Serialize = Trim$(CStr(CDbl(v)))
    ElseIf IsDate(v) Then
        Serialize = Quote(Format$(v, "yyyy-mm-dd\Thh:nn:ss"))
    Else
        Serialize = Quote(CStr(v))
    End If
End Function

'--- 字符串转义（含控制字符）---
Private Function Quote(ByVal s As String) As String
    Dim sb As clsStringBuilder
    Dim i As Long
    Dim c As String
    Dim code As Long

    Set sb = New clsStringBuilder
    sb.Append """"

    For i = 1 To Len(s)
        c = Mid$(s, i, 1)
        Select Case c
            Case """":  sb.Append "\"""
            Case "\":  sb.Append "\\"
            Case vbCr: sb.Append "\r"
            Case vbLf: sb.Append "\n"
            Case vbTab: sb.Append "\t"
            Case Else
                code = AscW(c)
                If code < 32 Then
                    sb.Append "\u" & Right$("000" & Hex$(code), 4)
                Else
                    sb.Append c
                End If
        End Select
    Next i

    sb.Append """"
    Quote = sb.ToString
End Function
