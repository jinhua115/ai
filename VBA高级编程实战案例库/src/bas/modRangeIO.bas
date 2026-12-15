Attribute VB_Name = "modRangeIO"
'============================================================
' 模块：modRangeIO                                        [骨架]
' 来源：第 1 章 案例 1.1  Range <-> 二维数组高速通道
' 依赖：无
' 说明：把区域当整体读写，消除逐单元格 COM 往返。
'       标 TODO 的过程体请从正文对应用例中粘贴。
'============================================================
Option Explicit

'--- 区域 -> 二维数组（强制 1 基，单单元格也返回二维）---
Public Function ReadRange(ByVal rng As Range) As Variant
    ' TODO 案例 1.1
End Function

'--- 二维数组 -> 区域（自动 Resize，可选先清空）---
Public Sub WriteRange(ByVal data As Variant, ByVal anchor As Range, _
                      Optional ByVal clearFirst As Boolean = False)
    ' TODO 案例 1.1
End Sub

'--- 分块写入：控制单次写入行数，降低内存峰值 ---
Public Sub WriteRangeChunked(ByVal data As Variant, ByVal anchor As Range, _
                             Optional ByVal rowsPerChunk As Long = 50000)
    ' TODO 案例 1.1
End Sub

'--- 判断 Variant 是否为二维数组 ---
Private Function Is2D(ByVal v As Variant) As Boolean
    ' TODO 案例 1.1
End Function
