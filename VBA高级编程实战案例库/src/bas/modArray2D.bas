Attribute VB_Name = "modArray2D"
'============================================================
' 模块名：modArray2D
' 说  明：二维数组（表结构）通用工具集
'============================================================
Option Explicit

'--- 取行数 ---
Public Function Arr2D_Rows(ByVal v As Variant) As Long
    On Error Resume Next
    Arr2D_Rows = UBound(v, 1) - LBound(v, 1) + 1
    If Err.Number <> 0 Then Arr2D_Rows = 0
    Err.Clear
End Function

'--- 取列数 ---
Public Function Arr2D_Cols(ByVal v As Variant) As Long
    On Error Resume Next
    Arr2D_Cols = UBound(v, 2) - LBound(v, 2) + 1
    If Err.Number <> 0 Then Arr2D_Cols = 0
    Err.Clear
End Function

'============================================================
' 转置：m 行 n 列 -> n 行 m 列（不依赖 Transpose 的 65536 限制）
'============================================================
Public Function Arr2D_Transpose(ByVal src As Variant) As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim dst() As Variant

    r = Arr2D_Rows(src): c = Arr2D_Cols(src)
    If r = 0 Or c = 0 Then Exit Function

    r0 = LBound(src, 1): c0 = LBound(src, 2)
    ReDim dst(1 To c, 1 To r)

    For i = 1 To r
        For j = 1 To c
            dst(j, i) = src(r0 + i - 1, c0 + j - 1)
        Next j
    Next i
    Arr2D_Transpose = dst
End Function

'============================================================
' 改变列数：保留前 n 列，多余列填 Empty，不足则补空列
' 用途：给读入的数据预留一列写计算结果
'============================================================
Public Function Arr2D_ResizeCols(ByVal src As Variant, ByVal newCols As Long) As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim dst() As Variant

    r = Arr2D_Rows(src)
    If r = 0 Then Exit Function
    c = Arr2D_Cols(src)
    r0 = LBound(src, 1): c0 = LBound(src, 2)

    ReDim dst(1 To r, 1 To newCols)
    For i = 1 To r
        For j = 1 To newCols
            If j <= c Then dst(i, j) = src(r0 + i - 1, c0 + j - 1)
        Next j
    Next i
    Arr2D_ResizeCols = dst
End Function

'============================================================
' 行切片：[startRow, endRow]（1 基，含两端）
'============================================================
Public Function Arr2D_SliceRows(ByVal src As Variant, ByVal startRow As Long, _
                                ByVal endRow As Long) As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim dst() As Variant

    r = Arr2D_Rows(src): c = Arr2D_Cols(src)
    If r = 0 Then Exit Function
    If startRow < 1 Then startRow = 1
    If endRow > r Then endRow = r
    If startRow > endRow Then Exit Function

    r0 = LBound(src, 1): c0 = LBound(src, 2)
    ReDim dst(1 To endRow - startRow + 1, 1 To c)

    For i = startRow To endRow
        For j = 1 To c
            dst(i - startRow + 1, j) = src(r0 + i - 1, c0 + j - 1)
        Next j
    Next i
    Arr2D_SliceRows = dst
End Function

'============================================================
' 按列筛选
'   col      列序号（1 基）
'   criteria 条件值；mode = "in" 时用 "|" 分隔多个值
'   mode     eq / ne / gt / ge / lt / le / like / notlike / in
'   keepHeader 是否保留第 1 行（表头）
'============================================================
Public Function Arr2D_FilterByColumn(ByVal src As Variant, ByVal col As Long, _
                                     ByVal criteria As Variant, _
                                     Optional ByVal mode As String = "eq", _
                                     Optional ByVal keepHeader As Boolean = False) As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim hits() As Long
    Dim n As Long
    Dim dst() As Variant
    Dim startRow As Long

    r = Arr2D_Rows(src): c = Arr2D_Cols(src)
    If r = 0 Or col < 1 Or col > c Then Exit Function

    r0 = LBound(src, 1): c0 = LBound(src, 2)
    startRow = IIf(keepHeader, 2, 1)

    ReDim hits(1 To r)
    For i = startRow To r
        If MatchOne(src(r0 + i - 1, c0 + col - 1), criteria, mode) Then
            n = n + 1
            hits(n) = i
        End If
    Next i

    If n = 0 Then Exit Function
    ReDim dst(1 To n, 1 To c)
    For i = 1 To n
        For j = 1 To c
            dst(i, j) = src(r0 + hits(i) - 1, c0 + j - 1)
        Next j
    Next i
    Arr2D_FilterByColumn = dst
