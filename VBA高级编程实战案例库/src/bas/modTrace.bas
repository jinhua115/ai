Attribute VB_Name = "modTrace"
'============================================================
' 模块名：modTrace
' 说  明：手工调用栈，用于错误日志回溯
' 用  法：
'   Sub Foo()
'       modTrace.Enter "Foo"
'       On Error GoTo EH
'       ...
'   CleanExit:
'       modTrace.Leave
'       Exit Sub
'   EH:
'       modError.Handle "Foo"
'   End Sub
'============================================================
Option Explicit

Private mStack As Collection
Private mEnabled As Boolean

Public Property Get Enabled() As Boolean
    Enabled = mEnabled
End Property

Public Property Let Enabled(ByVal v As Boolean)
    mEnabled = v
End Property

Private Sub EnsureStack()
    If mStack Is Nothing Then Set mStack = New Collection
End Sub

Public Sub Enter(ByVal procName As String)
    If Not mEnabled Then Exit Sub
    EnsureStack
    mStack.Add procName
End Sub

Public Sub Leave()
    If Not mEnabled Then Exit Sub
    If mStack Is Nothing Then Exit Sub
    If mStack.Count > 0 Then mStack.Remove mStack.Count
End Sub

Public Sub Reset()
    If mStack Is Nothing Then Exit Sub
    Set mStack = Nothing
End Sub

'--- 返回 "A -> B -> C" 形式的调用链 ---
Public Function StackText() As String
    Dim i As Long
    Dim s As String
    If mStack Is Nothing Then Exit Function
    For i = 1 To mStack.Count
        If Len(s) > 0 Then s = s & " -> "
        s = s & CStr(mStack(i))
    Next i
    StackText = s
End Function

Public Function Depth() As Long
    If mStack Is Nothing Then Exit Function
    Depth = mStack.Count
End Function
