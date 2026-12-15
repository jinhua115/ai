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
' 类模块：clsDb                                           [骨架]
' 来源：第 5 章 案例 5.1 / 5.2
' 依赖：modError / modLogger / modArray2D / modRangeIO
' 说明：全后期绑定（CreateObject），避免交付时「缺少引用」。
'       后期绑定下拿不到 ADO 常量，模块内自备。
'       事务不支持嵌套，mInTrans 已做保护。
'============================================================
Option Explicit

Private Const adStateOpen As Long = 1
Private Const adCmdText As Long = 1
Private Const adExecuteNoRecords As Long = &H80
Private Const adVarWChar As Long = 202
Private Const adLongVarWChar As Long = 203
Private Const adDouble As Long = 5
Private Const adBoolean As Long = 11
Private Const adDBTimeStamp As Long = 135
Private Const adInteger As Long = 3
Private Const adVarBinary As Long = 204

Private mConn As Object
Private mConnStr As String
Private mCmdTimeout As Long
Private mLastError As String
Private mInTrans As Boolean

Private Sub Class_Initialize()
    ' TODO 案例 5.1
End Sub

Private Sub Class_Terminate()
    ' TODO 案例 5.1
End Sub

Public Property Get LastError_() As String
    ' TODO 案例 5.1
End Property

Public Property Get InTransaction() As Boolean
    ' TODO 案例 5.1
End Property

Public Property Get ConnectionString_() As String
    ' TODO 案例 5.1
End Property

Public Property Let CommandTimeout(ByVal v As Long)
    ' TODO 案例 5.1
End Property

Public Property Get IsOpen() As Boolean
    ' TODO 案例 5.1
End Property

'==================== 连接字符串工厂 ====================
Public Function ExcelConnString(ByVal filePath As String, _
                                Optional ByVal hasHeader As Boolean = True, _
                                Optional ByVal readOnly As Boolean = True) As String
    ' TODO 案例 5.1
End Function

Public Function AccessConnString(ByVal filePath As String) As String
    ' TODO 案例 5.1
End Function

Public Function SqlServerConnString(ByVal server As String, ByVal database As String, _
                                    Optional ByVal useWindowsAuth As Boolean = True, _
                                    Optional ByVal user As String = "", _
                                    Optional ByVal password As String = "") As String
    ' TODO 案例 5.1
End Function

Public Function SqliteConnString(ByVal filePath As String) As String
    ' TODO 案例 5.1
End Function

'==================== 生命周期 ====================
'--- 不能叫 Open（保留字）---
Public Function Open_(ByVal connStr As String) As Boolean
    ' TODO 案例 5.1
End Function

Public Sub Close_()
    ' TODO 案例 5.1
End Sub

Private Function RequireOpen() As Boolean
    ' TODO 案例 5.1
End Function

'==================== 执行 ====================
Public Function Execute(ByVal sql As String) As Long
    ' TODO 案例 5.1
End Function

Public Function Query(ByVal sql As String) As Object
    ' TODO 案例 5.1
End Function

'--- 注意 GetRows 返回 (列, 行)，此处转置成 (行, 列) 并补表头 ---
Public Function RecordsetToArray(ByVal rs As Object) As Variant
    ' TODO 案例 5.1
End Function

Public Sub RecordsetToRange(ByVal rs As Object, ByVal anchor As Range)
    ' TODO 案例 5.1
End Sub

'==================== 参数化（防注入）====================
Public Function QueryParams(ByVal sql As String, ParamArray params() As Variant) As Object
    ' TODO 案例 5.2
End Function

Public Function ExecuteParams(ByVal sql As String, ParamArray params() As Variant) As Long
    ' TODO 案例 5.2
End Function

Private Sub AppendParameters(ByVal cmd As Object, ByRef params() As Variant)
    ' TODO 案例 5.2
End Sub

Private Sub AssignParamType(ByVal p As Object, ByRef v As Variant)
    ' TODO 案例 5.2
End Sub

'==================== 事务 ====================
Public Sub BeginTrans()
    ' TODO 案例 5.1
End Sub

Public Sub CommitTrans()
    ' TODO 案例 5.1
End Sub

Public Sub RollbackTrans()
    ' TODO 案例 5.1
End Sub
