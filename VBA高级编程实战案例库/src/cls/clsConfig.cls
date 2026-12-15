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
' 类模块：clsConfig                                       [骨架]
' 来源：第 2 章 案例 2.5  单例配置中心
' 依赖：modRangeIO / modError / modLogger
' 说明：数据源为隐藏表 _Config，列为 Key | Value | Type | Scope。
'       Type: string / long / double / boolean / date
'       Scope 留空表示所有环境通用。
'============================================================
Option Explicit

Private mData As Object
Private mLoaded As Boolean
Private mEnv As String
Private mSheetName As String

Private Sub Class_Initialize()
    ' TODO 案例 2.5
End Sub

Public Property Get EnvironmentName() As String
    ' TODO 案例 2.5
End Property

Public Property Let EnvironmentName(ByVal v As String)
    ' TODO 案例 2.5
End Property

Public Sub Load(Optional ByVal wb As Workbook = Nothing)
    ' TODO 案例 2.5
End Sub

Private Function ConvertValue(ByVal v As Variant, ByVal typ As String) As Variant
    ' TODO 案例 2.5
End Function

Public Function GetString(ByVal key As String, Optional ByVal defaultValue As String = "") As String
    ' TODO 案例 2.5
End Function

Public Function GetLong(ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    ' TODO 案例 2.5
End Function

Public Function GetDouble(ByVal key As String, Optional ByVal defaultValue As Double = 0#) As Double
    ' TODO 案例 2.5
End Function

Public Function GetBool(ByVal key As String, Optional ByVal defaultValue As Boolean = False) As Boolean
    ' TODO 案例 2.5
End Function

'--- 运行期覆盖，不落盘 ---
Public Sub SetValue(ByVal key As String, ByVal value As Variant)
    ' TODO 案例 2.5
End Sub

Public Function Has(ByVal key As String) As Boolean
    ' TODO 案例 2.5
End Function

Public Sub Reload()
    ' TODO 案例 2.5
End Sub

Private Sub EnsureLoaded()
    ' TODO 案例 2.5
End Sub
