VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsProgress"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsProgress                                     [骨架]
' 来源：第 6 章 案例 6.3  可取消的进度条
' 依赖：frmProgress（需自行新建窗体，控件见正文）
' 说明：frmProgress 只有 lblMsg / fraBar / lblBar / btnCancel
'       四个控件，并声明 Event Cancelled。
'       若暂不建窗体，可把 mForm 改成 Object，SetProgress 走
'       Application.StatusBar 分支。
'============================================================
Option Explicit

Private mForm As frmProgress
Private mCancelled As Boolean
Private mActive As Boolean

Public Sub Begin(ByVal title As String, ByVal total As Long)
    ' TODO 案例 6.3
End Sub

Public Sub Step(ByVal msg As String, ByVal current As Long)
    ' TODO 案例 6.3
End Sub

Public Function IsCancelled() As Boolean
    ' TODO 案例 6.3
End Function

'--- 不能叫 End（保留字）---
Public Sub End_()
    ' TODO 案例 6.3
End Sub
