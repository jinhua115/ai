VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsBufferPool"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsBufferPool                                   [骨架]
' 来源：第 2 章 案例 2.3
' 依赖：clsBuffer
' 说明：用 ObjPtr 做身份标识，防重复归还；池满即丢弃。
'============================================================
Option Explicit

Private mFree As Collection
Private mInUse As Object
Private mMaxSize As Long

Private Sub Class_Initialize()
    ' TODO 案例 2.3
End Sub

Public Property Get MaxSize() As Long
    ' TODO 案例 2.3
End Property

Public Property Let MaxSize(ByVal v As Long)
    ' TODO 案例 2.3
End Property

Public Property Get FreeCount() As Long
    ' TODO 案例 2.3
End Property

Public Property Get InUseCount() As Long
    ' TODO 案例 2.3
End Property

Public Function Rent(Optional ByVal minCapacity As Long = 0) As clsBuffer
    ' TODO 案例 2.3
End Function

Public Sub ReturnBuf(ByVal buf As clsBuffer)
    ' TODO 案例 2.3
End Sub

Public Sub Preload(ByVal count As Long, Optional ByVal capacity As Long = 4096)
    ' TODO 案例 2.3
End Sub

Public Sub Reset()
    ' TODO 案例 2.3
End Sub
