# USB Auto-Copy

Automatically backs up any USB drive to your PC the moment it's plugged in — no manual steps, no double-clicking, nothing to remember. Plug in, walk away, files are copied.

## How It Works

```
Login
  │
  ▼
Task Scheduler starts usb_watcher.ps1 (runs silently in background)
  │
  ▼
USB drive plugged in
  │
  ▼
usb_watcher.ps1 detects it via a WMI volume-change event
  │
  ▼
usb_watcher.ps1 launches usb_autocopy.bat
  │
  ▼
usb_autocopy.bat copies the drive's contents into a timestamped folder
```

Two scripts, one scheduled task:

| File | Role |
|---|---|
| `usb_autocopy.bat` | Does the actual copying (via `robocopy`) into a timestamped backup folder |
| `usb_watcher.ps1` | Runs quietly in the background, listens for USB insert events, and triggers the batch script |
| Task Scheduler task | Starts `usb_watcher.ps1` automatically every time you log in |

## Stack

- **Batch (`.bat`)** — copy logic, using `robocopy` for the actual file transfer
- **PowerShell (`.ps1`)** — background event listener, using WMI (`Win32_VolumeChangeEvent`) to detect drive arrivals
- **Windows Task Scheduler** — auto-starts the listener at login, no manual intervention needed
- **WMIC** — used both for drive-type detection (is this actually removable/USB?) and for generating a reliable, locale-independent timestamp

No third-party dependencies — everything here is built into Windows.

## Setup

### 1. Create a folder for the scripts

```
mkdir C:\Scripts
```

Place `usb_autocopy.bat` and `usb_watcher.ps1` inside it.

### 2. Configure the destination (optional)

Open `usb_autocopy.bat` and change this line if you want backups saved somewhere other than the default:

```batch
set "DEST=C:\USB_Backup"
```

### 3. Test the copy script manually

Plug in a USB drive, then run:

```
C:\Scripts\usb_autocopy.bat
```

Check `C:\USB_Backup` for a new timestamped folder containing the drive's files, and `copy_log.txt` for a run record.

### 4. Test the watcher manually

```
powershell -ExecutionPolicy Bypass -File "C:\Scripts\usb_watcher.ps1"
```

Leave the window open, plug in a USB, and confirm it triggers the copy automatically (check `C:\USB_Backup` again).

### 5. Automate the watcher with Task Scheduler

1. Open Task Scheduler (`Win + R` → `taskschd.msc`)
2. **Create Task** → name it `USB Watcher`
3. **General tab**: select **"Run only when user is logged on"**
4. **Triggers tab** → New → "Begin the task": **At log on**
5. **Actions tab** → New → Program/script:
   ```
   powershell.exe
   ```
   Arguments:
   ```
   -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\Scripts\usb_watcher.ps1"
   ```
6. Save.

### 6. Test the full automation

Log off and log back in (or reboot) — don't open anything manually — then plug in a USB drive. Check `C:\USB_Backup` for a new folder.

## Usage

Once set up, there's nothing to do. Plug in a USB drive, and its contents will appear in `C:\USB_Backup\<DriveLetter>_<Timestamp>` within a few seconds.

Each run is logged to `C:\USB_Backup\copy_log.txt`.

## Notes & Limitations

- Only scans drive letters D–P; drives outside that range won't be picked up.
- Removable-drive detection uses `DriveType=2` — some external drives/enclosures may report as fixed disks (`DriveType=3`) instead and won't be detected.
- The watcher only runs while you're logged in ("Run only when user is logged on"). If you need it to run before login too, switch to "Run whether user is logged on or not" — but note this runs the task as the SYSTEM account, so any paths depending on `%USERNAME%` will break. Stick to hardcoded paths (like the default `C:\USB_Backup`) if you do this.
- No file-locking/retry beyond `robocopy`'s built-in `/R:2 /W:5` (2 retries, 5 second wait) — very large drives or files in active use elsewhere may need a longer retry window.

made by SAV