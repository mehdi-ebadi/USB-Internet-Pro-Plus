Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$script:startHidden = (@($args) -contains '--startup')
[Windows.Forms.Application]::EnableVisualStyles()
$admin = (New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
 [Windows.Forms.MessageBox]::Show("این برنامه فقط برای ویندوز طراحی شده است.") | Out-Null
 exit
}

$form = New-Object Windows.Forms.Form
$appVersion = "1.5.2-free"
$form.Text = "USB Internet Pro Plus | Free $appVersion"
$form.Size = New-Object Drawing.Size(860,700)
$form.MinimumSize = New-Object Drawing.Size(720,580)
$form.MaximumSize = New-Object Drawing.Size(0,0)
$form.MaximizeBox = $true
$form.StartPosition = "CenterScreen"
$form.AutoScaleMode = [Windows.Forms.AutoScaleMode]::Dpi
$form.ShowInTaskbar = $true
$form.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$form.RightToLeft = "Yes"; $form.RightToLeftLayout = $true
$form.Font = New-Object Drawing.Font("Segoe UI",10)

$header = New-Object Windows.Forms.Panel
$header.Dock = "Top"; $header.Height = 88
$header.BackColor = [Drawing.Color]::FromArgb(22,36,64)
$form.Controls.Add($header)
$ht = New-Object Windows.Forms.Label
$ht.Text = "USB INTERNET PRO PLUS"
$ht.Location = New-Object Drawing.Point(22,12); $ht.Size = New-Object Drawing.Size(550,34); $ht.Anchor = 'Top,Left,Right'
$ht.ForeColor = [Drawing.Color]::White
$ht.Font = New-Object Drawing.Font("Segoe UI",18,[Drawing.FontStyle]::Bold)
$header.Controls.Add($ht)
$hs = New-Object Windows.Forms.Label
$hs.Text = "مدیریت اینترنت USB و دسترسی به فایل‌های گوشی اندروید"
$hs.Location = New-Object Drawing.Point(22,50); $hs.Size = New-Object Drawing.Size(550,25); $hs.Anchor = 'Top,Left,Right'
$hs.ForeColor = [Drawing.Color]::White; $header.Controls.Add($hs)
$langLabel = New-Object Windows.Forms.Label
$langLabel.Text = "Language"; $langLabel.Location = New-Object Drawing.Point(610,14); $langLabel.Size = New-Object Drawing.Size(80,22); $langLabel.Anchor = 'Top,Right'
$langLabel.ForeColor = [Drawing.Color]::White; $langLabel.TextAlign = "MiddleLeft"; $header.Controls.Add($langLabel)
$langCombo = New-Object Windows.Forms.ComboBox
$langCombo.Location = New-Object Drawing.Point(700,12); $langCombo.Size = New-Object Drawing.Size(135,28); $langCombo.Anchor = 'Top,Right'; $langCombo.DropDownStyle = "DropDownList"
[void]$langCombo.Items.Add("English"); [void]$langCombo.Items.Add("فارسی")
$langCombo.SelectedIndex = 0; $header.Controls.Add($langCombo)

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
$form.Controls.Add((MakeLabel $(if($admin){"دسترسی مدیر فعال است"}else{"اجرای عادی فعال است؛ فقط هنگام تعمیر شبکه تأیید UAC درخواست می‌شود."}) 22 96 850 24 9))

# Internet tools
$form.Controls.Add((MakeLabel "بخش اول: اتصال اینترنت گوشی" 22 127 850 26 12))
$combo=New-Object Windows.Forms.ComboBox
$combo.Location=New-Object Drawing.Point(22,158); $combo.Size=New-Object Drawing.Size(690,30); $combo.DropDownStyle="DropDownList"
$form.Controls.Add($combo)
$refresh=MakeButton "بازخوانی" 730 154 160 ([Drawing.Color]::FromArgb(71,85,105)); $form.Controls.Add($refresh)
$fix=MakeButton "تشخیص و تعمیر خودکار" 22 202 215 ([Drawing.Color]::FromArgb(37,99,235))
$test=MakeButton "تست اینترنت و DNS" 255 202 215 ([Drawing.Color]::FromArgb(22,163,74))
$diag=MakeButton "تشخیص علت اتصال" 488 202 215 ([Drawing.Color]::FromArgb(71,85,105))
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
$storagePanel.Controls.Add((MakeLabel "گوشی را باز (Unlock) کنید و در اعلان USB، گزینه «انتقال فایل / File Transfer (MTP)» را انتخاب کنید." 14 37 830 35 9))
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
$tabs.Size = New-Object Drawing.Size(836,590)
$tabs.Anchor = [Windows.Forms.AnchorStyles]::Top -bor [Windows.Forms.AnchorStyles]::Bottom -bor [Windows.Forms.AnchorStyles]::Left -bor [Windows.Forms.AnchorStyles]::Right
$tabs.Font = New-Object Drawing.Font("Segoe UI",10)
$homePage = New-Object Windows.Forms.TabPage
$homePage.Text = "خانه"
$homePage.BackColor = [Drawing.Color]::FromArgb(245,248,252); $homePage.AutoScroll = $true
$toolsPage = New-Object Windows.Forms.TabPage
$toolsPage.Text = "ابزارهای بیشتر"
$toolsPage.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$toolsPage.AutoScroll = $true
$monitorPage = New-Object Windows.Forms.TabPage
$monitorPage.Text = "مانیتور زنده"
$monitorPage.BackColor = [Drawing.Color]::FromArgb(245,248,252); $monitorPage.AutoScroll = $true
$qualityPage = New-Object Windows.Forms.TabPage
$qualityPage.Text = "کیفیت اتصال"
$qualityPage.BackColor = [Drawing.Color]::FromArgb(245,248,252); $qualityPage.AutoScroll = $true
$multiPage = New-Object Windows.Forms.TabPage
$multiPage.Text = "چند آداپتور"
$multiPage.BackColor = [Drawing.Color]::FromArgb(245,248,252); $multiPage.AutoScroll = $true
$routePage = New-Object Windows.Forms.TabPage
$routePage.Text = "مدیریت مسیر اینترنت"
$routePage.BackColor = [Drawing.Color]::FromArgb(245,248,252); $routePage.AutoScroll = $true
[void]$tabs.TabPages.Add($homePage)
[void]$tabs.TabPages.Add($toolsPage)
[void]$tabs.TabPages.Add($monitorPage)
[void]$tabs.TabPages.Add($qualityPage)
[void]$tabs.TabPages.Add($multiPage)
[void]$tabs.TabPages.Add($routePage)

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
$homeStatusPanel.Size = New-Object Drawing.Size(900,230)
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
$selfHealToggle = New-Object Windows.Forms.CheckBox
$selfHealToggle.Text = "پایش و تعمیر خودکار اتصال USB (فقط تا زمان بازبودن برنامه)"
$selfHealToggle.Location = New-Object Drawing.Point(18,106); $selfHealToggle.Size = New-Object Drawing.Size(850,26)
$selfHealToggle.Checked = $false; $selfHealToggle.AutoSize = $false
$selfHealToggle.ForeColor = [Drawing.Color]::FromArgb(22,99,66)
$homeStatusPanel.Controls.Add($selfHealToggle)
$selfHealStatus = MakeLabel "پایش خودکار خاموش است." 18 132 850 18 8
$selfHealStatus.ForeColor = [Drawing.Color]::DimGray
$homeStatusPanel.Controls.Add($selfHealStatus)
$homePhoneDetails = MakeLabel "Phone model: not identified" 18 151 860 18 8
$homePhoneDetails.ForeColor = [Drawing.Color]::DimGray
$homeStatusPanel.Controls.Add($homePhoneDetails)
$startupToggle = New-Object Windows.Forms.CheckBox
$startupToggle.Text = "اجرای خودکار همراه ورود به ویندوز (شروع مخفی کنار ساعت)"
$startupToggle.Location = New-Object Drawing.Point(18,174); $startupToggle.Size = New-Object Drawing.Size(850,24)
$startupToggle.Checked = $false; $startupToggle.AutoSize = $false
$startupToggle.ForeColor = [Drawing.Color]::FromArgb(55,65,81)
$homeStatusPanel.Controls.Add($startupToggle)
$monitorAtStartupToggle = New-Object Windows.Forms.CheckBox
$monitorAtStartupToggle.Text = "پس از اجرای خودکار ویندوز، پایش و تعمیر خودکار اتصال USB نیز فعال شود"
$monitorAtStartupToggle.Location = New-Object Drawing.Point(18,200); $monitorAtStartupToggle.Size = New-Object Drawing.Size(850,24)
$monitorAtStartupToggle.Checked = $false; $monitorAtStartupToggle.AutoSize = $false
$monitorAtStartupToggle.ForeColor = [Drawing.Color]::FromArgb(22,99,66)
$homeStatusPanel.Controls.Add($monitorAtStartupToggle)
$homeTip = MakeLabel "برای اینترنت، گزینه USB tethering را در گوشی روشن کنید." 18 82 860 22 9
$homeTip.ForeColor = [Drawing.Color]::DimGray
$homeStatusPanel.Controls.Add($homeTip)

$homeConnect = MakeButton "بررسی و راه‌اندازی اینترنت" 18 360 900 ([Drawing.Color]::FromArgb(37,99,235))
$homeConnect.Height = 58
$homeConnect.Font = New-Object Drawing.Font("Segoe UI",13,[Drawing.FontStyle]::Bold)
$homePage.Controls.Add($homeConnect)

$homeActions = New-Object Windows.Forms.Panel
$homeActions.Location = New-Object Drawing.Point(18,436)
$homeActions.Size = New-Object Drawing.Size(900,102)
$homeActions.BackColor = [Drawing.Color]::White
$homeActions.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeActions)
$homeFiles = MakeButton "باز کردن حافظه گوشی" 16 24 420 ([Drawing.Color]::FromArgb(124,58,237))
$homeHelp = MakeButton "راهنمای اتصال" 458 24 420 ([Drawing.Color]::FromArgb(71,85,105))
$homeActions.Controls.AddRange(@($homeFiles,$homeHelp))

$homeSteps = New-Object Windows.Forms.Panel
$homeSteps.Location = New-Object Drawing.Point(18,556)
$homeSteps.Size = New-Object Drawing.Size(900,142)
$homeSteps.BackColor = [Drawing.Color]::White
$homeSteps.BorderStyle = "FixedSingle"
$homePage.Controls.Add($homeSteps)
$stepsTitle = MakeLabel "سه قدم ساده برای اتصال" 16 8 860 25 11
$stepsTitle.Font = New-Object Drawing.Font("Segoe UI",11,[Drawing.FontStyle]::Bold)
$homeSteps.Controls.Add($stepsTitle)
$step1 = MakeLabel "۱. گوشی را با کابل دیتادار وصل و قفل آن را باز کنید." 16 42 860 23 9
$step2 = MakeLabel "۲. در تنظیمات یا اعلان گوشی، USB tethering را روشن کنید." 16 72 860 23 9
$step3 = MakeLabel "۳. دکمه آبی بالا را بزنید تا اتصال بررسی شود." 16 102 860 23 9
$homeSteps.Controls.AddRange(@($step1,$step2,$step3))

$homeFooter = MakeLabel "نسخه رایگان | بدون اشتراک و فعال‌سازی | برای مدیریت فایل، گوشی باید روی MTP باشد." 18 688 900 24 8
$homeFooter.ForeColor = [Drawing.Color]::DimGray
$homePage.Controls.Add($homeFooter)

# Live traffic monitor tab: samples the selected USB adapter counters once per second.
$monitorIntro = New-Object Windows.Forms.Panel
$monitorIntro.Location = New-Object Drawing.Point(18,16)
$monitorIntro.Size = New-Object Drawing.Size(900,78)
$monitorIntro.BackColor = [Drawing.Color]::FromArgb(232,240,250)
$monitorIntro.BorderStyle = "FixedSingle"
$monitorPage.Controls.Add($monitorIntro)
$monitorTitle = MakeLabel "مانیتور زنده ترافیک USB" 16 8 860 28 15
$monitorTitle.Font = New-Object Drawing.Font("Segoe UI",15,[Drawing.FontStyle]::Bold)
$monitorIntro.Controls.Add($monitorTitle)
$monitorSubtitle = MakeLabel "سرعت و حجم داده‌های دریافت و ارسال آداپتور انتخاب‌شده؛ نمونه‌برداری هر یک ثانیه" 16 42 860 24 9
$monitorIntro.Controls.Add($monitorSubtitle)
$trafficCards = New-Object Windows.Forms.Panel
$trafficCards.Location = New-Object Drawing.Point(18,108)
$trafficCards.Size = New-Object Drawing.Size(900,112)
$trafficCards.BackColor = [Drawing.Color]::White
$trafficCards.BorderStyle = "FixedSingle"
$monitorPage.Controls.Add($trafficCards)
$downloadSpeed = MakeLabel "دانلود: — MB/s" 18 12 420 34 14
$downloadSpeed.Font = New-Object Drawing.Font("Segoe UI",14,[Drawing.FontStyle]::Bold)
$downloadSpeed.ForeColor = [Drawing.Color]::FromArgb(22,163,74)
$uploadSpeed = MakeLabel "آپلود: — MB/s" 458 12 420 34 14
$uploadSpeed.Font = New-Object Drawing.Font("Segoe UI",14,[Drawing.FontStyle]::Bold)
$uploadSpeed.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$downloadTotal = MakeLabel "دریافت کل: —" 18 62 420 25 10
$uploadTotal = MakeLabel "ارسال کل: —" 458 62 420 25 10
$trafficCards.Controls.AddRange(@($downloadSpeed,$uploadSpeed,$downloadTotal,$uploadTotal))
$trafficChart = New-Object Windows.Forms.Panel
$trafficChart.Location = New-Object Drawing.Point(18,236)
$trafficChart.Size = New-Object Drawing.Size(900,330)
$trafficChart.BackColor = [Drawing.Color]::White
$trafficChart.BorderStyle = "FixedSingle"
$monitorPage.Controls.Add($trafficChart)
$chartCaption = MakeLabel "نمودار سرعت در ۶۰ ثانیه اخیر (MB/s) | سبز: دریافت، آبی: ارسال" 14 8 860 24 10
$trafficChart.Controls.Add($chartCaption)
$chartCanvas = New-Object Windows.Forms.Panel
$chartCanvas.Location = New-Object Drawing.Point(12,38)
$chartCanvas.Size = New-Object Drawing.Size(870,275)
$chartCanvas.BackColor = [Drawing.Color]::White
$trafficChart.Controls.Add($chartCanvas)
$monitorHint = MakeLabel "برای مشاهده داده‌ها، گوشی را با USB tethering متصل و آداپتور USB را از فهرست ابزارهای بیشتر انتخاب کنید." 18 572 900 42 9
$monitorHint.ForeColor = [Drawing.Color]::DimGray
$monitorPage.Controls.Add($monitorHint)
# Connection quality page: TCP connect latency bound to the selected USB adapter IPv4.
$qualityIntro = New-Object Windows.Forms.Panel
$qualityIntro.Location = New-Object Drawing.Point(18,16)
$qualityIntro.Size = New-Object Drawing.Size(900,82)
$qualityIntro.BackColor = [Drawing.Color]::FromArgb(232,240,250)
$qualityIntro.BorderStyle = "FixedSingle"
$qualityPage.Controls.Add($qualityIntro)
$qualityTitle = MakeLabel "پایش کیفیت اتصال USB" 16 8 860 28 15
$qualityTitle.Font = New-Object Drawing.Font("Segoe UI",15,[Drawing.FontStyle]::Bold)
$qualityIntro.Controls.Add($qualityTitle)
$qualitySubtitle = MakeLabel "اندازه‌گیری تأخیر برقراری TCP/443 از IP آداپتور انتخاب‌شده؛ نمونه‌برداری هر ۵ ثانیه" 16 43 860 25 9
$qualityIntro.Controls.Add($qualitySubtitle)
$qualitySummary = New-Object Windows.Forms.Panel
$qualitySummary.Location = New-Object Drawing.Point(18,114)
$qualitySummary.Size = New-Object Drawing.Size(900,110)
$qualitySummary.BackColor = [Drawing.Color]::White
$qualitySummary.BorderStyle = "FixedSingle"
$qualityPage.Controls.Add($qualitySummary)
$qualityLatency = MakeLabel "تأخیر: — ms" 18 12 270 34 14
$qualityLatency.Font = New-Object Drawing.Font("Segoe UI",14,[Drawing.FontStyle]::Bold)
$qualityLatency.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$qualityLoss = MakeLabel "عدم موفقیت: — %" 315 12 270 34 14
$qualityLoss.Font = New-Object Drawing.Font("Segoe UI",14,[Drawing.FontStyle]::Bold)
$qualityStatus = MakeLabel "وضعیت: در انتظار نمونه‌برداری" 610 12 270 34 11
$qualitySummary.Controls.AddRange(@($qualityLatency,$qualityLoss,$qualityStatus))
$qualityAdapter = MakeLabel "آداپتور: —" 18 62 860 25 9
$qualitySummary.Controls.Add($qualityAdapter)
$qualityChart = New-Object Windows.Forms.Panel
$qualityChart.Location = New-Object Drawing.Point(18,240)
$qualityChart.Size = New-Object Drawing.Size(900,340)
$qualityChart.BackColor = [Drawing.Color]::White
$qualityChart.BorderStyle = "FixedSingle"
$qualityPage.Controls.Add($qualityChart)
$qualityChartTitle = MakeLabel "روند تأخیر TCP در ۶۰ نمونه اخیر (ms)" 14 8 860 24 10
$qualityChart.Controls.Add($qualityChartTitle)
$qualityCanvas = New-Object Windows.Forms.Panel
$qualityCanvas.Location = New-Object Drawing.Point(12,40)
$qualityCanvas.Size = New-Object Drawing.Size(870,285)
$qualityCanvas.BackColor = [Drawing.Color]::White
$qualityChart.Controls.Add($qualityCanvas)
$qualityNote = MakeLabel "این سنجه، زمان برقراری TCP به مقصد آزمایشی است و معادل RTT پینگ ICMP یا تضمین کیفیت همه وب‌سایت‌ها نیست." 18 596 900 48 9
$qualityNote.ForeColor = [Drawing.Color]::DimGray
$qualityPage.Controls.Add($qualityNote)
$qualityReset = MakeButton "پاک‌کردن نمونه‌های نمودار" 18 650 240 ([Drawing.Color]::FromArgb(71,85,105))
$qualityPage.Controls.Add($qualityReset)

# Simultaneous USB/RNDIS adapter monitor. Each interface is sampled independently.
$multiIntro = New-Object Windows.Forms.Panel
$multiIntro.Location = New-Object Drawing.Point(18,16)
$multiIntro.Size = New-Object Drawing.Size(900,82)
$multiIntro.BackColor = [Drawing.Color]::FromArgb(232,240,250)
$multiIntro.BorderStyle = "FixedSingle"
$multiPage.Controls.Add($multiIntro)
$multiTitle = MakeLabel "پایش هم‌زمان آداپتورهای USB" 16 8 860 28 15
$multiTitle.Font = New-Object Drawing.Font("Segoe UI",15,[Drawing.FontStyle]::Bold)
$multiIntro.Controls.Add($multiTitle)
$multiSubtitle = MakeLabel "سرعت دریافت و ارسال هر آداپتور به‌صورت مستقل؛ نمونه‌برداری هر ۲ ثانیه" 16 43 860 25 9
$multiIntro.Controls.Add($multiSubtitle)
$multiSummary = MakeLabel "در انتظار نمونه‌برداری آداپتورها..." 18 112 900 30 10
$multiSummary.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$multiPage.Controls.Add($multiSummary)
$multiGrid = New-Object Windows.Forms.DataGridView
$multiGrid.Location = New-Object Drawing.Point(18,154)
$multiGrid.Size = New-Object Drawing.Size(900,390)
$multiGrid.ReadOnly = $true
$multiGrid.AllowUserToAddRows = $false
$multiGrid.AllowUserToDeleteRows = $false
$multiGrid.AllowUserToResizeRows = $false
$multiGrid.RowHeadersVisible = $false
$multiGrid.AutoSizeColumnsMode = "Fill"
$multiGrid.SelectionMode = "FullRowSelect"
$multiGrid.MultiSelect = $false
$multiGrid.BackgroundColor = [Drawing.Color]::White
$multiGrid.BorderStyle = "FixedSingle"
$multiGrid.EnableHeadersVisualStyles = $false
$multiGrid.ColumnHeadersDefaultCellStyle.BackColor = [Drawing.Color]::FromArgb(22,36,64)
$multiGrid.ColumnHeadersDefaultCellStyle.ForeColor = [Drawing.Color]::White
$multiGrid.Columns.Add("Adapter","آداپتور") | Out-Null
$multiGrid.Columns.Add("Status","وضعیت") | Out-Null
$multiGrid.Columns.Add("IPv4","IPv4") | Out-Null
$multiGrid.Columns.Add("Download","دانلود MB/s") | Out-Null
$multiGrid.Columns.Add("Upload","آپلود MB/s") | Out-Null
$multiGrid.Columns.Add("Received","دریافت کل") | Out-Null
$multiGrid.Columns.Add("Sent","ارسال کل") | Out-Null
$multiPage.Controls.Add($multiGrid)
$multiNote = MakeLabel "اطلاعات از شمارنده‌های مستقل Windows برای هر InterfaceIndex خوانده می‌شود. مصرف در زمان بسته‌بودن برنامه ثبت نمی‌شود." 18 560 900 54 9
$multiNote.ForeColor = [Drawing.Color]::DimGray

