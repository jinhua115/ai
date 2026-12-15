Attribute VB_Name = "modGuard"
'============================================================
' 模块：modGuard                                          [骨架]
' 来源：第 3 章 案例 3.3
' 依赖：clsGuard
' 说明：Begin 用于单过程；Acquire / Release 用于多过程共享，
'       内部按引用计数，归零时才真正恢复。
'============================================================
Option Explicit

Private mDepth As Long
Private mShared As clsGuard

Public Function Begin(Optional ByVal tag As String = "", _
                      Optional ByVal freezeCalculation As Boolean = True) As clsGuard
    ' TODO 案例 3.3
End Function

Public Function Acquire(Optional ByVal tag As String = "") As Long
    ' TODO 案例 3.3
End Function

Public Sub Release()
    ' TODO 案例 3.3
End Sub
