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
' 类模块：clsBuffer                                       [骨架]
' 来源：第 2 章 案例 2.3  工厂 + 对象池
' 依赖：无
' 说明：可扩容字节缓冲区。Clear 只重置长度、不释放内存，
'       这是池化复用的关键。
'============================================================
Option Explicit

Private mData() As Byte
Private mSize As Long
Private mCap As Long

Private Sub Class_Initialize()
    ' TODO 案例 2.3
End Sub

Public Property Get Size() As Long
    ' TODO 案例 2.3
End Property

Public Property Get Capacity() As Long
    ' TODO 案例 2.3
End Property

Public Sub EnsureCapacity(ByVal need As Long)
    ' TODO 案例 2.3
End Sub

Public Sub Clear()
    ' TODO 案例 2.3
End Sub

Public Sub AppendByte(ByVal b As Byte)
    ' TODO 案例 2.3
End Sub

Public Sub AppendBytes(ByRef src() As Byte, Optional ByVal count As Long = -1)
    ' TODO 案例 2.3
End Sub

Public Function ToArray() As Byte()
    ' TODO 案例 2.3
End Function

Public Sub AppendAscii(ByVal s As String)
    ' TODO 案例 2.3
End Sub
