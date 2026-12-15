VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "IPlugin"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：IPlugin                                         [骨架]
' 来源：第 7 章 案例 7.3  插件化架构
' 依赖：无
' 说明：同类工程内的插件契约。跨工作簿插件走 xlam + 约定入口
'       （Plugin_Info / Plugin_Run），见 modPluginHost。
'============================================================
Option Explicit

Public Property Get PluginId() As String
End Property

Public Property Get DisplayName() As String
End Property

Public Property Get Version() As String
End Property

Public Sub Initialize(ByRef host As Object)
End Sub

Public Sub Run(ByRef args As Object)
End Sub

Public Sub Shutdown()
End Sub
