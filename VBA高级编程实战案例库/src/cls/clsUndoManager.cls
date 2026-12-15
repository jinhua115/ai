VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsUndoManager"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsUndoManager                                  [骨架]
' 来源：第 6 章 案例 6.4
' 依赖：clsUndoEntry / modLogger / modError
' 说明：新操作会清空重做链；撤销时用 mApplying 短路
'       Worksheet_Change，否则递归记录。
'       必须同时限制深度与总字节数，否则 10 万行 × 20 层会撑爆内存。
'============================================================
Option Explicit

Private mUndo As Collection
Private mRedo As Collection
Private mMaxDepth As Long
Private mMaxBytes As Double
Private mBytes As Double
Private mApplying As Boolean

Private Sub Class_Initialize()
    ' TODO 案例 6.4
End Sub

Public Property Get CanUndo() As Boolean
    ' TODO 案例 6.4
End Property

Public Property Get CanRedo() As Boolean
    ' TODO 案例 6.4
End Property

Public Property Get UndoCount() As Long
    ' TODO 案例 6.4
End Property

Public Property Get RedoCount() As Long
    ' TODO 案例 6.4
End Property

Public Property Let MaxDepth(ByVal v As Long)
    ' TODO 案例 6.4
End Property

Public Property Let MaxBytes(ByVal v As Double)
    ' TODO 案例 6.4
End Property

Public Property Get IsApplying() As Boolean
    ' TODO 案例 6.4
End Property

'--- 写入之前调用 ---
Public Sub Capture(ByVal rng As Range, ByVal description As String)
    ' TODO 案例 6.4
End Sub

Public Function Undo() As Boolean
    ' TODO 案例 6.4
End Function

Public Function Redo() As Boolean
    ' TODO 案例 6.4
End Function

Public Sub ClearAll()
    ' TODO 案例 6.4
End Sub

Private Function ResolveRange(ByVal e As clsUndoEntry) As Range
    ' TODO 案例 6.4
End Function

Private Sub TrimToLimits()
    ' TODO 案例 6.4
End Sub
