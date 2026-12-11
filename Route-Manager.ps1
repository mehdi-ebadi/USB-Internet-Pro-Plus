param(
 [Parameter(Mandatory=$true)][ValidateSet('Apply','Restore','Failover','Failback')][string]$Mode,
 [int]$InterfaceIndex = -1,
 [Parameter(Mandatory=$true)][string]$BackupFile,
 [Parameter(Mandatory=$true)][string]$ResultFile
)
$ErrorActionPreference = 'Stop'
function Test-IsAdmin {
 $id = [Security.Principal.WindowsIdentity]::GetCurrent()
 $p = New-Object Security.Principal.WindowsPrincipal($id)
 return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Restore-Metrics($snapshot) {
 $failures = @()
 foreach($row in @($snapshot.Interfaces)) {
  try {
   Get-NetIPInterface -InterfaceIndex ([int]$row.InterfaceIndex) -AddressFamily IPv4 -ErrorAction Stop | Out-Null
   if([bool]$row.AutomaticMetric) {
    Set-NetIPInterface -InterfaceIndex ([int]$row.InterfaceIndex) -AddressFamily IPv4 -AutomaticMetric Enabled -ErrorAction Stop
   } else {
    Set-NetIPInterface -InterfaceIndex ([int]$row.InterfaceIndex) -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric ([int]$row.InterfaceMetric) -ErrorAction Stop
   }
  } catch { $failures += "ifIndex $($row.InterfaceIndex): $($_.Exception.Message)" }
 }
 if($failures.Count -gt 0) { throw ('Some interface metrics could not be restored: ' + ($failures -join '; ')) }
}
function Set-TransitionMetrics($snapshot,[string]$transition,[string]$backupFile) {
 $usbIndex = [int]$snapshot.SelectedInterfaceIndex
 $current = @()
 $backupCandidates = @()
 if($transition -eq 'Failback') {
  $usb = Get-NetAdapter -InterfaceIndex $usbIndex -ErrorAction Stop | Select-Object -First 1
  if($usb.Status -ne 'Up') { throw 'USB adapter is not Up; failback was not started.' }
  $usbRoutes = @(Get-NetRoute -InterfaceIndex $usbIndex -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
  if($usbRoutes.Count -eq 0) { throw 'USB adapter has no IPv4 default route; failback was not started.' }
 }
 $liveDefaultRoutes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
 foreach($idx in @($liveDefaultRoutes | Select-Object -ExpandProperty InterfaceIndex -Unique)) {
  $idx = [int]$idx
  if($idx -eq $usbIndex) { continue }
  try {
   $adapter = Get-NetAdapter -InterfaceIndex $idx -ErrorAction Stop | Select-Object -First 1
   if($adapter.Status -eq 'Up') { $backupCandidates += $idx }
  } catch { }
 }
 if($transition -eq 'Failover' -and $backupCandidates.Count -eq 0) { throw 'No alternate Wi-Fi/Ethernet adapter with an active IPv4 default route is available. USB-only mode remains available.' }
 # A Wi-Fi/Ethernet adapter may be connected after the user applied the USB route.
 # Capture its current metric now, before changing anything, so failback/Restore can
 # return it to its actual pre-failover value.
 if($transition -eq 'Failover') {
  $knownIndexes = @($snapshot.Interfaces | ForEach-Object { [int]$_.InterfaceIndex })
  foreach($idx in $backupCandidates) {
   if($knownIndexes -contains [int]$idx) { continue }
   $netIf = Get-NetIPInterface -InterfaceIndex ([int]$idx) -AddressFamily IPv4 -ErrorAction Stop | Select-Object -First 1
   $snapshot.Interfaces += [pscustomobject]@{
    InterfaceIndex = [int]$netIf.InterfaceIndex
    InterfaceAlias = [string]$netIf.InterfaceAlias
    AutomaticMetric = [bool]$netIf.AutomaticMetric
    InterfaceMetric = [int]$netIf.InterfaceMetric
   }
  }
  $snapshot | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $backupFile -Encoding UTF8
 }
 foreach($row in @($snapshot.Interfaces)) {
  $idx = [int]$row.InterfaceIndex
  try {
   $netIf = Get-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -ErrorAction Stop | Select-Object -First 1
   $current += [pscustomobject]@{InterfaceIndex=$idx; AutomaticMetric=[bool]$netIf.AutomaticMetric; InterfaceMetric=[int]$netIf.InterfaceMetric}
  } catch {
   if($idx -eq $usbIndex -and $transition -eq 'Failover') { continue }
   throw "Could not read current metric for ifIndex ${idx}: $($_.Exception.Message)"
  }
 }
 try {
  foreach($row in @($snapshot.Interfaces)) {
   $idx = [int]$row.InterfaceIndex
   try { Get-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -ErrorAction Stop | Out-Null }
   catch { if($idx -eq $usbIndex -and $transition -eq 'Failover') { continue } else { throw } }
   if($idx -eq $usbIndex) {
    if($transition -eq 'Failover') {
     Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric 9000 -ErrorAction Stop
    } else {
     Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric 5 -ErrorAction Stop
    }
   } elseif($transition -eq 'Failover') {
    if([bool]$row.AutomaticMetric) {
     Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -AutomaticMetric Enabled -ErrorAction Stop
    } else {
     Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric ([int]$row.InterfaceMetric) -ErrorAction Stop
    }
   } else {
    Set-NetIPInterface -InterfaceIndex $idx -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric 9000 -ErrorAction Stop
   }
  }
  # Do not report a transition as successful merely because Set-NetIPInterface
  # returned without an error. Verify the effective default-route winner in the
  # live Windows routing table, and roll back if Windows did not honor the change.
  $verifiedRoutes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop)
  if($verifiedRoutes.Count -eq 0) { throw 'No IPv4 default route remains after the metric transition.' }
  $verifiedEffective = @()
  foreach($route in $verifiedRoutes) {
   $routeIf = Get-NetIPInterface -InterfaceIndex ([int]$route.InterfaceIndex) -AddressFamily IPv4 -ErrorAction Stop | Select-Object -First 1
   $verifiedEffective += [pscustomobject]@{
    InterfaceIndex = [int]$route.InterfaceIndex
    EffectiveMetric = ([int]$route.RouteMetric + [int]$routeIf.InterfaceMetric)
   }
  }
  $minimumEffective = ($verifiedEffective | Measure-Object -Property EffectiveMetric -Minimum).Minimum
  $winningIndexes = @($verifiedEffective | Where-Object { $_.EffectiveMetric -eq $minimumEffective } | Select-Object -ExpandProperty InterfaceIndex -Unique)
  if($transition -eq 'Failover') {
   $winnerIsBackup = (@($winningIndexes).Count -gt 0) -and (@($winningIndexes | Where-Object { $backupCandidates -notcontains [int]$_ }).Count -eq 0)
   if(-not $winnerIsBackup) { throw 'Windows did not unambiguously prefer an active backup interface after failover.' }
  } else {
   if(@($winningIndexes).Count -ne 1 -or $winningIndexes[0] -ne $usbIndex) { throw 'Windows did not unambiguously prefer the USB interface after failback.' }
  }
 } catch {
  $transitionError = $_.Exception.Message
  try { Restore-Metrics ([pscustomobject]@{Interfaces=@($current)}) } catch { $transitionError += ' | Rollback error: ' + $_.Exception.Message }
  throw "Route transition was rolled back: $transitionError"
 }
}
try {
 if(-not (Test-IsAdmin)) { throw 'Administrator privileges are required to change Windows interface metrics.' }
 if($Mode -eq 'Apply') {
  $adapter = Get-NetAdapter -InterfaceIndex $InterfaceIndex -ErrorAction Stop | Select-Object -First 1
  if($adapter.Status -ne 'Up') { throw 'The selected USB adapter is not Up.' }
  $selectedRoutes = @(Get-NetRoute -InterfaceIndex $InterfaceIndex -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
  if($selectedRoutes.Count -eq 0) { throw 'The selected USB adapter has no IPv4 default gateway. Enable USB tethering and wait for DHCP before switching routes.' }
  $allDefaultRoutes = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)
  $targetIndexes = @($allDefaultRoutes | Select-Object -ExpandProperty InterfaceIndex -Unique)
  if($targetIndexes -notcontains $InterfaceIndex) { throw 'The selected USB adapter is not present in the IPv4 default-route table.' }
  $interfaces = @()
  foreach($idx in $targetIndexes) {
   $netIf = Get-NetIPInterface -InterfaceIndex ([int]$idx) -AddressFamily IPv4 -ErrorAction Stop | Select-Object -First 1
   $interfaces += [pscustomobject]@{
    InterfaceIndex = [int]$netIf.InterfaceIndex
    InterfaceAlias = [string]$netIf.InterfaceAlias
    AutomaticMetric = [bool]$netIf.AutomaticMetric
    InterfaceMetric = [int]$netIf.InterfaceMetric
   }
  }
  $snapshot = [pscustomobject]@{
   SchemaVersion = 1
   CreatedAt = (Get-Date).ToString('o')
   SelectedInterfaceIndex = $InterfaceIndex
   SelectedAdapterName = [string]$adapter.Name
   Interfaces = @($interfaces)
   DefaultRoutes = @($allDefaultRoutes | ForEach-Object { [pscustomobject]@{InterfaceIndex=[int]$_.InterfaceIndex; NextHop=[string]$_.NextHop; RouteMetric=[int]$_.RouteMetric} })
   RestoredAt = $null
  }
  $backupDir = Split-Path -Parent $BackupFile
  New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
  $snapshot | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $BackupFile -Encoding UTF8
  try {
   foreach($idx in $targetIndexes) {
    $metric = if([int]$idx -eq $InterfaceIndex) { 5 } else { 9000 }
    Set-NetIPInterface -InterfaceIndex ([int]$idx) -AddressFamily IPv4 -AutomaticMetric Disabled -InterfaceMetric $metric -ErrorAction Stop
   }
  } catch {
   Restore-Metrics $snapshot
   $snapshot.RestoredAt = (Get-Date).ToString('o')
   $snapshot | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $BackupFile -Encoding UTF8
   throw
  }
  $checkRoutes = @(Get-NetRoute -InterfaceIndex $InterfaceIndex -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop)
  $effective = @()
  foreach($route in $checkRoutes) {
   $m = Get-NetIPInterface -InterfaceIndex $InterfaceIndex -AddressFamily IPv4 | Select-Object -First 1
   $effective += ([int]$route.RouteMetric + [int]$m.InterfaceMetric)
  }
  $minEffective = ($effective | Measure-Object -Minimum).Minimum
  $allRoutesAfter = @(Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop)
  $allEffective = @()
  foreach($route in $allRoutesAfter) {
   $ifMetric = Get-NetIPInterface -InterfaceIndex ([int]$route.InterfaceIndex) -AddressFamily IPv4 | Select-Object -First 1
   $allEffective += [pscustomobject]@{InterfaceIndex=[int]$route.InterfaceIndex; Effective=([int]$route.RouteMetric + [int]$ifMetric.InterfaceMetric)}
  }
  $best = ($allEffective | Measure-Object -Property Effective -Minimum).Minimum
  if(-not (@($allEffective | Where-Object {$_.InterfaceIndex -eq $InterfaceIndex -and $_.Effective -eq $best}).Count -gt 0)) {
   Restore-Metrics $snapshot
   $snapshot.RestoredAt = (Get-Date).ToString('o')
   $snapshot | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $BackupFile -Encoding UTF8
   throw 'Windows did not select the USB adapter as the lowest-metric IPv4 default route. Previous metrics were restored.'
  }
  "SUCCESS|USB default-route preference applied. Adapter=$($adapter.Name); InterfaceIndex=$InterfaceIndex; EffectiveMetric=$minEffective; Backup=$BackupFile" | Set-Content -LiteralPath $ResultFile -Encoding UTF8
 }
 else {
  if(-not (Test-Path -LiteralPath $BackupFile)) { throw 'The route backup file was not found.' }
  $snapshot = Get-Content -LiteralPath $BackupFile -Raw | ConvertFrom-Json
  if([int]$snapshot.SchemaVersion -ne 1 -or @($snapshot.Interfaces).Count -eq 0) { throw 'The route backup file is invalid or unsupported.' }
  if($Mode -eq 'Restore') {
   Restore-Metrics $snapshot
   $snapshot.RestoredAt = (Get-Date).ToString('o')
   $snapshot | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $BackupFile -Encoding UTF8
   "SUCCESS|Previous IPv4 interface metric settings restored from $BackupFile" | Set-Content -LiteralPath $ResultFile -Encoding UTF8
  } else {
   if($snapshot.RestoredAt) { throw 'The route backup has already been restored and is no longer active.' }
   Set-TransitionMetrics $snapshot $Mode $BackupFile
   "SUCCESS|$Mode applied using saved route metrics. USB ifIndex=$($snapshot.SelectedInterfaceIndex)" | Set-Content -LiteralPath $ResultFile -Encoding UTF8
  }
 }
} catch {
 "ERROR|$($_.Exception.Message)" | Set-Content -LiteralPath $ResultFile -Encoding UTF8
 exit 1
}
