Attribute VB_Name = "modBinary"
'============================================================
' 模块：modBinary                                         [骨架]
' 来源：第 5 章 案例 5.5  二进制与 CSV 读写
' 依赖：modError / modJson
' 说明：文本读写统一走 ADODB.Stream 并显式指定 Charset。
'       不要用 Open For Output 写中文，会按系统代码页丢失。
'       ADODB 里 UTF-16 的 Charset 名是 "unicode"。
'============================================================
Option Explicit

Private Const adTypeBinary As Long = 1
Private Const adTypeText As Long = 2
Private Const adSaveCreateOverWrite As Long = 2
Private Const adReadAll As Long = -1

Public Function ReadText(ByVal path As String, _
                         Optional ByVal charset As String = "utf-8") As String
    ' TODO 案例 5.5
End Function

Public Function ReadTextUtf8(ByVal path As String) As String
    ' TODO 案例 5.5
End Function

Public Function ReadTextGbk(ByVal path As String) As String
    ' TODO 案例 5.5
End Function

'--- ADODB 对 utf-8 默认不写 BOM；需要 BOM 时先写 ChrW(&HFEFF) ---
Public Sub WriteText(ByVal path As String, ByVal content As String, _
                     Optional ByVal charset As String = "utf-8", _
                     Optional ByVal withBom As Boolean = False)
    ' TODO 案例 5.5
End Sub

Public Function ReadAllBytes(ByVal path As String) As Byte()
    ' TODO 案例 5.5
End Function

Public Sub WriteAllBytes(ByVal path As String, ByRef data() As Byte)
    ' TODO 案例 5.5
End Sub

'--- 定长记录：注意 4 字节对齐填充，跨语言交换时不要用 Type 直写 ---
Public Type OrderRec
    Id As Long
    Amount As Double
    Qty As Long
    Flag As Byte
End Type

Public Sub Demo_StructIO()
    ' TODO 案例 5.5
End Sub
