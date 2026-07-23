# ============================================
# USB Watcher Script
# Runs quietly in the background, listens for
# new drive (USB) arrivals via WMI, then triggers
# the copy batch script.
# ============================================

# --- CONFIG: change this if your batch script lives elsewhere ---
$BatchScript = "C:\Scripts\usb_autocopy.bat"
$LogFile = "C:\Scripts\watcher_log.txt"

# WMI query: fires when a new volume (drive letter) is added (EventType 2 = arrival)
$query = "SELECT * FROM Win32_VolumeChangeEvent WHERE EventType = 2"

Add-Content -Path $LogFile -Value "---- Watcher started: $(Get-Date) ----"

$watcher = New-Object System.Management.ManagementEventWatcher $query

while ($true) {
    try {
        $event = $watcher.WaitForNextEvent()
        $drive = $event.DriveName
        Add-Content -Path $LogFile -Value "$(Get-Date): Detected new drive $drive"
        Start-Sleep -Seconds 2   # give Windows a moment to finish mounting
        Start-Process -FilePath $BatchScript -WindowStyle Hidden
    } catch {
        Add-Content -Path $LogFile -Value "$(Get-Date): Error - $($_.Exception.Message)"
        Start-Sleep -Seconds 3
    }
}
