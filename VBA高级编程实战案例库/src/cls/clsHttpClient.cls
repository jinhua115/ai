VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsHttpClient"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsHttpClient                                   [骨架]
' 来源：第 7 章 案例 7.4
' 依赖：clsHttpResponse / modJson / modLogger / modBench / modWin32
' 说明：用 WinHttp.WinHttpRequest.5.1（走系统 schannel，
'       自动支持 TLS 1.2+），不用 ServerXMLHTTP。
'       必须 SetTimeouts，否则请求挂起会卡死 Excel。
'       WinHTTP 不会自动解压 gzip，要么不发 Accept-Encoding。
'       只对幂等方法 + 5xx/408/429/传输失败 重试。
'============================================================
Option Explicit

Private mBaseUrl As String
Private mHeaders As Object
Private mConnectTimeout As Long
Private mSendTimeout As Long
Private mReceiveTimeout As Long
Private mMaxRetries As Long
Private mIgnoreSslErrors As Boolean

Private Const WH_IgnoreSslErrorFlags As Long = 6
Private Const WH_EnableRedirects As Long = 7

Private Sub Class_Initialize()
    ' TODO 案例 7.4
End Sub

Public Property Let BaseUrl(ByVal v As String)
    ' TODO 案例 7.4
End Property

Public Property Let MaxRetries(ByVal v As Long)
    ' TODO 案例 7.4
End Property

Public Property Let IgnoreSslErrors(ByVal v As Boolean)
    ' TODO 案例 7.4
End Property

Public Sub SetTimeouts(Optional ByVal connectMs As Long = 10000, _
                       Optional ByVal sendMs As Long = 30000, _
                       Optional ByVal receiveMs As Long = 60000)
    ' TODO 案例 7.4
End Sub

Public Sub AddHeader(ByVal name As String, ByVal value As String)
    ' TODO 案例 7.4
End Sub

Public Sub SetBearerToken(ByVal token As String)
    ' TODO 案例 7.4
End Sub

'--- body 为 Dictionary / Collection 时自动序列化为 JSON ---
Public Function Request(ByVal method As String, ByVal path As String, _
                        Optional ByRef body As Variant = Empty, _
                        Optional ByVal contentType As String = "") As clsHttpResponse
    ' TODO 案例 7.4
End Function

'--- 不能叫 Get（保留字）---
Public Function Get_(ByVal path As String) As clsHttpResponse
    ' TODO 案例 7.4
End Function

Public Function PostJson(ByVal path As String, ByRef body As Variant) As clsHttpResponse
    ' TODO 案例 7.4
End Function

Private Sub SendOnce(ByVal method As String, ByVal url As String, _
                     ByVal payload As String, ByVal contentType As String, _
                     ByRef resp As clsHttpResponse)
    ' TODO 案例 7.4
End Sub

Private Sub ParseResponseHeaders(ByVal raw As String, ByRef resp As clsHttpResponse)
    ' TODO 案例 7.4
End Sub

Private Function BuildUrl(ByVal path As String) As String
    ' TODO 案例 7.4
End Function

Private Function BuildBody(ByRef body As Variant) As String
    ' TODO 案例 7.4
End Function

Private Function IsRetryable(ByVal method As String, ByRef resp As clsHttpResponse) As Boolean
    ' TODO 案例 7.4
End Function
