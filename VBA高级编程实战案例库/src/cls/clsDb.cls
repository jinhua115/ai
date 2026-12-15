VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsDb"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsDb
' 说  明：ADO 数据访问层（后期绑定，免引用）
'============================================================
Option Explicit

'--- ADO 常量（后期绑定下无法引用 adStateOpen 等，需自备）---
Private Const adStateOpen As Long = 1
Private Const adCmdText As Long = 1
Private Const adExecuteNoRecords As Long = &H80
Private Const adVarWChar As Long = 202
Private Const adDouble As Long = 5
Private Const adBoolean As Long = 11
Private Const adDBTimeStamp As Long = 135
Private Const adInteger As Long = 3
Private Const adBigInt As Long = 20
Private Const adVarBinary As Long = 204

Private mConn As Object
Private mConnStr As String
Private mCmdTimeout As Long
Private mLastError As String
Private mInTrans As Boolean

Private Sub Class_Initialize()
    mCmdTimeout = 60
End Sub

Private Sub Class_Terminate()
    Close_
End Sub

Public Property Get LastError_() As String
    LastError_ = mLastError
End Property

Public Property Get InTransaction() As Boolean
    InTransaction = mInTrans
End Property

Public Property Get ConnectionString_() As String
    ConnectionString_ = mConnStr
End Property

Public Property Let CommandTimeout(ByVal v As Long)
    mCmdTimeout = v
    On Error Resume Next
    If Not mConn Is Nothing Then mConn.CommandTimeout = v
    Err.Clear
End Property

Public Property Get IsOpen() As Boolean
    If mConn Is Nothing Then Exit Property
    On Error Resume Next
    IsOpen = (mConn.State = adStateOpen)
    Err.Clear
End Property