# Safe, user-confirmed IPv4 route preference manager. Changes only interface metrics.
$routeIntro = New-Object Windows.Forms.Panel
$routeIntro.Location = New-Object Drawing.Point(18,16)
$routeIntro.Size = New-Object Drawing.Size(900,112)
$routeIntro.BackColor = [Drawing.Color]::FromArgb(232,240,250)
$routeIntro.BorderStyle = "FixedSingle"
$routePage.Controls.Add($routeIntro)
$routeTitle = MakeLabel "مدیریت مسیر اصلی اینترنت" 16 8 860 30 15
$routeTitle.Font = New-Object Drawing.Font("Segoe UI",15,[Drawing.FontStyle]::Bold)
$routeIntro.Controls.Add($routeTitle)
$routeDescription = MakeLabel "آداپتور USB را به‌عنوان مسیر ترجیحی IPv4 انتخاب کنید. پیش از تغییر، Metric مسیرهای پیش‌فرض پشتیبان‌گیری می‌شود." 16 48 860 48 9
$routeDescription.ForeColor = [Drawing.Color]::FromArgb(65,80,100)
$routeIntro.Controls.Add($routeDescription)
$routeStatus = MakeLabel "وضعیت: هنوز تغییری در مسیر اینترنت اعمال نشده است." 18 148 900 48 10
$routeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$routePage.Controls.Add($routeStatus)
$routeApply = MakeButton "قرار دادن USB به‌عنوان مسیر اصلی" 18 214 430 ([Drawing.Color]::FromArgb(37,99,235))
$routeRestore = MakeButton "بازگردانی تنظیمات قبلی" 470 214 430 ([Drawing.Color]::FromArgb(22,163,74))
$routePage.Controls.AddRange(@($routeApply,$routeRestore))
$autoFailover = New-Object Windows.Forms.CheckBox
$autoFailover.Text = 'فعال‌سازی جابه‌جایی خودکار USB و Wi-Fi/Ethernet (اختیاری)'
$autoFailover.Location = New-Object Drawing.Point(18,264)
$autoFailover.Size = New-Object Drawing.Size(880,30)
$autoFailover.Checked = $false
$routePage.Controls.Add($autoFailover)
$failoverHint = MakeLabel 'این قابلیت اختیاری است. اگر Wi-Fi یا Ethernet ندارید، USB به‌تنهایی کار می‌کند و برنامه در حالت USB-only باقی می‌ماند؛ با اتصال مسیر پشتیبان، Failover خودکار قابل استفاده می‌شود. برای تغییر مسیر، برنامه باید با دسترسی مدیر اجرا شود.' 18 296 900 52 9
$failoverHint.ForeColor = [Drawing.Color]::DimGray
$routePage.Controls.Add($failoverHint)
$routeWarning = MakeLabel "هشدار: این عملیات تنظیمات مسیریابی IPv4 ویندوز را تغییر می‌دهد. فقط مسیرهای پیش‌فرض و Metric رابط‌ها تغییر می‌کنند؛ IP و DNS دست‌کاری نمی‌شوند. در صورت قطع اینترنت، تنظیمات قبلی را بازگردانید." 18 354 900 72 9
$routeWarning.ForeColor = [Drawing.Color]::DarkOrange
$routePage.Controls.Add($routeWarning)
$routeBackupInfo = MakeLabel "نسخه پشتیبان در پوشه محلی برنامه ذخیره می‌شود." 18 432 900 50 9
$routeBackupInfo.ForeColor = [Drawing.Color]::DimGray
$routePage.Controls.Add($routeBackupInfo)
$multiPage.Controls.Add($multiNote)

$dailyUsageLabel = MakeLabel "مصرف امروز: در حال محاسبه..." 18 620 280 28 9
$dailyUsageLabel.Font = New-Object Drawing.Font("Segoe UI",9,[Drawing.FontStyle]::Bold)
$monitorPage.Controls.Add($dailyUsageLabel)
$disconnectAlert = New-Object Windows.Forms.CheckBox
$disconnectAlert.Text = "هشدار قطع/وصل USB"
$disconnectAlert.Location = New-Object Drawing.Point(315,622)
$disconnectAlert.Size = New-Object Drawing.Size(170,26)
$disconnectAlert.Checked = $false
$monitorPage.Controls.Add($disconnectAlert)
$usageAlert = New-Object Windows.Forms.CheckBox
$usageAlert.Text = "هشدار سقف مصرف روزانه (MB):"
$usageAlert.Location = New-Object Drawing.Point(490,622)
$usageAlert.Size = New-Object Drawing.Size(230,26)
$usageAlert.Checked = $false
$monitorPage.Controls.Add($usageAlert)
$usageLimit = New-Object Windows.Forms.NumericUpDown
$usageLimit.Location = New-Object Drawing.Point(730,622)
$usageLimit.Size = New-Object Drawing.Size(120,26)
$usageLimit.Minimum = 100
$usageLimit.Maximum = 1048576
$usageLimit.Increment = 100
$usageLimit.Value = 1024
$monitorPage.Controls.Add($usageLimit)

# Responsive layout: wide cards and charts grow/shrink with the window; page scrolling
# remains available on compact screens instead of clipping controls.
function Set-ResponsiveAnchors([System.Windows.Forms.Control]$parent) {
 foreach($child in $parent.Controls) {
  $rightEdge = $child.Left + $child.Width
  if($child.Width -ge 420 -or $rightEdge -ge 820) {
   $child.Anchor = [Windows.Forms.AnchorStyles]::Top -bor [Windows.Forms.AnchorStyles]::Left -bor [Windows.Forms.AnchorStyles]::Right
  }
  if($child -is [Windows.Forms.Panel] -or $child -is [Windows.Forms.TabPage] -or $child -is [Windows.Forms.TabControl]) {
   Set-ResponsiveAnchors $child
  }
 }
}
foreach($page in @($homePage,$toolsPage,$monitorPage,$qualityPage,$multiPage,$routePage)) { Set-ResponsiveAnchors $page }
$homeIntro.Anchor = 'Top,Left,Right'
$homeStatusPanel.Anchor = 'Top,Left,Right'
$homeConnect.Anchor = 'Top,Left,Right'
$homeActions.Anchor = 'Top,Left,Right'
$homeFiles.Anchor = 'Top,Left'
$homeHelp.Anchor = 'Top,Right'
$homeActions.Add_Resize({
 $gap = 18; $inner = [Math]::Max(240, $homeActions.ClientSize.Width - 48); $half = [Math]::Max(110, [int](($inner - $gap) / 2))
 $homeFiles.Location = New-Object Drawing.Point(16,24); $homeFiles.Width = $half
 $homeHelp.Location = New-Object Drawing.Point((32 + $half),24); $homeHelp.Width = $half
})
$homeSteps.Anchor = 'Top,Left,Right'
$homeFooter.Anchor = 'Top,Left,Right'

$script:adapters = @()
$script:trafficHistory = New-Object System.Collections.ArrayList
$script:lastTrafficRx = $null
$script:lastTrafficTx = $null
$script:lastTrafficTime = $null
$script:lastTrafficAdapterName = $null
$script:report = ""
$script:qualityHistory = New-Object System.Collections.ArrayList
$script:qualityAdapterIndex = $null
$script:multiAdapterStats = @{}
$script:multiSessionRx = [double]0
$script:multiSessionTx = [double]0
function Format-ByteCount([double]$bytes) {
 if($bytes -ge 1GB) { return ("{0:N2} GB" -f ($bytes / 1GB)) }
 if($bytes -ge 1MB) { return ("{0:N2} MB" -f ($bytes / 1MB)) }
 if($bytes -ge 1KB) { return ("{0:N1} KB" -f ($bytes / 1KB)) }
 return ("{0:N0} B" -f $bytes)
}
$script:dataDir = Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus"
$script:historyDir = Join-Path $script:dataDir "UsageHistory"
New-Item -ItemType Directory -Path $script:historyDir -Force | Out-Null
$script:dailyRx = [double]0
$script:dailyTx = [double]0
$script:dailyAlertSent = $false
$script:usageDate = (Get-Date -Format yyyy-MM-dd)
$script:lastAdapterSnapshot = ""
$script:lastUsbPresence = $null
$script:settingsFile = Join-Path $script:dataDir "monitor-settings.json"
if(Test-Path -LiteralPath $script:settingsFile) {
 try {
  $saved = Get-Content -LiteralPath $script:settingsFile -Raw | ConvertFrom-Json
  $disconnectAlert.Checked = [bool]$saved.disconnectAlert
  $usageAlert.Checked = [bool]$saved.usageAlert
  if($null -ne $saved.autoStart){ $startupToggle.Checked = [bool]$saved.autoStart }
  if($null -ne $saved.monitorAtStartup){ $monitorAtStartupToggle.Checked = [bool]$saved.monitorAtStartup }
  if($saved.usageLimitMB -ge 100 -and $saved.usageLimitMB -le 1048576) { $usageLimit.Value = [decimal]$saved.usageLimitMB }
 } catch { }
}
function Save-MonitorSettings {
 try {
  [pscustomobject]@{disconnectAlert=[bool]$disconnectAlert.Checked; usageAlert=[bool]$usageAlert.Checked; usageLimitMB=[int]$usageLimit.Value; autoStart=[bool]$startupToggle.Checked; monitorAtStartup=[bool]$monitorAtStartupToggle.Checked} |
   ConvertTo-Json | Set-Content -LiteralPath $script:settingsFile -Encoding UTF8
 } catch { AddLog "ذخیره تنظیمات هشدار انجام نشد: $($_.Exception.Message)" }
}
function Set-StartupRegistration([bool]$Enabled) {
 $runPath = 'Software\Microsoft\Windows\CurrentVersion\Run'
 $valueName = 'USBInternetProPlus'
 $key = $null
 try {
  $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($runPath)
  if($Enabled) {
   $scriptPath = Join-Path $PSScriptRoot 'USB-Internet-Pro-Plus.ps1'
   if(-not (Test-Path -LiteralPath $scriptPath)) { throw 'Application script was not found beside the launcher.' }
   $powershellExe = Join-Path $PSHOME 'powershell.exe'
   $command = '"{0}" -NoLogo -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "{1}" --startup' -f $powershellExe,$scriptPath
   $key.SetValue($valueName,$command,[Microsoft.Win32.RegistryValueKind]::String)
   AddLog 'Run-at-logon enabled for the current Windows user. The app will start hidden in the notification area.'
  } else {
   if($key.GetValueNames() -contains $valueName) { $key.DeleteValue($valueName,$false) }
   AddLog 'Run-at-logon disabled for the current Windows user.'
  }
  return $true
 } catch {
  AddLog ("Could not update Windows startup registration: " + $_.Exception.Message)
  [Windows.Forms.MessageBox]::Show($(if($script:uiLanguage -eq 'fa'){'تنظیم اجرای خودکار ویندوز انجام نشد. دسترسی حساب کاربری یا مسیر برنامه را بررسی کنید.'}else{'Could not update Windows startup. Check the current-user permissions and application path.'}), 'USB Internet Pro Plus', [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
  return $false
 } finally { if($key){$key.Dispose()} }
}
$script:startupToggleUpdating = $false
$startupToggle.Add_CheckedChanged({
 if($script:startupToggleUpdating){return}
 $enabled = [bool]$startupToggle.Checked
 if(-not (Set-StartupRegistration $enabled)) {
  $script:startupToggleUpdating = $true
  $startupToggle.Checked = -not $enabled
  $script:startupToggleUpdating = $false
  return
 }
 Save-MonitorSettings
})
$monitorAtStartupToggle.Add_CheckedChanged({ Save-MonitorSettings })
function Get-TodayUsageFile { Join-Path $script:historyDir ("usage-{0}.csv" -f (Get-Date -Format yyyy-MM-dd)) }
function Load-TodayUsage {
 $script:dailyRx = 0.0; $script:dailyTx = 0.0
 $file = Get-TodayUsageFile
 if(Test-Path -LiteralPath $file) {
  try {
   foreach($row in (Import-Csv -LiteralPath $file)) {
    $script:dailyRx += [double]$row.RxBytes
    $script:dailyTx += [double]$row.TxBytes
   }
  } catch { AddLog "خواندن تاریخچه مصرف امروز ناموفق بود: $($_.Exception.Message)" }
 }
 Update-DailyUsageLabel
}
function Update-DailyUsageLabel {
 $total = $script:dailyRx + $script:dailyTx
 $dailyUsageLabel.Text = "مصرف امروز: دریافت $(Format-ByteCount $script:dailyRx) | ارسال $(Format-ByteCount $script:dailyTx) | مجموع $(Format-ByteCount $total)"
}
function Add-DailyUsage([double]$rxDelta,[double]$txDelta) {
 $today = Get-Date -Format yyyy-MM-dd
 if($today -ne $script:usageDate) {
  $script:usageDate = $today
  $script:dailyAlertSent = $false
  Load-TodayUsage
 }
 if($rxDelta -le 0 -and $txDelta -le 0) { return }
 $script:dailyRx += [Math]::Max(0,$rxDelta)
 $script:dailyTx += [Math]::Max(0,$txDelta)
 $file = Get-TodayUsageFile
 try {
  if(-not (Test-Path -LiteralPath $file)) { 'Timestamp,RxBytes,TxBytes' | Set-Content -LiteralPath $file -Encoding UTF8 }
  ('"{0}",{1},{2}' -f (Get-Date -Format o),[Math]::Max(0,$rxDelta),[Math]::Max(0,$txDelta)) | Add-Content -LiteralPath $file -Encoding UTF8
 } catch { AddLog "ثبت تاریخچه مصرف ناموفق بود: $($_.Exception.Message)" }
 Update-DailyUsageLabel
 $limitBytes = [double]$usageLimit.Value * 1MB
 if($usageAlert.Checked -and -not $script:dailyAlertSent -and ($script:dailyRx+$script:dailyTx) -ge $limitBytes) {
  $script:dailyAlertSent = $true
  [Windows.Forms.MessageBox]::Show("مصرف ثبت‌شده امروز از سقف $([int]$usageLimit.Value) مگابایت عبور کرد.","هشدار مصرف اینترنت",[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
  AddLog "هشدار: سقف مصرف روزانه $([int]$usageLimit.Value) MB رد شد."
 }
}
$disconnectAlert.Add_CheckedChanged({ Save-MonitorSettings })
$usageAlert.Add_CheckedChanged({ Save-MonitorSettings })
$usageLimit.Add_ValueChanged({ Save-MonitorSettings })
function Poll-UsbAdapterChanges {
 $found = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
  $_.InterfaceDescription -match '(?i)Remote NDIS|RNDIS|USB.*(Ethernet|Network)|Ethernet.*USB' -or
  ($_.Name -match '(?i)USB|RNDIS' -and $_.NdisPhysicalMedium -eq 14)
 })
 $snapshot = (($found | Sort-Object ifIndex | ForEach-Object {"$($_.ifIndex):$($_.Name):$($_.Status)"}) -join '|')
 if($snapshot -ne $script:lastAdapterSnapshot) {
  $old = SelectedAdapter
  $oldIndex = if($old){$old.ifIndex}else{$null}
  $oldStatus = if($old){[string]$old.Status}else{$null}
  $script:adapters = @($found)
  $combo.BeginUpdate(); $combo.Items.Clear()
  foreach($a in $script:adapters){[void]$combo.Items.Add("$($a.Name) | $($a.InterfaceDescription) | $($a.Status)")}
  $newIndex = -1
  if($null -ne $oldIndex) { for($i=0;$i -lt $script:adapters.Count;$i++){if($script:adapters[$i].ifIndex -eq $oldIndex){$newIndex=$i;break}} }
  if($newIndex -ge 0){$combo.SelectedIndex=$newIndex} elseif($combo.Items.Count -gt 0){$combo.SelectedIndex=0} else {$combo.SelectedIndex=-1}
  $combo.EndUpdate()
  if($found.Count -gt 0) { AddLog "تغییر وضعیت USB شناسایی شد؛ تعداد آداپتورهای سازگار: $($found.Count)." }
  else { AddLog "آداپتور شبکه USB/RNDIS در دسترس نیست." }
  $newSelected = SelectedAdapter
  $presenceChanged = ($null -ne $script:lastUsbPresence -and $script:lastUsbPresence -ne ($found.Count -gt 0))
  $selectedChanged = ($null -ne $oldIndex -and $null -ne $newSelected -and $oldIndex -ne $newSelected.ifIndex)
  $linkChanged = ($null -ne $oldStatus -and $null -ne $newSelected -and $oldStatus -ne [string]$newSelected.Status)
  if($presenceChanged -or $selectedChanged -or $linkChanged) {
   if($found.Count -eq 0) {
    $msg = "اتصال شبکه USB قطع یا آداپتور حذف شد."
    $homeStatus.Text = if($script:uiLanguage -eq 'fa') {'اتصال USB قطع شد؛ تلاش برای شناسایی مجدد...'} else {'USB disconnected; attempting to detect it again...'}
    $homeStatus.ForeColor = [Drawing.Color]::DarkOrange
    AddLog $msg
    # Automatically enter recovery monitoring after a previously present adapter disappears.
    if($script:lastUsbPresence -eq $true -and -not $script:connectionWaitTimer.Enabled) {
     $script:connectionWaitMode = 'recovery'
     $script:connectionWaitElapsed = 0
     $script:connectionWaitTimer.Start()
     AddLog 'Automatic USB reconnection monitoring started (90-second window).'
    }
   }
   elseif($presenceChanged) {
    $msg = "آداپتور شبکه USB دوباره شناسایی شد."
    $homeStatus.Text = if($script:uiLanguage -eq 'fa') {'آداپتور USB دوباره شناسایی شد؛ بررسی اتصال...'} else {'USB adapter detected again; checking connection...'}
    $homeStatus.ForeColor = [Drawing.Color]::ForestGreen
    AddLog $msg
    # Restart recovery even when the adapter returns after the original window expired.
    if($found.Count -gt 0 -and -not $script:connectionWaitTimer.Enabled) {
     $script:connectionWaitMode = 'recovery'
     $script:connectionWaitElapsed = 0
     $script:connectionWaitTimer.Start()
     AddLog 'USB adapter reappeared; automatic recovery check started.'
    }
   }
   elseif($linkChanged) {
    $msg = "وضعیت آداپتور USB از $oldStatus به $($newSelected.Status) تغییر کرد."
    AddLog $msg
    if(([string]$newSelected.Status -eq 'Up') -and ($oldStatus -ne 'Up') -and -not $script:connectionWaitTimer.Enabled) {
     $script:connectionWaitMode = 'recovery'
     $script:connectionWaitElapsed = 0
     $script:connectionWaitTimer.Start()
     $homeStatus.Text = if($script:uiLanguage -eq 'fa') {'پیوند USB فعال شد؛ در حال بررسی اینترنت...'} else {'USB link is up; checking internet...'}
     AddLog 'USB link changed to Up; automatic connection verification started.'
    }
   }
   else {
    $msg = "آداپتور انتخاب‌شده تغییر کرد؛ آداپتور جدید: $($newSelected.Name)."
    AddLog $msg
   }
  }
  $script:lastUsbPresence = ($found.Count -gt 0)
  $script:lastAdapterSnapshot = $snapshot
  UpdateDashboard
 }
}

function Update-MultiAdapterMonitor {
 $currentIds = @()
 $onlineCount = 0
 $sumRxRate = [double]0
 $sumTxRate = [double]0
 foreach($a in @($script:adapters)) {
  $id = [string]$a.ifIndex
  $currentIds += $id
  try {
   $stats = Get-NetAdapterStatistics -Name $a.Name -ErrorAction Stop
   $rx = [double]$stats.ReceivedBytes
   $tx = [double]$stats.SentBytes
   $now = Get-Date
   $rxRate = [double]0; $txRate = [double]0
   if($script:multiAdapterStats.ContainsKey($id)) {
    $prev = $script:multiAdapterStats[$id]
    $elapsed = ($now - $prev.At).TotalSeconds
    if($elapsed -gt 0 -and $rx -ge $prev.Rx -and $tx -ge $prev.Tx) {
     $rxDelta = $rx - $prev.Rx; $txDelta = $tx - $prev.Tx
     $rxRate = $rxDelta / $elapsed; $txRate = $txDelta / $elapsed
     $script:multiSessionRx += $rxDelta; $script:multiSessionTx += $txDelta
    }
   }
   $script:multiAdapterStats[$id] = [pscustomobject]@{Rx=$rx;Tx=$tx;At=$now;Name=$a.Name}
   if([string]$a.Status -eq 'Up') { $onlineCount++ }
   $sumRxRate += $rxRate; $sumTxRate += $txRate
   $ip = ''
   try { $cfg = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction Stop; $ip = (($cfg.IPv4Address | ForEach-Object {$_.IPv4Address}) -join ', ') } catch {}
   $row = $null
   foreach($candidate in $multiGrid.Rows) { if([string]$candidate.Tag -eq $id) { $row = $candidate; break } }
   if($null -eq $row) { $idx = $multiGrid.Rows.Add(); $row = $multiGrid.Rows[$idx]; $row.Tag = $id }
   $row.Cells[0].Value = $a.Name
   $row.Cells[1].Value = [string]$a.Status
   $row.Cells[2].Value = $(if($ip){$ip}else{'—'})
   $row.Cells[3].Value = ('{0:N3}' -f ($rxRate / 1MB))
   $row.Cells[4].Value = ('{0:N3}' -f ($txRate / 1MB))
   $row.Cells[5].Value = Format-ByteCount $rx
   $row.Cells[6].Value = Format-ByteCount $tx
   if([string]$a.Status -eq 'Up') { $row.DefaultCellStyle.ForeColor = [Drawing.Color]::FromArgb(22,101,52) }
   else { $row.DefaultCellStyle.ForeColor = [Drawing.Color]::Firebrick }
  } catch {
   AddLog "خطا در خواندن آمار آداپتور $($a.Name): $($_.Exception.Message)"
  }
 }
 # Remove rows for interfaces that are no longer present.
 for($i=$multiGrid.Rows.Count-1;$i -ge 0;$i--) {
  $rowId = [string]$multiGrid.Rows[$i].Tag
  if($rowId -and $rowId -notin $currentIds) { $multiGrid.Rows.RemoveAt($i) }
 }
 foreach($key in @($script:multiAdapterStats.Keys)) { if($key -notin $currentIds) { $script:multiAdapterStats.Remove($key) } }
 $multiSummary.Text = ("آداپتورهای شناسایی‌شده: {0} | فعال: {1} | مجموع سرعت دریافت: {2:N3} MB/s | مجموع سرعت ارسال: {3:N3} MB/s | ترافیک ثبت‌شده این نشست: {4} دریافت / {5} ارسال" -f $currentIds.Count,$onlineCount,($sumRxRate/1MB),($sumTxRate/1MB),(Format-ByteCount $script:multiSessionRx),(Format-ByteCount $script:multiSessionTx))
 if($currentIds.Count -eq 0) { $multiSummary.Text = 'هیچ آداپتور USB/RNDIS سازگاری شناسایی نشد.' }
}

function UpdateTrafficMonitor {
 $a = SelectedAdapter
 if(!$a) {
  $downloadSpeed.Text = "دانلود: — MB/s"; $uploadSpeed.Text = "آپلود: — MB/s"
  $downloadTotal.Text = "دریافت کل: —"; $uploadTotal.Text = "ارسال کل: —"
  $script:lastTrafficRx = $null; $script:lastTrafficTx = $null; $script:lastTrafficTime = $null
  $script:lastTrafficAdapterName = $null
  $script:trafficHistory.Clear()
  $trafficChart.Invalidate(); return
 }
 try {
  if($script:lastTrafficAdapterName -ne $a.Name) {
   $script:trafficHistory.Clear()
   $script:lastTrafficRx = $null; $script:lastTrafficTx = $null; $script:lastTrafficTime = $null
   $script:lastTrafficAdapterName = $a.Name
  }
  $stats = Get-NetAdapterStatistics -Name $a.Name -ErrorAction Stop
  $rx = [double]$stats.ReceivedBytes
  $tx = [double]$stats.SentBytes
  $now = Get-Date
  $rxRate = 0.0; $txRate = 0.0
  if($null -ne $script:lastTrafficTime -and $null -ne $script:lastTrafficRx -and $null -ne $script:lastTrafficTx) {
   $elapsed = ($now - $script:lastTrafficTime).TotalSeconds
   if($elapsed -gt 0 -and $rx -ge $script:lastTrafficRx -and $tx -ge $script:lastTrafficTx) {
    $rxRate = ($rx - $script:lastTrafficRx) / $elapsed
    $txRate = ($tx - $script:lastTrafficTx) / $elapsed
   }
  }
  $rxDelta = 0.0; $txDelta = 0.0
  if($null -ne $script:lastTrafficRx -and $null -ne $script:lastTrafficTx -and $rx -ge $script:lastTrafficRx -and $tx -ge $script:lastTrafficTx) {
   $rxDelta = $rx - $script:lastTrafficRx
   $txDelta = $tx - $script:lastTrafficTx
  }
  Add-DailyUsage -rxDelta $rxDelta -txDelta $txDelta
  $script:lastTrafficRx = $rx; $script:lastTrafficTx = $tx; $script:lastTrafficTime = $now
  $rxMB = $rxRate / 1MB; $txMB = $txRate / 1MB
  $downloadSpeed.Text = ("دانلود: {0:N3} MB/s" -f $rxMB)
  $uploadSpeed.Text = ("آپلود: {0:N3} MB/s" -f $txMB)
  $downloadTotal.Text = "دریافت کل: $(Format-ByteCount $rx)"
  $uploadTotal.Text = "ارسال کل: $(Format-ByteCount $tx)"
  [void]$script:trafficHistory.Add([pscustomobject]@{Rx=$rxMB;Tx=$txMB;At=$now})
  while($script:trafficHistory.Count -gt 60) { $script:trafficHistory.RemoveAt(0) }
  $monitorHint.Text = "آداپتور: $($a.Name) | آخرین نمونه: $($now.ToString('HH:mm:ss')) | مقادیر بر اساس شمارنده‌های ویندوز هستند."
  $trafficChart.Invalidate()
 } catch {
  $downloadSpeed.Text = "دانلود: نامشخص"; $uploadSpeed.Text = "آپلود: نامشخص"
  $monitorHint.Text = "خواندن آمار آداپتور ممکن نشد: $($_.Exception.Message)"
  $script:lastTrafficRx = $null; $script:lastTrafficTx = $null; $script:lastTrafficTime = $null
  $trafficChart.Invalidate()
 }
}
function Measure-UsbTcpLatency([string]$SourceIP,[string]$Target="1.1.1.1",[int]$Port=443,[int]$TimeoutMs=2500) {
 $client = [System.Net.Sockets.TcpClient]::new([System.Net.Sockets.AddressFamily]::InterNetwork)
 $watch = [Diagnostics.Stopwatch]::StartNew()
 try {
  $client.Client.Bind(([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($SourceIP),0)))
  $task = $client.ConnectAsync($Target,$Port)
  if(-not $task.Wait($TimeoutMs)) { return $null }
  if(-not $client.Connected) { return $null }
  $watch.Stop()
  return [double]$watch.Elapsed.TotalMilliseconds
 } catch { return $null }
 finally { $watch.Stop(); $client.Close() }
}
function Update-ConnectionQuality {
 $a = SelectedAdapter
 if(!$a) {
  $qualityLatency.Text = "تأخیر: — ms"; $qualityLoss.Text = "عدم موفقیت: — %"
  $qualityStatus.Text = "وضعیت: آداپتور انتخاب نشده"; $qualityAdapter.Text = "آداپتور: —"
  return
 }
 $sourceIP = Get-AdapterIPv4 $a
 $qualityAdapter.Text = "آداپتور: $($a.Name) | IP مبدأ: $(if($sourceIP){$sourceIP}else{'ندارد'})"
 if(!$sourceIP) {
  [void]$script:qualityHistory.Add([pscustomobject]@{Latency=$null;At=(Get-Date)})
  $qualityLatency.Text = "تأخیر: ناموجود"; $qualityStatus.Text = "وضعیت: IPv4 معتبر موجود نیست"
 } else {
  $latency = Measure-UsbTcpLatency -SourceIP $sourceIP -Target "1.1.1.1" -Port 443 -TimeoutMs 2500
  [void]$script:qualityHistory.Add([pscustomobject]@{Latency=$latency;At=(Get-Date)})
  if($null -eq $latency) {
   $qualityLatency.Text = "تأخیر: Timeout"
   $qualityStatus.Text = "وضعیت: مقصد آزمایشی پاسخ نداد"
   $qualityStatus.ForeColor = [Drawing.Color]::Firebrick
  } else {
   $qualityLatency.Text = ("تأخیر TCP: {0:N0} ms" -f $latency)
   $qualityStatus.Text = if($latency -lt 150){"وضعیت: سریع"}elseif($latency -lt 400){"وضعیت: متوسط"}else{"وضعیت: کند"}
   $qualityStatus.ForeColor = if($latency -lt 150){[Drawing.Color]::ForestGreen}elseif($latency -lt 400){[Drawing.Color]::DarkOrange}else{[Drawing.Color]::Firebrick}
  }
 }
 while($script:qualityHistory.Count -gt 60) { $script:qualityHistory.RemoveAt(0) }
 $valid = @($script:qualityHistory | Where-Object {$null -ne $_.Latency})
 $failed = $script:qualityHistory.Count - $valid.Count
 $loss = if($script:qualityHistory.Count -gt 0){100.0*$failed/$script:qualityHistory.Count}else{0}
 $qualityLoss.Text = ("عدم موفقیت: {0:N1}%" -f $loss)
 $qualityChart.Invalidate()
}
$qualityCanvas.Add_Paint({
 param($sender,$e)
 $g=$e.Graphics; $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
 $w=$sender.ClientSize.Width; $h=$sender.ClientSize.Height
 $left=55; $right=12; $top=12; $bottom=28; $plotW=$w-$left-$right; $plotH=$h-$top-$bottom
 if($plotW -le 0 -or $plotH -le 0){return}
 $grid=New-Object Drawing.Pen([Drawing.Color]::FromArgb(225,232,240),1)
 $line=New-Object Drawing.Pen([Drawing.Color]::FromArgb(37,99,235),2)
 $font=New-Object Drawing.Font("Segoe UI",8); $brush=New-Object Drawing.SolidBrush([Drawing.Color]::DimGray)
 $max=100.0; foreach($v in $script:qualityHistory){if($null -ne $v.Latency -and $v.Latency -gt $max){$max=$v.Latency}}
 $max=[Math]::Max(100,[Math]::Ceiling($max/50)*50)
 for($i=0;$i -le 4;$i++){ $y=$top+$plotH*$i/4; $g.DrawLine($grid,[single]$left,[single]$y,[single]($left+$plotW),[single]$y); $g.DrawString(("{0:N0}" -f ($max*(4-$i)/4)),$font,$brush,0,[single]($y-7)) }
 $pts=New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
 for($i=0;$i -lt $script:qualityHistory.Count;$i++){
  $v=$script:qualityHistory[$i].Latency
  if($null -eq $v){continue}
  $x=$left+($plotW*$i/59); $y=$top+$plotH-([Math]::Min($max,$v)/$max*$plotH)
  $pts.Add([Drawing.PointF]::new([single]$x,[single]$y))
 }
 if($pts.Count -gt 1){$g.DrawLines($line,$pts.ToArray())}
 $g.DrawString("نمونه‌های اخیر",$font,$brush,[single]$left,[single]($h-22))
 $grid.Dispose();$line.Dispose();$font.Dispose();$brush.Dispose()
})
$qualityReset.Add_Click({$script:qualityHistory.Clear();$qualityLatency.Text="تأخیر: — ms";$qualityLoss.Text="عدم موفقیت: — %";$qualityStatus.Text="وضعیت: نمونه‌ها پاک شدند";$qualityCanvas.Invalidate()})

$chartCanvas.Add_Paint({
 param($sender,$e)
 $g = $e.Graphics
 $g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
 $w = $sender.ClientSize.Width; $h = $sender.ClientSize.Height
 $left = 52; $right = 12; $top = 12; $bottom = 28
 $plotW = $w - $left - $right; $plotH = $h - $top - $bottom
 if($plotW -le 0 -or $plotH -le 0) { return }
 $gridPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(225,232,240),1)
 $rxPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(22,163,74),2)
 $txPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(37,99,235),2)
 $axisFont = New-Object Drawing.Font("Segoe UI",8)
 $brush = New-Object Drawing.SolidBrush([Drawing.Color]::DimGray)
 $maxVal = 0.1
 foreach($sample in $script:trafficHistory) { if($sample.Rx -gt $maxVal){$maxVal=$sample.Rx}; if($sample.Tx -gt $maxVal){$maxVal=$sample.Tx} }
 $maxVal = [Math]::Max(0.1, [Math]::Ceiling($maxVal * 1.15 * 10) / 10)
 for($i=0;$i -le 4;$i++) {
  $y = $top + ($plotH * $i / 4)
  $g.DrawLine($gridPen,[single]$left,[single]$y,[single]($left+$plotW),[single]$y)
  $label = "{0:N1}" -f ($maxVal * (4-$i) / 4)
  $g.DrawString($label,$axisFont,$brush,0,[single]($y-7))
 }
 if($script:trafficHistory.Count -gt 1) {
  $rxPoints = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  $txPoints = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  for($i=0;$i -lt $script:trafficHistory.Count;$i++) {
   $x = $left + ($plotW * $i / 59)
   $rxY = $top + $plotH - (($script:trafficHistory[$i].Rx / $maxVal) * $plotH)
   $txY = $top + $plotH - (($script:trafficHistory[$i].Tx / $maxVal) * $plotH)
   $rxPoints.Add([Drawing.PointF]::new([single]$x,[single]$rxY))
   $txPoints.Add([Drawing.PointF]::new([single]$x,[single]$txY))
  }
  if($rxPoints.Count -gt 1) { $g.DrawLines($rxPen,$rxPoints.ToArray()); $g.DrawLines($txPen,$txPoints.ToArray()) }
 }
 $g.DrawString("۶۰ ثانیه اخیر",$axisFont,$brush,[single]$left,[single]($h-22))
 $gridPen.Dispose(); $rxPen.Dispose(); $txPen.Dispose(); $axisFont.Dispose(); $brush.Dispose()
})
function AddLog($s) { $line="[$(Get-Date -Format HH:mm:ss)] $s"; $log.AppendText($line+[Environment]::NewLine); $script:report += $line+[Environment]::NewLine }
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
 # Keep USB-network matching broad enough for common Android and vendor RNDIS drivers.
 $script:adapters=@(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
   $_.InterfaceDescription -match '(?i)Remote NDIS|RNDIS|USB.*(Ethernet|Network)|Ethernet.*USB' -or
   ($_.Name -match '(?i)USB|RNDIS' -and $_.NdisPhysicalMedium -eq 14)
 })
 foreach($a in $script:adapters){[void]$combo.Items.Add("$($a.Name) | $($a.InterfaceDescription) | $($a.Status)")}
 if($combo.Items.Count -gt 0){$combo.SelectedIndex=0; AddLog "آداپتور USB پیدا شد."} else {AddLog "آداپتور RNDIS پیدا نشد؛ برای اینترنت USB tethering را روشن کنید."}
 UpdateDashboard
}
function SelectedAdapter { if($combo.SelectedIndex -ge 0){return $script:adapters[$combo.SelectedIndex]} return $null }

