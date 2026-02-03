Set WshShell = CreateObject("WScript.Shell")

' cmdString 是我們要執行的完整指令
' -WindowStyle Hidden: 隱藏 PowerShell 視窗
' -ExecutionPolicy Bypass: 繞過權限限制
' 注意：AutoNet.ps1 必須和這個 VBS 放在同一個資料夾
cmdString = "powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File ""AutoNet.ps1"""

' 數字 0 代表「隱藏視窗」
' False 代表「不等待程式結束」(點兩下後 VBS 會立刻消失，只留腳本在背景跑)
WshShell.Run cmdString, 0, False

Set WshShell = Nothing