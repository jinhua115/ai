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
' 类模块：clsLogger                                       [骨架]
' 来源：第 3 章 案例 3.2
' 依赖：modLogger（LogLevel 枚举）
' 说明：整个会话只保持一个 TextStream，避免每条日志开关文件；
'       WriteLine 会写 CrLf，消息内部换行由 Sanitize 抹平。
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
    ' TODO 案例 3.2
End Sub

Private Sub Class_Terminate()
    ' TODO 案例 3.2
End Sub

Public Property Get LogPath() As String
    ' TODO 案例 3.2
End Property

Public Property Get Level() As LogLevel
    ' TODO 案例 3.2
End Property

Public Property Let Level(ByVal v As LogLevel)
    ' TODO 案例 3.2
End Property

Public Property Let ToImmediate(ByVal v As Boolean)
    ' TODO 案例 3.2
End Property

Public Property Let MaxBytes(ByVal v As Double)
    ' TODO 案例 3.2
End Property

Public Sub Init(ByVal path As String, Optional ByVal level As LogLevel = llInfo)
    ' TODO 案例 3.2
End Sub

Public Sub Debug_(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Info(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Warn(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Error_(ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Public Sub Flush()
    ' TODO 案例 3.2
End Sub

Private Sub Write(ByVal lv As LogLevel, ByVal lvText As String, _
                  ByVal proc As String, ByVal msg As String)
    ' TODO 案例 3.2
End Sub

Private Function Sanitize(ByVal s As String) As String
    ' TODO 案例 3.2
End Function

Private Function PadRight(ByVal s As String, ByVal n As Long) As String
    ' TODO 案例 3.2
End Function

Private Sub EnsureDir(ByVal filePath As String)
    ' TODO 案例 3.2
End Sub

Private Sub RotateIfNeeded()
    ' TODO 案例 3.2
End Sub

Private Sub OpenStream()
    ' TODO 案例 3.2
End Sub

Private Sub CloseStream()
    ' TODO 案例 3.2
End Sub
