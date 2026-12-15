# 第 4 章　Windows API 与 64 位兼容

VBA 本身能做的事有限：没有文件选择器（除了 `Application.GetOpenFilename` 这种半成品）、没有高精度时钟、不能改窗口标题、读写 INI 也得自己撸。

Windows API 补上了这些能力，但也是 VBA 项目**最容易崩溃**的地方。原因集中在三点：

- 32 位写的声明拿到 64 位 Office 上跑，栈参数宽度不匹配，轻则返回垃圾值，重则直接崩掉 Excel；
- 字符串按 ANSI / Unicode 混淆，中文全部变成 `?`；
- 结构体里混用 `Long` 和指针，`sizeof` 算错，API 往错误偏移写数据。

本章四个案例，重点不是「怎么调 API」，而是**怎么调得 32/64 位都安全、中文不乱码、崩溃可复现**。

---

## 案例 4.1　`PtrSafe` 声明模板与常用 API 封装

### 场景

从网上抄一段代码：

```vba
Declare Function GetTickCount Lib "kernel32" () As Long
```

在 64 位 Office 2013+ 上，VBE 直接拒绝编译：

```
若要在 64 位系统上使用，则必须更新此项目中的代码。
请检查并修改 Declare 语句，然后用 PtrSafe 属性标记它们。
```

而如果只加个 `PtrSafe` 就完事，把 `Long` 当句柄用，会得到「找不到窗口」「句柄无效」这类诡异结果。

### 思路

三条规则，覆盖 99% 的情况：

| 场景 | 32 位写法 | 64 位写法 |
| --- | --- | --- |
| 返回值/参数是句柄、指针 | `Long` | `LongPtr` |
| 返回值/参数是整数（非指针） | `Long` | `Long`（不变） |
| 返回值/参数是字符串 | `ByVal s As String` | `ByVal s As LongPtr` + `StrPtr(s)` |
| 结构体含指针字段 | `Long` | `LongPtr` |

再加一层条件编译，让同一份代码在两种位宽下都能编译：

```vba
#If VBA7 Then
    ' Office 2010 及以后（含 32/64 位）
#Else
    ' Office 2007 及更早
#End If
```

`VBA7` 是 Office 2010 引入的编译常量，**它只表示 VBA 版本，不表示位宽**。要判断 64 位，用 `Win64`：

```vba
#If Win64 Then
    ' 仅 64 位
#End If
```

这个区别非常关键：`LongLong` 类型**只在 64 位 VBA 里存在**，如果在 `#If VBA7` 分支里写 `As LongLong`，32 位 Office 2013 会编译失败。

### 完整代码