'============================================================
' 连接字符串工厂
'============================================================
Public Function ExcelConnString(ByVal filePath As String, _
                                Optional ByVal hasHeader As Boolean = True, _
                                Optional ByVal readOnly As Boolean = True) As String
    ' IMEX=1：混合类型列按文本读取，避免 "00123" 变成 123
    ExcelConnString = "Provider=Microsoft.ACE.OLEDB.12.0;" & _
                      "Data Source=" & filePath & ";" & _
                      "Extended Properties=""Excel 12.0 Xml;HDR=" & _
                      IIf(hasHeader, "YES", "NO") & ";IMEX=" & _
                      IIf(readOnly, "1", "0") & """;"
End Function

Public Function AccessConnString(ByVal filePath As String) As String
    AccessConnString = "Provider=Microsoft.ACE.OLEDB.12.0;" & _
                       "Data Source=" & filePath & ";"
End Function

Public Function SqlServerConnString(ByVal server As String, ByVal database As String, _
                                    Optional ByVal useWindowsAuth As Boolean = True, _
                                    Optional ByVal user As String = "", _
                                    Optional ByVal password As String = "") As String
    If useWindowsAuth Then
        SqlServerConnString = "Provider=MSOLEDBSQL;Server=" & server & _
                              ";Database=" & database & ";Trusted_Connection=Yes;" & _
                              "Encrypt=Optional;"
    Else
        SqlServerConnString = "Provider=MSOLEDBSQL;Server=" & server & _
                              ";Database=" & database & ";UID=" & user & _
                              ";PWD=" & password & ";Encrypt=Optional;"
    End If
End Function

Public Function SqliteConnString(ByVal filePath As String) As String
    SqliteConnString = "DRIVER={SQLite3 ODBC Driver};Database=" & filePath & ";"
End Function

'============================================================
' 打开 / 关闭
'============================================================
Public Function Open_(ByVal connStr As String) As Boolean
    Const PROC$ = "clsDb.Open_"
    On Error GoTo EH

    Close_
    mConnStr = connStr
    Set mConn = CreateObject("ADODB.Connection")
    mConn.ConnectionTimeout = 30
    mConn.CommandTimeout = mCmdTimeout
    mConn.Open connStr

    Open_ = True
    Exit Function
EH:
    mLastError = Err.Description
    modError.Handle PROC
End Function

Public Sub Close_()
    On Error Resume Next
    If mInTrans Then
        mConn.RollbackTrans
        mInTrans = False
    End If
    If Not mConn Is Nothing Then
        If mConn.State = adStateOpen Then mConn.Close
    End If
    Set mConn = Nothing
    Err.Clear
End Sub

Private Function RequireOpen() As Boolean
    If IsOpen Then
        RequireOpen = True
    Else
        modError.Throw "连接未打开", "clsDb"
    End If
End Function

'============================================================
' 执行（无返回）：INSERT / UPDATE / DELETE / DDL
'============================================================
Public Function Execute(ByVal sql As String) As Long
    Const PROC$ = "clsDb.Execute"
    Dim n As Long
    On Error GoTo EH

    If Not RequireOpen() Then Exit Function
    mConn.Execute sql, n, adCmdText Or adExecuteNoRecords
    Execute = n
    Exit Function
EH:
    mLastError = Err.Description & " | SQL=" & sql
    modError.Handle PROC, True
End Function

'============================================================
' 查询：返回 Recordset（调用方负责关闭）
'============================================================
Public Function Query(ByVal sql As String) As Object
    Const PROC$ = "clsDb.Query"
    On Error GoTo EH

    If Not RequireOpen() Then Exit Function
    Set Query = mConn.Execute(sql)
    Exit Function
EH:
    mLastError = Err.Description & " | SQL=" & sql
    modError.Handle PROC, True
End Function

'============================================================
' Recordset -> 二维数组（含表头行）
'   GetRows 返回 (列, 行) 的 0 基数组，此处转置成 (行, 列) 1 基
'============================================================
Public Function RecordsetToArray(ByVal rs As Object) As Variant
    Dim data As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim dst() As Variant

    If rs Is Nothing Then Exit Function
    If rs.State = 0 Then Exit Function   ' 已关闭
    If rs.EOF And rs.BOF Then Exit Function

    data = rs.GetRows()                  ' (col, row)，均 0 基
    c = UBound(data, 1) - LBound(data, 1) + 1
    r = UBound(data, 2) - LBound(data, 2) + 1

    ReDim dst(1 To r + 1, 1 To c)
    For j = 1 To c
        dst(1, j) = rs.Fields(j - 1).Name
    Next j
    For i = 1 To r
        For j = 1 To c
            dst(i + 1, j) = data(j - 1, i - 1)
        Next j
    Next i

    RecordsetToArray = dst
End Function

'--- 直接把 Recordset 写到工作表（比数组更快，适合大结果集）---
Public Sub RecordsetToRange(ByVal rs As Object, ByVal anchor As Range)
    If rs Is Nothing Then Exit Sub
    If rs.EOF Then Exit Sub
    anchor.CopyFromRecordset rs
End Sub

'============================================================
' 事务
'============================================================
Public Sub BeginTrans()
    If Not RequireOpen() Then Exit Sub
    If mInTrans Then Exit Sub
    mConn.BeginTrans
    mInTrans = True
End Sub

Public Sub CommitTrans()
    If Not mInTrans Then Exit Sub
    On Error GoTo EH
    mConn.CommitTrans
    mInTrans = False
    Exit Sub
EH:
    modError.Handle "clsDb.CommitTrans", True
End Sub

Public Sub RollbackTrans()
    If Not mInTrans Then Exit Sub
    On Error Resume Next
    mConn.RollbackTrans
    mInTrans = False
    Err.Clear
End Sub

'============================================================
' 参数化查询
'   sql    : 用 ? 作为占位符（OLEDB 按位置绑定）
'   params : 与 ? 顺序一致的参数值
'============================================================
Public Function QueryParams(ByVal sql As String, ParamArray params() As Variant) As Object
    Const PROC$ = "clsDb.QueryParams"
    Dim cmd As Object
    On Error GoTo EH

    If Not RequireOpen() Then Exit Function

    Set cmd = CreateObject("ADODB.Command")
    Set cmd.ActiveConnection = mConn
    cmd.CommandType = adCmdText
    cmd.CommandTimeout = mCmdTimeout
    cmd.CommandText = sql

    AppendParameters cmd, params

    Set QueryParams = cmd.Execute
    Exit Function
EH:
    mLastError = Err.Description & " | SQL=" & sql
    modError.Handle PROC, True
End Function

'--- 参数化执行（无返回），返回受影响行数 ---
Public Function ExecuteParams(ByVal sql As String, ParamArray params() As Variant) As Long
    Const PROC$ = "clsDb.ExecuteParams"
    Dim cmd As Object
    Dim n As Long
    On Error GoTo EH

    If Not RequireOpen() Then Exit Function

    Set cmd = CreateObject("ADODB.Command")
    Set cmd.ActiveConnection = mConn
    cmd.CommandType = adCmdText
    cmd.CommandTimeout = mCmdTimeout
    cmd.CommandText = sql

    AppendParameters cmd, params
    cmd.Execute n, , adCmdText Or adExecuteNoRecords

    ExecuteParams = n
    Exit Function
EH:
    mLastError = Err.Description & " | SQL=" & sql
    modError.Handle PROC, True
End Function

Private Sub AppendParameters(ByVal cmd As Object, ByRef params() As Variant)
    Dim i As Long
    Dim p As Object
    Dim v As Variant

    If UBound(params) < LBound(params) Then Exit Sub

    For i = LBound(params) To UBound(params)
        v = params(i)
        Set p = cmd.CreateParameter("p" & i)
        AssignParamType p, v
        cmd.Parameters.Append p
    Next i
End Sub

'--- 按值的实际类型设置参数类型与值 ---
Private Sub AssignParamType(ByVal p As Object, ByRef v As Variant)
    Dim t As VbVarType

    If IsNull(v) Then
        p.Type = adVarWChar
        p.Size = 1
        p.Value = Null
        Exit Sub
    End If

    If IsEmpty(v) Then
        p.Type = adVarWChar
        p.Size = 1
        p.Value = Null
        Exit Sub
    End If

    t = VarType(v)

    Select Case t
        Case vbBoolean
            p.Type = adBoolean
            p.Value = v
        Case vbDate
            p.Type = adDBTimeStamp
            p.Value = v
        Case vbByte, vbInteger, vbLong
            p.Type = adInteger
            p.Value = CLng(v)
        Case vbSingle, vbDouble, vbCurrency, vbDecimal
            p.Type = adDouble
            p.Value = CDbl(v)
        Case Else
            ' 字符串统一按 Unicode 变长字符串，长度取实际长度（上限 8000）
            Dim s As String
            s = CStr(v)
            p.Type = adVarWChar
            p.Size = IIf(Len(s) = 0, 1, Len(s))
            p.Value = s
    End Select
End Sub
