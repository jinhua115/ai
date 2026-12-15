VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsGuard"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsGuard                                        [骨架]
' 来源：第 3 章 案例 3.3  资源守卫
' 依赖：无
' 说明：等效 try/finally。恢复动作挂在 Class_Terminate 上，
'       正常退出、Exit Sub、错误冒泡都会触发。
'       唯一例外：执行了 End 语句 —— 全项目禁用 End。
'============================================================
Option Explicit

Private mScreen As Boolean
Private mEvents As Boolean
Private mAlerts As Boolean
Private mCalc As Long
Private mStatusBar As Variant
Private mCursor As Long
Private mSaved As Boolean
Private mTag As String

Public Sub Capture()
    ' TODO 案例 3.3
End Sub

'--- 进入静默模式，返回自身便于 Set g = ...Begin ---
Public Function Begin(Optional ByVal tag As String = "", _
                      Optional ByVal freezeCalculation As Boolean = True) As clsGuard
    ' TODO 案例 3.3
End Function

'--- 恢复（幂等）。顺序：计算 -> 事件 -> 提示 -> 状态栏 -> 光标 -> 屏幕 ---
Public Sub Restore()
    ' TODO 案例 3.3
End Sub

Private Sub Class_Terminate()
    ' TODO 案例 3.3
End Sub

Public Sub RestoreCalculationOnly()
    ' TODO 案例 3.3
End Sub
