Attribute VB_Name = "modRegistry"
'============================================================
' 模块：modRegistry                                       [骨架]
' 来源：第 4 章 案例 4.3
' 依赖：modError
' 说明：基于 WScript.Shell，免 API。用户级设置一律用 HKCU，
'       HKLM 需要管理员权限。
'============================================================
Option Explicit

Private Const APP_KEY As String = "Software\MyCompany\MyAddin"

Private Function Shell() As Object
    ' TODO 案例 4.3
End Function

Public Function ReadStr(ByVal key As String, Optional ByVal defaultValue As String = "") As String
    ' TODO 案例 4.3
End Function

Public Function WriteStr(ByVal key As String, ByVal value As String) As Boolean
    ' TODO 案例 4.3
End Function

Public Function ReadLong(ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    ' TODO 案例 4.3
End Function

Public Function WriteLong(ByVal key As String, ByVal value As Long) As Boolean
    ' TODO 案例 4.3
End Function

'--- VBIDE 自动化（案例 7.2）必须先开启此信任设置 ---
Public Function IsVbomTrusted() As Boolean
    ' TODO 案例 4.3
End Function
