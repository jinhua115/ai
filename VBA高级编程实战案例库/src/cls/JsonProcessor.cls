VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "JsonProcessor"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：JsonProcessor                                   [骨架]
' 来源：第 2 章 案例 2.1
' 依赖：IProcessor / modJson / modBinary / modRangeIO / modError
'============================================================
Option Explicit
Implements IProcessor

Private mRows As Long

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
