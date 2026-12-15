VERSION 1.0 CLASS
BEGIN
  MultiUse = -1  'True
END
Attribute VB_Name = "clsUndoEntry"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False

'============================================================
' 类模块：clsUndoEntry                                    [骨架]
' 来源：第 6 章 案例 6.4  撤销 / 重做栈
' 依赖：无
' 说明：快照存「值」而不是「公式」。
'       绝对地址在插删行后会错位，必要时改用 ListObject + 相对位置。
'============================================================
Option Explicit

Public SheetName As String
Public Address As String
Public BeforeValues As Variant
Public AfterValues As Variant
Public Description As String
Public Timestamp As Date
Public RowsCount As Long
Public ColsCount As Long

'--- 粗估内存占用（每个 Variant 约 24 字节）---
Public Function ByteSize() As Double
    ' TODO 案例 6.4
End Function
