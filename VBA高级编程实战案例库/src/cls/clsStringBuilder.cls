VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsStringBuilder"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsStringBuilder
' 说  明：O(n) 复杂度字符串构建器
' 用  法：
'   Dim sb As clsStringBuilder: Set sb = New clsStringBuilder
'   sb.Append "abc": sb.AppendLine "def"
'   Debug.Print sb.ToString
'============================================================
Option Explicit

Private mParts() As String
Private mCount As Long
Private mCap As Long

Private Sub Class_Initialize()
    mCap = 32
    ReDim mParts(0 To mCap - 1)
    mCount = 0
End Sub

Public Property Get Length() As Long
    Dim i As Long, n As Long
    For i = 0 To mCount - 1
        n = n + Len(mParts(i))
    Next i
    Length = n
End Property

Public Property Get Count() As Long
    Count = mCount
End Property

Public Sub Append(ByVal s As String)
    If Len(s) = 0 Then Exit Sub
    If mCount >= mCap Then Grow
    mParts(mCount) = s
    mCount = mCount + 1
End Sub

Public Sub AppendLine(Optional ByVal s As String = vbNullString)
    Append s & vbCrLf
End Sub

'--- 带分隔符追加（首段不加分隔符）---
Public Sub AppendJoin(ByVal s As String, ByVal delimiter As String)
    If mCount > 0 Then Append delimiter
    Append s
End Sub

'--- 数字格式化追加，避免 CStr 的隐式区域设置影响 ---
Public Sub AppendNumber(ByVal d As Double, Optional ByVal decimals As Long = 2)
    Append Format$(d, "0." & String$(decimals, "0"))
End Sub

Public Sub Clear()
    mCount = 0
    Erase mParts
    mCap = 32
    ReDim mParts(0 To mCap - 1)
End Sub

Private Sub Grow()
    mCap = mCap * 2
    ReDim Preserve mParts(0 To mCap - 1)
End Sub

Public Function ToString() As String
    Dim tmp() As String
    If mCount = 0 Then Exit Function
    tmp = mParts
    ReDim Preserve tmp(0 To mCount - 1)
    ToString = Join(tmp, "")
End Function
