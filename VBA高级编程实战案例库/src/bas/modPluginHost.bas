Attribute VB_Name = "modPluginHost"
'============================================================
' 模块：modPluginHost                                     [骨架]
' 来源：第 7 章 案例 7.3
' 依赖：clsPluginInfo / modApp / modLogger / modError
' 约定：插件 .xlam 必须提供两个公共过程
'         Plugin_Info() As Object   -> Dictionary(id/name/version)
'         Plugin_Run(ByVal args As Object)
' 说明：VBA 没有反射，不能按类名字符串 New，所以走
'       Application.Run("'工作簿名'!过程名")，单引号不能省。
'============================================================
Option Explicit

Private mPlugins As Object
Private mContext As Object

Private Sub EnsureInit()
    ' TODO 案例 7.3
End Sub

Public Property Get PluginCount() As Long
    ' TODO 案例 7.3
End Property

Public Property Get Context() As Object
    ' TODO 案例 7.3
End Property

Public Function LoadAll(ByVal pluginFolder As String) As Long
    ' TODO 案例 7.3
End Function

Private Function LoadOne(ByVal path As String) As Boolean
    ' TODO 案例 7.3
End Function

Public Function RunPlugin(ByVal pluginId As String, _
                          Optional ByRef args As Object = Nothing) As Boolean
    ' TODO 案例 7.3
End Function

Public Sub SetEnabled(ByVal pluginId As String, ByVal enabled As Boolean)
    ' TODO 案例 7.3
End Sub

Public Function ListPlugins() As Variant
    ' TODO 案例 7.3
End Function