End Function

Private Function MatchOne(ByVal v As Variant, ByVal criteria As Variant, _
                          ByVal mode As String) As Boolean
    Dim a As String, b As String
    Dim m As String
    Dim parts() As String, k As Long

    m = LCase$(Trim$(mode))
    Select Case m
        Case "in"
            parts = Split(CStr(criteria), "|")
            a = CStr(v)
            For k = LBound(parts) To UBound(parts)
                If StrComp(a, parts(k), vbTextCompare) = 0 Then
                    MatchOne = True
                    Exit Function
                End If
            Next k
            Exit Function
        Case "like", "notlike"
            MatchOne = (CStr(v) Like CStr(criteria))
            If m = "notlike" Then MatchOne = Not MatchOne
            Exit Function
    End Select

    If IsNumeric(v) And IsNumeric(criteria) Then
        Select Case m
            Case "eq": MatchOne = (CDbl(v) = CDbl(criteria))
            Case "ne": MatchOne = (CDbl(v) <> CDbl(criteria))
            Case "gt": MatchOne = (CDbl(v) > CDbl(criteria))
            Case "ge": MatchOne = (CDbl(v) >= CDbl(criteria))
            Case "lt": MatchOne = (CDbl(v) < CDbl(criteria))
            Case "le": MatchOne = (CDbl(v) <= CDbl(criteria))
        End Select
    Else
        a = CStr(v): b = CStr(criteria)
        Select Case m
            Case "eq": MatchOne = (StrComp(a, b, vbTextCompare) = 0)
            Case "ne": MatchOne = (StrComp(a, b, vbTextCompare) <> 0)
            Case "gt": MatchOne = (StrComp(a, b, vbTextCompare) > 0)
            Case "ge": MatchOne = (StrComp(a, b, vbTextCompare) >= 0)
            Case "lt": MatchOne = (StrComp(a, b, vbTextCompare) < 0)
            Case "le": MatchOne = (StrComp(a, b, vbTextCompare) <= 0)
        End Select
    End If
End Function

'============================================================
' 按列去重（保留首次出现，默认保留表头）
'============================================================
Public Function Arr2D_DistinctByColumn(ByVal src As Variant, ByVal col As Long, _
                                      Optional ByVal keepHeader As Boolean = True) As Variant
    Dim r As Long, c As Long, i As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim dic As Object
    Dim n As Long, startRow As Long
    Dim tmp() As Variant
    Dim key As String

    r = Arr2D_Rows(src): c = Arr2D_Cols(src)
    If r = 0 Or col < 1 Or col > c Then Exit Function

    r0 = LBound(src, 1): c0 = LBound(src, 2)
    Set dic = CreateObject("Scripting.Dictionary")
    dic.CompareMode = 1                     ' TextCompare
    startRow = IIf(keepHeader, 2, 1)

    ReDim tmp(1 To r, 1 To c)
    If keepHeader Then
        For j = 1 To c
            tmp(1, j) = src(r0, c0 + j - 1)
        Next j
        n = 1
    Else
        n = 0
    End If

    For i = startRow To r
        key = CStr(src(r0 + i - 1, c0 + col - 1))
        If Not dic.Exists(key) Then
            dic.Add key, True
            n = n + 1
            For j = 1 To c
                tmp(n, j) = src(r0 + i - 1, c0 + j - 1)
            Next j
        End If
    Next i

    If n = 0 Then Exit Function
    Arr2D_DistinctByColumn = Arr2D_SliceRows(tmp, 1, n)
End Function

