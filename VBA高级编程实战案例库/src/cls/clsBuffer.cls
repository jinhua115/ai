VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsBuffer"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsBuffer
' 说  明：可扩容的字节缓冲区，支持池化复用
'============================================================
Option Explicit

Private mData() As Byte
Private mSize As Long
Private mCap As Long

Private Sub Class_Initialize()
    mCap = 4096
    ReDim mData(0 To mCap - 1)
    mSize = 0
End Sub

Public Property Get Size() As Long
    Size = mSize
End Property

Public Property Get Capacity() As Long
    Capacity = mCap
End Property

'--- 确保容量足够；倍增扩容 ---
Public Sub EnsureCapacity(ByVal need As Long)
    If need <= mCap Then Exit Sub
    Do While mCap < need
        mCap = mCap * 2
    Loop
    ReDim Preserve mData(0 To mCap - 1)
End Sub

Public Sub Clear()
    mSize = 0
End Sub

Public Sub AppendByte(ByVal b As Byte)
    If mSize >= mCap Then EnsureCapacity mSize + 1
    mData(mSize) = b
    mSize = mSize + 1
End Sub

Public Sub AppendBytes(ByRef src() As Byte, Optional ByVal count As Long = -1)
    Dim n As Long
    If count < 0 Then n = UBound(src) - LBound(src) + 1 Else n = count
    If n <= 0 Then Exit Sub
    EnsureCapacity mSize + n
    Dim i As Long
    For i = 0 To n - 1
        mData(mSize + i) = src(LBound(src) + i)
    Next i
    mSize = mSize + n
End Sub

'--- 拷贝出结果（切片长度，避免调用方拿到整个容量）---
Public Function ToArray() As Byte()
    Dim out() As Byte
    If mSize = 0 Then
        ReDim out(0 To 0)
        ToArray = out
        Exit Function
    End If
    ReDim out(0 To mSize - 1)
    Dim i As Long
    For i = 0 To mSize - 1
        out(i) = mData(i)
    Next i
    ToArray = out
End Function

'--- 以 ASCII 追加字符串 ---
Public Sub AppendAscii(ByVal s As String)
    Dim b() As Byte
    If Len(s) = 0 Then Exit Sub
    b = StrConv(s, vbFromUnicode)
    AppendBytes b
End Sub
