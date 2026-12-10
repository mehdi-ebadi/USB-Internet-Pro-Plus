Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$admin = (New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
 [Windows.Forms.MessageBox]::Show("این برنامه فقط برای ویندوز طراحی شده است.") | Out-Null
 exit
}

$form = New-Object Windows.Forms.Form
$appVersion = "1.0.7-free"
$form.Text = "USB Internet Pro Plus | نسخه رایگان $appVersion"
$form.Size = New-Object Drawing.Size(1000,850)
$form.StartPosition = "CenterScreen"
$form.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$form.RightToLeft = "Yes"; $form.RightToLeftLayout = $true
$form.Font = New-Object Drawing.Font("Segoe UI",10)

$header = New-Object Windows.Forms.Panel
$header.Dock = "Top"; $header.Height = 88
$header.BackColor = [Drawing.Color]::FromArgb(22,36,64)
$form.Controls.Add($header)
$ht = New-Object Windows.Forms.Label
$ht.Text = "USB INTERNET PRO PLUS"
$ht.Location = New-Object Drawing.Point(22,12); $ht.Size = New-Object Drawing.Size(850,34)
$ht.ForeColor = [Drawing.Color]::White
$ht.Font = New-Object Drawing.Font("Segoe UI",18,[Drawing.FontStyle]::Bold)
$header.Controls.Add($ht)
$hs = New-Object Windows.Forms.Label
$hs.Text = "اتصال یک‌کلیکی به اینترنت و مشاهده حافظه گوشی اندروید"
$hs.Location = New-Object Drawing.Point(22,50); $hs.Size = New-Object Drawing.Size(850,25)
$hs.ForeColor = [Drawing.Color]::White; $header.Controls.Add($hs)

function MakeLabel($text,$x,$y,$w,$h,$size=10) {
 $l=New-Object Windows.Forms.Label; $l.Text=$text
 $l.Location=New-Object Drawing.Point($x,$y); $l.Size=New-Object Drawing.Size($w,$h)
 $l.TextAlign="MiddleRight"; $l.Font=New-Object Drawing.Font("Segoe UI",$size); return $l
}
function MakeButton($text,$x,$y,$w,$color) {
 $b=New-Object Windows.Forms.Button; $b.Text=$text
 $b.Location=New-Object Drawing.Point($x,$y); $b.Size=New-Object Drawing.Size($w,44)
 $b.BackColor=$color; $b.ForeColor=[Drawing.Color]::White
 $b.FlatStyle="Flat"; $b.FlatAppearance.BorderSize=0
 $b.Font=New-Object Drawing.Font("Segoe UI",10,[Drawing.FontStyle]::Bold)
 return $b
}
$form.Controls.Add((MakeLabel $(if($admin){"دسترسی مدیر فعال است"}else{"برای تعمیر شبکه، برنامه را با Run as administrator اجرا کنید"}) 22 96 850 24 9))

# Internet tools
$form.Controls.Add((MakeLabel "بخش اول: اتصال اینترنت گوشی" 22 127 850 26 12))
$combo=New-Object Windows.Forms.ComboBox
$combo.Location=New-Object Drawing.Point(22,158); $combo.Size=New-Object Drawing.Size(690,30); $combo.DropDownStyle="DropDownList"
$form.Controls.Add($combo)
$refresh=MakeButton "بازخوانی" 730 154 160 ([Drawing.Color]::FromArgb(71,85,105)); $form.Controls.Add($refresh)
$fix=MakeButton "تعمیر خودکار IP و DNS" 22 202 215 ([Drawing.Color]::FromArgb(37,99,235))
$test=MakeButton "تست اینترنت و DNS" 255 202 215 ([Drawing.Color]::FromArgb(22,163,74))
$diag=MakeButton "اطلاعات سیستم" 488 202 215 ([Drawing.Color]::FromArgb(71,85,105))
$guide=MakeButton "راهنمای عیب‌یابی" 721 202 169 ([Drawing.Color]::FromArgb(124,58,237))
$form.Controls.AddRange(@($fix,$test,$diag,$guide))
$state=MakeLabel "آماده" 22 251 850 27 10
$state.ForeColor=[Drawing.Color]::FromArgb(37,99,235); $form.Controls.Add($state)

# Live connection dashboard
$dash = New-Object Windows.Forms.Panel
$dash.Location = New-Object Drawing.Point(22,282); $dash.Size = New-Object Drawing.Size(868,86)
$dash.BackColor = [Drawing.Color]::White
$dash.BorderStyle = "FixedSingle"
$form.Controls.Add($dash)
$dashTitle = MakeLabel "نمای کلی اتصال" 12 4 835 22 10
$dashTitle.Font = New-Object Drawing.Font("Segoe UI",10,[Drawing.FontStyle]::Bold)
$dash.Controls.Add($dashTitle)
$adapterCard = MakeLabel "آداپتور: شناسایی نشده" 10 31 170 32 8
$ipCard = MakeLabel "IPv4: —" 188 31 145 32 8
$gatewayCard = MakeLabel "Gateway: —" 340 31 155 32 8
$linkCard = MakeLabel "اینترنت: نامشخص" 502 31 150 32 8
$phoneCard = MakeLabel "گوشی: بررسی نشده" 660 31 195 32 8
$dash.Controls.AddRange(@($adapterCard,$ipCard,$gatewayCard,$linkCard,$phoneCard))

