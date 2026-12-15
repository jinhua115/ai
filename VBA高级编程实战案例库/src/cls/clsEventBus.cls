VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsEventBus"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsEventBus                                     [骨架]
' 来源：第 2 章 案例 2.4
' 依赖：IObserver / modLogger
' 说明：Dictionary(主题 -> Collection(IObserver))；
'       Publish 内部隔离单个订阅方的异常，不中断其余订阅方。
'============================================================
Option Explicit

Private mMap As Object
Private mErrorCount As Long

Private Sub Class_Initialize()
    ' TODO 案例 2.4
End Sub

Public Property Get ErrorCount() As Long
    ' TODO 案例 2.4
End Property

Public Sub Subscribe(ByVal topic As String, ByVal observer As IObserver)
    ' TODO 案例 2.4
End Sub

Public Sub Unsubscribe(ByVal topic As String, ByVal observer As IObserver)
    ' TODO 案例 2.4
End Sub

Public Sub Publish(ByVal topic As String, Optional ByRef payload As Object = Nothing)
    ' TODO 案例 2.4
End Sub

Private Function Contains(ByVal lst As Collection, ByVal observer As IObserver) As Boolean
    ' TODO 案例 2.4
End Function