```vba
'============================================================
' 模块名：modWin32
' 说  明：常用 Windows API 封装（32/64 位兼容）
'============================================================
Option Explicit

'--- 结构体：窗口矩形（成员为 LONG，4 字节，两种位宽一致）---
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

'--- ShowWindow 常量 ---
Public Const SW_HIDE As Long = 0
Public Const SW_SHOWNORMAL As Long = 1
Public Const SW_MINIMIZE As Long = 6
Public Const SW_RESTORE As Long = 9

'--- GetSystemMetrics 常量 ---
Private Const SM_CXSCREEN As Long = 0
Private Const SM_CYSCREEN As Long = 1

'--- SetWindowPos 常量 ---
Private Const SWP_NOSIZE As Long = &H1
Private Const SWP_NOZORDER As Long = &H4
Private Const SWP_NOACTIVATE As Long = &H10

'============================================================
' 等待：让出 CPU，比 DoEvents 空转省电得多
'============================================================
Public Sub WaitMs(ByVal ms As Long)
    If ms > 0 Then Sleep ms
End Sub

'--- 系统启动后的毫秒数（49.7 天回绕一次）---
Public Function UptimeMs() As Long
    UptimeMs = GetTickCount()
End Function

'--- 计算两次取值的间隔，自动处理 49.7 天回绕 ---
Public Function ElapsedMs(ByVal startTick As Long) As Double
    Dim nowTick As Long
    nowTick = GetTickCount()
    ElapsedMs = CDbl(nowTick) - CDbl(startTick)
    If ElapsedMs < 0 Then ElapsedMs = ElapsedMs + 4294967296#
End Function

'============================================================
' 窗口操作
'============================================================
Public Function WindowExists(ByVal hWnd As LongPtr) As Boolean
    If hWnd = 0 Then Exit Function
    WindowExists = (IsWindow(hWnd) <> 0)
End Function

'--- 修改 Excel 主窗口标题（不改变工作簿文件名）---
Public Sub SetExcelTitle(ByVal title As String)
    If Not WindowExists(Application.hwnd) Then Exit Sub
    SetWindowTextW Application.hwnd, StrPtr(title)
End Sub

'--- 精确查找窗口 ---
Public Function FindWindowByTitle(ByVal title As String) As LongPtr
    FindWindowByTitle = FindWindowW 0, StrPtr(title)
End Function

Public Function FindWindowByClass(ByVal className As String) As LongPtr
    FindWindowByClass = FindWindowW StrPtr(className), 0
End Function

'============================================================
' 把 Excel 主窗口居中（演示结构体 + 双 API 协作）
'============================================================
Public Sub CenterExcelWindow()
    Dim r As RECT
    Dim sw As Long, sh As Long
    Dim ww As Long, wh As Long
    Dim x As Long, y As Long
    Dim hWnd As LongPtr

    hWnd = Application.hwnd
    If Not WindowExists(hWnd) Then Exit Sub

    If GetWindowRect(hWnd, r) = 0 Then Exit Sub

    ww = r.Right - r.Left
    wh = r.Bottom - r.Top
    sw = GetSystemMetrics(SM_CXSCREEN)
    sh = GetSystemMetrics(SM_CYSCREEN)

    x = (sw - ww) \ 2
    y = (sh - wh) \ 2
    If x < 0 Then x = 0
    If y < 0 Then y = 0

    SetWindowPos hWnd, CLngPtr(0), x, y, 0, 0, _
                 SWP_NOSIZE Or SWP_NOZORDER Or SWP_NOACTIVATE
End Sub

'============================================================
' 危险操作示例：带确认的强制关闭窗口
'============================================================
Public Sub HideExcelWindowTemporarily(ByVal ms As Long)
    Dim hWnd As LongPtr
    hWnd = Application.hwnd
    If Not WindowExists(hWnd) Then Exit Sub
    ShowWindow hWnd, SW_MINIMIZE
    WaitMs ms
    ShowWindow hWnd, SW_RESTORE
End Sub
```

### 用法

```vba
Public Sub Demo_Win32()
    Dim t0 As Long

    SetExcelTitle "数据处理中，请稍候…"
    modGuard.Begin "Demo_Win32"

    t0 = modWin32.UptimeMs
    modWin32.WaitMs 800
    Debug.Print "耗时约 " & modWin32.ElapsedMs(t0) & " ms"

    CenterExcelWindow
    SetExcelTitle ThisWorkbook.Name
End Sub
```

### 坑与验证

| 坑 | 症状 | 处理 |
| --- | --- | --- |
| `Long` 当句柄 | 64 位下句柄被截断，`IsWindow` 返回 0 | 全部改 `LongPtr` |
| 声明写 `As Any` | 64 位下编译不报错，运行时随机崩溃 | 一律显式类型；`Any` 只在必须传多种类型时用，且要有注释 |
| 字符串用 `W` 版本 + `ByVal s As String` | 中文变成乱码或 `?` | `W` 版本必须配 `StrPtr`，参数声明为 `LongPtr` |
| 在 `#If VBA7` 里用 `LongLong` | 32 位 Office 2013 编译失败 | 用 `#If Win64` 单独包起来 |
| `Const ... As LongPtr` | 部分 VBA 版本报「常量表达式类型无效」 | 用 `CLngPtr(-1)` 在调用处转换 |
| `Application.hwnd` | WPS / 部分宿主没有这个属性 | 用 `FindWindowByClass "XLMAIN"` 兜底 |
| 忘记 `Declare` 必须在模块顶部 | 报「仅在模块级别有效」 | `Declare` 放在 `Option Explicit` 之后、过程之前 |

**验证**：在 32 位和 64 位 Office 上分别运行 `Demo_Win32`，标题应正常显示中文，耗时误差小于 100 ms。

---

## 案例 4.2　文件/文件夹选择对话框封装

### 场景

`Application.GetOpenFilename` 有几个明显缺陷：

