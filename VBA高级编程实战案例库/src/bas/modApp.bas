Attribute VB_Name = "modApp"
'============================================================
' 模块：modApp                                            [骨架]
' 来源：第 2 章 案例 2.5
' 依赖：clsConfig / clsBufferPool
' 说明：单例容器。VBA 的类模块没有 Static 成员，单例靠
'       「模块级私有变量 + Property Get 惰性初始化」实现。
'============================================================
Option Explicit

Private mConfig As clsConfig
Private mPool As clsBufferPool

Public Property Get Config() As clsConfig
    ' TODO 案例 2.5
End Property

Public Property Get BufferPool() As clsBufferPool
    ' TODO 案例 2.3
End Property

'--- 关闭时清理，避免下次打开残留状态 ---
Public Sub Shutdown()
    ' TODO 案例 2.5
End Sub