# DNS query bound to the selected USB adapter's source IPv4 address.
function Test-DnsServerOnInterface([string]$SourceIP,[string]$DnsServer,[int]$TimeoutMs=2500) {
 $udp=$null
 try {
  $udp=New-Object System.Net.Sockets.UdpClient
  $udp.Client.Bind(([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($SourceIP),0)))
  $udp.Client.ReceiveTimeout=$TimeoutMs
  $id=Get-Random -Minimum 1 -Maximum 65535
  $bytes=New-Object 'System.Collections.Generic.List[byte]'
  $bytes.Add([byte](($id -shr 8) -band 255)); $bytes.Add([byte]($id -band 255))
  $bytes.Add([byte]1); $bytes.Add([byte]0) # recursion desired
  $bytes.Add([byte]0); $bytes.Add([byte]1) # one question
  for($i=0;$i -lt 6;$i++){$bytes.Add([byte]0)} # answer/authority/additional counts
  foreach($label in 'example.com'.Split('.')) {
   $labelBytes=[Text.Encoding]::ASCII.GetBytes($label)
   $bytes.Add([byte]$labelBytes.Length)
   foreach($b in $labelBytes){$bytes.Add([byte]$b)}
  }
  $bytes.Add([byte]0); $bytes.Add([byte]0); $bytes.Add([byte]1) # QTYPE A
  $bytes.Add([byte]0); $bytes.Add([byte]1) # QCLASS IN
  $packet=$bytes.ToArray()
  $endpoint=[System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($DnsServer),53)
  [void]$udp.Send($packet,$packet.Length,$endpoint)
  $remote=[System.Net.IPEndPoint]::new([System.Net.IPAddress]::Any,0)
  $response=$udp.Receive([ref]$remote)
  if($response.Length -lt 12){return $false}
  $responseId=([int]$response[0] -shl 8) -bor [int]$response[1]
  $isResponse=(($response[2] -band 0x80) -ne 0)
  $noError=(($response[3] -band 0x0F) -eq 0)
  return ($responseId -eq $id -and $isResponse -and $noError)
 } catch { return $false }
 finally { if($udp){$udp.Close()} }
}

