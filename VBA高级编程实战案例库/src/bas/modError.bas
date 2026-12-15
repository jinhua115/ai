Attribute VB_Name = "modError"
'============================================================
' 模块：modError                                          [骨架]
' 来源：第 3 章 案例 3.1
' 依赖：modLogger / modTrace
' 说明：统一错误出口。Handle 必须「先快照 Err，再落日志」，
'       否则中途的 Process.SendKeys 之类的调用会把 Err 重置。
'
' 标准三段式：
'   Const PROC$ = "过程名"
'   On Error GoTo EH
'       ...
'   CleanExit:
'       modTrace.Leave
'       Exit Sub
'   EH:
'       modTrace.Leave
'       modError.Handle PROC
'============================================================
Option Explicit

Private mShowToUser As Boolean
Private mRaiseUp As Boolean

Public Property Get ShowToUser() As Boolean
    ' TODO 案例 3.1
End Property

Public Property Let ShowToUser(ByVal v As Boolean)
    ' TODO 案例 3.1
End Property

Public Property Get RaiseUp() As Boolean
    ' TODO 案例 3.1
End Property

Public Property Let RaiseUp(ByVal v As Boolean)
    ' TODO 案例 3.1
End Property

'--- 抛业务异常（错误号默认 vbObjectError + 5120）---
Public Sub Throw(ByVal message As String, Optional ByVal source As String = "", _
                 Optional ByVal number As Long = 0)
    ' TODO 案例 3.1
End Sub

'--- 在 EH 段调用：快照 Err -> 落日志 -> 可选弹窗 / 上抛 ---
Public Sub Handle(ByVal procName As String, Optional ByVal reRaise As Boolean = False)
    ' TODO 案例 3.1
End Sub

Private Function SafeActiveSheetName() As String
    ' TODO 案例 3.1
End Function

'--- 包装外部过程调用，把无错误处理的代码也纳入日志 ---
Public Function TryRun(ByVal procName As String, ParamArray args() As Variant) As Boolean
    ' TODO 案例 3.1
End Function
