Attribute VB_Name = "modApp"
'============================================================
' 模块：modApp
' 说  明：全局单例容器
'   VBA 的类模块没有 Static 成员，单例靠「模块级私有变量 +
'   Property Get 惰性初始化」实现。每个 VBA 工程各有一份实例。
'============================================================
Option Explicit

Private mConfig As clsConfig
Private mPool As clsBufferPool

'--- 全局配置（首次访问时加载）---
Public Property Get Config() As clsConfig
    If mConfig Is Nothing Then
        Set mConfig = New clsConfig
        mConfig.EnvironmentName = Environ$("APP_ENV")
        If Len(mConfig.EnvironmentName) = 0 Then mConfig.EnvironmentName = "Default"
        mConfig.Load ThisWorkbook
    End If
    Set Config = mConfig
End Property

'--- 全局缓冲区池 ---
Public Property Get BufferPool() As clsBufferPool
    If mPool Is Nothing Then Set mPool = New clsBufferPool
    Set BufferPool = mPool
End Property

'--- 关闭时清理，避免下次打开残留状态 ---
Public Sub Shutdown()
    Set mConfig = Nothing
    Set mPool = Nothing
End Sub
