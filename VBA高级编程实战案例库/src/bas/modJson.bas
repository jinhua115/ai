Attribute VB_Name = "modJson"
'============================================================
' 模块：modJson                                           [骨架]
' 来源：第 5 章 案例 5.4
' 依赖：clsJsonParser / clsStringBuilder
' 说明：门面 + 序列化。JsonGet 的路径用 a.b.0.c，数组下标 0 基，
'       任意层级缺失都返回默认值，不抛错。
'============================================================
Option Explicit

'--- 顶层是数组返回 Collection，是对象返回 Dictionary ---
Public Function JsonParse(ByVal text As String) As Variant
    ' TODO 案例 5.4
End Function

Public Function JsonGet(ByVal root As Variant, ByVal path As String, _
                        Optional ByVal defaultValue As Variant = Empty) As Variant
    ' TODO 案例 5.4
End Function

Public Function JsonStringify(ByVal v As Variant, _
                              Optional ByVal indent As Long = 0) As String
    ' TODO 案例 5.4
End Function

Private Function Serialize(ByVal v As Variant, ByVal indent As Long, _
                           ByVal depth As Long) As String
    ' TODO 案例 5.4
End Function

Private Function Quote(ByVal s As String) As String
    ' TODO 案例 5.4
End Function
