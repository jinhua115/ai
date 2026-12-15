Attribute VB_Name = "modError"
'============================================================
' 模块名：modError
' 说  明：统一错误处理
'============================================================
Option Explicit

Private mShowToUser As Boolean
Private mRaiseUp As Boolean

Public Property Get ShowToUser() As Boolean
    ShowToUser = mShowToUser
End Property

Public Property Let ShowToUser(ByVal v As Boolean)
    mShowToUser = v
End Property

Public Property Get RaiseUp() As Boolean
    RaiseUp = mRaiseUp
End Property

Public Property Let RaiseUp(ByVal v As Boolean)
    mRaiseUp = v
End Property

'============================================================
' 抛出一个业务异常
'============================================================
Public Sub Throw(ByVal message As String, Optional ByVal source As String = "", _
                 Optional ByVal number As Long = 0)
    If number = 0 Then number = vbObjectError + 5120
    Err.Raise number, IIf(Len(source) > 0, source, "App"), message
End Sub

'============================================================
' 在 EH 段调用：捕获 Err、记录日志、可选弹窗、可选上抛
'   否决式写法：调用后不再执行后续代码
'============================================================
Public Sub Handle(ByVal procName As String, Optional ByVal reRaise As Boolean = False)
    Dim n As Long, d As String, s As String
    Dim lineNo As Long
    Dim ctx As String
    Dim msg As String

    ' 1) 立刻快照，避免后续调用覆盖 Err
    n = Err.Number
    d = Err.Description
    s = Err.Source
    lineNo = Erl

    If n = 0 Then Exit Sub          ' 无错误（误调用），直接返回

    ' 2) 组装上下文
    ctx = "过程=" & procName & _
          "; 来源=" & s & _
          "; 行号=" & lineNo & _
          "; 文件=" & ThisWorkbook.Name & _
          "; 工作表=" & SafeActiveSheetName() & _
          "; 版本=" & Application.Version & _
          "; 位数=" & Environ$("PROCESSOR_ARCHITECTURE")
    msg = "[" & n & "] " & d & "  {" & ctx & "}"

    ' 3) 落日志（含调用栈）
    modLogger.ErrorLog procName, msg & "  调用栈: " & modTrace.StackText
    modLogger.ErrorLog procName, "堆栈深度: " & modTrace.Depth()

    ' 4) 面向用户
    If mShowToUser Then
        MsgBox "操作失败：" & vbCrLf & vbCrLf & _
               d & vbCrLf & vbCrLf & _
               "错误号 " & n & "，详见日志。", _
               vbCritical + vbOKOnly, "错误"
    End If

    ' 5) 上抛
    If reRaise Then
        Err.Raise n, s, d
    End If

    Err.Clear
End Sub

'--- 当前表名，处理「没有活动表」的极端情况 ---
Private Function SafeActiveSheetName() As String
    On Error Resume Next
    SafeActiveSheetName = ActiveSheet.Name
    If Err.Number <> 0 Then SafeActiveSheetName = "<none>"
    Err.Clear
End Function

'============================================================
' 包装任意过程：把「无错误处理的外部调用」也纳入日志
'============================================================
Public Function TryRun(ByVal procName As String, ParamArray args() As Variant) As Boolean
    Dim i As Long
    On Error GoTo EH

    Select Case UBound(args) - LBound(args) + 1
        Case 0: Application.Run procName
        Case 1: Application.Run procName, args(0)
        Case 2: Application.Run procName, args(0), args(1)
        Case 3: Application.Run procName, args(0), args(1), args(2)
        Case Else
            Throw "TryRun 最多支持 3 个参数", "modError.TryRun"
    End Select

    TryRun = True
    Exit Function
EH:
    Handle procName & "(TryRun)", False
    TryRun = False
End Function
