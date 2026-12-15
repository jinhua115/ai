Attribute VB_Name = "modBench"
'============================================================
' 模块名：modBench
' 说  明：高精度基准测试
' 用  法：
'   modBench.BenchStart
'   ...被测代码...
'   Debug.Print modBench.BenchElapsedMs
'
'   modBench.BenchRun "MyProc", 100, "我的算法"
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

Private Sub EnsureFreq()
    If mReady Then Exit Sub
    If QueryPerformanceFrequency(mFreq) = 0 Then
        mFreq = 0
    End If
    mReady = True
End Sub

Public Sub BenchStart()
    EnsureFreq
    QueryPerformanceCounter mStart
End Sub

'--- 返回自 BenchStart 起的毫秒数 ---
Public Function BenchElapsedMs() As Double
    Dim cur As Currency
    EnsureFreq
    QueryPerformanceCounter cur
    If mFreq = 0 Then
        BenchElapsedMs = (Timer - CSng(mStart)) * 1000#
    Else
        BenchElapsedMs = (cur - mStart) / mFreq * 1000#
    End If
End Function

'============================================================
' 对标准模块中的 Public Sub 做 N 次基准测试
'   procName   过程名（不带括号，不带参数）
'   iterations 迭代次数，建议 >= 20
'============================================================
Public Sub BenchRun(ByVal procName As String, _
                    Optional ByVal iterations As Long = 50, _
                    Optional ByVal label As String = "")
    Dim i As Long
    Dim t As Double
    Dim tMin As Double, tMax As Double, tSum As Double

    tMin = 1E+30

    For i = 1 To iterations
        BenchStart
        Application.Run procName
        t = BenchElapsedMs
        tSum = tSum + t
        If t < tMin Then tMin = t
        If t > tMax Then tMax = t
    Next i

    If Len(label) = 0 Then label = procName
    Debug.Print String$(60, "-")
    Debug.Print "用例：" & label & "（" & procName & "）"
    Debug.Print "  迭代  : " & iterations
    Debug.Print "  最小  : " & Format$(tMin, "0.000") & " ms"
    Debug.Print "  平均  : " & Format$(tSum / iterations, "0.000") & " ms"
    Debug.Print "  最大  : " & Format$(tMax, "0.000") & " ms"
End Sub

'--- 对比两个过程，输出倍数 ---
Public Sub BenchCompare(ByVal procA As String, ByVal procB As String, _
                        Optional ByVal iterations As Long = 50)
    Dim tA As Double, tB As Double
    tA = MeasureMin(procA, iterations)
    tB = MeasureMin(procB, iterations)
    Debug.Print String$(60, "-")
    Debug.Print "A = " & procA & "  : " & Format$(tA, "0.000") & " ms"
    Debug.Print "B = " & procB & "  : " & Format$(tB, "0.000") & " ms"
    If tB > 0 Then
        Debug.Print "B / A = " & Format$(tA / tB, "0.00") & " ×（小于 1 表示 B 更快）"
    End If
End Sub

Public Function MeasureMin(ByVal procName As String, _
                           Optional ByVal iterations As Long = 50) As Double
    Dim i As Long, t As Double
    Dim tMin As Double
    tMin = 1E+30
    For i = 1 To iterations
        BenchStart
        Application.Run procName
        t = BenchElapsedMs
        If t < tMin Then tMin = t
    Next i
    MeasureMin = tMin
End Function
