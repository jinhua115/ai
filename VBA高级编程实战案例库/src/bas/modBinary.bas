Attribute VB_Name = "modBinary"
'============================================================
' 模块名：modBinary
' 说  明：文本与二进制文件读写
'============================================================
Option Explicit

Private Const adTypeBinary As Long = 1
Private Const adTypeText As Long = 2
Private Const adSaveCreateOverWrite As Long = 2
Private Const adReadAll As Long = -1

'============================================================
' 文本读写（显式编码）
'============================================================
Public Function ReadText(ByVal path As String, _
                         Optional ByVal charset As String = "utf-8") As String
    Const PROC$ = "modBinary.ReadText"
    Dim st As Object
    On Error GoTo EH

    Set st = CreateObject("ADODB.Stream")
    st.Type = adTypeText
    st.Charset = charset
    st.Open
    st.LoadFromFile path
    ReadText = st.ReadText(adReadAll)
    st.Close
    Exit Function
EH:
    modError.Handle PROC
    On Error Resume Next
    If Not st Is Nothing Then st.Close
    Err.Clear
End Function

Public Function ReadTextUtf8(ByVal path As String) As String
    ReadTextUtf8 = ReadText(path, "utf-8")
End Function

Public Function ReadTextGbk(ByVal path As String) As String
    ReadTextGbk = ReadText(path, "gb2312")
End Function

Public Sub WriteText(ByVal path As String, ByVal content As String, _
                     Optional ByVal charset As String = "utf-8", _
                     Optional ByVal withBom As Boolean = False)
    Const PROC$ = "modBinary.WriteText"
    Dim st As Object
    Dim head As Object
    On Error GoTo EH

    Set st = CreateObject("ADODB.Stream")
    st.Type = adTypeText
    st.Charset = charset
    st.Open

    If withBom And LCase$(charset) = "utf-8" Then
        ' ADODB.Stream 默认不写 BOM，用二进制方式补 3 字节
        st.Position = 0
        st.WriteText ChrW$(&HFEFF)      ' 写一个 BOM 字符
    End If

    st.WriteText content
    st.SaveToFile path, adSaveCreateOverWrite
    st.Close
    Exit Sub
EH:
    modError.Handle PROC
    On Error Resume Next
    If Not st Is Nothing Then st.Close
    Err.Clear
End Sub

'============================================================
' 二进制读写
'============================================================
Public Function ReadAllBytes(ByVal path As String) As Byte()
    Dim st As Object
    Dim v As Variant
    Dim b() As Byte
    Dim i As Long
    Dim n As Long

    On Error GoTo EH
    Set st = CreateObject("ADODB.Stream")
    st.Type = adTypeBinary
    st.Open
    st.LoadFromFile path
    v = st.Read
    st.Close

    If Not IsArray(v) Then
        ReDim b(0 To 0)
        ReadAllBytes = b
        Exit Function
    End If

    n = UBound(v) - LBound(v)
    ReDim b(0 To n)
    For i = 0 To n
        b(i) = v(LBound(v) + i)
    Next i
    ReadAllBytes = b
    Exit Function
EH:
    modError.Handle "modBinary.ReadAllBytes"
End Function

Public Sub WriteAllBytes(ByVal path As String, ByRef data() As Byte)
    Dim st As Object
    On Error GoTo EH
    Set st = CreateObject("ADODB.Stream")
    st.Type = adTypeBinary
    st.Open
    st.Write data
    st.SaveToFile path, adSaveCreateOverWrite
    st.Close
    Exit Sub
EH:
    modError.Handle "modBinary.WriteAllBytes"
    On Error Resume Next
    If Not st Is Nothing Then st.Close
    Err.Clear
End Sub

'============================================================
' 结构体序列化：定长记录的批量读写
'============================================================
Public Type OrderRec
    Id As Long
    Amount As Double
    Qty As Long
    Flag As Byte
End Type

Public Sub Demo_StructIO()
    Dim rec As OrderRec
    Dim fnum As Integer
    Dim i As Long
    Dim path As String

    path = Environ$("TEMP") & "\orders.bin"

    fnum = FreeFile
    Open path For Binary Access Write As #fnum
    For i = 1 To 100
        rec.Id = i
        rec.Amount = i * 12.5
        rec.Qty = i Mod 7
        rec.Flag = IIf(i Mod 2 = 0, 1, 0)
        Put #fnum, , rec                 ' 定长写入
    Next i
    Close #fnum

    fnum = FreeFile
    Open path For Binary Access Read As #fnum
    Do While Not EOF(fnum)
        Get #fnum, , rec                 ' 定长读回
        Debug.Print rec.Id, rec.Amount, rec.Qty
    Loop
    Close #fnum
End Sub
