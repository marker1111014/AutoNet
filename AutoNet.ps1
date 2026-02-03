# 載入 Windows Form 框架 (為了使用系統匣圖示)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# --- 設定區 (請修改這裡) ---
$ConnectionName = "寬頻連線"  # 你的連線名稱
$Username = "74255685@hinet.net"  # 你的撥號帳號
$Password = "s61001s"       # 你的撥號密碼
$CheckInterval = 3           # 幾秒檢查一次
$PingTarget = "8.8.8.8"      # 檢查連線的目標 (Google DNS)
# -------------------------

# 建立系統匣圖示物件
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Text = "網路監控中 - 正常"
$notifyIcon.Visible = $true

# 嘗試從系統抓取一個「網路」圖示 (使用 shell32.dll 的圖示)
# 如果失敗，腳本仍可執行，只是圖示會是空白或預設
try {
    $iconPath = "$env:SystemRoot\system32\shell32.dll"
    $notifyIcon.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon($iconPath)
} catch {
    # 萬一抓不到圖示，就隨便抓個簡單的
    $notifyIcon.Icon = [System.Drawing.SystemIcons]::Application
}

# 建立右鍵選單
$contextMenu = New-Object System.Windows.Forms.ContextMenu
$exitMenuItem = $contextMenu.MenuItems.Add("退出監控 (Exit)")

# 當按下「退出」時的動作
$exitMenuItem.add_Click({
    $timer.Stop()
    $notifyIcon.Visible = $false
    $applicationContext.ExitThread()
})

$notifyIcon.ContextMenu = $contextMenu

# 定義檢查網路的函數
$checkNetworkBlock = {
    # 靜默 Ping 測試 (只等待 1000 毫秒)
    $ping = Test-Connection -ComputerName $PingTarget -Count 1 -Quiet -BufferSize 16 -Delay 1

    if (-not $ping) {
        # 如果 Ping 失敗，改變圖示狀態並重連
        $notifyIcon.Text = "狀態：斷線！正在重連..."
        $notifyIcon.ShowBalloonTip(3000, "網路已斷線", "正在嘗試自動撥號...", [System.Windows.Forms.ToolTipIcon]::Warning)
        
        # 執行重撥指令 (隱藏視窗模式)
        Start-Process "rasdial" -ArgumentList "`"$ConnectionName`" $Username $Password" -NoNewWindow -Wait
        
        # 重撥後再次測試
        if (Test-Connection -ComputerName $PingTarget -Count 1 -Quiet) {
            $notifyIcon.ShowBalloonTip(3000, "連線成功", "網路已恢復！", [System.Windows.Forms.ToolTipIcon]::Info)
        }
    } else {
        # 網路正常
        $notifyIcon.Text = "網路監控中 - 連線正常"
    }
}

# 設定計時器 (Timer)，每隔幾秒執行一次檢查
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = $CheckInterval * 1000
$timer.Add_Tick($checkNetworkBlock)
$timer.Start()

# 建立 Application Context 讓腳本保持執行狀態 (不會跑完就關閉)
$applicationContext = New-Object System.Windows.Forms.ApplicationContext
[System.Windows.Forms.Application]::Run($applicationContext)