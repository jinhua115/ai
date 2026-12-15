VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsConfig"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsConfig
' 说  明：键值配置中心
'============================================================
Option Explicit

Private mData As Object          ' Dictionary: 完整键 -> 值
Private mLoaded As Boolean
Private mEnv As String
Private mSheetName As String

Private Sub Class_Initialize()
    Set mData = CreateObject("Scripting.Dictionary")
    mData.CompareMode = 1
    mEnv = "Default"
    mSheetName = "_Config"
End Sub

Public Property Get EnvironmentName() As String
    EnvironmentName = mEnv
End Property

Public Property Let EnvironmentName(ByVal v As String)
    mEnv = v
End Property

'============================================================
' 从工作表加载
'   A 列 Key / B 列 Value / C 列 Type / D 列 Scope
'   Type  : string / long / double / boolean / date
'   Scope : 留空 = 所有环境；否则仅在对应环境生效
'============================================================
Public Sub Load(Optional ByVal wb As Workbook = Nothing)
    Const PROC$ = "clsConfig.Load"
    Dim ws As Worksheet
    Dim lastRow As Long
    Dim i As Long
    Dim raw As Variant
    Dim key As String
    Dim scope As String
    Dim typ As String

    On Error GoTo EH

    If wb Is Nothing Then Set wb = ThisWorkbook
    On Error Resume Next
    Set ws = wb.Worksheets(mSheetName)
    On Error GoTo EH

    If ws Is Nothing Then
        mLoaded = True
        Exit Sub
    End If

    If ws.Visible = xlSheetVisible Then
        modLogger.Warn PROC, "配置表 " & mSheetName & " 应为隐藏状态"
    End If

    lastRow = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
    If lastRow < 2 Then
        mLoaded = True
        Exit Sub
    End If

    raw = modRangeIO.ReadRange(ws.Range("A2:D" & lastRow))
    mData.RemoveAll

    For i = 1 To UBound(raw, 1)
        key = Trim$(CStr(raw(i, 1)))
        If Len(key) = 0 Then GoTo NextRow

        scope = ""
        typ = "string"
        If Not IsEmpty(raw(i, 3)) Then typ = LCase$(Trim$(CStr(raw(i, 3))))
        If Not IsEmpty(raw(i, 4)) Then scope = Trim$(CStr(raw(i, 4)))

        ' 环境不匹配则跳过（空 Scope 表示通用）
        If Len(scope) > 0 Then
            If StrComp(scope, mEnv, vbTextCompare) <> 0 Then GoTo NextRow
        End If

        mData(key) = ConvertValue(raw(i, 2), typ)
NextRow:
    Next i

    mLoaded = True
    Exit Sub
EH:
    modError.Handle PROC, True
End Sub

Private Function ConvertValue(ByVal v As Variant, ByVal typ As String) As Variant
    Select Case typ
        Case "long"
            If IsNumeric(v) Then ConvertValue = CLng(v) Else ConvertValue = 0
        Case "double"
            If IsNumeric(v) Then ConvertValue = CDbl(v) Else ConvertValue = 0#
        Case "boolean"
            If IsNumeric(v) Then
                ConvertValue = (CLng(v) <> 0)
            Else
                ConvertValue = (StrComp(CStr(v), "true", vbTextCompare) = 0)
            End If
        Case "date"
            If IsDate(v) Then ConvertValue = CDate(v) Else ConvertValue = Empty
        Case Else
            ConvertValue = CStr(v)
    End Select
End Function

'============================================================
' 读取（带默认值）
'============================================================
Public Function GetString(ByVal key As String, Optional ByVal defaultValue As String = "") As String
    EnsureLoaded
    If mData.Exists(key) Then GetString = CStr(mData(key)) Else GetString = defaultValue
End Function

Public Function GetLong(ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    EnsureLoaded
    If Not mData.Exists(key) Then
        GetLong = defaultValue
    ElseIf IsNumeric(mData(key)) Then
        GetLong = CLng(mData(key))
    Else
        GetLong = defaultValue
    End If
End Function

Public Function GetDouble(ByVal key As String, Optional ByVal defaultValue As Double = 0#) As Double
    EnsureLoaded
    If Not mData.Exists(key) Then
        GetDouble = defaultValue
    ElseIf IsNumeric(mData(key)) Then
        GetDouble = CDbl(mData(key))
    Else
        GetDouble = defaultValue
    End If
End Function

Public Function GetBool(ByVal key As String, Optional ByVal defaultValue As Boolean = False) As Boolean
    EnsureLoaded
    If Not mData.Exists(key) Then
        GetBool = defaultValue
    Else
        GetBool = CBool(mData(key))
    End If
End Function

'--- 运行期覆盖（优先级最高，不落盘）---
Public Sub SetValue(ByVal key As String, ByVal value As Variant)
    mData(key) = value
End Sub

Public Function Has(ByVal key As String) As Boolean
    EnsureLoaded
    Has = mData.Exists(key)
End Function

Public Sub Reload()
    mLoaded = False
    EnsureLoaded
End Sub

Private Sub EnsureLoaded()
    If Not mLoaded Then Load
End Sub
