VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsRegex"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsRegex                                        [骨架]
' 来源：第 5 章 案例 5.3  正则表达式引擎封装
' 依赖：无（后期绑定 VBScript.RegExp）
' 说明：Global 会改变 Execute 的返回语义，FirstMatch / Test
'       内部临时切换后必须复原。
'       注意：VBScript 的 \w 不含中文，匹配中文用 [\u4e00-\u9fa5]。
'============================================================
Option Explicit

Private mRe As Object
Private mPattern As String

Private Sub Class_Initialize()
    ' TODO 案例 5.3
End Sub

Public Property Get Pattern() As String
    ' TODO 案例 5.3
End Property

Public Property Let Pattern(ByVal v As String)
    ' TODO 案例 5.3
End Property

Public Property Let Global_(ByVal v As Boolean)
    ' TODO 案例 5.3
End Property

Public Property Let IgnoreCase(ByVal v As Boolean)
    ' TODO 案例 5.3
End Property

Public Property Let MultiLine(ByVal v As Boolean)
    ' TODO 案例 5.3
End Property

Public Function Test(ByVal text As String) As Boolean
    ' TODO 案例 5.3
End Function

Public Function FirstMatch(ByVal text As String) As String
    ' TODO 案例 5.3
End Function

Public Function FirstGroup(ByVal text As String, Optional ByVal groupIndex As Long = 1) As String
    ' TODO 案例 5.3
End Function

Public Function AllMatches(ByVal text As String) As String()
    ' TODO 案例 5.3
End Function

Public Function AllGroups(ByVal text As String, Optional ByVal groupIndex As Long = 1) As String()
    ' TODO 案例 5.3
End Function

'--- 替换支持 $1 $2 反向引用（不是 \1）---
Public Function Replace(ByVal text As String, ByVal replacement As String) As String
    ' TODO 案例 5.3
End Function

Public Function ReplaceWithUpper(ByVal text As String) As String
    ' TODO 案例 5.3
End Function

'--- 把任意字符串安全嵌入正则 ---
Public Function Escape(ByVal s As String) As String
    ' TODO 案例 5.3
End Function

Private Function ReplaceRaw(ByVal s As String, ByVal find As String, _
                            ByVal repl As String) As String
    ' TODO 案例 5.3
End Function
