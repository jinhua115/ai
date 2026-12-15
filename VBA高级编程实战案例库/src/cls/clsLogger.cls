VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsLogger"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsLogger
' 说  明：分级文件日志
' 依  赖：LogLevel 枚举定义在标准模块 modLogger 中
'        （枚举放在标准模块才能被全工程引用）
'============================================================
Option Explicit

Private mFso As Object
Private mStream As Object
Private mPath As String
Private mLevel As LogLevel
Private mMaxBytes As Double
Private mWritten As Double
Private mToImmediate As Boolean
Private mSessionId As String

Private Sub Class_Initialize()
    Set mFso = CreateObject("Scripting.FileSystemObject")
    mLevel = llInfo
    mMaxBytes = 5 * 1024 * 1024      ' 5 MB
    mToImmediate = True
    mSessionId = Format$(Now, "yyyymmdd_hhnnss")
End Sub

Private Sub Class_Terminate()
    CloseStream
    Set mFso = Nothing
End Sub

Public Property Get LogPath() As String
    LogPath = mPath
End Property

Public Property Get Level() As LogLevel
    Level = mLevel
End Property

Public Property Let Level(ByVal v As LogLevel)
    mLevel = v
End Property

Public Property Let ToImmediate(ByVal v As Boolean)
    mToImmediate = v
End Property

Public Property Let MaxBytes(ByVal v As Double)
    mMaxBytes = v
End Property

'--- 初始化：path 为完整文件名 ---
Public Sub Init(ByVal path As String, Optional ByVal level As LogLevel = llInfo)
    mPath = path
    mLevel = level
    EnsureDir mPath
    RotateIfNeeded
    OpenStream
End Sub

'==================== 对外接口 ====================

Public Sub Debug_(ByVal proc As String, ByVal msg As String)
    Write llDebug, "DEBUG", proc, msg
End Sub

Public Sub Info(ByVal proc As String, ByVal msg As String)
    Write llInfo, "INFO ", proc, msg
End Sub

Public Sub Warn(ByVal proc As String, ByVal msg As String)
    Write llWarn, "WARN ", proc, msg
End Sub

'--- 注意：不能命名为 Error，Error 是 VBA 语句保留字 ---
Public Sub Error_(ByVal proc As String, ByVal msg As String)
    Write llError, "ERROR", proc, msg
End Sub

'--- 显式落盘 ---
Public Sub Flush()
    On Error Resume Next
    If Not mStream Is Nothing Then mStream.Flush
    Err.Clear
End Sub

'==================== 内部实现 ====================

Private Sub Write(ByVal lv As LogLevel, ByVal lvText As String, _
                  ByVal proc As String, ByVal msg As String)
    Dim line As String
    Dim safe As String

    If lv < mLevel Then Exit Sub

    safe = Sanitize(msg)
    line = Format$(Now, "yyyy-mm-dd hh:nn:ss") & "." & _
           Format$(CLng(Timer * 1000) Mod 1000, "000") & " | " & _
           lvText & " | " & mSessionId & " | " & _
           Left$(PadRight(proc, 28), 28) & " | " & safe

    If mToImmediate Then Debug.Print line

    On Error Resume Next
    If mStream Is Nothing Then OpenStream
    If Not mStream Is Nothing Then
        mStream.WriteLine line
        mWritten = mWritten + Len(line) + 2
    End If
    Err.Clear
End Sub

'--- 去掉换行与竖线，保证一行一条日志 ---
Private Function Sanitize(ByVal s As String) As String
    s = Replace(s, vbCrLf, " \n ")
    s = Replace(s, vbCr, " \n ")
    s = Replace(s, vbLf, " \n ")
    s = Replace(s, "|", "/")
    Sanitize = s
End Function

Private Function PadRight(ByVal s As String, ByVal n As Long) As String
    If Len(s) >= n Then
        PadRight = s
    Else
        PadRight = s & String$(n - Len(s), " ")
    End If
End Function

Private Sub EnsureDir(ByVal filePath As String)
    Dim dir As String
    On Error Resume Next
    dir = mFso.GetParentFolderName(filePath)
    If Len(dir) > 0 Then
        If Not mFso.FolderExists(dir) Then mFso.CreateFolder dir
    End If
    Err.Clear
End Sub

Private Sub RotateIfNeeded()
    Dim f As Object
    Dim baseName As String
    Dim newName As String
    On Error Resume Next

    If Not mFso.FileExists(mPath) Then Exit Sub
    Set f = mFso.GetFile(mPath)
    If f.Size < mMaxBytes Then Exit Sub

    baseName = mFso.GetBaseName(mPath)
    newName = mFso.BuildPath(mFso.GetParentFolderName(mPath), _
                             baseName & "_" & Format$(Now, "yyyymmdd_hhnnss") & ".bak")
    f.Move newName
    Err.Clear
End Sub

Private Sub OpenStream()
    On Error Resume Next
    If Len(mPath) = 0 Then Exit Sub
    CloseStream
    ' 8 = ForAppending, True = 不存在则创建, 0 = ASCII
    Set mStream = mFso.OpenTextFile(mPath, 8, True, 0)
    If Err.Number <> 0 Then Set mStream = Nothing
    Err.Clear
End Sub

Private Sub CloseStream()
    On Error Resume Next
    If Not mStream Is Nothing Then mStream.Close
    Set mStream = Nothing
    Err.Clear
End Sub
