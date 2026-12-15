Attribute VB_Name = "modCsv"
'============================================================
' 模块名：modCsv
' 说  明：RFC 4180 风格 CSV 读写
'============================================================
Option Explicit

'============================================================
' 读 CSV，返回二维数组（自动识别编码与分隔符）
'============================================================
Public Function ReadCsv(ByVal path As String, _
                        Optional ByVal delimiter As String = "", _
                        Optional ByVal charset As String = "") As Variant
    Dim text As String
    Dim rows As Collection
    Dim width As Long
    Dim dst() As Variant
    Dim i As Long, j As Long
    Dim r As Variant

    If Len(charset) = 0 Then charset = DetectCharset(path)
    text = modBinary.ReadText(path, charset)

    ' 去掉 BOM
    If Len(text) > 0 Then
        If AscW(Left$(text, 1)) = &HFEFF Then text = Mid$(text, 2)
    End If
    text = Replace(Replace(text, vbCrLf, vbLf), vbCr, vbLf)

    If Len(delimiter) = 0 Then delimiter = DetectDelimiter(text)

    Set rows = ParseCsvText(text, delimiter)
    If rows.Count = 0 Then Exit Function

    ' 取最大列数，保证矩形
    For i = 1 To rows.Count
        Dim tmp() As String
        tmp = rows(i)
        If UBound(tmp) - LBound(tmp) + 1 > width Then width = UBound(tmp) - LBound(tmp) + 1
    Next i
    If width = 0 Then Exit Function

    ReDim dst(1 To rows.Count, 1 To width)
    For i = 1 To rows.Count
        Dim cells() As String
        cells = rows(i)
        For j = 0 To UBound(cells) - LBound(cells)
            dst(i, j + 1) = cells(LBound(cells) + j)
        Next j
    Next i

    ReadCsv = dst
End Function

'============================================================
' 状态机解析：处理 "" 转义、字段内逗号、字段内换行
'============================================================
Private Function ParseCsvText(ByVal text As String, _
                              ByVal delimiter As String) As Collection
    Dim rows As Collection
    Dim fields As Collection
    Dim field As String
    Dim inQuotes As Boolean
    Dim i As Long
    Dim c As String
    Dim delimLen As Long

    Set rows = New Collection
    Set fields = New Collection
    delimLen = Len(delimiter)
    inQuotes = False

    i = 1
    Do While i <= Len(text)
        c = Mid$(text, i, 1)

        If inQuotes Then
            If c = """" Then
                If Mid$(text, i + 1, 1) = """" Then
                    field = field & """"        ' "" -> 一个引号
                    i = i + 2
                Else
                    inQuotes = False
                    i = i + 1
                End If
            Else
                field = field & c
                i = i + 1
            End If
        Else
            If c = """" And Len(field) = 0 Then
                inQuotes = True
                i = i + 1
            ElseIf Mid$(text, i, delimLen) = delimiter Then
                fields.Add field
                field = ""
                i = i + delimLen
            ElseIf c = vbLf Then
                fields.Add field
                field = ""
                rows.Add ToArray(fields)
                Set fields = New Collection
                i = i + 1
            Else
                field = field & c
                i = i + 1
            End If
        End If
    Loop

    ' 最后一行没有换行符
    If Len(field) > 0 Or fields.Count > 0 Then
        fields.Add field
        rows.Add ToArray(fields)
    End If

    Set ParseCsvText = rows
End Function

Private Function ToArray(ByVal col As Collection) As String()
    Dim out() As String
    Dim i As Long
    ReDim out(0 To col.Count - 1)
    For i = 1 To col.Count
        out(i - 1) = CStr(col(i))
    Next i
    ToArray = out
End Function

'============================================================
' 写 CSV（自动加引号转义）
'============================================================
Public Sub WriteCsv(ByVal path As String, ByVal data As Variant, _
                    Optional ByVal delimiter As String = ",", _
                    Optional ByVal charset As String = "utf-8", _
                    Optional ByVal withBom As Boolean = True)
    Dim sb As clsStringBuilder
    Dim i As Long, j As Long
    Dim r As Long, c As Long
    Dim cell As String

    If Not IsArray(data) Then Exit Sub
    r = modArray2D.Arr2D_Rows(data)
    c = modArray2D.Arr2D_Cols(data)
    If r = 0 Or c = 0 Then Exit Sub

    Set sb = New clsStringBuilder
    For i = 1 To r
        For j = 1 To c
            cell = EscapeCell(CStr(data(i, j)), delimiter)
            sb.Append cell
            If j < c Then sb.Append delimiter
        Next j
        sb.AppendLine
    Next i

    modBinary.WriteText path, sb.ToString, charset, withBom
End Sub

Private Function EscapeCell(ByVal s As String, ByVal delimiter As String) As String
    If InStr(s, """") > 0 Then s = Replace(s, """", """""")
    If InStr(s, delimiter) > 0 Or InStr(s, """") > 0 Or _
       InStr(s, vbCr) > 0 Or InStr(s, vbLf) > 0 Then
        EscapeCell = """" & s & """"
    Else
        EscapeCell = s
    End If
End Function

'============================================================
' 编码与分隔符嗅探
'============================================================
Public Function DetectCharset(ByVal path As String) As String
    Dim b() As Byte
    b = modBinary.ReadAllBytes(path)
    If UBound(b) < 2 Then
        DetectCharset = "utf-8"
        Exit Function
    End If

    ' UTF-8 BOM
    If b(0) = &HEF And b(1) = &HBB And b(2) = &HBF Then
        DetectCharset = "utf-8"
    ' UTF-16 LE BOM
    ElseIf b(0) = &HFF And b(1) = &HFE Then
        DetectCharset = "unicode"
    ' UTF-16 BE BOM
    ElseIf b(0) = &HFE And b(1) = &HFF Then
        DetectCharset = "unicode"
    Else
        ' 无 BOM：交给系统代码页
        DetectCharset = "gb2312"
    End If
End Function

Private Function DetectDelimiter(ByVal text As String) As String
    Dim firstLine As String
    Dim pos As Long
    Dim tabs As Long, commas As Long, semis As Long

    pos = InStr(text, vbLf)
    If pos > 0 Then firstLine = Left$(text, pos - 1) Else firstLine = text

    tabs = CountChar(firstLine, vbTab)
    commas = CountChar(firstLine, ",")
    semis = CountChar(firstLine, ";")

    If tabs >= commas And tabs >= semis And tabs > 0 Then
        DetectDelimiter = vbTab
    ElseIf semis > commas Then
        DetectDelimiter = ";"
    Else
        DetectDelimiter = ","
    End If
End Function

Private Function CountChar(ByVal s As String, ByVal ch As String) As Long
    Dim n As Long, p As Long
    p = InStr(s, ch)
    Do While p > 0
        n = n + 1
        p = InStr(p + 1, s, ch)
    Loop
    CountChar = n
End Function
