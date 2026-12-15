Attribute VB_Name = "modGuard"
'============================================================
' 模块：modGuard
' 说  明：clsGuard 的静态门面
' 用  法：
'   单过程：  Dim g As clsGuard: Set g = modGuard.Begin("xxx")
'   多过程：  modGuard.Acquire "xxx"  ...  modGuard.Release
'============================================================
Option Explicit

Private mDepth As Long
Private mShared As clsGuard

'--- 单过程用法：靠 g 离开作用域触发 Class_Terminate 自动恢复 ---
Public Function Begin(Optional ByVal tag As String = "", _
                      Optional ByVal freezeCalculation As Boolean = True) As clsGuard
    Dim g As clsGuard
    Set g = New clsGuard
    g.Begin tag, freezeCalculation
    Set Begin = g
End Function

'============================================================
' 多过程共享用法：引用计数，归零时才真正恢复
'   Acquire / Release 必须成对，异常路径也要 Release
'============================================================
Public Function Acquire(Optional ByVal tag As String = "") As Long
    If mDepth = 0 Then
        Set mShared = New clsGuard
        mShared.Begin tag
    End If
    mDepth = mDepth + 1
    Acquire = mDepth
End Function

Public Sub Release()
    If mDepth = 0 Then Exit Sub
    mDepth = mDepth - 1
    If mDepth = 0 Then
        If Not mShared Is Nothing Then mShared.Restore
        Set mShared = Nothing
    End If
End Sub
