# Windows disk space checker
Explanation/Intent of repo:
A read-only PowerShell script for spotting local drives that are running low on space. It shows free space in GiB and as a percentage of capacity. The starter flags drives below 15% free as `LOW`.

## Run it

Open the folder containing the script in File Explorer. Press **Alt + D**, type `powershell.exe` in the address bar, and press Enter.

Try the four sample drives first.

```powershell
.\Check-DiskSpace.ps1 -Demo
```

To check the fixed drives on your Windows PC, run it without the switch.

```powershell
.\Check-DiskSpace.ps1
```

## How the script measures disk space

Without `-Demo`, the script uses [Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance?view=powershell-5.1) to read the current capacity of each logical drive. The [Win32_LogicalDisk](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-logicaldisk) filter `DriveType = 3` selects local fixed drives. Seeing only `C:` is normal if it is your only fixed drive.

To inspect the drive letters and raw byte counts, run this read-only query in PowerShell.

```powershell
Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' |
    Select-Object DeviceID, FreeSpace, Size
```

### Units and calculations

`FreeGiB` uses **gibibytes (GiB)**, the binary unit defined by [IEC 80000-13](https://webstore.iec.ch/en/publication/87379). One GiB is 1,073,741,824 bytes. A [decimal gigabyte (GB)](https://physics.nist.gov/cuu/Units/binary.html) is 1,000,000,000 bytes. In PowerShell, [the literal `1GB`](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_numeric_literals?view=powershell-5.1) equals one GiB.

| Column | How the script calculates it |
| --- | --- |
| `Drive` | Reads the drive letter from `DeviceID`. |
| `FreeGiB` | Divides `FreeSpace` by 1,073,741,824. |
| `FreePercent` | Calculates `100 × FreeSpace / Size` using the original byte counts. |
| `Status` | Compares the free percentage against the thresholds below before rounding. |

### How to read the status

The project uses 15% free as an early warning and reserves 5% for the optional critical alert. These are project choices. The IEC standard defines the units. The script evaluates remaining capacity only and does not test hardware health or predict drive failure.

| Free space | Starter script | With the optional critical alert |
| --- | --- | --- |
| 15% or more | `OK` | `OK` |
| At least 5% but below 15% | `LOW` | `LOW` |
| Below 5% | `LOW` | `CRITICAL` |

For example, 20 GiB free on a 100 GiB drive is 20% (`OK`). The same 20 GiB free on a 200 GiB drive is 10% (`LOW`). Check `FreeGiB` when deciding whether a specific file or update will fit.

The script rounds the displayed numbers to two decimal places. A drive with 14.999% free can display 15% and still show `LOW`.

## Troubleshooting — Script is not digitally signed

If PowerShell reports that the script is unsigned, check which execution policy applies.

```powershell
Get-ExecutionPolicy
Get-ExecutionPolicy -List
```

If the effective policy is `RemoteSigned`, check whether Windows marked the script as an internet download. Review the script in Notepad before deciding whether to trust it.

```powershell
Get-Item .\Check-DiskSpace.ps1 -Stream *
notepad.exe .\Check-DiskSpace.ps1
```

Look for `Zone.Identifier` in the list of streams. If you see it and have verified the script and its source, you can remove the download marker from this file on a PC where you have permission to do so. On managed devices, follow your organization's approval process.

```powershell
Unblock-File -LiteralPath .\Check-DiskSpace.ps1
```

This leaves the execution policy in place. The command normally finishes without printing anything. Run the demo again to verify that the script starts.

```powershell
.\Check-DiskSpace.ps1 -Demo
```

## First feature

Add a `CRITICAL` status for drives with less than 5% free. Find the `TODO` in the script, edit the condition, then run the demo again. Compare the four results with the last column.

| Demo drive | Free | Capacity | Free % | Starter | After your edit |
| --- | ---: | ---: | ---: | --- | --- |
| C: | 4 GiB | 100 GiB | 4% | LOW | CRITICAL |
| D: | 10 GiB | 200 GiB | 5% | LOW | LOW |
| E: | 14 GiB | 100 GiB | 14% | LOW | LOW |
| F: | 30 GiB | 200 GiB | 15% | OK | OK |

<details>
<summary>Hint if C: still says LOW</summary>

A drive with 4% free also has less than 15% free. PowerShell takes the first matching branch. Check `$freePercent -lt 5` first, then use `elseif` for the 15% check. Keep `else` for healthy drives.

</details>

When all four results match, update the opening description to describe both thresholds. Commit the feature as `Flag drives below 5% free as critical`.
