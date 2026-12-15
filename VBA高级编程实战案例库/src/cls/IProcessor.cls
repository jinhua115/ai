VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "IProcessor"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：IProcessor                                      [骨架]
' 来源：第 2 章 案例 2.1  Implements 接口与多态分发
' 依赖：无
' 说明：数据处理器契约。接口成员只能有空过程体。
'============================================================
Option Explicit

Public Property Get Name() As String
End Property

'--- 支持的扩展名，多个用 "|" 分隔，例如 "csv|txt" ---
Public Property Get SupportedExtensions() As String
End Property

'--- ctx 至少包含 SourcePath / TargetSheet 两个键 ---
Public Sub Execute(ByRef ctx As Object)
End Sub

'--- 返回 Dictionary：Rows / ElapsedMs ---
Public Function GetStatistics() As Object
End Function
