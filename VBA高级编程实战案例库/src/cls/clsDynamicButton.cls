VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsDynamicButton"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsDynamicButton                                [骨架]
' 来源：第 6 章 案例 6.2  用户窗体动态控件
' 依赖：无（MSForms）
' 说明：Controls.Add 返回的控件没有 Click 事件，必须用
'       带 WithEvents 的辅助类接住。传入控件用 Property Set。
'       按钮需设 TakeFocusOnClick = False，否则拖拽会被中断。
'============================================================
Option Explicit

Public Event Clicked(ByVal index As Long)
Public Event DragStart(ByVal index As Long, ByVal y As Single)
Public Event Dragging(ByVal index As Long, ByVal y As Single)
Public Event DragEnd(ByVal index As Long, ByVal y As Single)

Private WithEvents mBtn As MSForms.CommandButton
Private mIndex As Long

Public Property Let Index(ByVal v As Long)
    ' TODO 案例 6.2
End Property

Public Property Get Index() As Long
    ' TODO 案例 6.2
End Property

Public Property Set Button(ByVal b As MSForms.CommandButton)
    ' TODO 案例 6.2
End Property

Private Sub mBtn_Click()
    ' TODO 案例 6.2
End Sub

Private Sub mBtn_MouseDown(ByVal Button As Integer, ByVal Shift As Integer, _
                           ByVal X As Single, ByVal Y As Single)
    ' TODO 案例 6.2
End Sub

Private Sub mBtn_MouseMove(ByVal Button As Integer, ByVal Shift As Integer, _
                           ByVal X As Single, ByVal Y As Single)
    ' TODO 案例 6.2
End Sub

Private Sub mBtn_MouseUp(ByVal Button As Integer, ByVal Shift As Integer, _
                         ByVal X As Single, ByVal Y As Single)
    ' TODO 案例 6.2
End Sub
