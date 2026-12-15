VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsScheduler"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsScheduler                                    [骨架]
' 来源：第 4 章 案例 4.4
' 依赖：clsScheduledTask / modError / modLogger
' 说明：单心跳模型。不要给每个任务排 OnTime，否则任务数量
'       失控且无法统一取消。重排前必须先取消旧的排程。
'       注意：OnTime 只能调用标准模块的公共过程，
'       所以心跳回调固定在 modSchedulerHost.Heartbeat。
'============================================================
Option Explicit

Private mTasks As Object
Private mRunning As Boolean
Private mPendingAt As Date
Private mHeartbeatSec As Long

Private Sub Class_Initialize()
    ' TODO 案例 4.4
End Sub

Public Property Get IsRunning() As Boolean
    ' TODO 案例 4.4
End Property

Public Property Get PendingAt() As Date
    ' TODO 案例 4.4
End Property

Public Property Get TaskCount() As Long
    ' TODO 案例 4.4
End Property

Public Sub Register(ByVal name As String, ByVal procName As String, _
                    Optional ByVal intervalSec As Long = 5, _
                    Optional ByVal runImmediately As Boolean = False)
    ' TODO 案例 4.4
End Sub

Public Sub Unregister(ByVal name As String)
    ' TODO 案例 4.4
End Sub

Public Sub Start(Optional ByVal heartbeatSec As Long = 1)
    ' TODO 案例 4.4
End Sub

'--- 不能叫 Stop（保留字）---
Public Sub StopAll()
    ' TODO 案例 4.4
End Sub

Public Sub CancelPending()
    ' TODO 案例 4.4
End Sub

Private Sub ScheduleNext()
    ' TODO 案例 4.4
End Sub

'--- 心跳入口：由 modSchedulerHost.Heartbeat 转发调用 ---
Public Sub Pump(ByVal nowTime As Date)
    ' TODO 案例 4.4
End Sub
