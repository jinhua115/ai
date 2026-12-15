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
' 类模块：clsStringBuilder                                [骨架]
' 来源：第 1 章 案例 1.3  字符串构建器
' 依赖：无
' 说明：O(n) 字符串拼接（数组分段 + 倍增扩容 + 最后一次 Join）。
'============================================================
Option Explicit

Private mParts() As String
Private mCount As Long
Private mCap As Long

Private Sub Class_Initialize()
    ' TODO 案例 1.3
End Sub

Public Property Get Length() As Long
    ' TODO 案例 1.3
End Property

Public Property Get Count() As Long
    ' TODO 案例 1.3
End Property

Public Sub Append(ByVal s As String)
    ' TODO 案例 1.3
End Sub

Public Sub AppendLine(Optional ByVal s As String = vbNullString)
    ' TODO 案例 1.3
End Sub

'--- 带分隔符追加（首段不加分隔符）---
Public Sub AppendJoin(ByVal s As String, ByVal delimiter As String)
    ' TODO 案例 1.3
End Sub

'--- 数字格式化追加，避免 CStr 受区域设置影响 ---
Public Sub AppendNumber(ByVal d As Double, Optional ByVal decimals As Long = 2)
    ' TODO 案例 1.3
End Sub

Public Sub Clear()
    ' TODO 案例 1.3
End Sub

Private Sub Grow()
    ' TODO 案例 1.3
End Sub

Public Function ToString() As String
    ' TODO 案例 1.3
End Function