- 不支持直接选文件夹；
- 多选返回的 `Variant` 类型在取消时是 `Boolean`，用 `IsArray` 判断才算勉强安全；
- 无法指定初始目录（只能靠 `ChDir`，副作用很大）；
- 过滤器语法一写错就静默返回 `False`。

### 思路

统一用 `Application.FileDialog`。它有五种 `MsoFileDialogType`，覆盖打开、另存为、选文件夹；`InitialFileName` 可以指定起始位置；`Filters` 有结构化 API 而不是拼字符串。

关键设计：**统一返回类型**。取消时返回空数组（`UBound = -1`），而不是 `Boolean` / `Variant` 混着来。调用方只需要判断 `Arr2D_Rows` 或 `UBound`。

### 完整代码

```vba
'============================================================
' 模块名：modFileDialog
' 说  明：统一文件/文件夹选择
' 说  明：取消时返回「空数组」，永不返回 Boolean
'============================================================
Option Explicit

'--- 选单个文件，取消返回空串 ---
Public Function PickFile(Optional ByVal title As String = "选择文件", _
                         Optional ByVal filterDesc As String = "所有文件", _
                         Optional ByVal filterExt As String = "*.*", _
                         Optional ByVal startFolder As String = "") As String
    Dim arr As Variant
    arr = PickFiles(title, filterDesc, filterExt, startFolder, False)
    If UBound(arr) >= 0 Then PickFile = CStr(arr(0))
End Function

'============================================================
' 选多个文件，取消返回空数组（UBound = -1）
'   filterExt 用分号分隔，例如 "*.xlsx;*.xlsm;*.csv"
'============================================================
Public Function PickFiles(Optional ByVal title As String = "选择文件", _
                          Optional ByVal filterDesc As String = "所有文件", _
                          Optional ByVal filterExt As String = "*.*", _
                          Optional ByVal startFolder As String = "", _
                          Optional ByVal allowMulti As Boolean = True) As Variant
    Dim fd As Object
    Dim i As Long
    Dim n As Long
    Dim out() As String
    Dim emptyArr() As String

    On Error GoTo EH

    Set fd = Application.FileDialog(3)          ' 3 = msoFileDialogFilePicker
    With fd
        .title = title
        .AllowMultiSelect = allowMulti
        .Filters.Clear
        .Filters.Add filterDesc, filterExt, 1
        If Len(startFolder) > 0 Then .InitialFileName = EnsureSlash(startFolder)

        If .Show = -1 Then
            n = .SelectedItems.Count
            If n > 0 Then
                ReDim out(0 To n - 1)
                For i = 1 To n
                    out(i - 1) = .SelectedItems(i)
                Next i
                PickFiles = out
                Exit Function
            End If
        End If
    End With

    Erase emptyArr
    PickFiles = emptyArr
    Exit Function
EH:
    modError.Handle "modFileDialog.PickFiles"
    Erase emptyArr
    PickFiles = emptyArr
End Function

'--- 选文件夹（可选新建），取消返回空串 ---
Public Function PickFolder(Optional ByVal title As String = "选择文件夹", _
                           Optional ByVal startFolder As String = "") As String
    Dim fd As Object
    On Error GoTo EH

    Set fd = Application.FileDialog(4)          ' 4 = msoFileDialogFolderPicker
    With fd
        .title = title
        If Len(startFolder) > 0 Then .InitialFileName = EnsureSlash(startFolder)
        If .Show = -1 Then PickFolder = .SelectedItems(1)
    End With
    Exit Function
EH:
    modError.Handle "modFileDialog.PickFolder"
End Function

'--- 另存为，取消返回空串 ---
Public Function PickSaveAs(Optional ByVal title As String = "保存为", _
                           Optional ByVal defaultName As String = "新建文件.xlsx", _
                           Optional ByVal filterDesc As String = "Excel 文件", _
                           Optional ByVal filterExt As String = "*.xlsx") As String
    Dim fd As Object
    On Error GoTo EH

    Set fd = Application.FileDialog(2)          ' 2 = msoFileDialogSaveAs
    With fd
        .title = title
        .Filters.Clear
        .Filters.Add filterDesc, filterExt, 1
        .InitialFileName = defaultName
        If .Show = -1 Then PickSaveAs = .SelectedItems(1)
    End With
    Exit Function
EH:
    modError.Handle "modFileDialog.PickSaveAs"
End Function

'--- FileDialog 的 InitialFileName 若指向目录，必须以分隔符结尾 ---
Private Function EnsureSlash(ByVal folder As String) As String
    If Len(folder) = 0 Then Exit Function
    If Right$(folder, 1) = "\" Or Right$(folder, 1) = "/" Then
        EnsureSlash = folder
    Else
        EnsureSlash = folder & Application.PathSeparator
    End If
End Function
```

