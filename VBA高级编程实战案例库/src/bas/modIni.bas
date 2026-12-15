Attribute VB_Name = "modIni"
'============================================================
' 模块：modIni                                            [骨架]
' 来源：第 4 章 案例 4.3  INI 与注册表读写
' 依赖：无
' 说明：必须用 W（Unicode）版本，否则中文路径与中文值全丢。
'       写空串即删除该键；键名与节名都传空串即删除整节。
'============================================================
Option Explicit

#If VBA7 Then
    Private Declare PtrSafe Function GetPrivateProfileStringW Lib "kernel32" _
        (ByVal lpAppName As LongPtr, ByVal lpKeyName As LongPtr, _
         ByVal lpDefault As LongPtr, ByVal lpReturnedString As LongPtr, _
         ByVal nSize As Long, ByVal lpFileName As LongPtr) As Long
    Private Declare PtrSafe Function WritePrivateProfileStringW Lib "kernel32" _
        (ByVal lpAppName As LongPtr, ByVal lpKeyName As LongPtr, _
         ByVal lpString As LongPtr, ByVal lpFileName As LongPtr) As Long
#Else
    Private Declare Function GetPrivateProfileStringW Lib "kernel32" _
        (ByVal lpAppName As Long, ByVal lpKeyName As Long, _
         ByVal lpDefault As Long, ByVal lpReturnedString As Long, _
         ByVal nSize As Long, ByVal lpFileName As Long) As Long
    Private Declare Function WritePrivateProfileStringW Lib "kernel32" _
        (ByVal lpAppName As Long, ByVal lpKeyName As Long, _
         ByVal lpString As Long, ByVal lpFileName As Long) As Long
#End If

Private Const BUF_SIZE As Long = 4096

Public Function ReadString(ByVal filePath As String, ByVal section As String, _
                           ByVal key As String, Optional ByVal defaultValue As String = "") As String
    ' TODO 案例 4.3
End Function

Public Function ReadLong(ByVal filePath As String, ByVal section As String, _
                         ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    ' TODO 案例 4.3
End Function

Public Function ReadDouble(ByVal filePath As String, ByVal section As String, _
                           ByVal key As String, Optional ByVal defaultValue As Double = 0#) As Double
    ' TODO 案例 4.3
End Function

Public Function ReadBool(ByVal filePath As String, ByVal section As String, _
                         ByVal key As String, Optional ByVal defaultValue As Boolean = False) As Boolean
    ' TODO 案例 4.3
End Function

Public Function WriteString(ByVal filePath As String, ByVal section As String, _
                            ByVal key As String, ByVal value As String) As Boolean
    ' TODO 案例 4.3
End Function

Public Function DeleteKey(ByVal filePath As String, ByVal section As String, _
                          ByVal key As String) As Boolean
    ' TODO 案例 4.3
End Function

Public Function DeleteSection(ByVal filePath As String, ByVal section As String) As Boolean
    ' TODO 案例 4.3
End Function

Private Sub EnsureParentFolder(ByVal filePath As String)
    ' TODO 案例 4.3
End Sub
