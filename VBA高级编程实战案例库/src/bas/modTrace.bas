Attribute VB_Name = "modTrace"
'============================================================
' 模块：modTrace                                          [骨架]
' 来源：第 3 章 案例 3.1  统一错误处理框架
' 依赖：无
' 说明：VBA 没有内置调用栈，这里用 Collection 手工维护。
'       约定：每个公共过程 Enter，在 CleanExit / EH 段 Leave。
'============================================================
Option Explicit

Private mStack As Collection
Private mEnabled As Boolean

Public Property Get Enabled() As Boolean
    ' TODO 案例 3.1
End Property

Public Property Let Enabled(ByVal v As Boolean)
    ' TODO 案例 3.1
End Property

Private Sub EnsureStack()
    ' TODO 案例 3.1
End Sub

Public Sub Enter(ByVal procName As String)
    ' TODO 案例 3.1
End Sub

Public Sub Leave()
    ' TODO 案例 3.1
End Sub

Public Sub Reset()
    ' TODO 案例 3.1
End Sub

'--- 返回 "A -> B -> C" 形式的调用链 ---
Public Function StackText() As String
    ' TODO 案例 3.1
End Function

Public Function Depth() As Long
    ' TODO 案例 3.1
End Function
