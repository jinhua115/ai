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
' 类模块：clsBufferPool
' 说  明：clsBuffer 对象池
'============================================================
Option Explicit

Private mFree As Collection
Private mInUse As Object          ' Dictionary: 对象标识 -> True，防重复归还
Private mMaxSize As Long

Private Sub Class_Initialize()
    Set mFree = New Collection
    Set mInUse = CreateObject("Scripting.Dictionary")
    mInUse.CompareMode = 0
    mMaxSize = 16
End Sub

Public Property Get MaxSize() As Long
    MaxSize = mMaxSize
End Property

Public Property Let MaxSize(ByVal v As Long)
    mMaxSize = v
End Property

Public Property Get FreeCount() As Long
    FreeCount = mFree.Count
End Property

Public Property Get InUseCount() As Long
    InUseCount = mInUse.Count
End Property

'--- 借出一个缓冲区 ---
Public Function Rent(Optional ByVal minCapacity As Long = 0) As clsBuffer
    Dim buf As clsBuffer

    If mFree.Count > 0 Then
        Set buf = mFree(mFree.Count)
        mFree.Remove mFree.Count
        buf.Clear
    Else
        Set buf = New clsBuffer
    End If

    If minCapacity > 0 Then buf.EnsureCapacity minCapacity
    mInUse.Add ObjPtr(buf), True
    Set Rent = buf
End Function

'--- 归还；重复归还被忽略，防止两个持有者拿到同一对象 ---
Public Sub ReturnBuf(ByVal buf As clsBuffer)
    Dim id As Long
    If buf Is Nothing Then Exit Sub

    id = ObjPtr(buf)
    If Not mInUse.Exists(id) Then Exit Sub
    mInUse.Remove id

    buf.Clear
    If mFree.Count < mMaxSize Then
        mFree.Add buf
    End If
    ' 超过上限则不再持有，交由 GC 回收
End Sub

'--- 预热：提前分配若干缓冲区，避免首次使用时的抖动 ---
Public Sub Preload(ByVal count As Long, Optional ByVal capacity As Long = 4096)
    Dim i As Long, buf As clsBuffer
    For i = 1 To count
        If mFree.Count >= mMaxSize Then Exit For
        Set buf = New clsBuffer
        buf.EnsureCapacity capacity
        mFree.Add buf
    Next i
End Sub

Public Sub Reset()
    Set mFree = New Collection
    mInUse.RemoveAll
End Sub
