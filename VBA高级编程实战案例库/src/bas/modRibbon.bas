Attribute VB_Name = "modRibbon"
'============================================================
' 模块：modRibbon                                         [骨架]
' 来源：第 6 章 案例 6.1  自定义 Ribbon 功能区
' 依赖：modLogger / modFileDialog / modProcessorFactory / modProgress
' 说明：所有回调必须放在标准模块且为 Public。
'       签名首参固定为 IRibbonControl；toggleButton 的
'       onAction 还要多一个 pressed 参数。
'       getXxx 回调必须给 returnValue 显式赋值，否则控件永远灰。
'= 配  customUI14.xml 使用，XML 见正文案例 6.1 =
'============================================================
Option Explicit

Private mRibbon As IRibbonUI
Private mAutoMode As Boolean

'==================== 生命周期 ====================
Public Sub Ribbon_OnLoad(ByVal ribbon As IRibbonUI)
    ' TODO 案例 6.1
End Sub

'--- 让 Excel 重新调用所有 get* 回调 ---
Public Sub RefreshRibbon()
    ' TODO 案例 6.1
End Sub

Public Sub RefreshControl(ByVal controlId As String)
    ' TODO 案例 6.1
End Sub

'==================== 属性回调 ====================
Public Sub Ribbon_GetRefreshEnabled(ByVal control As IRibbonControl, ByRef returnValue As Variant)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_GetAutoPressed(ByVal control As IRibbonControl, ByRef returnValue As Variant)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_GetVerbose(ByVal control As IRibbonControl, ByRef returnValue As Variant)
    ' TODO 案例 6.1
End Sub

'==================== 动作回调 ====================
Public Sub Ribbon_OnImportCsv(ByVal control As IRibbonControl)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnImportJson(ByVal control As IRibbonControl)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnRefresh(ByVal control As IRibbonControl)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnToggleAuto(ByVal control As IRibbonControl, ByVal pressed As Boolean)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnToggleVerbose(ByVal control As IRibbonControl, ByVal pressed As Boolean)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnAbout(ByVal control As IRibbonControl)
    ' TODO 案例 6.1
End Sub

'==================== 动态菜单 ====================
Public Sub Ribbon_GetRecentMenu(ByVal control As IRibbonControl, ByVal content As Object)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnRecentClick(ByVal control As IRibbonControl)
    ' TODO 案例 6.1
End Sub

Public Sub Ribbon_OnNoop(ByVal control As IRibbonControl)
End Sub

'==================== 辅助 ====================
Private Function HasAnyData() As Boolean
    ' TODO 案例 6.1
End Function

Private Function GetFileName(ByVal path As String) As String
    ' TODO 案例 6.1
End Function

Private Function GetRecentFiles(ByVal maxCount As Long) As Variant
    ' TODO 案例 6.1
End Function
