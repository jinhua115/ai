Attribute VB_Name = "modWin32"
'============================================================
' 模块：modWin32                                          [骨架]
' 来源：第 4 章 案例 4.1  PtrSafe 声明模板
' 依赖：无
' 说明：32/64 位双分支声明。句柄一律 LongPtr；W 版本字符串
'       必须配 StrPtr，参数声明为 LongPtr。
'       注意：VBA7 表示 VBA 版本，Win64 才表示位宽。
'============================================================
Option Explicit

'--- 结构体成员为 LONG（4 字节），两种位宽一致 ---
Public Type RECT
    Left As Long
    Top As Long
    Right As Long
    Bottom As Long
End Type

#If VBA7 Then
    Private Declare PtrSafe Sub Sleep Lib "kernel32" (ByVal dwMilliseconds As Long)
    Private Declare PtrSafe Function GetTickCount Lib "kernel32" () As Long
    Private Declare PtrSafe Function FindWindowW Lib "user32" _
        (ByVal lpClassName As LongPtr, ByVal lpWindowName As LongPtr) As LongPtr
    Private Declare PtrSafe Function IsWindow Lib "user32" (ByVal hWnd As LongPtr) As Long
    Private Declare PtrSafe Function SetWindowTextW Lib "user32" _
        (ByVal hWnd As LongPtr, ByVal lpString As LongPtr) As Long
    Private Declare PtrSafe Function ShowWindow Lib "user32" _
        (ByVal hWnd As LongPtr, ByVal nCmdShow As Long) As Long
    Private Declare PtrSafe Function GetWindowRect Lib "user32" _
        (ByVal hWnd As LongPtr, ByRef lpRect As RECT) As Long
    Private Declare PtrSafe Function SetWindowPos Lib "user32" _
        (ByVal hWnd As LongPtr, ByVal hWndInsertAfter As LongPtr, _
         ByVal x As Long, ByVal y As Long, ByVal cx As Long, ByVal cy As Long, _
         ByVal uFlags As Long) As Long
    Private Declare PtrSafe Function GetSystemMetrics Lib "user32" _
        (ByVal nIndex As Long) As Long
#Else
    Private Declare Sub Sleep Lib "kernel32" (ByVal dwMilliseconds As Long)
    Private Declare Function GetTickCount Lib "kernel32" () As Long
    Private Declare Function FindWindowW Lib "user32" _
        (ByVal lpClassName As Long, ByVal lpWindowName As Long) As Long
    Private Declare Function IsWindow Lib "user32" (ByVal hWnd As Long) As Long
    Private Declare Function SetWindowTextW Lib "user32" _
        (ByVal hWnd As Long, ByVal lpString As Long) As Long
    Private Declare Function ShowWindow Lib "user32" _
        (ByVal hWnd As Long, ByVal nCmdShow As Long) As Long
    Private Declare Function GetWindowRect Lib "user32" _
        (ByVal hWnd As Long, ByRef lpRect As RECT) As Long
    Private Declare Function SetWindowPos Lib "user32" _
        (ByVal hWnd As Long, ByVal hWndInsertAfter As Long, _
         ByVal x As Long, ByVal y As Long, ByVal cx As Long, ByVal cy As Long, _
         ByVal uFlags As Long) As Long
    Private Declare Function GetSystemMetrics Lib "user32" _
        (ByVal nIndex As Long) As Long
#End If

Public Const SW_HIDE As Long = 0
Public Const SW_SHOWNORMAL As Long = 1
Public Const SW_MINIMIZE As Long = 6
Public Const SW_RESTORE As Long = 9

Private Const SM_CXSCREEN As Long = 0
Private Const SM_CYSCREEN As Long = 1

Private Const SWP_NOSIZE As Long = &H1
Private Const SWP_NOZORDER As Long = &H4
Private Const SWP_NOACTIVATE As Long = &H10

'--- 等待：让出 CPU，比 DoEvents 空转省电 ---
Public Sub WaitMs(ByVal ms As Long)
    ' TODO 案例 4.1
End Sub

Public Function UptimeMs() As Long
    ' TODO 案例 4.1
End Function

'--- 自动处理 49.7 天回绕 ---
Public Function ElapsedMs(ByVal startTick As Long) As Double
    ' TODO 案例 4.1
End Function

Public Function WindowExists(ByVal hWnd As LongPtr) As Boolean
    ' TODO 案例 4.1
End Function

Public Sub SetExcelTitle(ByVal title As String)
    ' TODO 案例 4.1
End Sub

Public Function FindWindowByTitle(ByVal title As String) As LongPtr
    ' TODO 案例 4.1
End Function

Public Function FindWindowByClass(ByVal className As String) As LongPtr
    ' TODO 案例 4.1
End Function

'--- 结构体 + 双 API 协作示例 ---
Public Sub CenterExcelWindow()
    ' TODO 案例 4.1
End Sub

Public Sub HideExcelWindowTemporarily(ByVal ms As Long)
    ' TODO 案例 4.1
End Sub
