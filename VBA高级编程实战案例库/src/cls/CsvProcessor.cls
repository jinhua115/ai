VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "CsvProcessor"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：CsvProcessor                                    [骨架]
' 来源：第 2 章 案例 2.1
' 依赖：IProcessor / modCsv / modRangeIO / modArray2D / modError
' 注意：Implements 要求每个接口成员都有 Private 实现，
'       命名必须是 接口名_成员名。
'============================================================
Option Explicit
Implements IProcessor

Private mRows As Long
Private mElapsed As Double

Private Property Get IProcessor_Name() As String
    ' TODO 案例 2.1
End Property

Private Property Get IProcessor_SupportedExtensions() As String
    ' TODO 案例 2.1
End Property

Private Sub IProcessor_Execute(ByRef ctx As Object)
    ' TODO 案例 2.1
End Sub

Private Function IProcessor_GetStatistics() As Object
    ' TODO 案例 2.1
End Function

Private Function HasTargetSheet(ByRef ctx As Object) As Boolean
    ' TODO 案例 2.1
End Function
