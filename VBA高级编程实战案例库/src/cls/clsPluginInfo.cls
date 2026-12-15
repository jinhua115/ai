VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsPluginInfo"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsPluginInfo                                   [骨架]
' 来源：第 7 章 案例 7.3
' 依赖：无
'============================================================
Option Explicit

Public PluginId As String
Public DisplayName As String
Public Version As String
Public WorkbookPath As String
Public Loaded As Boolean
Public Enabled As Boolean
Public LastError As String
