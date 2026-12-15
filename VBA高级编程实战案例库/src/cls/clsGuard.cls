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
' 类模块：clsGuard
' 说  明：界面/计算状态守卫，等效 try/finally
' 用  法：
'   Dim g As clsGuard
'   Set g = modGuard.Begin
'   ... 业务代码 ...
'   Set g = Nothing        ' 提前恢复（可选）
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

'--- 保存当前状态 ---
Public Sub Capture()
    If mSaved Then Exit Sub

    On Error Resume Next
    mScreen = Application.ScreenUpdating
    mEvents = Application.EnableEvents
    mAlerts = Application.DisplayAlerts
    mCalc = Application.Calculation
    mStatusBar = Application.StatusBar
    mCursor = Application.Cursor
    Err.Clear

    mSaved = True
End Sub

'--- 进入「静默模式」---
Public Function Begin(Optional ByVal tag As String = "", _
                      Optional ByVal freezeCalculation As Boolean = True) As clsGuard
    Capture
    mTag = tag

    On Error Resume Next
    Application.ScreenUpdating = False
    Application.EnableEvents = False
    Application.DisplayAlerts = False
    Application.Cursor = xlWait
    If freezeCalculation Then
        Application.Calculation = xlCalculationManual
    End If
    Err.Clear

    Set Begin = Me
End Function

'--- 恢复（幂等，可重复调用）---
'    顺序有讲究：先恢复计算模式，再恢复事件，最后恢复屏幕刷新，
'    这样整段恢复过程只产生一次重绘。
Public Sub Restore()
    If Not mSaved Then Exit Sub

    On Error Resume Next
    Application.Calculation = mCalc
    Application.EnableEvents = mEvents
    Application.DisplayAlerts = mAlerts
    Application.StatusBar = mStatusBar
    Application.Cursor = mCursor
    Application.ScreenUpdating = mScreen
    Err.Clear

    mSaved = False
End Sub

'--- 关键：无论正常退出还是错误冒泡，都会执行 ---
Private Sub Class_Terminate()
    Restore
End Sub

'--- 只恢复计算模式的场景（用于需要事件继续生效的长任务）---
Public Sub RestoreCalculationOnly()
    On Error Resume Next
    Application.Calculation = mCalc
    Err.Clear
End Sub
