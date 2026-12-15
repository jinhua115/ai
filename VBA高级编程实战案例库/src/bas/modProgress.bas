Attribute VB_Name = "modProgress"
'============================================================
' 模块：modProgress                                       [骨架]
' 来源：第 6 章 案例 6.3
' 依赖：clsProgress
' 说明：业务代码只依赖本门面。
'       循环里每 N 行进一次 Step（建议 500 行或 100 ms），
'       每行 DoEvents 会让性能掉一个数量级。
'============================================================
Option Explicit

Private mProgress As clsProgress

Public Function Instance() As clsProgress
    ' TODO 案例 6.3
End Function

Public Sub Begin(ByVal title As String, ByVal total As Long)
    ' TODO 案例 6.3
End Sub

Public Sub Step(ByVal msg As String, ByVal current As Long)
    ' TODO 案例 6.3
End Sub

Public Function IsCancelled() As Boolean
    ' TODO 案例 6.3
End Function

Public Sub End_()
    ' TODO 案例 6.3
End Sub
