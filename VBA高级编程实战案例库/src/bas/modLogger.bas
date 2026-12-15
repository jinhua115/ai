Attribute VB_Name = "modLogger"
'============================================================
' 模块名：modLogger
' 说  明：clsLogger 的静态门面，业务代码直接调用
'============================================================
Option Explicit

'--- 日志级别（枚举必须在标准模块中，全工程可见）---
Public Enum LogLevel
    llDebug = 0
    llInfo = 1
    llWarn = 2
    llError = 3
    llOff = 9
End Enum

Private mLogger As clsLogger

Public Property Get Instance() As clsLogger
    If mLogger Is Nothing Then
        Set mLogger = New clsLogger
        mLogger.Init DefaultLogPath(), llInfo
    End If
    Set Instance = mLogger
End Property

Public Sub Init(Optional ByVal path As String = "", Optional ByVal level As LogLevel = llInfo)
    Set mLogger = New clsLogger
    If Len(path) = 0 Then path = DefaultLogPath()
    mLogger.Init path, level
End Sub

Private Function DefaultLogPath() As String
    Dim base As String
    On Error Resume Next
    base = ThisWorkbook.Path
    If Len(base) = 0 Then base = Environ$("TEMP")
    If Len(base) = 0 Then base = "C:\Temp"
    Err.Clear
    DefaultLogPath = base & Application.PathSeparator & "logs" & _
                     Application.PathSeparator & "app_" & _
                     Format$(Date, "yyyymmdd") & ".log"
End Function

Public Sub Debug_(ByVal proc As String, ByVal msg As String)
    Instance.Debug_ proc, msg
End Sub

Public Sub Info(ByVal proc As String, ByVal msg As String)
    Instance.Info proc, msg
End Sub

Public Sub Warn(ByVal proc As String, ByVal msg As String)
    Instance.Warn proc, msg
End Sub

'--- 注意：不能命名为 Error，Error 是 VBA 语句保留字 ---
Public Sub ErrorLog(ByVal proc As String, ByVal msg As String)
    Instance.Error_ proc, msg
End Sub

Public Sub Flush()
    If mLogger Is Nothing Then Exit Sub
    mLogger.Flush
End Sub

Public Sub Shutdown()
    Set mLogger = Nothing
End Sub