# Read-only diagnostic engine. It classifies the most likely fault layer without
# changing adapter, IP, DNS, route, firewall, or phone settings.
function Get-UsbNetworkDiagnosis([object]$Adapter) {
 $checks = New-Object 'System.Collections.Generic.List[object]'
 $result = [pscustomobject]@{Status='Unknown';Cause='Unknown';Title='Diagnosis unavailable';Detail='';AdapterName='';InterfaceIndex=-1;IPv4='';Gateway='';DnsServers=@();Dhcp='Unknown';Checks=$checks;Tcp443=$false;DnsResolution=$false;GatewayPing=$null;DefaultRoute=$false}
 if(!$Adapter) {
  $result.Status='Blocked'; $result.Cause='NoUsbAdapter'
  $result.Title='USB/RNDIS adapter not detected'
  $result.Detail='Windows has not exposed a compatible USB network adapter. The cause may be USB tethering being off, a charge-only/damaged cable, USB port trouble, or a missing/failed phone driver. These cannot be distinguished reliably from Windows network data alone.'
  $checks.Add([pscustomobject]@{Name='USB/RNDIS adapter';Passed=$false;Detail='No compatible adapter found'})
  return $result
 }
 try {
  $fresh = Get-NetAdapter -InterfaceIndex ([int]$Adapter.ifIndex) -ErrorAction Stop | Select-Object -First 1
  if(!$fresh){throw 'Adapter disappeared during diagnosis.'}
  $result.AdapterName=[string]$fresh.Name; $result.InterfaceIndex=[int]$fresh.ifIndex
  $checks.Add([pscustomobject]@{Name='Adapter presence';Passed=$true;Detail="$($fresh.Name) | $($fresh.InterfaceDescription)"})
  if([string]$fresh.Status -ne 'Up') {
   $result.Status='Blocked'
   if([string]$fresh.Status -eq 'Disabled') { $result.Cause='AdapterDisabled'; $result.Title='USB network adapter is disabled'; $result.Detail='The selected USB/RNDIS adapter is disabled in Windows. The repair action can try to enable this adapter.' }
   else { $result.Cause='AdapterNotUp'; $result.Title='USB network link is not active'; $result.Detail="Windows reports adapter status '$($fresh.Status)'. Check the cable, phone USB mode, and USB tethering; the adapter may also need to reconnect." }
   $checks.Add([pscustomobject]@{Name='Adapter link';Passed=$false;Detail=[string]$fresh.Status})
   return $result
  }
  $checks.Add([pscustomobject]@{Name='Adapter link';Passed=$true;Detail='Status Up'})
  $cfg=Get-NetIPConfiguration -InterfaceIndex ([int]$fresh.ifIndex) -ErrorAction Stop
  $ipIf=Get-NetIPInterface -InterfaceIndex ([int]$fresh.ifIndex) -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
  if($ipIf){$result.Dhcp=[string]$ipIf.Dhcp}
  $ips=@($cfg.IPv4Address | ForEach-Object {[string]$_.IPv4Address} | Where-Object {$_})
  $usableIps=@($ips | Where-Object {$_ -notmatch '^169\.254\.'})
  $result.IPv4=$ips -join ', '
  $gateways=@($cfg.IPv4DefaultGateway | ForEach-Object {[string]$_.NextHop} | Where-Object {$_})
  $result.Gateway=$gateways -join ', '
  $dnsRows=@(Get-DnsClientServerAddress -InterfaceIndex ([int]$fresh.ifIndex) -AddressFamily IPv4 -ErrorAction SilentlyContinue)
  $dns=@($dnsRows | ForEach-Object {$_.ServerAddresses} | Where-Object {$_} | Select-Object -Unique)
  $result.DnsServers=$dns
  if($usableIps.Count -gt 0) {$checks.Add([pscustomobject]@{Name='IPv4 address';Passed=$true;Detail=($usableIps -join ', ')})}
  else {
   $checks.Add([pscustomobject]@{Name='IPv4 address';Passed=$false;Detail=$(if($ips.Count -gt 0){'Only APIPA/self-assigned address: '+($ips -join ', ')}else{'No IPv4 address'})})
   $result.Status='Blocked'
   if($result.Dhcp -eq 'Enabled') {$result.Cause='DhcpLeaseMissing';$result.Title='No valid DHCP IPv4 address';$result.Detail='The adapter is active, but Windows has no usable IPv4 lease. DHCP renewal may fix this; if it does not, check phone tethering, cable, and driver.'}
   else {$result.Cause='Ipv4ConfigurationMissing';$result.Title='IPv4 configuration is missing or invalid';$result.Detail='No usable IPv4 address is present. The adapter may use a manual configuration; automatic repair will not overwrite static settings.'}
   return $result
  }
  if($gateways.Count -eq 0) {
   $checks.Add([pscustomobject]@{Name='Default gateway';Passed=$false;Detail='No IPv4 default gateway on selected USB adapter'})
   $result.Status='Blocked';$result.Cause='GatewayMissing';$result.Title='USB default gateway is missing';$result.Detail='The adapter has an IPv4 address but no default gateway. With DHCP enabled, renewing the lease may restore it; otherwise check the phone tethering configuration.'
   return $result
  }
  $checks.Add([pscustomobject]@{Name='Default gateway';Passed=$true;Detail=($gateways -join ', ')})
  $routes=@(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -InterfaceIndex ([int]$fresh.ifIndex) -ErrorAction SilentlyContinue | Where-Object {$_.State -ne 'Invalid'})
  $result.DefaultRoute=($routes.Count -gt 0)
  $checks.Add([pscustomobject]@{Name='USB default route';Passed=$result.DefaultRoute;Detail=$(if($result.DefaultRoute){'Default route exists on selected USB adapter'}else{'No default route on selected USB adapter'})})
  if(!$result.DefaultRoute) {
   $result.Status='Degraded';$result.Cause='UsbDefaultRouteMissing';$result.Title='USB adapter has no default Internet route';$result.Detail='IP and gateway exist, but Windows has no IPv4 default route through this USB adapter. Another interface may currently be the preferred route.'
   return $result
  }
  $gatewayPing=$false
  try {$gatewayPing=[bool](Test-Connection -ComputerName $gateways[0] -Count 1 -Quiet -ErrorAction Stop)} catch {}
  $result.GatewayPing=$gatewayPing
  # ICMP may be blocked by Android or a carrier, so a failed ping is informational only.
  $checks.Add([pscustomobject]@{Name='Gateway ICMP';Passed=$gatewayPing;Detail=$(if($gatewayPing){'Gateway replied to ping'}else{'No ping reply; ICMP may be filtered, so this alone is not treated as a fault'})})
  if($dns.Count -eq 0) {
   $checks.Add([pscustomobject]@{Name='DNS configuration';Passed=$false;Detail='No DNS server configured on selected adapter'})
   $result.Status='Degraded';$result.Cause='DnsServerMissing';$result.Title='DNS server is not configured';$result.Detail='The adapter has IP and gateway but no DNS server. If DHCP is enabled, automatic DNS restoration is a safe repair candidate.'
   return $result
  }
  $dnsOk=$false; $dnsError='No DNS server responded to a USB-bound DNS query'
  foreach($server in $dns) {
   if(Test-DnsServerOnInterface -SourceIP $usableIps[0] -DnsServer ([string]$server) -TimeoutMs 2500) { $dnsOk=$true; break }
  }
  $result.DnsResolution=$dnsOk
  $checks.Add([pscustomobject]@{Name='USB-bound DNS resolution';Passed=$dnsOk;Detail=$(if($dnsOk){'DNS response received from a configured DNS server using the USB IPv4 source'}else{$dnsError+'; servers: '+($dns -join ', ')})})
  # Bind the TCP probe to an IPv4 address owned by this USB adapter. This avoids
  # mistaking a working Wi-Fi/Ethernet path for a working USB path.
  $tcpOk=$false; $tcpError=''
  $sourceIp=$usableIps[0]
  $client=$null; $async=$null
  try {
   $client=New-Object System.Net.Sockets.TcpClient
   $client.Client.Bind(([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($sourceIp),0)))
   $async=$client.BeginConnect('1.1.1.1',443,$null,$null)
   if($async.AsyncWaitHandle.WaitOne(3000,$false)) {$client.EndConnect($async);$tcpOk=$client.Connected}
   else {$tcpError='TCP connection timed out'}
  } catch {$tcpError=$_.Exception.Message}
  finally {if($client){$client.Close()}}
  $result.Tcp443=$tcpOk
  $checks.Add([pscustomobject]@{Name='USB-bound Internet TCP';Passed=$tcpOk;Detail=$(if($tcpOk){'TCP connection to 1.1.1.1:443 succeeded from USB IPv4'}else{$tcpError})})
  if($tcpOk -and $dnsOk) {
   $result.Status='Healthy';$result.Cause='None';$result.Title='USB Internet is working';$result.Detail='USB adapter, IPv4, gateway, DNS resolution, and a USB-bound external TCP test all passed.'
  } elseif($tcpOk -and !$dnsOk) {
   $result.Status='Degraded';$result.Cause='DnsResolutionFailed';$result.Title='DNS failure detected';$result.Detail='External TCP works through USB, but DNS lookup through the DNS servers configured on this adapter fails. Check the DNS server or phone-provided DNS; custom DNS is not overwritten automatically.'
  } elseif(!$tcpOk -and $dnsOk) {
   $result.Status='Blocked';$result.Cause='UpstreamOrRoute';$result.Title='USB upstream Internet is unavailable';$result.Detail='DNS works, but an external TCP connection bound to the USB adapter failed. Likely causes include mobile data/internet unavailable on the phone, carrier restrictions, or upstream routing/firewall behavior. Windows cannot identify which one with certainty.'
  } else {
   $result.Status='Blocked';$result.Cause='DnsAndUpstreamFailed';$result.Title='DNS and external Internet tests failed';$result.Detail='IP, gateway, and default route exist, but DNS and external TCP through USB both failed. Check phone mobile data/tethering and the configured DNS server; this may also be a carrier or firewall issue.'
  }
  return $result
 } catch {
  $result.Status='Unknown';$result.Cause='DiagnosticError';$result.Title='Diagnosis could not be completed';$result.Detail=$_.Exception.Message
  $checks.Add([pscustomobject]@{Name='Diagnostic engine';Passed=$false;Detail=$_.Exception.Message})
  return $result
 }
}
function Get-UsbDiagnosisDisplayTitle([object]$Diagnosis) {
 if($script:uiLanguage -ne 'fa'){return [string]$Diagnosis.Title}
 switch([string]$Diagnosis.Cause) {
  'NoUsbAdapter' {return 'آداپتور USB/RNDIS شناسایی نشد'}
  'AdapterDisabled' {return 'آداپتور شبکه USB غیرفعال است'}
  'AdapterNotUp' {return 'پیوند شبکه USB فعال نیست'}
  'DhcpLeaseMissing' {return 'آدرس معتبر DHCP دریافت نشده است'}
  'Ipv4ConfigurationMissing' {return 'پیکربندی IPv4 موجود یا معتبر نیست'}
  'GatewayMissing' {return 'Gateway پیش‌فرض USB وجود ندارد'}
  'UsbDefaultRouteMissing' {return 'مسیر پیش‌فرض اینترنت روی USB وجود ندارد'}
  'DnsServerMissing' {return 'سرور DNS تنظیم نشده است'}
  'DnsResolutionFailed' {return 'آزمون DNS ناموفق است'}
  'UpstreamOrRoute' {return 'اینترنت بالادستی USB در دسترس نیست'}
  'DnsAndUpstreamFailed' {return 'آزمون DNS و اینترنت هر دو ناموفق‌اند'}
  'None' {return 'اینترنت USB سالم است'}
  'DiagnosticError' {return 'تشخیص کامل نشد'}
  default {return [string]$Diagnosis.Title}
 }
}
function Write-UsbDiagnosisLog([object]$Diagnosis,[string]$Prefix='Diagnosis') {
 if(!$Diagnosis){return}
 $displayTitle=Get-UsbDiagnosisDisplayTitle -Diagnosis $Diagnosis
 AddLog ("{0}: {1} | Cause={2} | Status={3}" -f $Prefix,$displayTitle,$Diagnosis.Cause,$Diagnosis.Status)
 if($Diagnosis.Detail){AddLog ("{0} detail: {1}" -f $Prefix,$Diagnosis.Detail)}
 foreach($check in $Diagnosis.Checks) { AddLog ("{0} check [{1}]: {2} | {3}" -f $Prefix,$check.Name,$check.Passed,$check.Detail) }
}

