Attribute VB_Name = "modFileDialog"
'============================================================
' 模块：modFileDialog                                     [骨架]
' 来源：第 4 章 案例 4.2
' 依赖：modError
' 说明：统一用 Application.FileDialog。取消时返回空串或空数组，
'       永不返回 Boolean，调用方只需判断 UBound。
'============================================================
Option Explicit

Public Function PickFile(Optional ByVal title As String = "选择文件", _
                         Optional ByVal filterDesc As String = "所有文件", _
                         Optional ByVal filterExt As String = "*.*", _
                         Optional ByVal startFolder As String = "") As String
    ' TODO 案例 4.2
End Function

'--- 取消返回空数组（UBound = -1）---
Public Function PickFiles(Optional ByVal title As String = "选择文件", _
                          Optional ByVal filterDesc As String = "所有文件", _
                          Optional ByVal filterExt As String = "*.*", _
                          Optional ByVal startFolder As String = "", _
                          Optional ByVal allowMulti As Boolean = True) As Variant
    ' TODO 案例 4.2
End Function

Public Function PickFolder(Optional ByVal title As String = "选择文件夹", _
                           Optional ByVal startFolder As String = "") As String
    ' TODO 案例 4.2
End Function

Public Function PickSaveAs(Optional ByVal title As String = "保存为", _
                           Optional ByVal defaultName As String = "新建文件.xlsx", _
                           Optional ByVal filterDesc As String = "Excel 文件", _
                           Optional ByVal filterExt As String = "*.xlsx") As String
    ' TODO 案例 4.2
End Function

'--- InitialFileName 指向目录时必须以分隔符结尾 ---
Private Function EnsureSlash(ByVal folder As String) As String
    ' TODO 案例 4.2
End Function