'============================================================
' 按列排序（快速排序，不稳定；含表头时表头不参与）
'============================================================
Public Function Arr2D_SortByColumn(ByVal src As Variant, ByVal col As Long, _
                                   Optional ByVal ascending As Boolean = True, _
                                   Optional ByVal keepHeader As Boolean = True) As Variant
    Dim r As Long, c As Long, j As Long
    Dim r0 As Long, c0 As Long
    Dim dst() As Variant
    Dim startRow As Long
    Dim i As Long, k As Long

    r = Arr2D_Rows(src): c = Arr2D_Cols(src)
    If r = 0 Or col < 1 Or col > c Then Exit Function

    r0 = LBound(src, 1): c0 = LBound(src, 2)
    ReDim dst(1 To r, 1 To c)
    For i = 1 To r
        For j = 1 To c
            dst(i, j) = src(r0 + i - 1, c0 + j - 1)
        Next j
    Next i

    startRow = IIf(keepHeader, 2, 1)
    If r - startRow + 1 > 1 Then
        QuickSortRows dst, startRow, r, col, c, ascending
    End If

    ' 表头行不动，但排序区间可能把表头卷进去，此处重排序号对齐
    If keepHeader And r > 1 Then
        For j = 1 To c
            dst(1, j) = src(r0, c0 + j - 1)
        Next j
    End If

    Arr2D_SortByColumn = dst
End Function

Private Sub QuickSortRows(ByRef a As Variant, ByVal lo As Long, ByVal hi As Long, _
                          ByVal col As Long, ByVal colCount As Long, ByVal asc As Boolean)
    Dim i As Long, j As Long
    Dim pivot As Variant
    Dim s As Long

    If lo >= hi Then Exit Sub
    If lo < 1 Then Exit Sub

    s = IIf(asc, 1, -1)
    i = lo: j = hi
    pivot = a((lo + hi) \ 2, col)

    Do While i <= j
        Do While i <= hi
            If s * CompareVals(a(i, col), pivot) >= 0 Then Exit Do
            i = i + 1
        Loop
        Do While j >= lo
            If s * CompareVals(a(j, col), pivot) <= 0 Then Exit Do
            j = j - 1
        Loop
        If i <= j Then
            SwapRows a, i, j, colCount
            i = i + 1
            j = j - 1
        End If
    Loop

    If lo < j Then QuickSortRows a, lo, j, col, colCount, asc
    If i < hi Then QuickSortRows a, i, hi, col, colCount, asc
End Sub

Private Sub SwapRows(ByRef a As Variant, ByVal x As Long, ByVal y As Long, ByVal colCount As Long)
    Dim t As Variant
    Dim k As Long
    For k = 1 To colCount
        t = a(x, k)
        a(x, k) = a(y, k)
        a(y, k) = t
    Next k
End Sub

'--- 三态比较：-1 小于 / 0 等于 / 1 大于 ---
Public Function CompareVals(ByVal x As Variant, ByVal y As Variant) As Long
    Dim sx As String, sy As String

    If IsEmpty(x) And IsEmpty(y) Then Exit Function
    If IsEmpty(x) Then CompareVals = -1: Exit Function
    If IsEmpty(y) Then CompareVals = 1: Exit Function

    If IsNumeric(x) And IsNumeric(y) Then
        If CDbl(x) < CDbl(y) Then
            CompareVals = -1
        ElseIf CDbl(x) > CDbl(y) Then
            CompareVals = 1
        End If
    Else
        sx = CStr(x): sy = CStr(y)
        CompareVals = StrComp(sx, sy, vbTextCompare)
        If CompareVals > 0 Then CompareVals = 1
        If CompareVals < 0 Then CompareVals = -1
    End If
End Function

'============================================================
' 按表头名取列序号（找不到返回 0）
'============================================================
Public Function Arr2D_ColByName(ByVal src As Variant, ByVal headerName As String) As Long
    Dim c As Long, j As Long
    c = Arr2D_Cols(src)
    For j = 1 To c
        If StrComp(Trim$(CStr(src(LBound(src, 1), LBound(src, 2) + j - 1))), _
                   Trim$(headerName), vbTextCompare) = 0 Then
            Arr2D_ColByName = j
            Exit Function
        End If
    Next j
End Function

'============================================================
' 单个列 -> 一维数组（便于 Join / 写入单列）
'============================================================
Public Function Arr2D_Column(ByVal src As Variant, ByVal col As Long) As Variant
    Dim r As Long, i As Long, r0 As Long, c0 As Long
    Dim dst() As Variant

    r = Arr2D_Rows(src)
    If r = 0 Then Exit Function
    r0 = LBound(src, 1): c0 = LBound(src, 2)

    ReDim dst(1 To r)
    For i = 1 To r
        dst(i) = src(r0 + i - 1, c0 + col - 1)
    Next i
    Arr2D_Column = dst
End Function
