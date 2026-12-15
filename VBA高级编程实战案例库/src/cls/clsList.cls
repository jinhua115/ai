VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsList"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
'============================================================
' 类模块：clsList
' 说  明：可枚举、带事件的对象列表
' 来  源：《VBA 高级编程实战案例库》案例 2.2
'
' 导 入 方 式：
'   VBE -> 文件 -> 导入文件 -> 选择本文件
'
' 注 意：
'   本文件含 Attribute 行（NewEnum 的 -4 / 40），只能在文本
'   文件中维护。若在 VBE 里修改后重新导出，Attribute 行会丢失，
'   此时必须回到本文件重新导入。
'============================================================
Option Explicit

Public Event ItemAdded(ByVal Index As Long, ByVal Item As Object)
Public Event ItemRemoved(ByVal Index As Long, ByVal Key As String)
Public Event Cleared()

Private mItems As Collection
Private mIndex As Object
Private mAllowDuplicateKey As Boolean

Private Sub Class_Initialize()
    Set mItems = New Collection
    Set mIndex = CreateObject("Scripting.Dictionary")
    mIndex.CompareMode = 1
End Sub

Private Sub Class_Terminate()
    Set mItems = Nothing
    Set mIndex = Nothing
End Sub

Public Property Get Count() As Long
    Count = mItems.Count
End Property

Public Property Get AllowDuplicateKey() As Boolean
    AllowDuplicateKey = mAllowDuplicateKey
End Property

Public Property Let AllowDuplicateKey(ByVal v As Boolean)
    mAllowDuplicateKey = v
End Property

'--- 按位置取（1 基）---
Public Property Get Item(ByVal index As Long) As Object
    If index < 1 Or index > mItems.Count Then Exit Property
    Set Item = mItems(index)
End Property

'--- 按 Key 取；不存在返回 Nothing ---
Public Property Get ItemByKey(ByVal key As String) As Object
    Dim pos As Long
    pos = IndexOfKey(key)
    If pos > 0 Then Set ItemByKey = mItems(pos)
End Property

Public Function IndexOfKey(ByVal key As String) As Long
    If mIndex.Exists(key) Then IndexOfKey = mIndex(key)
End Function

Public Function Exists(ByVal key As String) As Boolean
    Exists = mIndex.Exists(key)
End Function

Public Sub Add(ByVal obj As Object, Optional ByVal key As String = "")
    Dim pos As Long
    Dim n As Long

    If obj Is Nothing Then Exit Sub

    If Len(key) = 0 Then key = "#" & (mItems.Count + 1)

    If mIndex.Exists(key) Then
        If Not mAllowDuplicateKey Then
            Err.Raise vbObjectError + 4001, "clsList.Add", "Key 重复：" & key
        End If
        n = 2
        Do While mIndex.Exists(key & "_" & n)
            n = n + 1
        Loop
        key = key & "_" & n
    End If

    mItems.Add obj
    pos = mItems.Count
    mIndex.Add key, pos

    RaiseEvent ItemAdded(pos, obj)
End Sub

Public Sub RemoveAt(ByVal index As Long)
    Dim key As String
    If index < 1 Or index > mItems.Count Then Exit Sub

    key = KeyOf(index)
    mItems.Remove index
    RebuildIndex
    RaiseEvent ItemRemoved(index, key)
End Sub

Public Sub RemoveByKey(ByVal key As String)
    Dim pos As Long
    pos = IndexOfKey(key)
    If pos > 0 Then RemoveAt pos
End Sub

Public Sub Clear()
    Set mItems = New Collection
    mIndex.RemoveAll
    RaiseEvent Cleared
End Sub

'--- 反查 Key（O(n)，仅供日志/调试用）---
Public Function KeyOf(ByVal index As Long) As String
    Dim k As Variant
    If index < 1 Or index > mItems.Count Then Exit Function
    For Each k In mIndex.Keys
        If mIndex(k) = index Then
            KeyOf = CStr(k)
            Exit Function
        End If
    Next k
End Function

'--- Collection 删除后序号会整体前移，必须重建映射 ---
Private Sub RebuildIndex()
    Dim k As Variant
    Dim i As Long
    Dim keys() As String
    Dim n As Long

    If mIndex.Count = 0 Then Exit Sub

    ReDim keys(0 To mIndex.Count - 1)
    For Each k In mIndex.Keys
        keys(n) = CStr(k)
        n = n + 1
    Next k

    mIndex.RemoveAll
    For i = 0 To n - 1
        mIndex.Add keys(i), i + 1
    Next i
End Sub

'============================================================
' For Each 支持
'   VB_UserMemId = -4  -> DISPID_NEWENUM，VBA 据此识别枚举器
'   VB_MemberFlags = "40" -> 在智能提示中隐藏
'============================================================
Public Property Get NewEnum() As IUnknown
Attribute NewEnum.VB_UserMemId = -4
Attribute NewEnum.VB_MemberFlags = "40"
    Set NewEnum = mItems.[_NewEnum]
End Property
