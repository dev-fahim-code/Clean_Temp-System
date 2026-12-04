# PC Cleaner

A Windows maintenance utility that removes temporary files and runs the built-in Windows Disk Cleanup tool. The project includes a Batch launcher and a PowerShell script.

## Features

- Cleans the current user's `%TEMP%` and `%TMP%` folders.
- Attempts to clean the Windows `%WINDIR%\Temp` folder.
- Configures Windows Disk Cleanup categories and runs `cleanmgr.exe`.
- Requests Administrator permission through UAC when required.
- Uses built-in Windows tools; no third-party package is required.

## Project files

| File | Purpose |
|---|---|
| `Clean_Temp-System/PC-Cleaner.bat` | Double-click launcher |
| `Clean_Temp-System/PC-Cleaner.ps1` | Performs the cleanup operations |

## Requirements

- Windows 10 or Windows 11.
- Windows PowerShell.
- Administrator access for system-level cleanup.

## Quick start

1. Download or clone this repository.
2. Open the `Clean_Temp-System` folder.
3. Double-click `PC-Cleaner.bat`.
4. Approve the UAC prompt if you want to continue with administrator privileges.
5. Wait for Disk Cleanup to finish.

You can also run the PowerShell script directly from inside the `Clean_Temp-System` folder:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\PC-Cleaner.ps1"
```

## Important safety information

- Review the PowerShell script before running it because it requests administrator privileges.
- Temporary files are deleted. There is no restore feature for files removed by the cleanup.
- The script sets Disk Cleanup `StateFlags0001` registry values for available VolumeCaches categories before running `cleanmgr.exe /sagerun:1`.
- Some files may remain because Windows or another application is using them.
- Do not run maintenance scripts on a managed work or school PC without permission.

## Troubleshooting

- **UAC prompt does not appear:** run the launcher from an interactive Windows session and check Windows security settings.
- **Some files remain:** close applications that may be using temporary files and run the cleaner again.
- **Disk Cleanup does not start:** confirm that `cleanmgr.exe` is available on your Windows installation.

## License

MIT License. See [LICENSE](LICENSE).

## Author

[Dev-Fahim-Code](https://github.com/dev-fahim-code)