### 用法

```vba
Public Sub Demo_PickFiles()
    Dim files As Variant
    Dim i As Long

    files = PickFiles("选择要导入的数据文件", "数据文件", "*.csv;*.xlsx", _
                      ThisWorkbook.Path, True)

    If UBound(files) < 0 Then
        Debug.Print "用户取消"
        Exit Sub
    End If

    For i = LBound(files) To UBound(files)
        Debug.Print "选中：" & files(i)
    Next i
End Sub
```

### 坑与验证

| 坑 | 说明 |
| --- | --- |
| `FileDialog` 需要 `Application` 可用 | 在无头环境（如计划任务自动化）中会失败，改用 `GetOpenFilename` 或参数传入路径 |
| `.Show = -1` | 返回值是 `-1` / `0` 而不是 `True` / `False`。写 `If .Show Then` 也能工作，但 `If .Show = True` 在某些版本行为不一致，用 `-1` 最稳 |
| `InitialFileName` 只给目录 | 必须以 `\` 结尾，否则会被当成文件名，起始目录不生效 |
| 多选顺序 | `SelectedItems` 的顺序**是用户点选顺序**，不是目录顺序。需要按名排序的话自己排 |
| 取消时返回空数组 | `Dim a() As String` 后直接赋值即为 `UBound = -1` 的空数组，比返回 `Boolean` 安全得多 |

**验证**：分别测试「选中 3 个文件」「一个都不选直接取消」「关闭对话框」三种情况，返回值都应是数组，`UBound` 分别为 2 / -1 / -1。

---

## 案例 4.3　INI 与注册表读写

### 场景

配置需要**跨工作簿共享**、或者需要**用户级隔离**（同一台机器上不同 Windows 账户看到不同配置）。工作簿内的隐藏表做不到这两点。

INI 适合便携式配置（随程序目录走），注册表适合用户级/机器级设置。

### 思路

- INI：直接调 `GetPrivateProfileStringW` / `WritePrivateProfileStringW`。**必须用 `W`（Unicode）版本**，否则中文路径和中文值全部丢失。
- 注册表：`WScript.Shell` 的 `RegRead` / `RegWrite`，比 API 简单得多，且天然支持 `REG_SZ` / `REG_DWORD`。

Unicode 版本的关键在于参数全部声明为 `LongPtr`，用 `StrPtr` 传字符串指针。接收缓冲区用一个预分配的 `String`，调用后按第一个 `vbNullChar` 截断。

### 完整代码

**`modIni`**

```vba
'============================================================
' 模块名：modIni
' 说  明：INI 文件读写（Unicode 安全）
' 说  明：调用前需确保文件所在目录存在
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

'============================================================
' 读字符串
'============================================================
Public Function ReadString(ByVal filePath As String, ByVal section As String, _
                           ByVal key As String, Optional ByVal defaultValue As String = "") As String
    Dim buf As String
    Dim n As Long

    If Len(filePath) = 0 Or Len(section) = 0 Or Len(key) = 0 Then
        ReadString = defaultValue
        Exit Function
    End If

    buf = String$(BUF_SIZE, vbNullChar)
    n = GetPrivateProfileStringW(StrPtr(section), StrPtr(key), StrPtr(defaultValue), _
                                 StrPtr(buf), BUF_SIZE, StrPtr(filePath))
    If n <= 0 Then
        ReadString = defaultValue
        Exit Function
    End If
    ReadString = Left$(buf, n)
End Function

