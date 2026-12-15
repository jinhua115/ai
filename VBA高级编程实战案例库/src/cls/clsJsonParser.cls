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
' 类模块：clsJsonParser                                   [骨架]
' 来源：第 5 章 案例 5.4  纯 VBA JSON 解析器
' 依赖：无
' 说明：内部递归统一用 Sub + ByRef Variant，因为 Variant 函数
'       返回对象必须 Set、返回标量不能 Set，混写必报 438。
'
' 类型映射：object -> Dictionary，array -> Collection，
'          number -> Double，null -> Empty，bool -> Boolean
'============================================================
Option Explicit

Private mText As String
Private mPos As Long
Private mLen As Long

Public Sub ParseInto(ByVal text As String, ByRef result As Variant)
    ' TODO 案例 5.4
End Sub

Private Sub ParseValue(ByRef result As Variant)
    ' TODO 案例 5.4
End Sub

Private Function ParseObject() As Object
    ' TODO 案例 5.4
End Function

Private Function ParseArray() As Collection
    ' TODO 案例 5.4
End Function

Private Function ParseString() As String
    ' TODO 案例 5.4
End Function

Private Function ParseNumber() As Double
    ' TODO 案例 5.4
End Function

Private Function ParseBool() As Boolean
    ' TODO 案例 5.4
End Function

Private Sub ParseNull()
    ' TODO 案例 5.4
End Sub

Private Sub SkipWs()
    ' TODO 案例 5.4
End Sub

Private Function PeekChar() As String
    ' TODO 案例 5.4
End Function

Private Sub Consume(ByVal expected As String)
    ' TODO 案例 5.4
End Sub

Private Sub Fail(ByVal msg As String)
    ' TODO 案例 5.4
End Sub