# Continuous self-healing is opt-in and runs only while this desktop app is open.
# It uses a USB-source-bound TCP probe, two consecutive failures, a cooldown,
# and a strict per-session repair cap to prevent repair loops.
function Test-UsbBoundTcp([object]$Adapter,[int]$TimeoutMs=2500) {
 if(!$Adapter){return $false}
 $client=$null; $async=$null
 try {
  $cfg=Get-NetIPConfiguration -InterfaceIndex ([int]$Adapter.ifIndex) -ErrorAction Stop
  $source=@($cfg.IPv4Address | ForEach-Object {[string]$_.IPv4Address} | Where-Object {$_ -and $_ -notmatch '^169\.254\.'} | Select-Object -First 1)
  if($source.Count -eq 0){return $false}
  $client=New-Object System.Net.Sockets.TcpClient
  $client.Client.Bind([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($source[0]),0))
  $async=$client.BeginConnect('1.1.1.1',443,$null,$null)
  if(!$async.AsyncWaitHandle.WaitOne($TimeoutMs,$false)){return $false}
  $client.EndConnect($async)
  return [bool]$client.Connected
 } catch { return $false }
 finally { if($client){$client.Close()} }
}
function Invoke-MonitorSafeRepair([object]$Adapter,[object]$Diagnosis) {
 if(!$admin) {
  AddLog 'Self-healing monitor: repair skipped because this process is not elevated. Monitoring continues; run the app as administrator to allow automatic repairs.'
  return $false
 }
 if($script:selfHealRepairCount -ge 3) {
  AddLog 'Self-healing monitor: session repair limit (3) reached; no further automatic changes will be attempted.'
  return $false
 }
 $fresh=Get-NetAdapter -InterfaceIndex ([int]$Adapter.ifIndex) -ErrorAction SilentlyContinue | Select-Object -First 1
 if(!$fresh){AddLog 'Self-healing monitor: adapter disappeared; no repair attempted.';return $false}
 $ipIf=Get-NetIPInterface -InterfaceIndex ([int]$fresh.ifIndex) -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
 $dhcpMode=if($ipIf){[string]$ipIf.Dhcp}else{'Unknown'}
 $cfg=Get-NetIPConfiguration -InterfaceIndex ([int]$fresh.ifIndex) -ErrorAction SilentlyContinue
 $usable=@($cfg.IPv4Address | Where-Object {$_.IPv4Address -and $_.IPv4Address -notmatch '^169\.254\.'})
 $hasGateway=@($cfg.IPv4DefaultGateway).Count -gt 0
 $dns=@(Get-DnsClientServerAddress -InterfaceIndex ([int]$fresh.ifIndex) -AddressFamily IPv4 -ErrorAction SilentlyContinue | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
 $changes=New-Object 'System.Collections.Generic.List[string]'
 $backupDir=Join-Path $env:LOCALAPPDATA 'USB Internet Pro Plus\Backups'
 New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
 $backup=Join-Path $backupDir ('Network-monitor-{0}-{1}.txt' -f $fresh.ifIndex,(Get-Date -Format 'yyyyMMdd-HHmmss'))
 $snapshot=Get-NetIPConfiguration -InterfaceIndex $fresh.ifIndex -ErrorAction SilentlyContinue | Format-List * | Out-String
 $dnsSnapshot=Get-DnsClientServerAddress -InterfaceIndex $fresh.ifIndex -ErrorAction SilentlyContinue | Format-List * | Out-String
 [IO.File]::WriteAllText($backup,"Adapter: $($fresh.Name)`r`nDHCP: $dhcpMode`r`n$snapshot`r`n$dnsSnapshot",[Text.Encoding]::UTF8)
 AddLog "Self-healing monitor: pre-repair snapshot saved to $backup"
 try {
  if([string]$fresh.Status -eq 'Disabled') {
   Enable-NetAdapter -InterfaceIndex $fresh.ifIndex -Confirm:$false -ErrorAction Stop
   $changes.Add('Enabled disabled USB adapter')
   Start-Sleep -Seconds 2
  }
  if($dhcpMode -eq 'Enabled' -and ($usable.Count -eq 0 -or !$hasGateway)) {
   $renew=& ipconfig.exe /renew "$($fresh.Name)" 2>&1
   if($LASTEXITCODE -eq 0){$changes.Add('Renewed DHCP lease')} else {AddLog "Self-healing monitor: DHCP renew returned $LASTEXITCODE; $($renew -join ' ')"}
   Start-Sleep -Seconds 3
  } elseif($dhcpMode -eq 'Disabled') {
   AddLog 'Self-healing monitor: static/manual IPv4 detected; IP and gateway were preserved.'
  }
  if($dns.Count -eq 0 -and $dhcpMode -eq 'Enabled') {
   Set-DnsClientServerAddress -InterfaceIndex $fresh.ifIndex -ResetServerAddresses -ErrorAction Stop
   $changes.Add('Restored automatic DNS (DHCP)')
  } elseif($dns.Count -gt 0) {
   AddLog 'Self-healing monitor: configured DNS exists; custom DNS was preserved.'
  }
  if($changes.Count -gt 0) {
   ipconfig.exe /flushdns | Out-Null
   $changes.Add('Flushed local DNS cache')
  }
  $script:selfHealRepairCount++
  AddLog "Self-healing monitor actions: $($changes -join '; ')"
  if($changes.Count -eq 0){AddLog 'Self-healing monitor found no safe automatic repair for this fault; no network settings were changed.'}
  return ($changes.Count -gt 0)
 } catch {
  AddLog "Self-healing monitor repair error: $($_.Exception.Message)"
  return $false
 }
}
function Update-SelfHealingMonitor {
 if(!$selfHealToggle -or !$selfHealToggle.Checked){return}
 if($script:selfHealBusy){return}
 $script:selfHealBusy=$true
 try {
  $now=Get-Date
  if($script:selfHealLastRepair -and ($now-$script:selfHealLastRepair).TotalSeconds -lt 120){return}
  $adapter=SelectedAdapter
  if(!$adapter) {
   if(!$script:selfHealNoAdapterLogged){AddLog 'Self-healing monitor: no USB/RNDIS adapter is currently selected or detected; waiting for reconnection.';$script:selfHealNoAdapterLogged=$true}
   if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='پایش فعال است؛ در انتظار شناسایی آداپتور USB.'}else{$selfHealStatus.Text='Monitoring active; waiting for USB adapter.'}
   return
  }
  $script:selfHealNoAdapterLogged=$false
  $fresh=Get-NetAdapter -InterfaceIndex ([int]$adapter.ifIndex) -ErrorAction SilentlyContinue | Select-Object -First 1
  if(!$fresh){return}
  if([string]$fresh.Status -ne 'Up') {
   $script:selfHealFailureCount++
   if($script:selfHealFailureCount -lt 2){return}
   $diagnosis=Get-UsbNetworkDiagnosis -Adapter $fresh
  } else {
   $tcpOk=Test-UsbBoundTcp -Adapter $fresh -TimeoutMs 2500
   if($tcpOk) {
    $script:selfHealFailureCount=0
    $script:selfHealLastHealthy=$now
    if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='پایش فعال: اینترنت USB سالم است.'}else{$selfHealStatus.Text='Monitoring active: USB Internet is healthy.'}
    # Full DNS diagnosis every fourth 15-second cycle; this is observational only.
    $script:selfHealHealthyCycles++
    if(($script:selfHealHealthyCycles % 4) -eq 0) {
     $periodic=Get-UsbNetworkDiagnosis -Adapter $fresh
     if($periodic.Cause -eq 'DnsResolutionFailed' -or $periodic.Cause -eq 'DnsServerMissing') {
      Write-UsbDiagnosisLog -Diagnosis $periodic -Prefix 'Background DNS check'
      if($periodic.Cause -eq 'DnsServerMissing' -and (!$script:selfHealLastRepair -or ($now-$script:selfHealLastRepair).TotalSeconds -ge 120)) {
       if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='DNS پیکربندی نشده؛ تلاش برای بازیابی DNS خودکار...'}else{$selfHealStatus.Text='DNS is missing; attempting safe automatic DNS recovery...'}
       $null=Invoke-MonitorSafeRepair -Adapter $fresh -Diagnosis $periodic
       $script:selfHealLastRepair=Get-Date
       $afterDns=Get-UsbNetworkDiagnosis -Adapter (Get-NetAdapter -InterfaceIndex ([int]$fresh.ifIndex) -ErrorAction SilentlyContinue | Select-Object -First 1)
       Write-UsbDiagnosisLog -Diagnosis $afterDns -Prefix 'Background DNS repair verification'
       if($afterDns.Status -eq 'Healthy') {
        if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='DNS بازیابی شد؛ اینترنت USB سالم است.'}else{$selfHealStatus.Text='DNS restored; USB Internet is healthy.'}
       } else {
        if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='مشکل DNS باقی است؛ تنظیمات دستی تغییر داده نشد.'}else{$selfHealStatus.Text='DNS issue remains; manual DNS settings were not overwritten.'}
       }
      } else {
       if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='اینترنت برقرار است، اما DNS مشکل دارد؛ تنظیم دستی بدون تغییر حفظ شد.'}else{$selfHealStatus.Text='Internet works, but DNS has an issue; manual settings were preserved.'}
      }
     }
    }
    return
   }
   $script:selfHealFailureCount++
   if($script:selfHealFailureCount -lt 2) {
    if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='پایش فعال: یک خطای موقت؛ در حال تأیید مجدد...'}else{$selfHealStatus.Text='Monitoring active: transient failure; confirming...'}
    return
   }
   $diagnosis=Get-UsbNetworkDiagnosis -Adapter $fresh
  }
  Write-UsbDiagnosisLog -Diagnosis $diagnosis -Prefix 'Background monitor diagnosis'
  if($script:selfHealRepairCount -ge 3) {
   if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='حد مجاز تعمیر خودکار در این نشست تمام شد؛ بررسی دستی لازم است.'}else{$selfHealStatus.Text='Automatic repair limit reached for this session; manual review required.'}
   return
  }
  if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='اختلال تأیید شد؛ تلاش برای تعمیر امن...'}else{$selfHealStatus.Text='Fault confirmed; attempting safe repair...'}
  $null=Invoke-MonitorSafeRepair -Adapter $fresh -Diagnosis $diagnosis
  $script:selfHealLastRepair=Get-Date
  $script:selfHealFailureCount=0
  Start-Sleep -Milliseconds 800
  $afterAdapter=Get-NetAdapter -InterfaceIndex ([int]$fresh.ifIndex) -ErrorAction SilentlyContinue | Select-Object -First 1
  $after=Get-UsbNetworkDiagnosis -Adapter $afterAdapter
  Write-UsbDiagnosisLog -Diagnosis $after -Prefix 'Background post-repair check'
  if($after.Status -eq 'Healthy') {
   $script:selfHealLastHealthy=Get-Date
   if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='اتصال USB با موفقیت بازیابی و تأیید شد.'}else{$selfHealStatus.Text='USB connection recovered and verified.'}
  } else {
   if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text="تعمیر خودکار کافی نبود: $(Get-UsbDiagnosisDisplayTitle -Diagnosis $after)"}else{$selfHealStatus.Text="Automatic repair was insufficient: $($after.Title)"}
  }
 } catch {AddLog "Self-healing monitor error: $($_.Exception.Message)"}
 finally {$script:selfHealBusy=$false}
}
function UpdateDashboard {
 $a = SelectedAdapter
 $mtpDevices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
   $_.FriendlyName -match '(?i)MTP|Portable Device|Android|Xiaomi|Redmi|POCO|Samsung|Pixel'
 })
 $phoneIdentity = $null
 if($mtpDevices.Count -gt 0) {
  $candidate = $mtpDevices | Select-Object -First 1
  $phoneIdentity = [pscustomobject]@{Name=[string]$candidate.FriendlyName;Manufacturer='';InstanceId=[string]$candidate.InstanceId}
  try {
   $pnp = Get-PnpDeviceProperty -InstanceId $candidate.InstanceId -KeyName 'DEVPKEY_Device_Manufacturer' -ErrorAction Stop
   if($pnp.Data) { $phoneIdentity.Manufacturer = [string]$pnp.Data }
  } catch {}
  try {
   $pnpDesc = Get-PnpDeviceProperty -InstanceId $candidate.InstanceId -KeyName 'DEVPKEY_Device_DeviceDesc' -ErrorAction Stop
   if($pnpDesc.Data -and $phoneIdentity.Name -eq '') { $phoneIdentity.Name = [string]$pnpDesc.Data }
  } catch {}
  $displayName = $phoneIdentity.Name
  if($phoneIdentity.Manufacturer) { $displayName = "$($phoneIdentity.Manufacturer) | $displayName" }
  if($displayName.Length -gt 110) { $displayName = $displayName.Substring(0,107) + '...' }
  $homePhoneDetails.Text = "Phone (Windows PnP): $displayName"
 } else { $homePhoneDetails.Text = 'Phone model: not identified by Windows PnP' }
 if($mtpDevices.Count -gt 0) {
  $phoneCard.Text = "گوشی/MTP: مشاهده شد"
  $phoneCard.ForeColor = [Drawing.Color]::ForestGreen
 } else {
  $phoneCard.Text = "گوشی/MTP: مشاهده نشد"
  $phoneCard.ForeColor = [Drawing.Color]::DarkOrange
 }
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
    $homeStatus.Text = "آداپتور شبکه USB شناسایی شد؛ برای بررسی مسیر اینترنت دکمه آبی را بزنید."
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
  $homeDevice.Text = "آداپتور شبکه USB: $($a.Name) | $($a.Status)"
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
    AddLog "----- تشخیص علت اتصال (فقط خواندنی) -----"
    $diagnosisAdapter=SelectedAdapter
    $diagnosis=Get-UsbNetworkDiagnosis -Adapter $diagnosisAdapter
    Write-UsbDiagnosisLog -Diagnosis $diagnosis -Prefix 'Diagnosis'
    if($script:uiLanguage -eq 'fa') { $state.Text = "تشخیص: $(Get-UsbDiagnosisDisplayTitle -Diagnosis $diagnosis)" } else { $state.Text = "Diagnosis: $($diagnosis.Title)" }
    AddLog "----- اطلاعات سیستم -----"
    AddLog "Windows: $([Environment]::OSVersion.VersionString)"
    AddLog "PowerShell: $($PSVersionTable.PSVersion)"
    $a=SelectedAdapter
    if($a){
      AddLog "Adapter: $($a.Name)"
      AddLog "Description: $($a.InterfaceDescription)"
      AddLog "Status: $($a.Status)"
      $mtpDevices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {$_.FriendlyName -match "MTP|Portable Device|Android|Xiaomi|Redmi|POCO"})
      AddLog "MTP/Android-like devices detected: $($mtpDevices.Count)"
      foreach($device in $mtpDevices){
       $manufacturer = ''
       try { $manufacturer = [string](Get-PnpDeviceProperty -InstanceId $device.InstanceId -KeyName 'DEVPKEY_Device_Manufacturer' -ErrorAction Stop).Data } catch {}
       AddLog "Device: $($device.FriendlyName) | Manufacturer: $manufacturer | Status: $($device.Status) | PnP ID: $($device.InstanceId)"
      }
      AddLog "USB/RNDIS adapters detected: $($script:adapters.Count)"
      foreach($usbAdapter in $script:adapters){ AddLog "USB adapter: $($usbAdapter.Name) | ifIndex=$($usbAdapter.ifIndex) | $($usbAdapter.Status) | $($usbAdapter.InterfaceDescription)" }
      AddLog "----- IPv4 default routes (read-only; no route settings are changed) -----"
      $defaultRoutes = @(Get-DefaultRouteDiagnostics -SelectedInterfaceIndex ([int]$a.ifIndex))
      if($defaultRoutes.Count -eq 0) { AddLog "No IPv4 default route is currently reported by Windows." }
      foreach($route in $defaultRoutes) {
       AddLog ("Default route: {0} | ifIndex={1} | gateway={2} | route metric={3} | interface metric={4} | effective metric={5} | selected USB={6} | state={7}" -f $route.InterfaceName,$route.InterfaceIndex,$route.NextHop,$route.RouteMetric,$route.InterfaceMetric,$route.EffectiveMetric,$route.SelectedAdapter,$route.State)
      }
      $c=Get-NetIPConfiguration -InterfaceIndex $a.ifIndex
      AddLog "IPv4: $(($c.IPv4Address | ForEach-Object {$_.IPv4Address}) -join ', ')"
      AddLog "Gateway: $(($c.IPv4DefaultGateway | ForEach-Object {$_.NextHop}) -join ', ')"
    } else { AddLog "آداپتور USB انتخاب نشده است." }
  } catch { AddLog "خطای دریافت اطلاعات: $($_.Exception.Message)" }
})
$guide.Add_Click({
 [Windows.Forms.MessageBox]::Show(
 "راهنمای عیب‌یابی اتصال USB`r`n`r`n۱) گوشی را با کابل دیتادار به رایانه وصل کنید و قفل گوشی را باز کنید.`r`n۲) در تنظیمات گوشی، USB tethering را روشن کنید.`r`n۳) چند ثانیه صبر کنید و در برنامه «بازخوانی» را بزنید.`r`n۴) اگر آداپتور پیدا نشد، کابل یا درگاه USB دیگری امتحان کنید.`r`n۵) اگر IP دارید ولی نام سایت‌ها باز نمی‌شود، «تست اینترنت و DNS» را اجرا کنید.`r`n۶) در صورت نیاز «تعمیر خودکار IP و DNS» را اجرا کنید؛ پیش از تغییر، نسخه پشتیبان گرفته می‌شود و تأیید شما لازم است.`r`n`r`nبرای انتقال فایل، USB mode گوشی را جداگانه روی File Transfer (MTP) قرار دهید. پشتیبانی هم‌زمان MTP و tethering به مدل گوشی بستگی دارد.",
 "راهنمای عیب‌یابی", [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
})

$fix.Add_Click({
 # Self-healing is intentionally conservative: it never overwrites a manually
 # configured static IPv4 address or static DNS server.
 if(!$admin){
  $elevated = [Windows.Forms.MessageBox]::Show("برای تعمیر آداپتور شبکه، ویندوز باید دسترسی مدیر بدهد. پنجره تأیید UAC نمایش داده می‌شود؛ پس از بازشدن نسخه مدیریتی، دکمه تشخیص و تعمیر را دوباره بزنید.","دسترسی لازم است",[Windows.Forms.MessageBoxButtons]::OKCancel,[Windows.Forms.MessageBoxIcon]::Information)
  if($elevated -eq [Windows.Forms.DialogResult]::OK) {
   try { Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-STA','-File',('"' + $PSCommandPath + '"')) }
   catch { AddLog "درخواست دسترسی مدیر لغو شد یا اجرا نشد: $($_.Exception.Message)" }
  }
  return
 }
 $a=SelectedAdapter
 if(!$a){ AddLog "تعمیر متوقف شد: آداپتور USB انتخاب نشده است."; $state.Text="ابتدا آداپتور USB را انتخاب کنید."; return }
 try {
  $state.Text="در حال تشخیص خودکار مشکل..."
  AddLog "----- شروع تشخیص و تعمیر یک‌مرحله‌ای برای $($a.Name) -----"
  AddLog "با فشردن این دکمه، اجازه اجرای تعمیرات کم‌خطر روی آداپتور انتخابی داده شده است؛ تنظیمات IP ثابت و DNS سفارشی دست‌نخورده می‌مانند."
  $preDiagnosis=Get-UsbNetworkDiagnosis -Adapter $a
  Write-UsbDiagnosisLog -Diagnosis $preDiagnosis -Prefix 'Pre-repair diagnosis'
  $backupDir = Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus\Backups"
  New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $backupFile = Join-Path $backupDir "Network-before-self-repair-$stamp.txt"
  $cfgBefore = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue | Format-List * | Out-String
  $dnsBefore = Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue | Format-List * | Out-String
  $ipIfBefore = Get-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
  $dhcpMode = if($ipIfBefore){[string]$ipIfBefore.Dhcp}else{'Unknown'}
  [IO.File]::WriteAllText($backupFile, "Adapter: $($a.Name)`r`nDHCP: $dhcpMode`r`n$cfgBefore`r`n$dnsBefore", [Text.Encoding]::UTF8)
  AddLog "Snapshot saved: $backupFile"
  AddLog "IPv4 DHCP mode: $dhcpMode"

  $changes = New-Object System.Collections.Generic.List[string]
  $fresh = Get-NetAdapter -InterfaceIndex $a.ifIndex -ErrorAction Stop | Select-Object -First 1
  if($fresh.Status -ne 'Up') {
   Enable-NetAdapter -InterfaceIndex $a.ifIndex -Confirm:$false -ErrorAction Stop
   Start-Sleep -Seconds 3
   $changes.Add('USB network adapter enabled')
   AddLog "آداپتور شبکه USB به‌صورت خودکار فعال شد."
  }

  $cfg = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue
  $validIp = @($cfg.IPv4Address | Where-Object {$_.IPv4Address -and $_.IPv4Address -notmatch '^169\.254\.'})
  $hasGateway = @($cfg.IPv4DefaultGateway).Count -gt 0
  if($dhcpMode -eq 'Enabled' -and ($validIp.Count -eq 0 -or -not $hasGateway)) {
   AddLog "DHCP خودکار است و IP/Gateway معتبر وجود ندارد؛ تمدید اجاره DHCP به‌صورت خودکار انجام می‌شود."
   $renewOutput = & ipconfig.exe /renew "$($a.Name)" 2>&1
   $renewExit = $LASTEXITCODE
   if($renewExit -eq 0) { $changes.Add('DHCP lease renewed'); AddLog "درخواست تمدید DHCP اجرا شد." }
   else { AddLog "تمدید DHCP با کد $renewExit پایان یافت: $($renewOutput -join ' ')" }
   Start-Sleep -Seconds 4
  } elseif($dhcpMode -eq 'Disabled') {
   AddLog "پیکربندی IPv4 دستی تشخیص داده شد؛ IP/Gateway تغییر داده نشد تا تنظیمات ثابت کاربر حفظ شود."
  } elseif($dhcpMode -eq 'Unknown') {
   AddLog "حالت DHCP قابل تشخیص نیست؛ تنظیم IP دست‌نخورده باقی ماند."
  }

  $dnsRows = @(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue)
  $dnsServers = @($dnsRows | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
  if($dnsServers.Count -eq 0 -and $dhcpMode -eq 'Enabled') {
   Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses -ErrorAction Stop
   $changes.Add('DNS restored to automatic DHCP settings')
   AddLog "DNS بدون آدرس دستی و با DHCP فعال بود؛ دریافت خودکار DNS فعال شد."
  } elseif($dnsServers.Count -gt 0) {
   AddLog "DNS موجود است ($($dnsServers -join ', ')); برای جلوگیری از حذف DNS سفارشی، تغییری اعمال نشد."
  } elseif($dhcpMode -eq 'Disabled') {
   AddLog "DNS ثابت/دستی یا بدون پیکربندی؛ به‌صورت خودکار تغییر داده نشد."
  }

  ipconfig.exe /flushdns | Out-Null
  $changes.Add('Local DNS cache flushed')
  Start-Sleep -Seconds 2
  $postDiagnosis=Get-UsbNetworkDiagnosis -Adapter (Get-NetAdapter -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue | Select-Object -First 1)
  Write-UsbDiagnosisLog -Diagnosis $postDiagnosis -Prefix 'Post-repair verification'
  if($postDiagnosis.Status -eq 'Healthy') {
   $state.Text=if($script:uiLanguage -eq 'fa'){'تعمیر موفق بود؛ اینترنت USB با آزمون مقید به همین آداپتور تأیید شد.'}else{'Repair succeeded; USB Internet passed tests bound to this adapter.'}
  } elseif($postDiagnosis.Cause -eq 'DnsResolutionFailed') {
   $state.Text=if($script:uiLanguage -eq 'fa'){'اتصال اینترنت برقرار است، اما DNS همین آداپتور پاسخ نمی‌دهد؛ DNS سفارشی تغییر نکرد.'}else{'Internet TCP works, but this adapter DNS lookup failed; custom DNS was preserved.'}
  } elseif($postDiagnosis.Status -eq 'Degraded') {
   $state.Text=if($script:uiLanguage -eq 'fa'){"شبکه ناقص است: $(Get-UsbDiagnosisDisplayTitle -Diagnosis $postDiagnosis)"}else{"Network is degraded: $($postDiagnosis.Title)"}
  } else {
   $state.Text=if($script:uiLanguage -eq 'fa'){"تعمیر کامل نشد: $(Get-UsbDiagnosisDisplayTitle -Diagnosis $postDiagnosis)"}else{"Repair incomplete: $($postDiagnosis.Title)"}
  }
  if($changes.Count -eq 0) { AddLog "هیچ تغییر شبکه‌ای لازم/مجاز نبود؛ فقط تشخیص و پاک‌سازی کش DNS انجام شد." }
  ScanAdapters
  AddLog "موارد اجراشده: $($changes -join '; ')"
 } catch {
  AddLog "خطای عیب‌یابی/تعمیر خودکار: $($_.Exception.Message)"
  $state.Text="تعمیر کامل نشد؛ گزارش خطا ثبت شد."
 }
})

function Get-DefaultRouteDiagnostics([int]$SelectedInterfaceIndex = -1) {
 $routes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
 $result = @()
 foreach($route in $routes) {
  $interfaceMetric = 0
  $interfaceName = "Interface $($route.InterfaceIndex)"
  try {
   $netIf = Get-NetIPInterface -InterfaceIndex $route.InterfaceIndex -AddressFamily IPv4 -ErrorAction Stop | Select-Object -First 1
   if($null -ne $netIf.InterfaceMetric) { $interfaceMetric = [int]$netIf.InterfaceMetric }
  } catch {}
  try {
   $adapterInfo = Get-NetAdapter -InterfaceIndex $route.InterfaceIndex -ErrorAction Stop | Select-Object -First 1
   if($adapterInfo.Name) { $interfaceName = [string]$adapterInfo.Name }
  } catch {}
  $routeMetric = [int]$route.RouteMetric
  $result += [pscustomobject]@{
   InterfaceIndex = [int]$route.InterfaceIndex
   InterfaceName = $interfaceName
   NextHop = [string]$route.NextHop
   RouteMetric = $routeMetric
   InterfaceMetric = $interfaceMetric
   EffectiveMetric = ($routeMetric + $interfaceMetric)
   SelectedAdapter = ([int]$route.InterfaceIndex -eq $SelectedInterfaceIndex)
   State = [string]$route.State
  }
 }
 return @($result | Sort-Object EffectiveMetric,InterfaceIndex)
}

function Get-AdapterIPv4($adapter) {
 try {
  $cfg = Get-NetIPConfiguration -InterfaceIndex $adapter.ifIndex -ErrorAction Stop
  $candidate = @($cfg.IPv4Address | Where-Object { $_.IPAddress -and $_.IPAddress -notmatch '^169\.254\.' })
  if($candidate.Count -gt 0) { return [string]$candidate[0].IPAddress }
 } catch {}
 return $null
}
function Test-TcpFromAdapter([string]$SourceIP,[string]$Target,[int]$Port,[int]$TimeoutMs=3500) {
 $client = [System.Net.Sockets.TcpClient]::new([System.Net.Sockets.AddressFamily]::InterNetwork)
 try {
  $client.Client.Bind(([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($SourceIP),0)))
  $task = $client.ConnectAsync($Target,$Port)
  if(-not $task.Wait($TimeoutMs)) { return $false }
  return $client.Connected
 } catch { return $false }
 finally { $client.Close() }
}
function Test-DnsFromAdapter([string]$SourceIP,[string]$DnsServer,[string]$Domain='example.com',[int]$TimeoutMs=2500) {
 $udp = $null
 try {
  $udp = [System.Net.Sockets.UdpClient]::new([System.Net.Sockets.AddressFamily]::InterNetwork)
  $udp.Client.Bind(([System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($SourceIP),0)))
  $udp.Client.ReceiveTimeout = $TimeoutMs
  $id = Get-Random -Minimum 1 -Maximum 65535
  $packet = New-Object System.Collections.Generic.List[byte]
  $packet.Add([byte](($id -shr 8) -band 255)); $packet.Add([byte]($id -band 255))
  $packet.AddRange([byte[]](0x01,0x00,0x00,0x01,0x00,0x00,0x00,0x00,0x00,0x00))
  foreach($part in $Domain.Split('.')) {
   $bytes = [Text.Encoding]::ASCII.GetBytes($part)
   if($bytes.Length -gt 63) { return $false }
   $packet.Add([byte]$bytes.Length); $packet.AddRange($bytes)
  }
  $packet.Add(0); $packet.AddRange([byte[]](0x00,0x01,0x00,0x01))
  $endpoint = [System.Net.IPEndPoint]::new([System.Net.IPAddress]::Parse($DnsServer),53)
  [void]$udp.Send($packet.ToArray(),$packet.Count,$endpoint)
  $remote = [System.Net.IPEndPoint]::new([System.Net.IPAddress]::Any,0)
  $response = $udp.Receive([ref]$remote)
  if($remote.Address.ToString() -ne $DnsServer) { return $false }
  if($response.Length -lt 12) { return $false }
  $responseId = ($response[0] -shl 8) -bor $response[1]
  $flags = ($response[2] -shl 8) -bor $response[3]
  return ($responseId -eq $id -and (($flags -band 0x8000) -ne 0) -and (($flags -band 0x000F) -eq 0))
 } catch { return $false }
 finally { if($udp) { $udp.Close() } }
}
$test.Add_Click({
 $a=SelectedAdapter; if(!$a){AddLog "آداپتور USB انتخاب نشده است."; return}
 try {
  $cfg=Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction Stop
  $sourceIP = Get-AdapterIPv4 $a
  if(!$sourceIP) {
   AddLog "آزمون مسیر USB انجام نشد: آداپتور IPv4 معتبر ندارد."
   $state.Text="آداپتور USB آدرس IPv4 معتبر ندارد."
   return
  }
  AddLog "آزمون مسیر اختصاصی آداپتور '$($a.Name)' با مبدأ $sourceIP آغاز شد."
  $routeRows = @(Get-DefaultRouteDiagnostics -SelectedInterfaceIndex ([int]$a.ifIndex))
  $selectedDefaultRoute = @($routeRows | Where-Object {$_.SelectedAdapter})
  if($selectedDefaultRoute.Count -gt 0) {
   foreach($routeRow in $selectedDefaultRoute) { AddLog ("آداپتور USB دارای مسیر پیش‌فرض است: gateway={0}, effective metric={1}. این برنامه مسیر را تغییر نمی‌دهد." -f $routeRow.NextHop,$routeRow.EffectiveMetric) }
  } else {
   AddLog "برای آداپتور انتخاب‌شده مسیر پیش‌فرض IPv4 ثبت نشده است؛ اتصال مقید به IP همچنان آزمایش می‌شود و هیچ Routeای تغییر نمی‌کند."
  }
  if($cfg.IPv4DefaultGateway) {
   $gw=$cfg.IPv4DefaultGateway[0].NextHop
   AddLog "Gateway ثبت‌شده برای آداپتور USB: $gw"
  } else { AddLog "Gateway برای آداپتور USB دریافت نشده است." }
  $tcpok = Test-TcpFromAdapter -SourceIP $sourceIP -Target "1.1.1.1" -Port 443 -TimeoutMs 4000
  AddLog "TCP/HTTPS به 1.1.1.1:443 با اتصال مقید به IP آداپتور USB: $(if($tcpok){'موفق'}else{'ناموفق'})"
  $dnsList=@(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
  if($dnsList.Count -gt 0) {
   AddLog "DNSهای ثبت‌شده برای آداپتور USB: $($dnsList -join ', ')"
   $dnsok=$false
   foreach($dnsServer in $dnsList) {
    $ok = Test-DnsFromAdapter -SourceIP $sourceIP -DnsServer $dnsServer -Domain 'example.com'
    AddLog "پرس‌وجوی DNS به $dnsServer از مسیر USB: $(if($ok){'موفق'}else{'ناموفق یا بدون پاسخ'})"
    if($ok){$dnsok=$true}
   }
  } else {
   $dnsok=$false
   AddLog "روی آداپتور USB DNS اختصاصی ثبت نشده است؛ DNS سیستم به‌جای آن بررسی نشد تا نتیجه اشتباه به USB نسبت داده نشود."
  }
  if($tcpok -and $dnsok) { $state.Text="اینترنت و DNS از مسیر آداپتور USB تأیید شدند." }
  elseif($tcpok) { $state.Text="اینترنت از مسیر USB برقرار است؛ DNS آداپتور تأیید نشد." }
  elseif($dnsok) { $state.Text="DNS از مسیر USB پاسخ داد، اما اتصال HTTPS تأیید نشد." }
  else { $state.Text="اینترنت از مسیر USB تأیید نشد؛ گزارش را بررسی کنید." }
  AddLog "نتیجه: $($state.Text)"
 } catch {AddLog "خطای تست: $($_.Exception.Message)"; $state.Text="خطا در آزمون اتصال USB."}
})

# Xiaomi USB-tethering assistant. Android does not expose a universal Windows
# command to switch the phone-side USB tethering toggle; guide the user and
# automatically detect the RNDIS interface once they enable it on the phone.
function Get-ConnectedAndroidInfo {
  $devices = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object {
    $_.FriendlyName -match '(?i)Android|Xiaomi|Redmi|POCO|MTP|Portable Device|USB Composite Device'
  })
  $candidate = $devices | Where-Object {$_.FriendlyName -match '(?i)Xiaomi|Redmi|POCO|Android'} | Select-Object -First 1
  if(-not $candidate) { $candidate = $devices | Select-Object -First 1 }
  if(-not $candidate) { return $null }
  $manufacturer = ''
  try {
    $prop = Get-PnpDeviceProperty -InstanceId $candidate.InstanceId -KeyName 'DEVPKEY_Device_Manufacturer' -ErrorAction Stop
    if($prop.Data) { $manufacturer = [string]$prop.Data }
  } catch {}
  return [pscustomobject]@{Name=[string]$candidate.FriendlyName; Manufacturer=$manufacturer; InstanceId=[string]$candidate.InstanceId}
}

$script:connectionWaitElapsed = 0
$script:connectionWaitMode = 'manual'
$script:connectionWaitTimer = New-Object Windows.Forms.Timer
$script:connectionWaitTimer.Interval = 2000
$script:connectionWaitTimer.Add_Tick({
  $script:connectionWaitElapsed += 2
  $detected = @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
    ($_.InterfaceDescription -match '(?i)Remote NDIS|RNDIS|USB.*(Ethernet|Network)|Ethernet.*USB' -or
     ($_.Name -match '(?i)USB|RNDIS' -and $_.NdisPhysicalMedium -eq 14)) -and
    ([string]$_.Status -eq 'Up')
  })
  if($detected.Count -gt 0) {
    $recovery = ($script:connectionWaitMode -eq 'recovery')
    $script:connectionWaitTimer.Stop()
    $script:connectionWaitMode = 'idle'
    ScanAdapters
    $tabs.SelectedTab = $homePage
    if($script:uiLanguage -eq 'fa') { $homeStatus.Text = 'آداپتور USB شناسایی شد؛ در حال آزمایش اینترنت...' }
    else { $homeStatus.Text = 'USB adapter detected; testing internet connection...' }
    if($recovery) { AddLog 'USB adapter returned during automatic recovery; re-testing the connection.' }
    else { AddLog 'USB/RNDIS adapter detected after the user enabled tethering on the Xiaomi phone.' }
    $test.PerformClick()
    $homeStatus.Text = $state.Text
    if($state.Text -match 'تأیید شدند|برقرار است|verified|connected') { $homeStatus.ForeColor = [Drawing.Color]::ForestGreen }
    else { $homeStatus.ForeColor = [Drawing.Color]::DarkOrange }
  } elseif($script:connectionWaitElapsed -ge 90) {
    $script:connectionWaitTimer.Stop()
    $timedOutMode = $script:connectionWaitMode
    $script:connectionWaitMode = 'idle'
    if($timedOutMode -eq 'recovery') {
      if($script:uiLanguage -eq 'fa') { $homeStatus.Text = 'اتصال USB بازنگشت؛ کابل و USB tethering گوشی را بررسی کنید.' }
      else { $homeStatus.Text = 'USB connection did not return; check the cable and phone tethering setting.' }
      $homeStatus.ForeColor = [Drawing.Color]::DarkOrange
      AddLog 'Automatic USB reconnection window expired; no adapter was detected.'
      return
    }
    if($script:uiLanguage -eq 'fa') {
      $homeStatus.Text = 'آداپتور USB شناسایی نشد؛ کابل و کلید USB tethering را بررسی کنید.'
      $timeoutText = "آداپتور USB/RNDIS در ۹۰ ثانیه شناسایی نشد.`r`n`r`n۱) گوشی را باز نگه دارید و کابل دیتادار دیگری را امتحان کنید.`r`n۲) در Xiaomi/Redmi/POCO مسیر Settings > Portable hotspot را باز کنید.`r`n۳) کلید USB tethering را روشن کنید.`r`n۴) اگر گزینه خاکستری است، اتصال کابل یا شناسایی USB را بررسی کنید."
      $timeoutTitle = 'USB tethering شناسایی نشد'
    } else {
      $homeStatus.Text = 'USB adapter not detected; check the cable and USB tethering switch.'
      $timeoutText = "No USB/RNDIS adapter was detected within 90 seconds.`r`n`r`n1) Keep the phone unlocked and try another data-capable cable.`r`n2) On Xiaomi/Redmi/POCO, open Settings > Portable hotspot.`r`n3) Turn on USB tethering.`r`n4) If the switch is unavailable, check the cable and USB connection."
      $timeoutTitle = 'USB tethering not detected'
    }
    $homeStatus.ForeColor = [Drawing.Color]::DarkOrange
    AddLog '90-second wait for a USB/RNDIS adapter timed out.'
    [Windows.Forms.MessageBox]::Show($timeoutText,$timeoutTitle,[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Warning) | Out-Null
  } elseif(($script:connectionWaitElapsed % 30) -eq 0) {
    AddLog "Still waiting for Xiaomi USB/RNDIS adapter ($($script:connectionWaitElapsed)s/90s)."
  }
})

function Get-ActiveRouteBackup {
 $dir = Join-Path $env:LOCALAPPDATA "USB Internet Pro Plus\Backups"
 if(-not (Test-Path -LiteralPath $dir)) { return $null }
 $files = @(Get-ChildItem -LiteralPath $dir -Filter 'RouteBackup-*.json' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
 foreach($file in $files) {
  try {
   $obj = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
   if(-not $obj.RestoredAt) { return $file.FullName }
  } catch { }
 }
 return $null
}
function Invoke-RouteHelper([string]$Mode,[int]$IfIndex,[string]$BackupFile) {
 $helper = Join-Path $PSScriptRoot 'Route-Manager.ps1'
 if(-not (Test-Path -LiteralPath $helper)) { throw 'Route-Manager.ps1 is missing from the application folder.' }
 $resultFile = Join-Path $env:LOCALAPPDATA ("USB Internet Pro Plus\route-result-{0}.txt" -f ([guid]::NewGuid().ToString('N')))
 $helperArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$helper`" -Mode $Mode -InterfaceIndex $IfIndex -BackupFile `"$BackupFile`" -ResultFile `"$resultFile`""
 $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
 $isElevated = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
 if($isElevated) {
  $process = Start-Process -FilePath 'powershell.exe' -ArgumentList $helperArgs -Wait -PassThru -ErrorAction Stop
 } else {
  $process = Start-Process -FilePath 'powershell.exe' -ArgumentList $helperArgs -Verb RunAs -Wait -PassThru -ErrorAction Stop
 }
 if(-not (Test-Path -LiteralPath $resultFile)) { throw "Elevated route operation returned exit code $($process.ExitCode) without a result. UAC may have been cancelled." }
 $result = Get-Content -LiteralPath $resultFile -Raw
 Remove-Item -LiteralPath $resultFile -Force -ErrorAction SilentlyContinue
 if($result -match '^ERROR\|') { throw ($result -replace '^ERROR\|','').Trim() }
 if($process.ExitCode -ne 0 -or $result -notmatch '^SUCCESS\|') { throw "Route operation failed: $result" }
 return ($result -replace '^SUCCESS\|','').Trim()
}
$script:failoverState = 'USB'
$script:failoverBadCount = 0
$script:failoverGoodCount = 0
$script:failoverBusy = $false
$script:failoverNoBackupLogged = $false
function Update-AutoFailover {
 if(-not $autoFailover.Checked -or $script:failoverBusy) { return }
 $backupFile = Get-ActiveRouteBackup
 if(-not $backupFile) {
  $autoFailover.Checked = $false
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'برای Failover ابتدا مسیر USB را اعمال کنید تا نسخه پشتیبان ساخته شود.'} else {'Apply USB route preference first to create a route backup.'}
  return
 }
 $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
 if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  $autoFailover.Checked = $false
  [Windows.Forms.MessageBox]::Show($(if($script:uiLanguage -eq 'fa'){'برای Failover خودکار، برنامه را با گزینه Run as administrator اجرا کنید. پس از یک‌بار تأیید UAC، جابه‌جایی‌های بعدی در همان نشست بدون پنجره UAC انجام می‌شوند.'}else{'Automatic failover requires running the app as administrator. After the one-time UAC approval, route transitions in this session will not show another UAC prompt.'}), 'Automatic failover', [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
  return
 }
 $snapshot = $null
 try { $snapshot = Get-Content -LiteralPath $backupFile -Raw | ConvertFrom-Json } catch { return }
 $usbIndex = [int]$snapshot.SelectedInterfaceIndex
 # A backup route is optional. If no Wi-Fi/Ethernet route exists, keep USB-only operation
 # working and wait; if one appears later, failover becomes available without reconfiguring USB.
 $alternateRoutes = @()
 foreach($route in @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)) {
  $idx = [int]$route.InterfaceIndex
  if($idx -eq $usbIndex) { continue }
  $altAdapter = Get-NetAdapter -InterfaceIndex $idx -ErrorAction SilentlyContinue | Select-Object -First 1
  if($altAdapter -and $altAdapter.Status -eq 'Up') { $alternateRoutes += $route }
 }
 $hasAlternateRoute = ($alternateRoutes.Count -gt 0)
 if(-not $hasAlternateRoute) {
  $script:failoverBadCount = 0
  $script:failoverNoBackupLogged = $true
  if($script:failoverState -eq 'USB') {
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'حالت USB مستقل فعال است؛ Wi-Fi/Ethernet پشتیبان متصل نیست. اینترنت USB بدون نیاز به Wi-Fi کار می‌کند؛ با اتصال شبکه پشتیبان، جابه‌جایی خودکار در دسترس می‌شود.'} else {'USB-only mode: no Wi-Fi/Ethernet backup route is connected. USB Internet continues to work; automatic failover becomes available when a backup route appears.'}
   return
  }
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'شبکه پشتیبان فعلاً در دسترس نیست؛ پایش USB برای بازگشت ادامه دارد.'} else {'Backup network is currently unavailable; USB recovery monitoring continues.'}
 } else {
  if($script:failoverNoBackupLogged) { AddLog 'An alternate IPv4 default route is now available; automatic failover can use it.' }
  $script:failoverNoBackupLogged = $false
 }
 $adapter = Get-NetAdapter -InterfaceIndex $usbIndex -ErrorAction SilentlyContinue | Select-Object -First 1
 $sourceIP = $null
 if($adapter -and $adapter.Status -eq 'Up') { $sourceIP = Get-AdapterIPv4 $adapter }
 $healthy = $false
 if($sourceIP) {
  $healthy = Test-TcpFromAdapter -SourceIP $sourceIP -Target '1.1.1.1' -Port 443 -TimeoutMs 2200
  if(-not $healthy) { $healthy = Test-TcpFromAdapter -SourceIP $sourceIP -Target '8.8.8.8' -Port 443 -TimeoutMs 2200 }
 }
 if($script:failoverState -eq 'USB') {
  if($healthy) { $script:failoverBadCount = 0; return }
  $script:failoverBadCount++
  if($script:failoverBadCount -lt 3) { return }
  $script:failoverBusy = $true
  try {
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'اینترنت USB سه بار ناموفق بود؛ انتقال به مسیر پشتیبان...'} else {'USB Internet failed three consecutive probes; switching to backup route...'}
   $result = Invoke-RouteHelper -Mode Failover -IfIndex $usbIndex -BackupFile $backupFile
   $script:failoverState = 'Backup'; $script:failoverBadCount = 0; $script:failoverGoodCount = 0
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'مسیر پشتیبان فعال شد؛ پایش USB برای بازگشت خودکار ادامه دارد.'} else {'Backup route active; monitoring USB for automatic failback.'}
   AddLog "Automatic failover completed: $result"
  } catch { $script:failoverBadCount = 0; $routeStatus.Text = "Failover failed: $($_.Exception.Message)"; AddLog "Automatic failover failed: $($_.Exception.Message)" }
  finally { $script:failoverBusy = $false }
 } else {
  if(-not $healthy) { $script:failoverGoodCount = 0; return }
  $script:failoverGoodCount++
  if($script:failoverGoodCount -lt 3) { return }
  $script:failoverBusy = $true
  try {
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'اینترنت USB پایدار شد؛ بازگشت به مسیر USB...'} else {'USB Internet is healthy again; switching back to USB...'}
   $result = Invoke-RouteHelper -Mode Failback -IfIndex $usbIndex -BackupFile $backupFile
   $script:failoverState = 'USB'; $script:failoverGoodCount = 0; $script:failoverBadCount = 0
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'مسیر اینترنت به USB بازگشت.'} else {'Internet route returned to USB.'}
   AddLog "Automatic failback completed: $result"
  } catch { $script:failoverGoodCount = 0; $routeStatus.Text = "Failback failed: $($_.Exception.Message)"; AddLog "Automatic failback failed: $($_.Exception.Message)" }
  finally { $script:failoverBusy = $false }
 }
}
$autoFailover.Add_CheckedChanged({
 if($autoFailover.Checked) {
  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if(-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
   $autoFailover.Checked = $false
   [Windows.Forms.MessageBox]::Show($(if($script:uiLanguage -eq 'fa'){'برای فعال‌کردن Failover خودکار، برنامه را با Run as administrator اجرا کنید. این کار یک‌بار تأیید UAC می‌خواهد.'}else{'To enable automatic failover, restart the app using Run as administrator. This requires one UAC approval.'}), 'Automatic failover', [Windows.Forms.MessageBoxButtons]::OK, [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
   return
  }
  $script:failoverState = 'USB'
  try {
   $active = Get-ActiveRouteBackup
   if($active) {
    $snap = Get-Content -LiteralPath $active -Raw | ConvertFrom-Json
    $usbIf = Get-NetIPInterface -InterfaceIndex ([int]$snap.SelectedInterfaceIndex) -AddressFamily IPv4 -ErrorAction SilentlyContinue | Select-Object -First 1
    if($usbIf -and [int]$usbIf.InterfaceMetric -ge 9000) { $script:failoverState = 'Backup' }
   }
  } catch { }
  $script:failoverBadCount = 0; $script:failoverGoodCount = 0; $script:failoverNoBackupLogged = $false
  AddLog "Automatic USB failover enabled by user. Initial route state=$($script:failoverState). Three consecutive probes are required for each transition."
 } else {
  if($script:failoverState -eq 'Backup') {
   $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'پایش خودکار خاموش شد؛ مسیر پشتیبان فعال باقی ماند. برای بازگشت دستی از بازگردانی تنظیمات استفاده کنید.'} else {'Automatic monitoring stopped; backup route remains active. Use Restore to return manually.'}
  }
  AddLog 'Automatic USB failover disabled by user. Current route is left unchanged.'
 }
})
$failoverTimer = New-Object Windows.Forms.Timer
$failoverTimer.Interval = 5000
$failoverTimer.Add_Tick({ Update-AutoFailover; Apply-UiLanguage })
$failoverTimer.Start()
$routeApply.Add_Click({
 $a = SelectedAdapter
 if(-not $a) {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'ابتدا آداپتور USB را از فهرست ابزارهای بیشتر انتخاب کنید.'} else {'Select a USB adapter under More tools first.'}
  return
 }
 $activeBackup = Get-ActiveRouteBackup
 if($activeBackup) {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'یک تغییر قبلی هنوز بازیابی نشده است؛ ابتدا تنظیمات قبلی را بازگردانید.'} else {'An earlier route change is still active. Restore it before applying another change.'}
  AddLog "Route change blocked because an unrestored backup exists: $activeBackup"
  return
 }
 $cfg = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue
 if(-not $cfg -or -not $cfg.IPv4DefaultGateway) {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'برای این آداپتور Gateway پیش‌فرض IPv4 وجود ندارد؛ ابتدا USB tethering را فعال و دریافت IP را بررسی کنید.'} else {'No IPv4 default gateway exists on this adapter. Enable USB tethering and verify DHCP first.'}
  return
 }
 $warning = if($script:uiLanguage -eq 'fa') {"آیا می‌خواهید '$($a.Name)' مسیر ترجیحی اینترنت IPv4 ویندوز شود؟`r`n`r`nMetric تمام رابط‌هایی که مسیر پیش‌فرض دارند ذخیره می‌شود. برای تغییر، UAC نمایش داده خواهد شد. IP و DNS تغییر نمی‌کنند."} else {"Make '$($a.Name)' the preferred IPv4 Internet route?`r`n`r`nMetrics for interfaces with default routes will be backed up. Windows UAC will appear. IP and DNS settings will not be changed."}
 $confirm = [Windows.Forms.MessageBox]::Show($warning, $(if($script:uiLanguage -eq 'fa'){'تأیید تغییر مسیر اینترنت'}else{'Confirm Internet route change'}), [Windows.Forms.MessageBoxButtons]::YesNo, [Windows.Forms.MessageBoxIcon]::Warning)
 if($confirm -ne [Windows.Forms.DialogResult]::Yes) { AddLog 'User cancelled IPv4 route preference change.'; return }
 try {
  $backupDir = Join-Path $env:LOCALAPPDATA 'USB Internet Pro Plus\Backups'
  New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
  $backupFile = Join-Path $backupDir ("RouteBackup-{0}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'در حال درخواست دسترسی مدیر و تغییر مسیر...'} else {'Requesting administrator permission and applying route preference...'}
  $result = Invoke-RouteHelper -Mode Apply -IfIndex ([int]$a.ifIndex) -BackupFile $backupFile
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'مسیر USB ترجیحی شد. نسخه پشتیبان ذخیره شد؛ برای بازگشت از دکمه بازگردانی استفاده کنید.'} else {'USB is now the preferred route. A backup was saved; use Restore to revert.'}
  $routeBackupInfo.Text = "Backup: $backupFile"
  AddLog $result
  AddLog "IPv4 route metrics backed up to $backupFile"
 } catch {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {"تغییر مسیر انجام نشد: $($_.Exception.Message)"} else {"Route change failed: $($_.Exception.Message)"}
  AddLog "Route apply failed: $($_.Exception.Message)"
 }
})
$routeRestore.Add_Click({
 $backupFile = Get-ActiveRouteBackup
 if(-not $backupFile) {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'نسخه پشتیبان فعال برای بازگردانی پیدا نشد.'} else {'No active route backup was found to restore.'}
  return
 }
 $confirm = [Windows.Forms.MessageBox]::Show($(if($script:uiLanguage -eq 'fa'){"تنظیمات Metric رابط‌های شبکه از نسخه پشتیبان زیر بازگردانی شود؟`r`n$backupFile"}else{"Restore network interface metrics from this backup?`r`n$backupFile"}), $(if($script:uiLanguage -eq 'fa'){'تأیید بازگردانی'}else{'Confirm restore'}), [Windows.Forms.MessageBoxButtons]::YesNo, [Windows.Forms.MessageBoxIcon]::Question)
 if($confirm -ne [Windows.Forms.DialogResult]::Yes) { return }
 try {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'در حال بازگردانی تنظیمات قبلی...'} else {'Restoring previous network settings...'}
  $result = Invoke-RouteHelper -Mode Restore -IfIndex -1 -BackupFile $backupFile
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {'تنظیمات قبلی Metric با موفقیت بازگردانی شد.'} else {'Previous interface metrics were restored successfully.'}
  $routeBackupInfo.Text = "Restored backup: $backupFile"
  AddLog $result
 } catch {
  $routeStatus.Text = if($script:uiLanguage -eq 'fa') {"بازگردانی انجام نشد: $($_.Exception.Message)"} else {"Restore failed: $($_.Exception.Message)"}
  AddLog "Route restore failed: $($_.Exception.Message)"
 }
})