Public Function ReadLong(ByVal filePath As String, ByVal section As String, _
                         ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    Dim s As String
    s = ReadString(filePath, section, key, CStr(defaultValue))
    If IsNumeric(s) Then ReadLong = CLng(s) Else ReadLong = defaultValue
End Function

Public Function ReadDouble(ByVal filePath As String, ByVal section As String, _
                           ByVal key As String, Optional ByVal defaultValue As Double = 0#) As Double
    Dim s As String
    s = ReadString(filePath, section, key, CStr(defaultValue))
    If IsNumeric(s) Then ReadDouble = CDbl(s) Else ReadDouble = defaultValue
End Function

Public Function ReadBool(ByVal filePath As String, ByVal section As String, _
                         ByVal key As String, Optional ByVal defaultValue As Boolean = False) As Boolean
    Dim s As String
    s = ReadString(filePath, section, key, IIf(defaultValue, "1", "0"))
    If IsNumeric(s) Then ReadBool = (CLng(s) <> 0) Else ReadBool = defaultValue
End Function

'============================================================
' 写值；返回是否成功
'============================================================
Public Function WriteString(ByVal filePath As String, ByVal section As String, _
                            ByVal key As String, ByVal value As String) As Boolean
    Dim rc As Long

    If Len(filePath) = 0 Or Len(section) = 0 Or Len(key) = 0 Then Exit Function
    EnsureParentFolder filePath

    rc = WritePrivateProfileStringW(StrPtr(section), StrPtr(key), _
                                    StrPtr(value), StrPtr(filePath))
    WriteString = (rc <> 0)
End Function

'--- 传 vbNullString 即删除该键 ---
Public Function DeleteKey(ByVal filePath As String, ByVal section As String, _
                          ByVal key As String) As Boolean
    DeleteKey = WriteString(filePath, section, key, vbNullString)
End Function

'--- 删除整个节 ---
Public Function DeleteSection(ByVal filePath As String, ByVal section As String) As Boolean
    DeleteSection = WriteString(filePath, section, vbNullString, vbNullString)
End Function

Private Sub EnsureParentFolder(ByVal filePath As String)
    Dim fso As Object, dir As String
    On Error Resume Next
    Set fso = CreateObject("Scripting.FileSystemObject")
    dir = fso.GetParentFolderName(filePath)
    If Len(dir) > 0 Then
        If Not fso.FolderExists(dir) Then fso.CreateFolder dir
    End If
    Err.Clear
End Sub
```

**`modRegistry`**

```vba
'============================================================
' 模块名：modRegistry
' 说  明：注册表读写（基于 WScript.Shell，免 API）
' 说  明：HKCU 无需管理员权限；HKLM 需要
'============================================================
Option Explicit

Private Const APP_KEY As String = "Software\MyCompany\MyAddin"

Private Function Shell() As Object
    Set Shell = CreateObject("WScript.Shell")
End Function

Public Function ReadStr(ByVal key As String, Optional ByVal defaultValue As String = "") As String
    On Error GoTo EH
    ReadStr = CStr(Shell().RegRead(APP_KEY & "\" & key))
    Exit Function
EH:
    ReadStr = defaultValue
End Function

Public Function WriteStr(ByVal key As String, ByVal value As String) As Boolean
    On Error GoTo EH
    Shell().RegWrite APP_KEY & "\" & key, value, "REG_SZ"
    WriteStr = True
    Exit Function
EH:
    modError.Handle "modRegistry.WriteStr"
End Function

Public Function ReadLong(ByVal key As String, Optional ByVal defaultValue As Long = 0) As Long
    Dim v As Variant
    On Error GoTo EH
    v = Shell().RegRead(APP_KEY & "\" & key)
    If IsNumeric(v) Then ReadLong = CLng(v) Else ReadLong = defaultValue
    Exit Function
EH:
    ReadLong = defaultValue
End Function

Public Function WriteLong(ByVal key As String, ByVal value As Long) As Boolean
    On Error GoTo EH
    Shell().RegWrite APP_KEY & "\" & key, value, "REG_DWORD"
    WriteLong = True
    Exit Function
EH:
    modError.Handle "modRegistry.WriteLong"
End Function

'============================================================
' 判断 Excel 是否允许访问 VBA 工程对象模型
'   （案例 7.2 的 VBIDE 自动化必须开启此信任设置）
'============================================================
Public Function IsVbomTrusted() As Boolean
    Const K As String = "AccessVBOM"
    Const BASE As String = "HKEY_CURRENT_USER\Software\Microsoft\Office\"
    Dim ver As String
    Dim path As String

    ver = Application.Version
    path = BASE & ver & "\Excel\Security\" & K

    On Error Resume Next
    IsVbomTrusted = (CLng(Shell().RegRead(path)) = 1)
    Err.Clear
End Function
```

### 用法

```vba
Public Sub Demo_IniRegistry()
    Dim iniPath As String
    iniPath = ThisWorkbook.Path & "\settings.ini"

    modIni.WriteString iniPath, "Http", "Timeout", "30000"
    modIni.WriteString iniPath, "Http", "BaseUrl", "https://api.example.com/v1"

    Debug.Print modIni.ReadString(iniPath, "Http", "BaseUrl", "http://localhost")
    Debug.Print modIni.ReadLong(iniPath, "Http", "Timeout", 10000)

    modRegistry.WriteStr "LastUser", Environ$("USERNAME")
    Debug.Print "上次用户：" & modRegistry.ReadStr("LastUser", "<未记录>")
    Debug.Print "VBA 工程访问已信任：" & modRegistry.IsVbomTrusted
End Sub
```

生成的 INI：

```ini
[Http]
Timeout=30000
BaseUrl=https://api.example.com/v1
```

### 坑与验证

| 坑 | 说明 |
| --- | --- |
| 用 `A` 版本写中文 | 中文值变成 `???`，且不可逆。**永远用 `W` 版本** |
| `GetPrivateProfileStringW` 返回 0 | 可能是键不存在、也可能是值本身为空串。要区分就用一个哨兵默认值 |
| INI 文件每写一次都会被重写 | Windows 会重排整个文件（去掉注释）。**INI 不要写注释**，注释会丢 |
| 读取路径含中文 | `StrPtr` 传的是 Unicode 指针，`W` 版本能正确处理；`A` 版本会因代码页丢失 |
| 注册表键不存在会抛错 | `RegRead` 对不存在的键抛异常，所有读操作都用 `On Error GoTo EH` 兜默认值 |
| `HKLM` 写入失败 | 非管理员权限会被拒绝。用户级设置一律用 `HKCU` |
| 32/64 位注册表重定向 | 32 位程序读 `HKLM\Software\...` 会被重定向到 `WOW6432Node`。用 `WScript.Shell` 时行为取决于宿主进程位宽 |

**验证**：在 INI 里写入 `BaseUrl=https://例子.com/测试`，读回应完全一致；把文件用记事本另存为 ANSI 后再读，应看到乱码——这正是 `A` 版本的表现，反证 `W` 版本的必要性。

---

## 案例 4.4　高精度计时与任务调度器

### 场景

需要「每 5 秒检查一次外部文件是否更新」，或者「后台每 30 秒刷新一次行情」。可选方案：

| 方案 | 精度 | 问题 |
| --- | --- | --- |
| `Do ... Loop` + `DoEvents` | 很高 | 独占 CPU，用户无法操作，且无法并行 |
| `Application.OnTime` | 1 秒 | 只能整秒，且 Excel 忙时会被延后 |
| `Sleep` 阻塞 | 毫秒 | 阻塞主线程，界面完全不响应 |
| `SetTimer` API | 毫秒 | 需要 `AddressOf` 回调，64 位下坑多 |

结论：**在 Excel 宿主里，`Application.OnTime` 是唯一既精确又不卡界面的选择**，代价是精度只到秒级。对绝大多数业务（定时刷新、超时检查、心跳）完全够用。

### 思路

不要给每个任务都排一个 `OnTime`——那会导致任务数量失控、无法统一取消。正确做法是**单心跳**：

```
一个每 1 秒触发的 Heartbeat
  └─ 遍历任务表，执行所有 NextRun <= Now 的任务
  └─ 重新排下一次 Heartbeat
```

三个必须处理的细节：

1. **防重复排程**：同一时间只能有一个待触发的 `OnTime`，重排前要先取消旧的。
2. **任务内部报错不能杀死心跳**：每个任务单独 `On Error`，且用 `TryRun` 包一层。
3. **工作簿关闭时要停掉**：否则下次打开会出现「找不到宏」的弹窗。

### 完整代码

**`clsScheduledTask.cls`**

```vba
'============================================================
' 类模块：clsScheduledTask
'============================================================
Option Explicit

Public Name As String
Public ProcName As String
Public IntervalSec As Long
Public NextRun As Date
Public LastRun As Date
Public RunCount As Long
Public FailCount As Long
Public Enabled As Boolean

Private Sub Class_Initialize()
    Enabled = True
End Sub
```

**`clsScheduler.cls`**

```vba
'============================================================
' 类模块：clsScheduler
' 说  明：基于 Application.OnTime 的单心跳调度器
'============================================================
Option Explicit

Private mTasks As Object          ' Dictionary: Name -> clsScheduledTask
Private mRunning As Boolean
Private mPendingAt As Date        ' 已排程的心跳时间，用于取消
Private mHeartbeatSec As Long

Private Sub Class_Initialize()
    Set mTasks = CreateObject("Scripting.Dictionary")
    mTasks.CompareMode = 1
    mHeartbeatSec = 1
End Sub

Public Property Get IsRunning() As Boolean
    IsRunning = mRunning
End Property

Public Property Get PendingAt() As Date
    PendingAt = mPendingAt
End Property

Public Property Get TaskCount() As Long
    TaskCount = mTasks.Count
End Property

'============================================================
' 注册任务
'   procName    标准模块中的 Public Sub，不能带参数
'   intervalSec 间隔秒数，最小 1
'   runImmediately 是否注册后立刻执行一次
'============================================================
Public Sub Register(ByVal name As String, ByVal procName As String, _
                    Optional ByVal intervalSec As Long = 5, _
                    Optional ByVal runImmediately As Boolean = False)
    Dim t As clsScheduledTask
    If Len(name) = 0 Or Len(procName) = 0 Then Exit Sub
    If intervalSec < 1 Then intervalSec = 1

    Set t = New clsScheduledTask
    t.Name = name
    t.ProcName = procName
    t.IntervalSec = intervalSec
    If runImmediately Then
        t.NextRun = Now
    Else
        t.NextRun = DateAdd("s", intervalSec, Now)
    End If
    Set mTasks(name) = t
End Sub

Public Sub Unregister(ByVal name As String)
    If mTasks.Exists(name) Then mTasks.Remove name
End Sub

'============================================================
' 启动 / 停止
'============================================================
Public Sub Start(Optional ByVal heartbeatSec As Long = 1)
    If heartbeatSec < 1 Then heartbeatSec = 1
    mHeartbeatSec = heartbeatSec
    mRunning = True
    ScheduleNext
End Sub

Public Sub StopAll()
    mRunning = False
    CancelPending
End Sub

Public Sub CancelPending()
    On Error Resume Next
    If mPendingAt > 0 Then
        Application.OnTime EarliestTime:=mPendingAt, _
                           Procedure:="modSchedulerHost.Heartbeat", _
                           Schedule:=False
    End If
    mPendingAt = 0
    Err.Clear
End Sub

Private Sub ScheduleNext()
    If Not mRunning Then Exit Sub
    On Error Resume Next
    CancelPending
    mPendingAt = Now + TimeSerial(0, 0, mHeartbeatSec)
    Application.OnTime EarliestTime:=mPendingAt, _
                       Procedure:="modSchedulerHost.Heartbeat"
    Err.Clear
End Sub

'============================================================
' 心跳入口：由 modSchedulerHost 转发调用
'============================================================
Public Sub Pump(ByVal nowTime As Date)
    Dim k As Variant
    Dim t As clsScheduledTask

    If Not mRunning Then Exit Sub

    For Each k In mTasks.Keys
        Set t = mTasks(k)
        If t.Enabled Then
            If nowTime >= t.NextRun Then
                t.LastRun = nowTime
                t.RunCount = t.RunCount + 1
                ' 先推进下次时间，再执行，避免任务内抛错导致永久卡死
                t.NextRun = DateAdd("s", t.IntervalSec, nowTime)

                If Not modError.TryRun(t.ProcName) Then
                    t.FailCount = t.FailCount + 1
                    modLogger.Warn "clsScheduler", _
                        "任务失败 " & t.Name & " (" & t.FailCount & " 次)"
                    ' 连续失败 3 次自动禁用，避免刷屏
                    If t.FailCount >= 3 Then
                        t.Enabled = False
                        modLogger.Error_ "clsScheduler", _
                            "任务 " & t.Name & " 连续失败，已自动禁用"
                    End If
                End If
            End If
        End If
    Next k

    ScheduleNext
End Sub
```

**`modSchedulerHost`（必须在标准模块中，`OnTime` 只能调用标准模块的公共过程）**

```vba
'============================================================
' 模块名：modSchedulerHost
' 说  明：调度器宿主
'============================================================
Option Explicit

Public gScheduler As clsScheduler

Public Function Scheduler() As clsScheduler
    If gScheduler Is Nothing Then Set gScheduler = New clsScheduler
    Set Scheduler = gScheduler
End Function

'--- 心跳回调：名字不能改，clsScheduler 里硬编码引用了它 ---
Public Sub Heartbeat()
    On Error GoTo EH
    If gScheduler Is Nothing Then Exit Sub
    gScheduler.Pump Now
    Exit Sub
EH:
    modError.Handle "modSchedulerHost.Heartbeat"
End Sub

Public Sub StartScheduler()
    Scheduler.Start 1
End Sub

Public Sub StopScheduler()
    If gScheduler Is Nothing Then Exit Sub
    gScheduler.StopAll
End Sub
```

### 用法

```vba
'--- 被调度的任务：必须是标准模块中的 Public Sub，不能有参数 ---
Public Sub Task_CheckInbox()
    Debug.Print Format$(Now, "hh:nn:ss") & " 检查收件箱"
End Sub

Public Sub Task_RefreshQuotes()
    Debug.Print Format$(Now, "hh:nn:ss") & " 刷新行情"
End Sub

Public Sub Demo_Scheduler()
    Dim s As clsScheduler
    Set s = modSchedulerHost.Scheduler

    s.Register "收件箱", "Task_CheckInbox", 5, True
    s.Register "行情", "Task_RefreshQuotes", 30, False

    modSchedulerHost.StartScheduler
    Debug.Print "调度器已启动，共 " & s.TaskCount & " 个任务"

    ' 60 秒后手动停止（也可以放到 Workbook_BeforeClose 里）
    Application.OnTime Now + TimeSerial(0, 1, 0), "StopScheduler"
End Sub
```

### 坑与验证

| 坑 | 说明 |
| --- | --- |
| `OnTime` 只能调标准模块过程 | 写成 `"clsScheduler.Pump"` 会报 `1004`。必须经 `modSchedulerHost` 转发 |
| 过程名带参数 | `OnTime` 不接受参数，需要参数就用模块级变量传 |
| 重复排程 | 同一 `Procedure` + 同一 `EarliestTime` 才幂等。时间不同就会产生两个计时器，所以必须先 `CancelPending` |
| 关闭工作簿时未取消 | 下次打开弹「无法运行宏 Task_X」。在 `Workbook_BeforeClose` 里调 `StopScheduler` |
| 电脑休眠 | 唤醒后 `Now` 已经跳过多个周期，`Pump` 只会补执行一次（不是多次），这是期望行为 |
| 精度 | 秒级。需要 100 ms 级只能上 `SetTimer` + `AddressOf`，且 64 位下要额外处理回调约定，不建议在业务工程里用 |
| `Stop` 作为方法名 | `Stop` 是 VBA 保留字（中断语句），不能直接当过程名。本库统一命名为 `StopAll` |

**验证**：注册间隔 2 秒的任务，运行 10 秒后应看到约 5 次执行记录；期间拖动 Excel 窗口、编辑单元格，界面不卡顿。

---

## 章末小结

| 主题 | 必守规则 | 案例 |
| --- | --- | --- |
| 声明 | `VBA7` 判版本，`Win64` 判位宽；句柄一律 `LongPtr` | 4.1 |
| 字符串 | `W` 版本 + `LongPtr` + `StrPtr`，否则中文必丢 | 4.1 / 4.3 |
| 结构体 | 含指针字段用 `LongPtr`，其余保持 `Long` | 4.1 |
| 对话框 | 统一用 `FileDialog`，取消返回空数组 | 4.2 |
| 定时 | 单心跳 + 任务表，不要给每个任务排 `OnTime` | 4.4 |

**一条经验**：凡是看到 `Declare` 后面跟着 `As Any`，都要当成技术债。它意味着调用约定没有被检查，一旦出错，崩溃点会离现场非常远。宁可写四份重载声明，也不要用 `Any`。
