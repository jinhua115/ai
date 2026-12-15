VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "IObserver"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：IObserver                                       [骨架]
' 来源：第 2 章 案例 2.4  观察者模式与事件总线
' 依赖：无
' 说明：VBA 的 WithEvents 不能作用于集合元素，所以观察者
'       必须走接口回调，而不是事件订阅。
'============================================================
Option Explicit

Public Sub OnEvent(ByVal topic As String, ByRef payload As Object)
End Sub

Public Property Get ObserverName() As String
End Property
