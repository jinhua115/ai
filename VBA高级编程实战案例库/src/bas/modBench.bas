Attribute VB_Name = "modBench"
'============================================================
' 模块：modBench                                          [骨架]
' 来源：第 1 章 案例 1.4  高精度性能基准测试框架
' 依赖：无
' 说明：QueryPerformanceCounter 取高精度计数器，多次运行取最小值。
'       被 VBA 工程中多处引用（modError / modTestRunner / clsHttpClient）。
'============================================================
Option Explicit

#If VBA7 Then
    Private Declare PtrSafe Function QueryPerformanceCounter Lib "kernel32" _
        (ByRef lpPerformanceCount As Currency) As Long
    Private Declare PtrSafe Function QueryPerformanceFrequency Lib "kernel32" _
        (ByRef lpFrequency As Currency) As Long
#Else
    Private Declare Function QueryPerformanceCounter Lib "kernel32" _
        (ByRef lpPerformanceCount As Currency) As Long
    Private Declare Function QueryPerformanceFrequency Lib "kernel32" _
        (ByRef lpFrequency As Currency) As Long
#End If

Private mFreq As Currency
Private mStart As Currency
Private mReady As Boolean

'--- 读取计数器频率，只做一次 ---
Private Sub EnsureFreq()
    ' TODO 案例 1.4
End Sub

'--- 开始计时 ---
Public Sub BenchStart()
    ' TODO 案例 1.4
End Sub

'--- 返回自 BenchStart 起的毫秒数 ---
Public Function BenchElapsedMs() As Double
    ' TODO 案例 1.4
End Function

'--- 对标准模块中的 Public Sub 做 N 次基准测试 ---
Public Sub BenchRun(ByVal procName As String, _
                    Optional ByVal iterations As Long = 50, _
                    Optional ByVal label As String = "")
    ' TODO 案例 1.4
End Sub

'--- 对比两个过程的耗时倍数 ---
Public Sub BenchCompare(ByVal procA As String, ByVal procB As String, _
                        Optional ByVal iterations As Long = 50)
    ' TODO 案例 1.4
End Sub

'--- 多次运行取最小值（最接近无干扰的真实耗时）---
Public Function MeasureMin(ByVal procName As String, _
                           Optional ByVal iterations As Long = 50) As Double
    ' TODO 案例 1.4
End Function
