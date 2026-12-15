Attribute VB_Name = "modLogger"
'============================================================
' 模块：modLogger                                         [骨架]
' 来源：第 3 章 案例 3.2  分级日志器
' 依赖：clsLogger
' 说明：clsLogger 的静态门面，业务代码只依赖本模块。
'       枚举放标准模块才能被全工程引用。
'============================================================
Option Explicit

Public Enum LogLevel
    llDebug = 0
    llInfo = 1
    llWarn = 2
    llError = 3
    llOff = 9
End Enum

Private mLogger As clsLogger

Public Property Get Instance() As clsLogger
    ' TODO 案例 3.2
End Property

Public Sub Init(Optional ByVal path As String = "", Optional ByVal level As LogLevel = llInfo)
    ' TODO 案例 3.2
End Sub

Private Function DefaultLogPath() As String
    ' TODO 案例 3.2
End Function

'--- 注意：Debug 是保留字，所以叫 Debug_ ---
Public Sub Debug_(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Info(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Warn(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

'--- 注意：Error 是保留字，所以叫 ErrorLog ---
Public Sub ErrorLog(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Flush()
    ' TODO 案例 3.2
End Sub

Public Sub Shutdown()
    ' TODO 案例 3.2
End Sub
