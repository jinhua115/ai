Attribute VB_Name = "modCsv"
'============================================================
' 模块：modCsv                                            [骨架]
' 来源：第 5 章 案例 5.5
' 依赖：modBinary / modArray2D / clsStringBuilder
' 说明：CSV 必须用状态机解析，Split 遇到字段内逗号/换行必错。
'       引号内 "" 表示一个 "。
'============================================================
Option Explicit

'--- 自动识别编码（BOM）与分隔符（逗号/分号/制表符）---
Public Function ReadCsv(ByVal path As String, _
                        Optional ByVal delimiter As String = "", _
                        Optional ByVal charset As String = "") As Variant
    ' TODO 案例 5.5
End Function

Private Function ParseCsvText(ByVal text As String, _
                              ByVal delimiter As String) As Collection
    ' TODO 案例 5.5
End Function

Private Function ToArray(ByVal col As Collection) As String()
    ' TODO 案例 5.5
End Function

Public Sub WriteCsv(ByVal path As String, ByVal data As Variant, _
                    Optional ByVal delimiter As String = ",", _
                    Optional ByVal charset As String = "utf-8", _
                    Optional ByVal withBom As Boolean = True)
    ' TODO 案例 5.5
End Sub

Private Function EscapeCell(ByVal s As String, ByVal delimiter As String) As String
    ' TODO 案例 5.5
End Function

Public Function DetectCharset(ByVal path As String) As String
    ' TODO 案例 5.5
End Function

Private Function DetectDelimiter(ByVal text As String) As String
    ' TODO 案例 5.5
End Function

Private Function CountChar(ByVal s As String, ByVal ch As String) As Long
    ' TODO 案例 5.5
End Function