# Phone storage section
$storagePanel=New-Object Windows.Forms.Panel
$storagePanel.Location=New-Object Drawing.Point(22,378); $storagePanel.Size=New-Object Drawing.Size(868,126)
$storagePanel.BackColor=[Drawing.Color]::White
$storagePanel.BorderStyle="FixedSingle"; $form.Controls.Add($storagePanel)
$storagePanel.Controls.Add((MakeLabel "بخش دوم: حافظه و انتقال فایل گوشی" 14 7 830 25 12))
$storagePanel.Controls.Add((MakeLabel "با یک کلیک، حالت انتقال فایل (MTP) به‌صورت خودکار فعال و حافظه گوشی باز می‌شود." 14 37 830 35 9))
$browse=MakeButton "باز کردن حافظه گوشی و مدیریت فایل‌ها" 14 79 830 ([Drawing.Color]::FromArgb(124,58,237))
$storagePanel.Controls.Add($browse)

# Log area
$form.Controls.Add((MakeLabel "گزارش عملیات" 22 512 420 24 11))
$copyLog = MakeButton "کپی گزارش" 700 508 190 ([Drawing.Color]::FromArgb(71,85,105)); $form.Controls.Add($copyLog)
$networkSettings = MakeButton "تنظیمات شبکه ویندوز" 490 508 195 ([Drawing.Color]::FromArgb(71,85,105)); $form.Controls.Add($networkSettings)
$log=New-Object Windows.Forms.TextBox
$log.Location=New-Object Drawing.Point(22,540); $log.Size=New-Object Drawing.Size(868,135)
$log.Multiline=$true; $log.ReadOnly=$true; $log.ScrollBars="Vertical"
$log.Font=New-Object Drawing.Font("Consolas",9); $log.RightToLeft="No"; $form.Controls.Add($log)
$save=MakeButton "ذخیره گزارش" 22 688 180 ([Drawing.Color]::FromArgb(71,85,105)); $form.Controls.Add($save)
$form.Controls.Add((MakeLabel "نسخه رایگان | بدون اشتراک و کد فعال‌سازی | انتقال فایل با Windows Explorer و MTP" 215 690 500 38 8))
$about = MakeButton "درباره برنامه" 740 688 150 ([Drawing.Color]::FromArgb(30,64,100)); $form.Controls.Add($about)

# Modern, simplified home screen. Existing technical controls are grouped under "ابزارهای بیشتر".
$tabs = New-Object Windows.Forms.TabControl
$tabs.Location = New-Object Drawing.Point(12,94)
$tabs.Size = New-Object Drawing.Size(960,710)
$tabs.Font = New-Object Drawing.Font("Segoe UI",10)
$homePage = New-Object Windows.Forms.TabPage
$homePage.Text = "خانه"
$homePage.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$toolsPage = New-Object Windows.Forms.TabPage
$toolsPage.Text = "ابزارهای بیشتر"
$toolsPage.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$toolsPage.AutoScroll = $true
[void]$tabs.TabPages.Add($homePage)
[void]$tabs.TabPages.Add($toolsPage)

# Move the existing technical UI into the tools page.
$existingControls = @($form.Controls | Where-Object { $_ -ne $header })
foreach($ctrl in $existingControls) { [void]$toolsPage.Controls.Add($ctrl) }
$form.Controls.Add($tabs)
$tabs.BringToFront()

$homeIntro = New-Object Windows.Forms.Panel
$homeIntro.Location = New-Object Drawing.Point(18,16)
$homeIntro.Size = New-Object Drawing.Size(900,92)
$homeIntro.BackColor = [Drawing.Color]::FromArgb(232,240,250)
$homeIntro.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeIntro)
$homeTitle = MakeLabel "به USB Internet Pro Plus خوش آمدید" 18 10 860 32 16
$homeTitle.Font = New-Object Drawing.Font("Segoe UI",16,[Drawing.FontStyle]::Bold)
$homeTitle.ForeColor = [Drawing.Color]::FromArgb(22,52,88)
$homeIntro.Controls.Add($homeTitle)
$homeSubtitle = MakeLabel "گوشی را با کابل وصل کنید؛ وضعیت اتصال را بررسی و در صورت نیاز تعمیر کنید." 18 49 860 27 10
$homeSubtitle.ForeColor = [Drawing.Color]::FromArgb(65,80,100)
$homeIntro.Controls.Add($homeSubtitle)

