Attribute VB_Name = "modRangeIO"
'============================================================
' 模块名：modRangeIO
' 说  明：Range <-> 二维数组 的高速双向通道
' 依  赖：Excel 对象模型
'============================================================
Option Explicit

'--- 区域 -> 二维数组（强制 1 基，单单元格也返回二维）---
Public Function ReadRange(ByVal rng As Range) As Variant
    Dim v As Variant
    Dim buf(1 To 1, 1 To 1) As Variant

    If rng Is Nothing Then
        ReadRange = buf
        Exit Function
    End If

    If rng.Cells.CountLarge = 1 Then
        ' 单单元格 .Value 返回标量，包一层保证调用方逻辑统一
        buf(1, 1) = rng.Value
        ReadRange = buf
    Else
        ReadRange = rng.Value
    End If
End Function

'--- 二维数组 -> 区域（自动 Resize，可选先清空）---
Public Sub WriteRange(ByVal data As Variant, ByVal anchor As Range, _
                      Optional ByVal clearFirst As Boolean = False)
    Dim r As Long, c As Long
    Dim r0 As Long, c0 As Long
    Dim target As Range

    If anchor Is Nothing Then Exit Sub
    If Not IsArray(data) Then Exit Sub
    If Not Is2D(data) Then Exit Sub

    r0 = LBound(data, 1)
    c0 = LBound(data, 2)
    r = UBound(data, 1) - r0 + 1
    c = UBound(data, 2) - c0 + 1

    If r <= 0 Or c <= 0 Then Exit Sub

    Set target = anchor.Resize(r, c)
    If clearFirst Then target.ClearContents
    target.Value = data
End Sub

'--- 分块写入：超宽表（>16384 列）或需要控制内存峰值时使用 ---
Public Sub WriteRangeChunked(ByVal data As Variant, ByVal anchor As Range, _
                             Optional ByVal rowsPerChunk As Long = 50000)
    Dim r As Long, c As Long, r0 As Long, c0 As Long
    Dim i As Long, n As Long
    Dim block As Variant
    Dim j As Long, k As Long

    If anchor Is Nothing Then Exit Sub
    If Not IsArray(data) Then Exit Sub
    If Not Is2D(data) Then Exit Sub

    r0 = LBound(data, 1): c0 = LBound(data, 2)
    r = UBound(data, 1) - r0 + 1
    c = UBound(data, 2) - c0 + 1
    If r <= 0 Or c <= 0 Then Exit Sub

    For i = 1 To r Step rowsPerChunk
        n = rowsPerChunk
        If i + n - 1 > r Then n = r - i + 1
        ReDim block(1 To n, 1 To c)
        For j = 1 To n
            For k = 1 To c
                block(j, k) = data(r0 + i + j - 2, c0 + k - 1)
            Next k
        Next j
        anchor.Offset(i - 1, 0).Resize(n, c).Value = block
    Next i
End Sub

'--- 判断 Variant 是否为二维数组 ---
Private Function Is2D(ByVal v As Variant) As Boolean
    On Error Resume Next
    Dim n As Long
    n = UBound(v, 2)
    Is2D = (Err.Number = 0)
    Err.Clear
End Function
