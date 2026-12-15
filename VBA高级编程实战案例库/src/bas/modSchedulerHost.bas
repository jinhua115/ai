Attribute VB_Name = "modSchedulerHost"
'============================================================
' 模块：modSchedulerHost                                  [骨架]
' 来源：第 4 章 案例 4.4
' 依赖：clsScheduler / modError
' 说明：必须放在标准模块，Application.OnTime 只认标准模块过程。
'       Heartbeat 的名字被 clsScheduler 硬编码引用，不要改。
'============================================================
Option Explicit

Public gScheduler As clsScheduler

Public Function Scheduler() As clsScheduler
    ' TODO 案例 4.4
End Function

Public Sub Heartbeat()
    ' TODO 案例 4.4
End Sub

Public Sub StartScheduler()
    ' TODO 案例 4.4
End Sub

Public Sub StopScheduler()
    ' TODO 案例 4.4
End Sub
