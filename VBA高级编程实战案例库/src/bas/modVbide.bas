Attribute VB_Name = "modVbide"
'============================================================
' 模块：modVbide                                          [骨架]
' 来源：第 7 章 案例 7.2  VBIDE 自动化
' 依赖：modError / modLogger
' 前提：必须开启「信任对 VBA 工程对象模型的访问」。
' 警告：不要修改正在执行的模块，会导致工程重置、变量全丢。
'       删除模块前必须先 ExportAll 备份。
'============================================================
Option Explicit

Private Const vbext_ct_StdModule As Long = 1
Private Const vbext_ct_ClassModule As Long = 2
Private Const vbext_ct_MSForm As Long = 3
Private Const vbext_ct_Document As Long = 100

Public Function IsTrusted() As Boolean
    ' TODO 案例 7.2
End Function

Private Function Proj() As Object
    ' TODO 案例 7.2
End Function

Public Sub ReportProjectSize()
    ' TODO 案例 7.2
End Sub

Public Function ExportAll(ByVal targetFolder As String) As Long
    ' TODO 案例 7.2
End Function

Private Function ExtOf(ByVal compType As Long) As String
    ' TODO 案例 7.2
End Function

Private Sub EnsureFolder(ByVal path As String)
    ' TODO 案例 7.2
End Sub

Public Function ImportAll(ByVal sourceFolder As String) As Long
    ' TODO 案例 7.2
End Function

Public Function CreateStdModule(ByVal moduleName As String, _
                                ByVal code As String) As Object
    ' TODO 案例 7.2
End Function

Public Function ComponentExists(ByVal name As String) As Boolean
    ' TODO 案例 7.2
End Function

Public Function FindReplace(ByVal findText As String, ByVal replaceText As String, _
                            Optional ByVal caseSensitive As Boolean = True, _
                            Optional ByVal skipComments As Boolean = True, _
                            Optional ByVal moduleFilter As String = "") As Long
    ' TODO 案例 7.2
End Function

Private Function ReplaceText(ByVal src As String, ByVal find As String, _
                             ByVal repl As String, ByVal cmp As VbCompareMethod) As String
    ' TODO 案例 7.2
End Function

Public Function AddReferenceByGuid(ByVal guid As String, ByVal major As Long, _
                                   ByVal minor As Long) As Boolean
    ' TODO 案例 7.2
End Function

Public Sub ListReferences()
    ' TODO 案例 7.2
End Sub

'--- 危险操作：默认 dryRun = True，只打印不删除 ---
Public Sub DeleteAllStdModules(Optional ByVal dryRun As Boolean = True)
    ' TODO 案例 7.2
End Sub