$homeStatusPanel = New-Object Windows.Forms.Panel
$homeStatusPanel.Location = New-Object Drawing.Point(18,124)
$homeStatusPanel.Size = New-Object Drawing.Size(900,132)
$homeStatusPanel.BackColor = [Drawing.Color]::White
$homeStatusPanel.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeStatusPanel)
$homeStatus = MakeLabel "برای شروع، گوشی را با کابل USB وصل کنید." 18 10 860 32 13
$homeStatus.Font = New-Object Drawing.Font("Segoe UI",13,[Drawing.FontStyle]::Bold)
$homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$homeStatusPanel.Controls.Add($homeStatus)
$homeDevice = MakeLabel "دستگاه: هنوز شناسایی نشده" 18 54 420 25 10
$homeNetwork = MakeLabel "شبکه: در انتظار بررسی" 465 54 410 25 10
$homeStatusPanel.Controls.AddRange(@($homeDevice,$homeNetwork))
$homeTip = MakeLabel "یک‌بار USB debugging را در گوشی فعال کنید؛ سپس اتصال و حافظه با یک کلیک انجام می‌شود." 18 88 860 24 9
$homeTip.ForeColor = [Drawing.Color]::DimGray
$homeStatusPanel.Controls.Add($homeTip)

$homeConnect = MakeButton "اتصال یک‌کلیکی به اینترنت (فقط بار اول یک تأیید روی گوشی)" 18 278 900 ([Drawing.Color]::FromArgb(37,99,235))
$homeConnect.Height = 58
$homeConnect.Font = New-Object Drawing.Font("Segoe UI",13,[Drawing.FontStyle]::Bold)
$homePage.Controls.Add($homeConnect)

$homeActions = New-Object Windows.Forms.Panel
$homeActions.Location = New-Object Drawing.Point(18,354)
$homeActions.Size = New-Object Drawing.Size(900,102)
$homeActions.BackColor = [Drawing.Color]::White
$homeActions.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeActions)
$homeFiles = MakeButton "مشاهده حافظه گوشی (یک کلیک)" 16 24 420 ([Drawing.Color]::FromArgb(124,58,237))
$homeHelp = MakeButton "راهنمای اتصال" 458 24 420 ([Drawing.Color]::FromArgb(71,85,105))
$homeActions.Controls.AddRange(@($homeFiles,$homeHelp))

$homeSteps = New-Object Windows.Forms.Panel
$homeSteps.Location = New-Object Drawing.Point(18,474)
$homeSteps.Size = New-Object Drawing.Size(900,142)
$homeSteps.BackColor = [Drawing.Color]::White
$homeSteps.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeSteps)
$stepsTitle = MakeLabel "سه قدم ساده برای اتصال" 16 8 860 25 11
$stepsTitle.Font = New-Object Drawing.Font("Segoe UI",11,[Drawing.FontStyle]::Bold)
$homeSteps.Controls.Add($stepsTitle)
$step1 = MakeLabel "۱. گوشی را با کابل دیتادار وصل و قفل آن را باز کنید." 16 42 860 23 9
$step2 = MakeLabel "۲. یک‌بار USB debugging را فعال کنید و پیام «Allow USB debugging» روی گوشی را تأیید کنید." 16 72 860 23 9
$step3 = MakeLabel "۳. از این پس دکمه آبی، اینترنت را یک‌کلیکی وصل و دکمه حافظه، فایل‌ها را باز می‌کند." 16 102 860 23 9
$homeSteps.Controls.AddRange(@($step1,$step2,$step3))

$homeFooter = MakeLabel "نسخه رایگان | بدون اشتراک و فعال‌سازی | برای مدیریت فایل، گوشی باید روی MTP باشد." 18 632 900 24 8
$homeFooter.ForeColor = [Drawing.Color]::DimGray
$homePage.Controls.Add($homeFooter)

$script:adapters=@(); $script:report=""
function AddLog($s) { $line="[$(Get-Date -Format HH:mm:ss)] $s"; $log.AppendText($line+[Environment]::NewLine); $script:report += $line+[Environment]::NewLine }

# ================= ADB (Android Debug Bridge) helper layer =================
# هدف: اتصال یک‌کلیکی به اینترنت و مشاهده حافظه گوشی.
# تنها تأیید لازم، پیام «Allow USB debugging» روی گوشی است که فقط یک‌بار نمایش داده می‌شود.
$script:AdbPath = $null

