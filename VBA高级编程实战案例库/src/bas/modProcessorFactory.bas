Attribute VB_Name = "modProcessorFactory"
'============================================================
' 模块：modProcessorFactory                               [骨架]
' 来源：第 2 章 案例 2.1
' 依赖：IProcessor / CsvProcessor / JsonProcessor / modError / modLogger
' 说明：新增格式只需新增实现类 + 在 CreateProcessor 里加一行 Case，
'       调用方代码不动。
'============================================================
Option Explicit

Public Function CreateProcessor(ByVal name As String) As IProcessor
    ' TODO 案例 2.1
End Function

Public Function ProcessorForFile(ByVal filePath As String) As IProcessor
    ' TODO 案例 2.1
End Function

Public Sub ImportFile(ByVal filePath As String, ByVal target As Worksheet)
    ' TODO 案例 2.1
End Sub
