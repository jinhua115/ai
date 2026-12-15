VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsScheduledTask"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsScheduledTask                                [骨架]
' 来源：第 4 章 案例 4.4  高精度计时与任务调度器
' 依赖：无
' 说明：纯数据对象，字段全部 Public。
'============================================================
Option Explicit

Public Name As String
Public ProcName As String
Public IntervalSec As Long
Public NextRun As Date
Public LastRun As Date
Public RunCount As Long
Public FailCount As Long
Public Enabled As Boolean

Private Sub Class_Initialize()
    ' TODO 案例 4.4
End Sub
