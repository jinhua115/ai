Attribute VB_Name = "modAssert"
'============================================================
' 模块：modAssert                                         [骨架]
' 来源：第 7 章 案例 7.1  轻量单元测试框架
' 依赖：modArray2D
' 说明：断言失败抛 vbObjectError + 7001，由运行器捕获。
'       注意 IsNothing / IsEmpty 是 VBA 函数名，所以加下划线。
'============================================================
Option Explicit

Public Sub Fail(ByVal msg As String)
    ' TODO 案例 7.1
End Sub

Public Sub IsTrue(ByVal actual As Boolean, Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub IsFalse(ByVal actual As Boolean, Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub AreEqual(ByVal expected As Variant, ByVal actual As Variant, _
                    Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub AreNotEqual(ByVal notExpected As Variant, ByVal actual As Variant, _
                       Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub IsNothing_(ByVal obj As Object, Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub IsNotNothing(ByVal obj As Object, Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub IsEmpty_(ByVal v As Variant, Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub IsArraySize(ByVal v As Variant, ByVal rows As Long, ByVal cols As Long, _
                       Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Public Sub AreClose(ByVal expected As Double, ByVal actual As Double, _
                    Optional ByVal tolerance As Double = 0.000001, _
                    Optional ByVal hint As String = "")
    ' TODO 案例 7.1
End Sub

Private Function ValuesEqual(ByVal a As Variant, ByVal b As Variant) As Boolean
    ' TODO 案例 7.1
End Function

Private Function ToText(ByVal v As Variant) As String
    ' TODO 案例 7.1
End Function

Private Function Suffix(ByVal hint As String) As String
    ' TODO 案例 7.1
End Function