$homeConnect.Add_Click({
  $a = SelectedAdapter
  if(!$a) {
    $tabs.SelectedTab = $homePage
    $script:connectionWaitElapsed = 0
    $script:connectionWaitMode = 'manual'
    $script:connectionWaitTimer.Stop()
    $phone = Get-ConnectedAndroidInfo
    $phoneText = if($phone) {
      $n = $phone.Name
      if($phone.Manufacturer) { "$($phone.Manufacturer) — $n" } else { $n }
    } else {
      if($script:uiLanguage -eq 'fa') {'گوشی در Windows PnP شناسایی نشد.'} else {'Phone not identified by Windows PnP.'}
    }
    if($script:uiLanguage -eq 'fa') {
      $homeStatus.Text = 'در انتظار روشن‌شدن USB tethering در گوشی...'
      $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
      $wizardText = "دستگاه شناسایی‌شده: $phoneText`r`n`r`nبرای Xiaomi / Redmi / POCO:`r`n۱) گوشی را با کابل USB دارای قابلیت انتقال داده وصل و قفل آن را باز کنید.`r`n۲) در گوشی وارد Settings شوید.`r`n۳) Portable hotspot را باز کنید (در بعضی نسخه‌ها: Connection & sharing > Portable hotspot).`r`n۴) کلید USB tethering را روشن کنید.`r`n`r`nنکته: در گوشی‌های شیائومی معمولاً پنجره تأیید جداگانه‌ای ظاهر نمی‌شود؛ باید کلید USB tethering را در تنظیمات روشن کنید.`r`n`r`nپس از بستن این پیام، برنامه تا ۹۰ ثانیه هر ۲ ثانیه آداپتور USB را بررسی می‌کند. پس از شناسایی، تست اینترنت خودکار اجرا می‌شود و تأیید اضافی لازم نیست."
      $wizardTitle = 'راهنمای اتصال اینترنت USB شیائومی'
    } else {
      $homeStatus.Text = 'Waiting for USB tethering to be enabled on the phone...'
      $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
      $wizardText = "Detected device: $phoneText`r`n`r`nFor Xiaomi / Redmi / POCO:`r`n1) Connect the phone with a data-capable USB cable and unlock it.`r`n2) Open Settings on the phone.`r`n3) Open Portable hotspot (on some versions: Connection & sharing > Portable hotspot).`r`n4) Turn on USB tethering.`r`n`r`nNote: Xiaomi phones normally do not show a separate confirmation popup. You need to turn on the USB tethering switch in Settings.`r`n`r`nAfter you close this message, the app checks for the USB adapter every 2 seconds for up to 90 seconds. Internet testing starts automatically when the adapter appears; no extra confirmation is required."
      $wizardTitle = 'Xiaomi USB tethering guide'
    }
    [Windows.Forms.MessageBox]::Show($wizardText,$wizardTitle,[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Information) | Out-Null
    AddLog "USB tethering guide displayed. Detected phone: $phoneText. Waiting for RNDIS."
    $script:connectionWaitTimer.Start()
    return
  }
  AddLog 'Starting USB connection test from the home page; no repair confirmation is requested.'
  $test.PerformClick()
  $homeStatus.Text = $state.Text
  if($state.Text -match 'تأیید شدند|برقرار است|verified|connected') { $homeStatus.ForeColor = [Drawing.Color]::ForestGreen }
  elseif($state.Text -match 'مشکل|ناموفق|تأیید نشد|برقرار نشد|failed|not verified') { $homeStatus.ForeColor = [Drawing.Color]::DarkOrange }
  else { $homeStatus.ForeColor = [Drawing.Color]::FromArgb(37,99,235) }
})
$homeFiles.Add_Click({ $browse.PerformClick() })
$homeHelp.Add_Click({ $guide.PerformClick() })

$browse.Add_Click({
 AddLog "باز کردن بخش This PC برای دسترسی به گوشی از طریق MTP."
 [Windows.Forms.MessageBox]::Show(
 "برای انتقال فایل:`r`n۱) گوشی را با کابل وصل و قفل صفحه را باز کنید.`r`n۲) اعلان USB گوشی را باز کنید و «File Transfer / MTP» را انتخاب کنید.`r`n۳) در پنجره This PC، نام گوشی را باز کنید و وارد Internal shared storage شوید.`r`n۴) فایل‌ها را با Copy/Paste یا Drag & Drop جابه‌جا کنید.`r`n`r`nاگر گوشی دیده نمی‌شود، کابل دیگری امتحان کنید و گوشی را باز نگه دارید.",
 "راهنمای دسترسی به حافظه گوشی",
 [Windows.Forms.MessageBoxButtons]::OK,
 [Windows.Forms.MessageBoxIcon]::Information) | Out-Null
 Start-Process explorer.exe "shell:MyComputerFolder"
})
$save.Add_Click({
 $dlg=New-Object Windows.Forms.SaveFileDialog; $dlg.Filter="Text report (*.txt)|*.txt"; $dlg.FileName="USB-Internet-Report.txt"
 if($dlg.ShowDialog() -eq "OK"){[IO.File]::WriteAllText($dlg.FileName,$script:report,[Text.Encoding]::UTF8); [Windows.Forms.MessageBox]::Show("گزارش ذخیره شد.") | Out-Null}
})
# English is the default UI language. Persian remains selectable at runtime.
$script:uiLanguage = 'en'
$script:faToEn = @{
'مدیریت مسیر اینترنت'='Internet routing';
'مدیریت مسیر اصلی اینترنت'='Manage primary Internet route';
'آداپتور USB را به‌عنوان مسیر ترجیحی IPv4 انتخاب کنید. پیش از تغییر، Metric مسیرهای پیش‌فرض پشتیبان‌گیری می‌شود.'='Set the USB adapter as the preferred IPv4 route. Default-route metrics are backed up before changes.';
'وضعیت: هنوز تغییری در مسیر اینترنت اعمال نشده است.'='Status: no Internet route changes have been applied.';
'قرار دادن USB به‌عنوان مسیر اصلی'='Prefer USB as primary route';
'بازگردانی تنظیمات قبلی'='Restore previous settings';
'فعال‌سازی جابه‌جایی خودکار USB و Wi-Fi/Ethernet (اختیاری)'='Enable optional automatic USB and Wi-Fi/Ethernet failover';
'این قابلیت اختیاری است. اگر Wi-Fi یا Ethernet ندارید، USB به‌تنهایی کار می‌کند و برنامه در حالت USB-only باقی می‌ماند؛ با اتصال مسیر پشتیبان، Failover خودکار قابل استفاده می‌شود. برای تغییر مسیر، برنامه باید با دسترسی مدیر اجرا شود.'='This feature is optional. If you do not have Wi-Fi or Ethernet, USB works on its own and the app stays in USB-only mode. Automatic failover becomes available when a backup route is connected. Administrator mode is required for route changes.';
'هشدار: این عملیات تنظیمات مسیریابی IPv4 ویندوز را تغییر می‌دهد و برای اجرا UAC لازم است. فقط مسیرهای پیش‌فرض و Metric رابط‌ها تغییر می‌کنند؛ آدرس IP و DNS دست‌کاری نمی‌شوند. در صورت قطع اینترنت، تنظیمات قبلی را بازگردانید.'='Warning: This changes Windows IPv4 routing metrics and requires UAC. Only default-route interface metrics are changed; IP and DNS are untouched. Restore previous settings if connectivity is lost.';
'نسخه پشتیبان در پوشه محلی برنامه ذخیره می‌شود.'='A backup is stored in the application local-data folder.';
'مدیریت اینترنت USB و دسترسی به فایل‌های گوشی اندروید'='USB tethering management and Android phone file access';
'دسترسی مدیر فعال است'='Administrator privileges are active';
'اجرای عادی فعال است؛ فقط هنگام تعمیر شبکه تأیید UAC درخواست می‌شود.'='Running normally; UAC is requested only for network repair.';
'بخش اول: اتصال اینترنت گوشی'='1. Phone Internet';
'بازخوانی'='Refresh';
'تعمیر خودکار IP و DNS'='Automatic IP and DNS repair';
'تشخیص و تعمیر خودکار'='Auto Diagnose & Repair';
'تست اینترنت و DNS'='Test Internet and DNS';
'تشخیص علت اتصال'='Diagnose connection';
'پایش و تعمیر خودکار اتصال USB (فقط تا زمان بازبودن برنامه)'='Monitor and automatically repair USB connection (while the app is open only)';
'پایش خودکار خاموش است.'='Automatic monitoring is off.';
'اطلاعات سیستم'='System information';
'راهنمای عیب‌یابی'='Troubleshooting guide';
'آماده'='Ready';
'نمای کلی اتصال'='Connection overview';
'آداپتور: شناسایی نشده'='Adapter: not detected';
'اینترنت: نامشخص'='Internet: unknown';
'گوشی: بررسی نشده'='Phone: not checked';
'بخش دوم: حافظه و انتقال فایل گوشی'='2. Phone storage and file transfer';
'گوشی را باز (Unlock) کنید و در اعلان USB، گزینه «انتقال فایل / File Transfer (MTP)» را انتخاب کنید.'='Unlock your phone and select File Transfer (MTP) in the USB notification.';
'باز کردن حافظه گوشی و مدیریت فایل‌ها'='Open phone storage and manage files';
'گزارش عملیات'='Operation log';
'کپی گزارش'='Copy log';
'تنظیمات شبکه ویندوز'='Windows network settings';
'ذخیره گزارش'='Save report';
'درباره برنامه'='About';
'ابزارهای بیشتر'='More tools';
'خانه'='Home';
'مانیتور زنده'='Live monitor';
'کیفیت اتصال'='Connection quality';
'چند آداپتور'='Multiple adapters';
'به USB Internet Pro Plus خوش آمدید'='Welcome to USB Internet Pro Plus';
'گوشی را با کابل وصل کنید؛ وضعیت اتصال را بررسی و در صورت نیاز تعمیر کنید.'='Connect your phone by USB, check the connection, and repair it if needed.';
'برای شروع، گوشی را با کابل USB وصل کنید.'='Connect a phone with a USB cable to get started.';
'دستگاه: هنوز شناسایی نشده'='Device: not detected yet';
'شبکه: در انتظار بررسی'='Network: waiting for check';
'برای اینترنت، گزینه USB tethering را در گوشی روشن کنید.'='Enable USB tethering on your phone to share its internet.';
'بررسی و راه‌اندازی اینترنت'='Check and set up Internet';
'باز کردن حافظه گوشی'='Open phone storage';
'راهنمای اتصال'='Connection guide';
'نسخه رایگان | بدون اشتراک و کد فعال‌سازی | انتقال فایل با Windows Explorer و MTP'='Free edition | No subscription or activation | File transfer via Windows Explorer and MTP';
'نسخه رایگان | بدون اشتراک و فعال‌سازی | برای مدیریت فایل، گوشی باید روی MTP باشد.'='Free edition | No subscription or activation | Set the phone to MTP for file management.';
'سه قدم ساده برای اتصال'='Three simple connection steps';
'۱. گوشی را با کابل دیتادار وصل و قفل آن را باز کنید.'='1. Connect the phone with a data-capable cable and unlock it.';
'۲. در تنظیمات یا اعلان گوشی، USB tethering را روشن کنید.'='2. Enable USB tethering in the phone settings or notification.';
'۳. دکمه آبی بالا را بزنید تا اتصال بررسی شود.'='3. Select the blue button above to check the connection.';
'مانیتور زنده ترافیک USB'='Live USB traffic monitor';
'سرعت و حجم داده‌های دریافت و ارسال آداپتور انتخاب‌شده؛ نمونه‌برداری هر یک ثانیه'='Upload/download rates and totals for the selected adapter; sampled every second';
'دانلود: — MB/s'='Download: — MB/s';
'آپلود: — MB/s'='Upload: — MB/s';
'دریافت کل: —'='Total received: —';
'ارسال کل: —'='Total sent: —';
'نمودار سرعت در ۶۰ ثانیه اخیر (MB/s) | سبز: دریافت، آبی: ارسال'='Speed over the last 60 seconds (MB/s) | Green: download, blue: upload';
'پایش کیفیت اتصال USB'='USB connection quality';
'اندازه‌گیری تأخیر برقراری TCP/443 از IP آداپتور انتخاب‌شده؛ نمونه‌برداری هر ۵ ثانیه'='Measures TCP/443 connection time from the selected adapter IP; sampled every 5 seconds';
'تأخیر: — ms'='Latency: — ms';
'عدم موفقیت: — %'='Failed samples: — %';
'وضعیت: در انتظار نمونه‌برداری'='Status: waiting for samples';
'آداپتور: —'='Adapter: —';
'روند تأخیر TCP در ۶۰ نمونه اخیر (ms)'='TCP connection time over the last 60 samples (ms)';
'پاک‌کردن نمونه‌های نمودار'='Clear chart samples';
'پایش هم‌زمان آداپتورهای USB'='Simultaneous USB adapter monitoring';
'سرعت دریافت و ارسال هر آداپتور به‌صورت مستقل؛ نمونه‌برداری هر ۲ ثانیه'='Independent upload/download rates per adapter; sampled every 2 seconds';
'در انتظار نمونه‌برداری آداپتورها...'='Waiting for adapter samples...';
'آداپتور'='Adapter';
'وضعیت'='Status';
'دانلود MB/s'='Download MB/s';
'آپلود MB/s'='Upload MB/s';
'دریافت کل'='Total received';
'ارسال کل'='Total sent';
'مصرف امروز: در حال محاسبه...'='Today usage: calculating...';
'مدل گوشی شناسایی نشد'='Phone model: not identified';
'مدل گوشی توسط Windows PnP شناسایی نشد'='Phone model: not identified by Windows PnP';
'گوشی (Windows PnP): '='Phone (Windows PnP): ';
'هشدار قطع/وصل USB'='USB disconnect/reconnect alert';
'هشدار سقف مصرف روزانه (MB):'='Daily usage limit alert (MB):';
'گوشی/MTP: مشاهده شد'='Phone/MTP: detected';
'گوشی/MTP: مشاهده نشد'='Phone/MTP: not detected';
'نشانگر گوشی/MTP تقریبی است و ممکن است به‌دلیل درایور یا نام دستگاه، گوشی را تشخیص ندهد.'='The phone/MTP indicator is approximate and may miss devices depending on drivers or device names.';
'اطلاعات از شمارنده‌های مستقل Windows برای هر InterfaceIndex خوانده می‌شود. مصرف در زمان بسته‌بودن برنامه ثبت نمی‌شود.'='Counters are read independently for each Windows InterfaceIndex. Usage is not recorded while the app is closed.';
'این سنجه، زمان برقراری TCP به مقصد آزمایشی است و معادل RTT پینگ ICMP یا تضمین کیفیت همه وب‌سایت‌ها نیست.'='This measures TCP connection time to a test endpoint; it is not ICMP ping RTT and does not guarantee all websites will perform similarly.';
'برای مشاهده داده‌ها، گوشی را با USB tethering متصل و آداپتور USB را از فهرست ابزارهای بیشتر انتخاب کنید.'='Enable USB tethering and select a USB adapter under More tools to view data.';
'IPv4: —'='IPv4: —';
'Gateway: —'='Gateway: —';
'شبکه: متصل'='Network: connected';
'شبکه: قطع'='Network: disconnected';
'شبکه: خطا'='Network: error';
'شبکه: بدون IP/GW'='Network: no IP/gateway';
'تأخیر: ناموجود'='Latency: unavailable';
'تأخیر: Timeout'='Latency: timeout';
'وضعیت: سریع'='Status: fast';
'وضعیت: متوسط'='Status: moderate';
'وضعیت: کند'='Status: slow';
'آداپتور شبکه USB شناسایی شد؛ برای بررسی مسیر اینترنت دکمه آبی را بزنید.'='USB network adapter detected. Select the blue button to test its Internet route.';
'آداپتور پیدا شد؛ دریافت نشدن IP را بررسی می‌کنیم.'='Adapter detected; checking why it did not receive an IP address.';
'گوشی دیده شد، اما آداپتور USB فعال نیست.'='Phone detected, but the USB network adapter is not active.';
'آداپتور USB آدرس IPv4 معتبر ندارد.'='The USB adapter has no valid IPv4 address.';
'اینترنت و DNS از مسیر آداپتور USB تأیید شدند.'='Internet and DNS were verified through the USB adapter.';
'اینترنت از مسیر USB برقرار است؛ DNS آداپتور تأیید نشد.'='Internet works through USB, but adapter DNS was not verified.';
'DNS از مسیر USB پاسخ داد، اما اتصال HTTPS تأیید نشد.'='DNS responded through USB, but HTTPS connectivity was not verified.';
'اینترنت از مسیر USB تأیید نشد؛ گزارش را بررسی کنید.'='Internet through USB could not be verified; review the log.';
'وضعیت: آداپتور انتخاب نشده'='Status: no adapter selected';
'وضعیت: IPv4 معتبر موجود نیست'='Status: no valid IPv4 address';
'وضعیت: مقصد آزمایشی پاسخ نداد'='Status: test endpoint did not respond';
'نمونه‌های اخیر'='Recent samples';
'۶۰ ثانیه اخیر'='Last 60 seconds';
'آداپتور شبکه USB/RNDIS در دسترس نیست.'='No compatible USB/RNDIS network adapter is available.';
'هیچ آداپتور USB/RNDIS سازگاری شناسایی نشد.'='No compatible USB/RNDIS adapter was detected.';
'آداپتور USB پیدا شد.'='USB adapter detected.';
'آداپتور RNDIS پیدا نشد؛ برای اینترنت USB tethering را روشن کنید.'='No RNDIS adapter found; enable USB tethering on your phone.';
'تغییر وضعیت USB شناسایی شد؛ تعداد آداپتورهای سازگار: $($found.Count).'='USB adapter change detected; compatible adapters: $($found.Count).';
'اتصال شبکه USB قطع یا آداپتور حذف شد.'='USB network disconnected or adapter removed.';
'آداپتور شبکه USB دوباره شناسایی شد.'='USB network adapter detected again.';
'وضعیت اتصال USB'='USB connection status';
'Phone model: not identified'='مدل گوشی شناسایی نشد';
'Phone model: not identified by Windows PnP'='مدل گوشی توسط Windows PnP شناسایی نشد';
}
$script:enToFa = @{}
foreach($key in $script:faToEn.Keys) { $script:enToFa[$script:faToEn[$key]] = $key }
function Convert-UiText([string]$value) {
 if($script:uiLanguage -eq 'en') {
  if($script:faToEn.ContainsKey($value)) { return $script:faToEn[$value] }
  $v=$value
  $v=$v -replace '^آداپتور: (.+) \| IP مبدأ: (.+)$','Adapter: $1 | Source IP: $2' -replace '^آداپتور: (.+) \| آخرین نمونه: (.+)$','Adapter: $1 | Last sample: $2' -replace '^آداپتور: (.+)$','Adapter: $1' -replace '^دستگاه: (.+)$','Device: $1' -replace '^شبکه: (.+)$','Network: $1' -replace '^آداپتور شبکه USB: (.+)$','USB network adapter: $1' -replace '^USB: (.+)$','USB: $1'
  $v=$v -replace '^مصرف امروز: ','Today usage: ' -replace '^دانلود: ','Download: ' -replace '^آپلود: ','Upload: ' -replace '^دریافت کل: ','Total received: ' -replace '^ارسال کل: ','Total sent: '
  $v=$v -replace '^آداپتورهای شناسایی‌شده: (.+)$','Adapters detected: $1' -replace '^وضعیت: ','Status: ' -replace '^تأخیر TCP: ','TCP latency: ' -replace '^عدم موفقیت: ','Failed samples: ' -replace '^آداپتور: (.+) \| IP مبدأ: (.+)$','Adapter: $1 | Source IP: $2' -replace '^آداپتور: (.+) \| آخرین نمونه: (.+)$','Adapter: $1 | Last sample: $2'
  return $v
 }
 if($script:enToFa.ContainsKey($value)) { return $script:enToFa[$value] }
 $v=$value
 $v=$v -replace '^Adapter: (.+) \| Source IP: (.+)$','آداپتور: $1 | IP مبدأ: $2' -replace '^Adapter: (.+) \| Last sample: (.+)$','آداپتور: $1 | آخرین نمونه: $2' -replace '^Adapter: (.+)$','آداپتور: $1' -replace '^Device: (.+)$','دستگاه: $1' -replace '^Network: (.+)$','شبکه: $1' -replace '^USB network adapter: (.+)$','آداپتور شبکه USB: $1'
 $v=$v -replace '^Today usage: ','مصرف امروز: ' -replace '^Download: ','دانلود: ' -replace '^Upload: ','آپلود: ' -replace '^Total received: ','دریافت کل: ' -replace '^Total sent: ','ارسال کل: '
 $v=$v -replace '^Adapters detected: (.+)$','آداپتورهای شناسایی‌شده: $1' -replace '^Status: ','وضعیت: ' -replace '^TCP latency: ','تأخیر TCP: ' -replace '^Failed samples: ','عدم موفقیت: ' -replace '^Phone \(Windows PnP\): (.+)$','گوشی (Windows PnP): $1' -replace '^Adapter: (.+) \| Source IP: (.+)$','آداپتور: $1 | IP مبدأ: $2' -replace '^Adapter: (.+) \| Last sample: (.+)$','آداپتور: $1 | آخرین نمونه: $2'
 return $v
}
# Compact floating dashboard and Windows notification-area integration.
# The mini panel is a lightweight view over the existing live counters; it does not
# create a second network sampler or alter connection/repair behavior.
$script:allowRealExit = $false
$script:allowMiniClose = $false
$miniForm = New-Object Windows.Forms.Form
$miniForm.Text = 'USB Internet Pro Plus'
$miniForm.Size = New-Object Drawing.Size(440,420)
$miniForm.MinimumSize = New-Object Drawing.Size(440,420)
$miniForm.MaximumSize = New-Object Drawing.Size(440,420)
$miniForm.FormBorderStyle = [Windows.Forms.FormBorderStyle]::FixedSingle
$miniForm.MaximizeBox = $false
$miniForm.MinimizeBox = $false
$miniForm.ShowInTaskbar = $false
$miniForm.TopMost = $true
$miniForm.StartPosition = [Windows.Forms.FormStartPosition]::Manual
$miniForm.BackColor = [Drawing.Color]::FromArgb(245,248,252)
$miniForm.RightToLeft = $form.RightToLeft
$miniForm.RightToLeftLayout = $form.RightToLeftLayout
$miniHeader = New-Object Windows.Forms.Panel
$miniHeader.Location = New-Object Drawing.Point(0,0)
$miniHeader.Size = New-Object Drawing.Size(440,43)
$miniHeader.BackColor = [Drawing.Color]::FromArgb(22,36,64)
$miniForm.Controls.Add($miniHeader)
$miniTitle = New-Object Windows.Forms.Label
$miniTitle.Text = 'USB INTERNET PRO PLUS'
$miniTitle.Location = New-Object Drawing.Point(13,8)
$miniTitle.Size = New-Object Drawing.Size(390,27)
$miniTitle.ForeColor = [Drawing.Color]::White
$miniTitle.Font = New-Object Drawing.Font('Segoe UI',10,[Drawing.FontStyle]::Bold)
$miniTitle.TextAlign = 'MiddleLeft'
$miniHeader.Controls.Add($miniTitle)
$miniStatus = New-Object Windows.Forms.Label
$miniStatus.Text = 'Status: checking...'
$miniStatus.Location = New-Object Drawing.Point(12,51)
$miniStatus.Size = New-Object Drawing.Size(394,25)
$miniStatus.Font = New-Object Drawing.Font('Segoe UI',10,[Drawing.FontStyle]::Bold)
$miniStatus.ForeColor = [Drawing.Color]::DarkOrange
$miniStatus.TextAlign = 'MiddleLeft'
$miniForm.Controls.Add($miniStatus)
$miniAdapter = New-Object Windows.Forms.Label
$miniAdapter.Text = 'USB adapter: —'
$miniAdapter.Location = New-Object Drawing.Point(12,78)
$miniAdapter.Size = New-Object Drawing.Size(394,22)
$miniAdapter.Font = New-Object Drawing.Font('Segoe UI',8)
$miniAdapter.ForeColor = [Drawing.Color]::FromArgb(71,85,105)
$miniAdapter.TextAlign = 'MiddleLeft'
$miniForm.Controls.Add($miniAdapter)
$miniTrafficPanel = New-Object Windows.Forms.Panel
$miniTrafficPanel.Location = New-Object Drawing.Point(10,104)
$miniTrafficPanel.Size = New-Object Drawing.Size(410,42)
$miniTrafficPanel.BackColor = [Drawing.Color]::White
$miniTrafficPanel.BorderStyle = [Windows.Forms.BorderStyle]::FixedSingle
$miniForm.Controls.Add($miniTrafficPanel)
$miniDownload = New-Object Windows.Forms.Label
$miniDownload.Text = 'Download: —'
$miniDownload.Location = New-Object Drawing.Point(8,5)
$miniDownload.Size = New-Object Drawing.Size(194,32)
$miniDownload.Font = New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)
$miniDownload.ForeColor = [Drawing.Color]::FromArgb(22,163,74)
$miniDownload.TextAlign = 'MiddleCenter'
$miniTrafficPanel.Controls.Add($miniDownload)
$miniUpload = New-Object Windows.Forms.Label
$miniUpload.Text = 'Upload: —'
$miniUpload.Location = New-Object Drawing.Point(208,5)
$miniUpload.Size = New-Object Drawing.Size(194,32)
$miniUpload.Font = New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)
$miniUpload.ForeColor = [Drawing.Color]::FromArgb(37,99,235)
$miniUpload.TextAlign = 'MiddleCenter'
$miniTrafficPanel.Controls.Add($miniUpload)
$miniGraph = New-Object Windows.Forms.Panel
$miniGraph.Location = New-Object Drawing.Point(10,152)
$miniGraph.Size = New-Object Drawing.Size(410,108)
$miniGraph.BackColor = [Drawing.Color]::White
$miniGraph.BorderStyle = [Windows.Forms.BorderStyle]::FixedSingle
$miniForm.Controls.Add($miniGraph)
$miniGraph.Add_Paint({
 param($sender,$e)
 $g=$e.Graphics
 $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
 $w=$sender.ClientSize.Width; $h=$sender.ClientSize.Height
 $gridPen=New-Object Drawing.Pen([Drawing.Color]::FromArgb(232,237,244),1)
 $rxPen=New-Object Drawing.Pen([Drawing.Color]::FromArgb(22,163,74),2)
 $txPen=New-Object Drawing.Pen([Drawing.Color]::FromArgb(37,99,235),2)
 $captionBrush=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(100,116,139))
 $captionFont=New-Object Drawing.Font('Segoe UI',7)
 $emptyFont=New-Object Drawing.Font('Segoe UI',8)
 try {
  for($i=1;$i -le 3;$i++){ $y=[single](($h-14)*$i/4+5); $g.DrawLine($gridPen,7,$y,$w-7,$y) }
  $g.DrawString('60s  •  Download / Upload', $captionFont, $captionBrush, 7, 3)
  $history=@($script:trafficHistory | Select-Object -Last 60)
  if($history.Count -ge 2) {
   $max=0.05
   foreach($sample in $history){$max=[Math]::Max($max,[Math]::Max([double]$sample.Rx,[double]$sample.Tx))}
   $plotTop=19.0; $plotBottom=$h-8.0; $plotHeight=[Math]::Max(10.0,$plotBottom-$plotTop)
   $rxPoints=New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
   $txPoints=New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
   for($i=0;$i -lt $history.Count;$i++) {
    $x=7.0+(($w-14.0)*$i/[Math]::Max(1,($history.Count-1)))
    $ry=$plotBottom-([Math]::Min($max,[double]$history[$i].Rx)/$max*$plotHeight)
    $ty=$plotBottom-([Math]::Min($max,[double]$history[$i].Tx)/$max*$plotHeight)
    $rxPoints.Add([Drawing.PointF]::new([single]$x,[single]$ry))
    $txPoints.Add([Drawing.PointF]::new([single]$x,[single]$ty))
   }
   if($rxPoints.Count -gt 1){$g.DrawLines($rxPen,$rxPoints.ToArray());$g.DrawLines($txPen,$txPoints.ToArray())}
  } else { $g.DrawString('Collecting traffic samples...', $emptyFont, $captionBrush, 7, 43) }
 } finally { $gridPen.Dispose();$rxPen.Dispose();$txPen.Dispose();$captionBrush.Dispose();$captionFont.Dispose();$emptyFont.Dispose() }
})
$miniQuality = New-Object Windows.Forms.Label
$miniQuality.Text = 'Connection quality: —'
$miniQuality.Location = New-Object Drawing.Point(12,265)
$miniQuality.Size = New-Object Drawing.Size(394,21)
$miniQuality.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
$miniQuality.ForeColor = [Drawing.Color]::FromArgb(71,85,105)
$miniForm.Controls.Add($miniQuality)
$miniHealing = New-Object Windows.Forms.Label
$miniHealing.Text = 'Auto-monitor: off'
$miniHealing.Location = New-Object Drawing.Point(12,287)
$miniHealing.Size = New-Object Drawing.Size(394,21)
$miniHealing.Font = New-Object Drawing.Font('Segoe UI',8)
$miniHealing.ForeColor = [Drawing.Color]::FromArgb(71,85,105)
$miniForm.Controls.Add($miniHealing)
$miniConnect = New-Object Windows.Forms.Button
$miniConnect.Text = 'Connect'
$miniConnect.Location = New-Object Drawing.Point(10,316)
$miniConnect.Size = New-Object Drawing.Size(124,34)
$miniConnect.BackColor = [Drawing.Color]::FromArgb(37,99,235)
$miniConnect.ForeColor = [Drawing.Color]::White
$miniConnect.FlatStyle = 'Flat'; $miniConnect.FlatAppearance.BorderSize = 0
$miniConnect.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
$miniForm.Controls.Add($miniConnect)
$miniRepair = New-Object Windows.Forms.Button
$miniRepair.Text = 'Repair'
$miniRepair.Location = New-Object Drawing.Point(148,316)
$miniRepair.Size = New-Object Drawing.Size(124,34)
$miniRepair.BackColor = [Drawing.Color]::FromArgb(22,163,74)
$miniRepair.ForeColor = [Drawing.Color]::White
$miniRepair.FlatStyle = 'Flat'; $miniRepair.FlatAppearance.BorderSize = 0
$miniRepair.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
$miniForm.Controls.Add($miniRepair)
$miniOpenMain = New-Object Windows.Forms.Button
$miniOpenMain.Text = 'Full app'
$miniOpenMain.Location = New-Object Drawing.Point(286,316)
$miniOpenMain.Size = New-Object Drawing.Size(124,34)
$miniOpenMain.BackColor = [Drawing.Color]::FromArgb(71,85,105)
$miniOpenMain.ForeColor = [Drawing.Color]::White
$miniOpenMain.FlatStyle = 'Flat'; $miniOpenMain.FlatAppearance.BorderSize = 0
$miniOpenMain.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
$miniForm.Controls.Add($miniOpenMain)
$miniHint = New-Object Windows.Forms.Label
$miniHint.Text = 'Live status • Close to hide'
$miniHint.Location = New-Object Drawing.Point(10,354)
$miniHint.Size = New-Object Drawing.Size(400,20)
$miniHint.Font = New-Object Drawing.Font('Segoe UI',7)
$miniHint.ForeColor = [Drawing.Color]::DimGray
$miniHint.TextAlign = 'MiddleCenter'
$miniForm.Controls.Add($miniHint)

