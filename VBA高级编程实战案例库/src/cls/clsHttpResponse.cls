VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsHttpResponse"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsHttpResponse                                 [骨架]
' 来源：第 7 章 案例 7.4  WinHTTP 调用 REST API
' 依赖：modJson / modError
' 说明：StatusCode = -1 表示传输层失败（不是 HTTP 错误）。
'============================================================
Option Explicit

Public StatusCode As Long
Public StatusText As String
Public Body As String
Public Headers As Object
Public ElapsedMs As Double
Public Attempts As Long
Public Success As Boolean
Public ErrorMessage As String

Private Sub Class_Initialize()
    ' TODO 案例 7.4
End Sub

Public Function AsJson() As Variant
    ' TODO 案例 7.4
End Function
