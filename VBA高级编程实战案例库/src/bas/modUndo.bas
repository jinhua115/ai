Attribute VB_Name = "modUndo"
'============================================================
' 模块：modUndo                                           [骨架]
' 来源：第 6 章 案例 6.4
' 依赖：clsUndoManager / modRibbon
' 说明：覆盖 Ctrl+Z 会破坏 Excel 原生撤销，建议改用 Ctrl+Shift+Z
'       或在 Ribbon 上放按钮。
'============================================================
Option Explicit

Private mUndo As clsUndoManager

Public Function Undoer() As clsUndoManager
    ' TODO 案例 6.4
End Function

'--- 业务代码里：写入前先记录 ---
Public Sub SafeWrite(ByVal rng As Range, ByVal data As Variant, ByVal desc As String)
    ' TODO 案例 6.4
End Sub

Public Sub DoUndo()
    ' TODO 案例 6.4
End Sub

Public Sub DoRedo()
    ' TODO 案例 6.4
End Sub

Public Sub BindUndoKeys()
    ' TODO 案例 6.4
End Sub

Public Sub UnbindUndoKeys()
    ' TODO 案例 6.4
End Sub