function Update-MiniDashboard {
 if(!$miniForm -or $miniForm.IsDisposed){return}
 $miniStatus.Text = [string]$linkCard.Text
 $miniStatus.ForeColor = $linkCard.ForeColor
 $miniAdapter.Text = [string]$adapterCard.Text
 $miniDownload.Text = [string]$downloadSpeed.Text
 $miniUpload.Text = [string]$uploadSpeed.Text
 $miniQuality.Text = [string]$qualityLatency.Text
 if($selfHealToggle -and $selfHealToggle.Checked) {
  $miniHealing.Text = if($script:uiLanguage -eq 'fa'){'پایش خودکار: روشن | ' + [string]$selfHealStatus.Text}else{'Auto-monitor: ON | ' + [string]$selfHealStatus.Text}
  $miniHealing.ForeColor = [Drawing.Color]::FromArgb(22,101,52)
 } else {
  $miniHealing.Text = if($script:uiLanguage -eq 'fa'){'پایش خودکار: خاموش'}else{'Auto-monitor: OFF'}
  $miniHealing.ForeColor = [Drawing.Color]::FromArgb(100,116,139)
 }
 $miniGraph.Invalidate()
 # Notify only on a real link-state transition; do not probe the network again here.
 $linkState = if($linkCard.ForeColor.ToArgb() -eq [Drawing.Color]::ForestGreen.ToArgb()){'ready'} elseif($linkCard.ForeColor.ToArgb() -eq [Drawing.Color]::Firebrick.ToArgb()){'down'}else{'attention'}
 if($script:miniLastLinkState -and $script:miniLastLinkState -ne $linkState -and $script:trayIcon) {
  $script:trayIcon.BalloonTipTitle = 'USB Internet Pro Plus'
  if($script:uiLanguage -eq 'fa') {
   $script:trayIcon.BalloonTipText = switch($linkState){'ready'{'پیوند شبکه USB برقرار شد.'} 'down'{'اتصال شبکه USB قطع شد.'} default{'وضعیت شبکه USB نیاز به بررسی دارد.'}}
  } else {
   $script:trayIcon.BalloonTipText = switch($linkState){'ready'{'USB network link is ready.'} 'down'{'USB network link disconnected.'} default{'USB network needs attention.'}}
  }
  $script:trayIcon.ShowBalloonTip(2500)
 }
 $script:miniLastLinkState=$linkState
 $miniForm.RightToLeft = $form.RightToLeft
 $miniForm.RightToLeftLayout = $form.RightToLeftLayout
}
function Show-MiniDashboard {
 UpdateDashboard
 Update-MiniDashboard
 $area = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
 $miniForm.Location = New-Object Drawing.Point([Math]::Max($area.Left,$area.Right-$miniForm.Width-12),[Math]::Max($area.Top,$area.Bottom-$miniForm.Height-12))
 if(!$miniForm.Visible){$miniForm.Show()}
 $miniForm.TopMost = $true
 $miniForm.BringToFront()
}
$miniConnect.Add_Click({ $homeConnect.PerformClick() })
$miniRepair.Add_Click({ $fix.PerformClick() })
$miniOpenMain.Add_Click({
 $miniForm.Hide()
 $form.Show(); $form.WindowState = [Windows.Forms.FormWindowState]::Normal
 $form.ShowInTaskbar = $true; $form.Activate()
})
$miniForm.Add_FormClosing({
 param($sender,$e)
 if(-not $script:allowMiniClose){$e.Cancel=$true;$miniForm.Hide()}
})
$miniTimer = New-Object Windows.Forms.Timer
$miniTimer.Interval = 1000
$miniTimer.Add_Tick({ if($miniForm.Visible){Update-MiniDashboard} })
$miniTimer.Start()