function Find-Adb {
  $cands = New-Object System.Collections.Generic.List[string]
  if($PSScriptRoot){
    [void]$cands.Add((Join-Path $PSScriptRoot "platform-tools\adb.exe"))
    [void]$cands.Add((Join-Path $PSScriptRoot "adb.exe"))
  }
  [void]$cands.Add((Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus\platform-tools\adb.exe"))
  [void]$cands.Add((Join-Path $env:LOCALAPPDATA "Android\Sdk\platform-tools\adb.exe"))
  [void]$cands.Add((Join-Path $env:USERPROFILE "AppData\Local\Android\Sdk\platform-tools\adb.exe"))
  if($env:ProgramFiles){ [void]$cands.Add((Join-Path $env:ProgramFiles "platform-tools\adb.exe")) }
  if(${env:ProgramFiles(x86)}){ [void]$cands.Add((Join-Path ${env:ProgramFiles(x86)} "platform-tools\adb.exe")) }
  foreach($c in $cands){ if($c -and (Test-Path -LiteralPath $c)){ return $c } }
  $cmd = Get-Command adb.exe -ErrorAction SilentlyContinue
  if($cmd){ return $cmd.Source }
  return $null
}

function Install-PlatformTools {
  $dest = Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus\platform-tools"
  $adb = Join-Path $dest "adb.exe"
  if(Test-Path -LiteralPath $adb){ return $adb }
  $urls = @(
    "https://dl.google.com/android/repository/platform-tools-latest-windows.zip",
    "https://dl-ssl.google.com/android/repository/platform-tools-latest-windows.zip"
  )
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
  $tmp = Join-Path $env:TEMP ("platform-tools-" + [guid]::NewGuid().ToString("N") + ".zip")
  $ok = $false
  foreach($u in $urls){
    try {
      AddLog "دانلود ADB از $u ..."
      Invoke-WebRequest -Uri $u -OutFile $tmp -UseBasicParsing -TimeoutSec 180
      if((Test-Path -LiteralPath $tmp) -and ((Get-Item -LiteralPath $tmp).Length -gt 100000)){ $ok = $true; break }
    } catch { AddLog "دانلود ناموفق: $($_.Exception.Message)" }
  }
  if(-not $ok){ AddLog "نصب خودکار ADB ممکن نشد (اینترنت یا دسترسی مسدود است)."; return $null }
  try {
    $extract = Join-Path $env:TEMP ("pt-" + [guid]::NewGuid().ToString("N"))
    Expand-Archive -LiteralPath $tmp -DestinationPath $extract -Force
    $inner = Join-Path $extract "platform-tools"
    if(-not (Test-Path -LiteralPath $inner)){ $inner = $extract }
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Copy-Item -Path (Join-Path $inner "*") -Destination $dest -Recurse -Force
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $extract -Recurse -Force -ErrorAction SilentlyContinue
    if(Test-Path -LiteralPath $adb){ AddLog "ADB نصب شد: $adb"; return $adb }
  } catch { AddLog "استخراج ADB ناموفق: $($_.Exception.Message)" }
  return $null
}

function Invoke-Adb {
  param([string[]]$Arguments, [int]$TimeoutSec = 25)
  if(-not $script:AdbPath){ return [pscustomobject]@{ Ok=$false; Output="ADB در دسترس نیست."; Code=-1 } }
  try {
    $argStr = ($Arguments | ForEach-Object { if($_ -match '\s'){ '"' + ($_ -replace '"','\"') + '"' } else { $_ } }) -join ' '
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $script:AdbPath
    $psi.Arguments = $argStr
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    $out = $p.StandardOutput.ReadToEnd()
    $err = $p.StandardError.ReadToEnd()
    if(-not $p.WaitForExit($TimeoutSec * 1000)){ try { $p.Kill() } catch {} }
    $text = (($out + $err) -replace "`r`n","`n").Trim()
    return [pscustomobject]@{ Ok=($p.ExitCode -eq 0); Output=$text; Code=$p.ExitCode }
  } catch { return [pscustomobject]@{ Ok=$false; Output=$_.Exception.Message; Code=-1 } }
}

function Get-AdbDeviceState {
  $r = Invoke-Adb -Arguments @("devices")
  if(-not $r.Ok){ return "no-adb" }
  foreach($line in ($r.Output -split "`n")){
    if($line -match "^\s*(\S+)\s+(device|unauthorized|offline|authorizing|recovery|sideload)\s*$"){ return $matches[2] }
  }
  return "no-device"
}

function Ensure-AdbDevice {
  param([int]$WaitSeconds = 60)
  if(-not $script:AdbPath){ $script:AdbPath = Find-Adb }
  if(-not $script:AdbPath){ $script:AdbPath = Install-PlatformTools }
  if(-not $script:AdbPath){ return "no-adb" }
  Invoke-Adb -Arguments @("start-server") | Out-Null
  $st = Get-AdbDeviceState
  if($st -eq "unauthorized"){
    AddLog "گوشی در حالت unauthorized است؛ منتظر تأیید «Allow USB debugging» روی گوشی هستم."
    $waited = 0
    while($waited -lt $WaitSeconds){
      Start-Sleep -Seconds 2; $waited += 2
      try { [Windows.Forms.Application]::DoEvents() } catch {}
      $st = Get-AdbDeviceState
      if($st -eq "device" -or $st -eq "no-device"){ break }
    }
  }
  return $st
}

function Enable-UsbTethering {
  foreach($fn in @("rndis,adb","rndis")){
    $r = Invoke-Adb -Arguments @("shell","svc","usb","setFunctions",$fn)
    if($r.Ok -and $r.Output -notmatch "Exception|Error|denied"){ AddLog "USB tethering فعال شد (functions=$fn)."; return $true }
    AddLog "تلاش tethering با '$fn' نتیجه نداد: $($r.Output)"
  }
  Invoke-Adb -Arguments @("shell","am","start","-a","android.settings.TETHER_SETTINGS") | Out-Null
  AddLog "تنظیمات Tethering روی گوشی باز شد؛ در صورت نیاز آن را روشن کنید."
  return $false
}

function Set-UsbFileTransfer {
  foreach($fn in @("mtp,adb","mtp")){
    $r = Invoke-Adb -Arguments @("shell","svc","usb","setFunctions",$fn)
    if($r.Ok -and $r.Output -notmatch "Exception|Error|denied"){ AddLog "حالت انتقال فایل (MTP) فعال شد (functions=$fn)."; return $true }
    AddLog "تلاش MTP با '$fn' نتیجه نداد: $($r.Output)"
  }
  return $false
}
$copyLog.Add_Click({
 try {
  if([string]::IsNullOrWhiteSpace($log.Text)){ AddLog "گزارشی برای کپی وجود ندارد."; return }
  [Windows.Forms.Clipboard]::SetText($log.Text)
  $state.Text="گزارش در حافظه موقت کپی شد."
  AddLog "گزارش عملیات کپی شد."
 } catch { AddLog "خطا در کپی گزارش: $($_.Exception.Message)" }
})
$networkSettings.Add_Click({
 try { Start-Process "ncpa.cpl"; AddLog "پنجره تنظیمات آداپتورهای شبکه باز شد." }
 catch { AddLog "خطا در باز کردن تنظیمات شبکه: $($_.Exception.Message)" }
})
$about.Add_Click({
 [Windows.Forms.MessageBox]::Show("USB Internet Pro Plus`r`nنسخه: $appVersion`r`n`r`nابزار مدیریت اتصال USB و دسترسی MTP گوشی‌های اندرویدی.`r`nاین نسخه رایگان است و برای استفاده شخصی هزینه یا کد فعال‌سازی ندارد.",
 "درباره برنامه", [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
})
function ScanAdapters {
 $combo.Items.Clear()
 $script:adapters=@(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {$_.InterfaceDescription -match "Remote NDIS|RNDIS|USB.*Ethernet"})
 foreach($a in $script:adapters){[void]$combo.Items.Add("$($a.Name) | $($a.InterfaceDescription) | $($a.Status)")}
 if($combo.Items.Count -gt 0){$combo.SelectedIndex=0; AddLog "آداپتور USB پیدا شد."} else {AddLog "آداپتور RNDIS پیدا نشد؛ برای اینترنت USB tethering را روشن کنید."}
 UpdateDashboard
}
function SelectedAdapter { if($combo.SelectedIndex -ge 0){return $script:adapters[$combo.SelectedIndex]} return $null }
function UpdateDashboard {
 $a = SelectedAdapter
 if(!$a) {
  $adapterCard.Text = "آداپتور: شناسایی نشده"
  $ipCard.Text = "IPv4: —"
  $gatewayCard.Text = "Gateway: —"
  $linkCard.Text = "اینترنت: نامشخص"
  $linkCard.ForeColor = [Drawing.Color]::DarkOrange
  $phoneCard.Text = "گوشی: بررسی نشده"
  $phoneCard.ForeColor = [Drawing.Color]::DimGray
  $homeDevice.Text = "دستگاه: هنوز شناسایی نشده"
  $homeNetwork.Text = "شبکه: در انتظار بررسی"
  $homeStatus.Text = "برای شروع، گوشی را با کابل USB وصل کنید."
  $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
  return
 }
 try {
  $fresh = Get-NetAdapter -InterfaceIndex $a.ifIndex -ErrorAction Stop
  $script:adapters[$combo.SelectedIndex] = $fresh
  $a = $fresh
  $cfg = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction Stop
  $ip = (($cfg.IPv4Address | ForEach-Object {$_.IPv4Address}) -join ", ")
  $gw = (($cfg.IPv4DefaultGateway | ForEach-Object {$_.NextHop}) -join ", ")
  $adapterCard.Text = "USB: $($a.Name) | $($a.Status)"
  $ipCard.Text = "IPv4: $(if($ip){$ip}else{'—'})"
  $gatewayCard.Text = "Gateway: $(if($gw){$gw}else{'—'})"
  if($a.Status -eq "Up" -and $ip -and $gw) {
    $linkCard.Text = "شبکه: متصل"
    $linkCard.ForeColor = [Drawing.Color]::ForestGreen
    $homeNetwork.Text = "شبکه: آداپتور فعال و IP دریافت شده"
    $homeNetwork.ForeColor = [Drawing.Color]::ForestGreen
    $homeStatus.Text = "گوشی شناسایی شد؛ برای بررسی اینترنت دکمه آبی را بزنید."
    $homeStatus.ForeColor = [Drawing.Color]::ForestGreen
  } elseif($a.Status -eq "Up") {
    $linkCard.Text = "شبکه: بدون IP/GW"
    $linkCard.ForeColor = [Drawing.Color]::DarkOrange
    $homeNetwork.Text = "شبکه: متصل، اما IP یا Gateway موجود نیست"
    $homeNetwork.ForeColor = [Drawing.Color]::DarkOrange
    $homeStatus.Text = "آداپتور پیدا شد؛ دریافت نشدن IP را بررسی می‌کنیم."
    $homeStatus.ForeColor = [Drawing.Color]::DarkOrange
  } else {
    $linkCard.Text = "شبکه: قطع"
    $linkCard.ForeColor = [Drawing.Color]::Firebrick
    $homeNetwork.Text = "شبکه: آداپتور غیرفعال است"
    $homeNetwork.ForeColor = [Drawing.Color]::Firebrick
    $homeStatus.Text = "گوشی دیده شد، اما آداپتور USB فعال نیست."
    $homeStatus.ForeColor = [Drawing.Color]::Firebrick
  }
  $homeDevice.Text = "دستگاه: $($a.Name) | $($a.Status)"
  # PnP visibility is a best-effort indicator; Windows may expose MTP separately from RNDIS.
  $mtp = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
    $_.FriendlyName -match "MTP|Portable Device|Android|Xiaomi|Redmi|POCO"
  })
  if($mtp.Count -gt 0) {
    $phoneCard.Text = "گوشی/MTP: مشاهده شد"
    $phoneCard.ForeColor = [Drawing.Color]::ForestGreen
  } else {
    $phoneCard.Text = "گوشی/MTP: مشاهده نشد"
    $phoneCard.ForeColor = [Drawing.Color]::DarkOrange
  }
 } catch {
  $adapterCard.Text = "آداپتور: $($a.Name)"
  $ipCard.Text = "IPv4: نامشخص"
  $gatewayCard.Text = "Gateway: نامشخص"
  $linkCard.Text = "شبکه: خطا"
  $linkCard.ForeColor = [Drawing.Color]::Firebrick
 }
}
$combo.Add_SelectedIndexChanged({ UpdateDashboard })
$refresh.Add_Click({ScanAdapters; UpdateDashboard})
$diag.Add_Click({
  try {
    AddLog "----- اطلاعات سیستم -----"
    AddLog "Windows: $([Environment]::OSVersion.VersionString)"
    AddLog "PowerShell: $($PSVersionTable.PSVersion)"
    $a=SelectedAdapter
    if($a){
      AddLog "Adapter: $($a.Name)"
      AddLog "Description: $($a.InterfaceDescription)"
      AddLog "Status: $($a.Status)"
      $mtpDevices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {$_.FriendlyName -match "MTP|Portable Device|Android|Xiaomi|Redmi|POCO"})
      AddLog "MTP/Android devices detected: $($mtpDevices.Count)"
      foreach($device in $mtpDevices){ AddLog "Device: $($device.FriendlyName) | Status: $($device.Status)" }
      $c=Get-NetIPConfiguration -InterfaceIndex $a.ifIndex
      AddLog "IPv4: $(($c.IPv4Address | ForEach-Object {$_.IPv4Address}) -join ', ')"
      AddLog "Gateway: $(($c.IPv4DefaultGateway | ForEach-Object {$_.NextHop}) -join ', ')"
    } else { AddLog "آداپتور USB انتخاب نشده است." }
  } catch { AddLog "خطای دریافت اطلاعات: $($_.Exception.Message)" }
})
$guide.Add_Click({
 [Windows.Forms.MessageBox]::Show(
 "راهنمای اتصال یک‌کلیکی`r`n`r`n۱) گوشی را با کابل دیتادار به رایانه وصل و قفل آن را باز کنید.`r`n۲) یک‌بار در Developer options گوشی، USB debugging را روشن کنید.`r`n۳) اولین بار که دکمه «اتصال یک‌کلیکی» را می‌زنید، روی گوشی پیام «Allow USB debugging» ظاهر می‌شود؛ آن را (با گزینه Always allow) تأیید کنید.`r`n۴) از این پس هیچ تأییدیه‌ای روی رایانه یا گوشی لازم نیست: با یک کلیک، USB tethering فعال و IP/DNS به‌صورت خودکار اصلاح می‌شود.`r`n۵) برای دیدن حافظه گوشی، دکمه «مشاهده حافظه گوشی» را بزنید؛ حالت MTP خودکار فعال و پوشه گوشی باز می‌شود.`r`n`r`nنکته: اگر ADB در دسترس نباشد، برنامه تلاش می‌کند آن را خودکار نصب کند؛ در غیر این صورت کافی است USB tethering را در گوشی روشن کنید.",
 "راهنمای عیب‌یابی", [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
})

function Repair-SelectedAdapter {
 if(!$admin){ AddLog "برای تعمیر شبکه، برنامه را با Run as administrator اجرا کنید."; $state.Text="دسترسی مدیر لازم است."; return $false }
 $a=SelectedAdapter; if(!$a){ AddLog "آداپتور USB انتخاب نشده است."; return $false }
 try {
  $state.Text="در حال تعمیر خودکار IP و DNS..."
  $backupDir = Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus\Backups"
  New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $backupFile = Join-Path $backupDir "Network-before-repair-$stamp.txt"
  $cfgBefore = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex | Format-List * | Out-String
  $dnsBefore = Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex | Format-List * | Out-String
  [IO.File]::WriteAllText($backupFile, "Adapter: $($a.Name)`r`n$cfgBefore`r`n$dnsBefore", [Text.Encoding]::UTF8)
  if($a.Status -ne "Up"){Enable-NetAdapter -Name $a.Name -Confirm:$false -ErrorAction SilentlyContinue; Start-Sleep 2}
  Set-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -Dhcp Enabled
  Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses
  ipconfig.exe /flushdns | Out-Null
  AddLog "DHCP و DNS خودکار برای $($a.Name) بازگردانده شد. نسخه پشتیبان: $backupFile"
  $state.Text="تنظیمات به‌صورت خودکار اصلاح شد."
  ScanAdapters
  return $true
 } catch { AddLog "خطای تعمیر: $($_.Exception.Message)"; $state.Text="تعمیر کامل نشد."; return $false }
}
$fix.Add_Click({ Repair-SelectedAdapter | Out-Null })
$test.Add_Click({
 $a=SelectedAdapter; if(!$a){return}
 try {
  $cfg=Get-NetIPConfiguration -InterfaceIndex $a.ifIndex
  if($cfg.IPv4DefaultGateway){$gw=$cfg.IPv4DefaultGateway[0].NextHop; $g=Test-Connection $gw -Count 2 -Quiet -ErrorAction SilentlyContinue; AddLog "Gateway $gw : $(if($g){"پاسخ می‌دهد"}else{"بدون پاسخ"})"} else {AddLog "Gateway دریافت نشده است."}
  $ipok=Test-Connection "1.1.1.1" -Count 2 -Quiet -ErrorAction SilentlyContinue
  AddLog "Ping 1.1.1.1 : $(if($ipok){"موفق"}else{"بدون پاسخ؛ ممکن است ICMP مسدود باشد"})"
  $tcpok=$false
  try { $tcpok=Test-NetConnection "1.1.1.1" -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue } catch {}
  AddLog "اتصال TCP به 1.1.1.1:443 : $(if($tcpok){"موفق"}else{"ناموفق"})"
  $dnsList=@(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
  if($dnsList.Count -gt 0){ AddLog "DNSهای تنظیم‌شده روی آداپتور: $($dnsList -join ', ')" } else { AddLog "برای آداپتور DNS ثبت نشده است." }
  $dnsok=$false
  foreach($dnsServer in $dnsList){
    try { Resolve-DnsName "example.com" -Server $dnsServer -Type A -DnsOnly -ErrorAction Stop | Out-Null; AddLog "DNS $dnsServer : موفق"; $dnsok=$true } catch { AddLog "DNS $dnsServer : بدون پاسخ" }
  }
  if($dnsList.Count -eq 0){
    try { Resolve-DnsName "example.com" -Type A -DnsOnly -ErrorAction Stop | Out-Null; AddLog "DNS پیش‌فرض ویندوز: موفق"; $dnsok=$true } catch { AddLog "DNS پیش‌فرض ویندوز: ناموفق" }
  }
  $state.Text=if($tcpok -and $dnsok){"اینترنت و DNS در دسترس هستند."}elseif($tcpok){"اینترنت IP برقرار است؛ DNS مشکل دارد یا پاسخ نداده است."}elseif($ipok){"Ping پاسخ داد؛ اتصال TCP/HTTPS برقرار نشد."}else{"اتصال اینترنت تأیید نشد؛ گزارش را بررسی کنید."}
 } catch {AddLog "خطای تست: $($_.Exception.Message)"}
})

$homeConnect.Add_Click({
  $homeConnect.Enabled = $false
  try {
    $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
    $homeStatus.Text = "در حال اتصال خودکار..."
    try { [Windows.Forms.Application]::DoEvents() } catch {}

    # ۱) تلاش برای فعال‌سازی خودکار USB tethering از طریق ADB (بدون تأیید روی رایانه)
    $adbState = "no-adb"
    if(-not $script:AdbPath){ $script:AdbPath = Find-Adb }
    if(-not $script:AdbPath){ $script:AdbPath = Install-PlatformTools }
    if($script:AdbPath){
      AddLog "ADB: $($script:AdbPath)"
      $homeStatus.Text = "اگر پیام «Allow USB debugging» روی گوشی آمد، یک‌بار تأیید کنید."
      try { [Windows.Forms.Application]::DoEvents() } catch {}
      $adbState = Ensure-AdbDevice -WaitSeconds 60
      AddLog "وضعیت دستگاه ADB: $adbState"
      if($adbState -eq "device"){
        $a0 = SelectedAdapter
        if(-not ($a0 -and $a0.Status -eq "Up")){ Enable-UsbTethering | Out-Null; Start-Sleep -Seconds 3 }
      }
    } else {
      AddLog "ADB در دسترس نیست؛ از آداپتور RNDIS استفاده می‌شود (USB tethering را در گوشی روشن کنید)."
    }

    # ۲) شناسایی آداپتور
    ScanAdapters
    try { [Windows.Forms.Application]::DoEvents() } catch {}
    $a = SelectedAdapter

    # ۳) تعمیر خودکار IP/DNS بدون هیچ تأییدیه‌ای
    if($a){ Repair-SelectedAdapter | Out-Null; Start-Sleep -Seconds 2 }

    # ۴) تست اینترنت
    $test.PerformClick()
    try { [Windows.Forms.Application]::DoEvents() } catch {}

    # ۵) نمایش وضعیت نهایی
    $homeStatus.Text = $state.Text
    if($state.Text -match "در دسترس هستند"){ $homeStatus.ForeColor = [Drawing.Color]::ForestGreen }
    elseif($state.Text -match "مشکل|ناموفق|تأیید نشد|برقرار نشد"){ $homeStatus.ForeColor = [Drawing.Color]::DarkOrange }
    else { $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235) }

    if(-not $a -and $adbState -ne "device"){
      $homeStatus.Text = "گوشی پیدا نشد. کابل دیتادار را وصل و USB debugging را یک‌بار فعال کنید."
      $homeStatus.ForeColor = [Drawing.Color]::Firebrick
    }
  } finally { $homeConnect.Enabled = $true }
})
function Open-PhoneStorage {
 AddLog "آماده‌سازی دسترسی به حافظه گوشی..."
 $st = "no-adb"
 if(-not $script:AdbPath){ $script:AdbPath = Find-Adb }
 if(-not $script:AdbPath){ $script:AdbPath = Install-PlatformTools }
 if($script:AdbPath){
  $st = Ensure-AdbDevice -WaitSeconds 30
  AddLog "وضعیت ADB برای حافظه: $st"
  if($st -eq "device"){
   Set-UsbFileTransfer | Out-Null
   Start-Sleep -Seconds 2
   $r = Invoke-Adb -Arguments @("shell","ls","-la","/sdcard")
   if($r.Ok -and $r.Output){ AddLog "محتوای Internal storage (/sdcard):`r`n$($r.Output)" }
  }
 }
 try { Start-Process explorer.exe "shell:MyComputerFolder" } catch { AddLog "خطا در باز کردن This PC: $($_.Exception.Message)" }
 $homeStatus.Text = "پنجره This PC باز شد؛ روی نام گوشی کلیک کنید تا حافظه را ببینید."
 $homeStatus.ForeColor = [Drawing.Color]::FromArgb(124,58,237)
}
$homeFiles.Add_Click({ Open-PhoneStorage })
$homeHelp.Add_Click({ $guide.PerformClick() })

$browse.Add_Click({ Open-PhoneStorage })
$save.Add_Click({
 $dlg=New-Object Windows.Forms.SaveFileDialog; $dlg.Filter="Text report (*.txt)|*.txt"; $dlg.FileName="USB-Internet-Report.txt"
 if($dlg.ShowDialog() -eq "OK"){[IO.File]::WriteAllText($dlg.FileName,$script:report,[Text.Encoding]::UTF8); [Windows.Forms.MessageBox]::Show("گزارش ذخیره شد.") | Out-Null}
})
AddLog "USB Internet Pro Plus نسخه رایگان $appVersion آماده است."; AddLog "نشانگر گوشی/MTP تقریبی است و ممکن است به‌دلیل درایور یا نام دستگاه، گوشی را تشخیص ندهد."
ScanAdapters
$dashboardTimer = New-Object Windows.Forms.Timer
$dashboardTimer.Interval = 4000
$dashboardTimer.Add_Tick({ UpdateDashboard })
$dashboardTimer.Start()
$form.Add_FormClosed({ $dashboardTimer.Stop(); $dashboardTimer.Dispose() })
[void]$form.ShowDialog()
