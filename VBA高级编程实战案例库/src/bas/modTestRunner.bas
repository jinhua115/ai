Attribute VB_Name = "modTestRunner"
'============================================================
' 模块：modTestRunner                                     [骨架]
' 来源：第 7 章 案例 7.1
' 依赖：clsTestResult / modBench / modLogger
' 前提：选项 -> 信任中心 -> 宏设置 ->
'       「信任对 VBA 工程对象模型的访问」必须勾选，
'       否则 VBProject 访问会抛 1004（已做降级）。
' 说明：测试发现靠扫描标准模块里 Test_ 开头的 Public Sub，
'       新增用例不需要改任何注册代码。
'============================================================
Option Explicit

Private mResults As Collection

Public Function Discover(ByVal moduleFilter As String) As Collection
    ' TODO 案例 7.1
End Function

Private Function IsTestProcLine(ByVal line As String) As Boolean
    ' TODO 案例 7.1
End Function

Private Function ExtractProcName(ByVal line As String) As String
    ' TODO 案例 7.1
End Function

Public Function RunAll(Optional ByVal moduleFilter As String = "") As Boolean
    ' TODO 案例 7.1
End Function

Private Sub RunOne(ByVal fullName As String, ByRef passCount As Long, _
                   ByRef failCount As Long, ByRef detail As String)
    ' TODO 案例 7.1
End Sub

Public Property Get Results() As Collection
    ' TODO 案例 7.1
End Property