$trayMenu = New-Object Windows.Forms.ContextMenuStrip
$trayMiniItem = New-Object Windows.Forms.ToolStripMenuItem
$trayOpenItem = New-Object Windows.Forms.ToolStripMenuItem
$trayConnectItem = New-Object Windows.Forms.ToolStripMenuItem
$trayMonitorItem = New-Object Windows.Forms.ToolStripMenuItem
$traySeparator = New-Object Windows.Forms.ToolStripSeparator
$trayExitItem = New-Object Windows.Forms.ToolStripMenuItem
[void]$trayMenu.Items.Add($trayMiniItem)
[void]$trayMenu.Items.Add($trayOpenItem)
[void]$trayMenu.Items.Add($trayConnectItem)
[void]$trayMenu.Items.Add($trayMonitorItem)
[void]$trayMenu.Items.Add($traySeparator)
[void]$trayMenu.Items.Add($trayExitItem)
$script:trayIcon = New-Object Windows.Forms.NotifyIcon
$script:trayIcon.Icon = [Drawing.Icon]::ExtractAssociatedIcon((Join-Path $PSScriptRoot 'USB-Internet-Pro-Plus.ico'))
$script:trayIcon.Text = 'USB Internet Pro Plus'
$script:trayIcon.ContextMenuStrip = $trayMenu
$script:trayIcon.Visible = $true
$script:trayIcon.Add_DoubleClick({ Show-MiniDashboard })
$trayMiniItem.Add_Click({ Show-MiniDashboard })
$trayOpenItem.Add_Click({
 $miniForm.Hide()
 $form.Show()
 $form.WindowState = [Windows.Forms.FormWindowState]::Normal
 $form.ShowInTaskbar = $true
 $form.Activate()
})
$trayConnectItem.Add_Click({ $homeConnect.PerformClick() })
$trayMonitorItem.Add_Click({ $selfHealToggle.Checked = -not $selfHealToggle.Checked })
$trayExitItem.Add_Click({ $script:allowRealExit = $true; $form.Close() })
$trayIcon.Add_BalloonTipClicked({ Show-MiniDashboard })
$form.Add_Resize({
 if($form.WindowState -eq [Windows.Forms.FormWindowState]::Minimized) {
  $form.Hide(); $form.ShowInTaskbar = $false
  $script:trayIcon.BalloonTipTitle = 'USB Internet Pro Plus'
  $script:trayIcon.BalloonTipText = if($script:uiLanguage -eq 'fa'){'برنامه در کنار ساعت ویندوز فعال است. برای بازکردن، روی نماد دوبار کلیک کنید.'}else{'The app is running in the notification area. Double-click its icon to open.'}
  $script:trayIcon.ShowBalloonTip(2500)
 }
})

function Apply-UiLanguage {
 $script:uiLanguage = if($langCombo.SelectedIndex -eq 1){'fa'}else{'en'}
 $form.RightToLeft = if($script:uiLanguage -eq 'fa'){'Yes'}else{'No'}
 $form.RightToLeftLayout = ($script:uiLanguage -eq 'fa')
 $langLabel.Text = if($script:uiLanguage -eq 'fa'){'زبان'}else{'Language'}
 $form.Text = if($script:uiLanguage -eq 'fa'){"USB Internet Pro Plus | نسخه رایگان $appVersion"}else{"USB Internet Pro Plus | Free $appVersion"}
 $trayOpenItem.Text = if($script:uiLanguage -eq 'fa'){'بازکردن برنامه'}else{'Open application'}
 $trayConnectItem.Text = if($script:uiLanguage -eq 'fa'){'بررسی و راه‌اندازی اتصال'}else{'Check / connect'}
 $trayMonitorItem.Text = if($script:uiLanguage -eq 'fa'){'تغییر وضعیت پایش خودکار'}else{'Toggle auto-monitoring'}
 $trayExitItem.Text = if($script:uiLanguage -eq 'fa'){'خروج کامل'}else{'Exit'}
 $trayMiniItem.Text = if($script:uiLanguage -eq 'fa'){'نمایش پنل کوچک شناور'}else{'Show mini dashboard'}
 $miniTitle.Text = 'USB INTERNET PRO PLUS'
 $miniConnect.Text = if($script:uiLanguage -eq 'fa'){'اتصال'}else{'Connect'}
 $miniRepair.Text = if($script:uiLanguage -eq 'fa'){'تعمیر'}else{'Repair'}
 $miniOpenMain.Text = if($script:uiLanguage -eq 'fa'){'برنامه کامل'}else{'Full app'}
 $miniHint.Text = if($script:uiLanguage -eq 'fa'){'وضعیت زنده • بستن برای مخفی‌سازی'}else{'Live status • Close to hide'}

 $hs.Text = if($script:uiLanguage -eq 'fa'){'مدیریت اینترنت USB و دسترسی به فایل‌های گوشی اندروید'}else{'USB tethering management and Android phone file access'}
 $startupToggle.Text = if($script:uiLanguage -eq 'fa'){'اجرای خودکار همراه ورود به ویندوز (شروع مخفی کنار ساعت)'}else{'Start with Windows (launch hidden in the notification area)'}
 $monitorAtStartupToggle.Text = if($script:uiLanguage -eq 'fa'){'پس از اجرای خودکار ویندوز، پایش و تعمیر خودکار اتصال USB نیز فعال شود'}else{'Also enable USB monitoring and self-healing after automatic Windows startup'}
 $langLabel.TextAlign = if($script:uiLanguage -eq 'fa'){'MiddleRight'}else{'MiddleLeft'}
 $walk = New-Object 'System.Collections.Generic.Queue[System.Windows.Forms.Control]'
 foreach($c in $form.Controls){$walk.Enqueue($c)}
 while($walk.Count -gt 0) {
  $c=$walk.Dequeue()
  if($c -ne $langCombo -and $c -ne $langLabel -and $c -isnot [Windows.Forms.ComboBox]) {
   if($c.Text) { $c.Text = Convert-UiText ([string]$c.Text) }
   if($c -is [Windows.Forms.Label]) { $c.TextAlign = if($script:uiLanguage -eq 'fa'){'MiddleRight'}else{'MiddleLeft'} }
  }
  foreach($child in $c.Controls){$walk.Enqueue($child)}
 }
 if($multiGrid.Columns.Count -ge 7) {
  $headers = if($script:uiLanguage -eq 'en'){@('Adapter','Status','IPv4','Download MB/s','Upload MB/s','Total received','Total sent')}else{@('آداپتور','وضعیت','IPv4','دانلود MB/s','آپلود MB/s','دریافت کل','ارسال کل')}
  for($i=0;$i -lt 7;$i++){$multiGrid.Columns[$i].HeaderText=$headers[$i]}
 }
}
$langCombo.Add_SelectedIndexChanged({ Apply-UiLanguage })
$langCombo.SelectedIndex = 0
Apply-UiLanguage
if($startupToggle.Checked) { $null = Set-StartupRegistration $true } else { $null = Set-StartupRegistration $false }

AddLog "USB Internet Pro Plus نسخه رایگان $appVersion آماده است."; AddLog "نشانگر گوشی/MTP تقریبی است و ممکن است به‌دلیل درایور یا نام دستگاه، گوشی را تشخیص ندهد."
Load-TodayUsage
ScanAdapters
$script:lastAdapterSnapshot = (($script:adapters | Sort-Object ifIndex | ForEach-Object {"$($_.ifIndex):$($_.Name):$($_.Status)"}) -join '|')
$script:lastUsbPresence = ($script:adapters.Count -gt 0)
Update-MultiAdapterMonitor
$script:miniLastLinkState=$null
Update-MiniDashboard
$script:selfHealFailureCount=0
$script:selfHealRepairCount=0
$script:selfHealHealthyCycles=0
$script:selfHealLastRepair=$null
$script:selfHealLastHealthy=$null
$script:selfHealBusy=$false
$script:selfHealNoAdapterLogged=$false
$selfHealToggle.Add_CheckedChanged({
 $script:selfHealFailureCount=0
 $script:selfHealRepairCount=0
 $script:selfHealHealthyCycles=0
 $script:selfHealLastRepair=$null
 if($selfHealToggle.Checked) {
  AddLog 'Continuous USB monitoring and safe self-healing enabled by user. It runs only while this app remains open.'
  if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='پایش فعال شد؛ بررسی هر ۱۵ ثانیه انجام می‌شود.'}else{$selfHealStatus.Text='Monitoring enabled; checks run every 15 seconds.'}
  $selfHealTimer.Start()
 } else {
  $selfHealTimer.Stop()
  AddLog 'Continuous USB monitoring and self-healing disabled by user.'
  if($script:uiLanguage -eq 'fa'){$selfHealStatus.Text='پایش خودکار خاموش است.'}else{$selfHealStatus.Text='Automatic monitoring is off.'}
 }
})
$selfHealTimer = New-Object Windows.Forms.Timer
$selfHealTimer.Interval = 15000
$selfHealTimer.Add_Tick({Update-SelfHealingMonitor})
$dashboardTimer = New-Object Windows.Forms.Timer
$dashboardTimer.Interval = 4000
$dashboardTimer.Add_Tick({ Poll-UsbAdapterChanges; UpdateDashboard; Apply-UiLanguage })
$dashboardTimer.Start()
$trafficTimer = New-Object Windows.Forms.Timer
$trafficTimer.Interval = 1000
$trafficTimer.Add_Tick({ UpdateTrafficMonitor; Apply-UiLanguage })
$trafficTimer.Start()
$qualityTimer = New-Object Windows.Forms.Timer
$qualityTimer.Interval = 5000
$qualityTimer.Add_Tick({ if($tabs.SelectedTab -eq $qualityPage){ Update-ConnectionQuality }; Apply-UiLanguage })
$qualityTimer.Start()
$multiTimer = New-Object Windows.Forms.Timer
$multiTimer.Interval = 2000
$multiTimer.Add_Tick({ Update-MultiAdapterMonitor; Apply-UiLanguage })
$multiTimer.Start()
if($script:startHidden -and $monitorAtStartupToggle.Checked) { $selfHealToggle.Checked = $true }
$combo.Add_SelectedIndexChanged({ $script:qualityHistory.Clear(); $qualityCanvas.Invalidate() })
$form.Add_FormClosed({ $selfHealTimer.Stop(); $selfHealTimer.Dispose(); $failoverTimer.Stop(); $failoverTimer.Dispose(); $script:connectionWaitTimer.Stop(); $script:connectionWaitTimer.Dispose(); $dashboardTimer.Stop(); $dashboardTimer.Dispose(); $trafficTimer.Stop(); $trafficTimer.Dispose(); $qualityTimer.Stop(); $qualityTimer.Dispose(); $multiTimer.Stop(); $multiTimer.Dispose(); $miniTimer.Stop(); $miniTimer.Dispose(); $script:allowMiniClose=$true; if($miniForm -and -not $miniForm.IsDisposed){$miniForm.Close();$miniForm.Dispose()}; $script:trayIcon.Visible=$false; $script:trayIcon.Dispose(); $trayMenu.Dispose() })
$form.Add_FormClosing({
 param($sender,$e)
 if(-not $script:allowRealExit) {
  $e.Cancel = $true
  $form.Hide(); $form.ShowInTaskbar = $false
  $script:trayIcon.BalloonTipTitle = 'USB Internet Pro Plus'
  $script:trayIcon.BalloonTipText = if($script:uiLanguage -eq 'fa'){'برنامه بسته نشد و در کنار ساعت ویندوز به کار ادامه می‌دهد. برای خروج کامل از منوی نماد گزینه «خروج کامل» را انتخاب کنید.'}else{'The app is still running in the notification area. Choose Exit from the tray menu to quit completely.'}
  $script:trayIcon.ShowBalloonTip(3000)
  return
 }
 $activeBackup = Get-ActiveRouteBackup
 if($activeBackup) {
  $choice = [Windows.Forms.MessageBox]::Show($(if($script:uiLanguage -eq 'fa'){"نسخه پشتیبان تنظیمات مسیر هنوز فعال است.`r`n`r`nبله: پیش از خروج تنظیمات اولیه بازگردانی شود.`r`nخیر: مسیر فعلی حفظ شود و برنامه خارج شود.`r`nلغو: بازگشت به برنامه."}else{"A route backup is still active.`r`n`r`nYes: restore original route metrics before exit.`r`nNo: keep the current route and exit.`r`nCancel: return to the app."}), 'Route settings still active', [Windows.Forms.MessageBoxButtons]::YesNoCancel, [Windows.Forms.MessageBoxIcon]::Warning)
  if($choice -eq [Windows.Forms.DialogResult]::Cancel) { $e.Cancel = $true; return }
  if($choice -eq [Windows.Forms.DialogResult]::Yes) {
   try {
    $null = Invoke-RouteHelper -Mode Restore -IfIndex -1 -BackupFile $activeBackup
    AddLog 'Original route metrics restored during application shutdown.'
   } catch {
    [Windows.Forms.MessageBox]::Show("Restore failed. The application will remain open.`r`n$($_.Exception.Message)",'Restore failed',[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Error) | Out-Null
    $e.Cancel = $true
   }
  } else { AddLog 'Application closed while preserving the currently active route metrics and backup file.' }
 }
})
if($script:startHidden) {
 $form.Opacity = 0
 $form.Add_Shown({
  $form.Hide()
  $form.Opacity = 1
  $form.ShowInTaskbar = $false
  if($script:trayIcon) {
   $script:trayIcon.BalloonTipTitle = 'USB Internet Pro Plus'
   $script:trayIcon.BalloonTipText = if($script:uiLanguage -eq 'fa'){'برنامه همراه ویندوز اجرا شد و در کنار ساعت آماده است.'}else{'Started with Windows and is running in the notification area.'}
   $script:trayIcon.ShowBalloonTip(1800)
  }
 })
}
[Windows.Forms.Application]::Run($form)
