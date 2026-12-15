Attribute VB_Name = "modArray2D"
'============================================================
' 模块：modArray2D                                        [骨架]
' 来源：第 1 章 案例 1.2  二维数组工具集
' 依赖：无
' 说明：把二维数组当「无类型的表」处理，所有函数返回新数组，
'       不修改入参；内部用 LBound 换算，兼容 0 基与 1 基。
'============================================================
Option Explicit

'==================== 维度 ====================
Public Function Arr2D_Rows(ByVal v As Variant) As Long
    ' TODO 案例 1.2
End Function

Public Function Arr2D_Cols(ByVal v As Variant) As Long
    ' TODO 案例 1.2
End Function

'==================== 结构变换 ====================
'--- 转置：m x n -> n x m（不依赖 Transpose 的 65536 行上限）---
Public Function Arr2D_Transpose(ByVal src As Variant) As Variant
    ' TODO 案例 1.2
End Function

'--- 改变列数：保留前 n 列，不足补空列 ---
Public Function Arr2D_ResizeCols(ByVal src As Variant, ByVal newCols As Long) As Variant
    ' TODO 案例 1.2
End Function

'--- 行切片：[startRow, endRow]（1 基，含两端）---
Public Function Arr2D_SliceRows(ByVal src As Variant, ByVal startRow As Long, _
                                ByVal endRow As Long) As Variant
    ' TODO 案例 1.2
End Function

'==================== 查询与筛选 ====================
'--- mode: eq / ne / gt / ge / lt / le / like / notlike / in ---
Public Function Arr2D_FilterByColumn(ByVal src As Variant, ByVal col As Long, _
                                     ByVal criteria As Variant, _
                                     Optional ByVal mode As String = "eq", _
                                     Optional ByVal keepHeader As Boolean = False) As Variant
    ' TODO 案例 1.2
End Function

Public Function Arr2D_DistinctByColumn(ByVal src As Variant, ByVal col As Long, _
                                      Optional ByVal keepHeader As Boolean = True) As Variant
    ' TODO 案例 1.2
End Function

'--- 快速排序（不稳定）；keepHeader 时表头不参与比较 ---
Public Function Arr2D_SortByColumn(ByVal src As Variant, ByVal col As Long, _
                                   Optional ByVal ascending As Boolean = True, _
                                   Optional ByVal keepHeader As Boolean = True) As Variant
    ' TODO 案例 1.2
End Function

'--- 按表头名取列序号（找不到返回 0）---
Public Function Arr2D_ColByName(ByVal src As Variant, ByVal headerName As String) As Long
    ' TODO 案例 1.2
End Function

'--- 单个列 -> 一维数组 ---
Public Function Arr2D_Column(ByVal src As Variant, ByVal col As Long) As Variant
    ' TODO 案例 1.2
End Function

'--- 三态比较：-1 小于 / 0 等于 / 1 大于 ---
Public Function CompareVals(ByVal x As Variant, ByVal y As Variant) As Long
    ' TODO 案例 1.2
End Function

'==================== 内部 ====================
Private Function MatchOne(ByVal v As Variant, ByVal criteria As Variant, _
                          ByVal mode As String) As Boolean
    ' TODO 案例 1.2
End Function

Private Sub QuickSortRows(ByRef a As Variant, ByVal lo As Long, ByVal hi As Long, _
                          ByVal col As Long, ByVal colCount As Long, ByVal asc As Boolean)
    ' TODO 案例 1.2
End Sub

Private Sub SwapRows(ByRef a As Variant, ByVal x As Long, ByVal y As Long, ByVal colCount As Long)
    ' TODO 案例 1.2
End Sub
