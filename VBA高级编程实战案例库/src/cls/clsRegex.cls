VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsRegex"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsRegex
' 说  明：VBScript.RegExp 的友好封装
'============================================================
Option Explicit

Private mRe As Object
Private mPattern As String

Private Sub Class_Initialize()
    Set mRe = CreateObject("VBScript.RegExp")
    mRe.Global = True
    mRe.IgnoreCase = True
    mRe.MultiLine = False
End Sub

Public Property Get Pattern() As String
    Pattern = mPattern
End Property

Public Property Let Pattern(ByVal v As String)
    mPattern = v
    mRe.Pattern = v
End Property

Public Property Let Global_(ByVal v As Boolean)
    mRe.Global = v
End Property

Public Property Let IgnoreCase(ByVal v As Boolean)
    mRe.IgnoreCase = v
End Property

Public Property Let MultiLine(ByVal v As Boolean)
    mRe.MultiLine = v
End Property

'============================================================
' 是否匹配
'============================================================
Public Function Test(ByVal text As String) As Boolean
    If Len(mPattern) = 0 Then Exit Function
    Test = mRe.Test(text)
End Function

'--- 第一个匹配的完整文本 ---
Public Function FirstMatch(ByVal text As String) As String
    Dim mc As Object
    If Len(mPattern) = 0 Then Exit Function
    mRe.Global = False
    Set mc = mRe.Execute(text)
    If mc.Count > 0 Then FirstMatch = mc(0).Value
    mRe.Global = True
End Function

'--- 第一个匹配的第 n 个捕获组 ---
Public Function FirstGroup(ByVal text As String, Optional ByVal groupIndex As Long = 1) As String
    Dim mc As Object
    If Len(mPattern) = 0 Then Exit Function
    mRe.Global = False
    Set mc = mRe.Execute(text)
    If mc.Count > 0 Then
        If groupIndex <= mc(0).SubMatches.Count Then
            FirstGroup = mc(0).SubMatches(groupIndex - 1)
        End If
    End If
    mRe.Global = True
End Function

'--- 所有匹配的完整文本，返回 0 基字符串数组 ---
Public Function AllMatches(ByVal text As String) As String()
    Dim mc As Object
    Dim out() As String
    Dim i As Long

    If Len(mPattern) = 0 Then
        ReDim out(0 To -1)
        AllMatches = out
        Exit Function
    End If

    mRe.Global = True
    Set mc = mRe.Execute(text)
    If mc.Count = 0 Then
        ReDim out(0 To -1)
        AllMatches = out
        Exit Function
    End If

    ReDim out(0 To mc.Count - 1)
    For i = 0 To mc.Count - 1
        out(i) = mc(i).Value
    Next i
    AllMatches = out
End Function

'============================================================
' 取第 n 个捕获组的所有匹配值（常用：批量抽数字）
'============================================================
Public Function AllGroups(ByVal text As String, Optional ByVal groupIndex As Long = 1) As String()
    Dim mc As Object
    Dim out() As String
    Dim i As Long

    mRe.Global = True
    Set mc = mRe.Execute(text)
    If mc.Count = 0 Then
        ReDim out(0 To -1)
        AllGroups = out
        Exit Function
    End If

    ReDim out(0 To mc.Count - 1)
    For i = 0 To mc.Count - 1
        If groupIndex <= mc(i).SubMatches.Count Then
            out(i) = mc(i).SubMatches(groupIndex - 1)
        End If
    Next i
    AllGroups = out
End Function

'============================================================
' 替换
'   支持 $1 $2 反向引用；也支持「函数式替换」的模板占位
'============================================================
Public Function Replace(ByVal text As String, ByVal replacement As String) As String
    If Len(mPattern) = 0 Then
        Replace = text
        Exit Function
    End If
    Replace = mRe.Replace(text, replacement)
End Function

'--- 把匹配到的内容统一大写（RegExp 不支持回调，用两段式模拟）---
Public Function ReplaceWithUpper(ByVal text As String) As String
    Dim mc As Object
    Dim i As Long
    Dim result As String
    Dim lastPos As Long

    mRe.Global = True
    Set mc = mRe.Execute(text)
    If mc.Count = 0 Then
        ReplaceWithUpper = text
        Exit Function
    End If

    result = ""
    lastPos = 1
    For i = 0 To mc.Count - 1
        result = result & Mid$(text, lastPos, mc(i).FirstIndex + 1 - lastPos)
        result = result & UCase$(mc(i).Value)
        lastPos = mc(i).FirstIndex + mc(i).Length + 1
    Next i
    result = result & Mid$(text, lastPos)
    ReplaceWithUpper = result
End Function

'============================================================
' 转义：把任意字符串安全地嵌入正则
'============================================================
Public Function Escape(ByVal s As String) As String
    Dim specials As Variant
    Dim i As Long
    Dim r As String

    specials = Array("\", ".", "+", "*", "?", "[", "]", "^", "$", _
                     "(", ")", "{", "}", "|", "/")
    r = s
    For i = LBound(specials) To UBound(specials)
        r = ReplaceRaw(r, CStr(specials(i)), "\" & CStr(specials(i)))
    Next i
    Escape = r
End Function

Private Function ReplaceRaw(ByVal s As String, ByVal find As String, _
                            ByVal repl As String) As String
    Dim pos As Long
    Dim r As String
    r = s
    pos = InStr(1, r, find, vbBinaryCompare)
    Do While pos > 0
        r = Left$(r, pos - 1) & repl & Mid$(r, pos + Len(find))
        pos = InStr(pos + Len(repl), r, find, vbBinaryCompare)
    Loop
    ReplaceRaw = r
End Function
