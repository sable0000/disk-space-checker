# Windows disk space checker

A read-only PowerShell script for spotting local drives that are running low on space. It shows free space in GiB and as a percentage of capacity. The starter flags drives below 15% free as `LOW`.

## Run it

Open the folder containing the script in File Explorer. Type `powershell` in the address bar and press Enter.

Try the four sample drives first.

```powershell
.\Check-DiskSpace.ps1 -Demo
```

To check the fixed drives on your Windows PC, run it without the switch.

```powershell
.\Check-DiskSpace.ps1
```
## Troubleshooting — Script Is Not Digitally Signed

When attempting to execute the script, you may encounter the following error:

> Check-DiskSpace.ps1 is not digitally signed. You cannot run this script on the current system.

### Why this happens

Windows may apply a Mark of the Web (MOTW) to files downloaded from the internet. PowerShell's `RemoteSigned` execution policy can prevent unsigned downloaded scripts from executing.

### Step 1 — Identify the execution policy

```powershell
Get-ExecutionPolicy
Get-ExecutionPolicy -List
```

If the effective execution policy is `RemoteSigned`, continue to the next step.

### Step 2 — Verify the download marker

```powershell
Get-Item .\Check-DiskSpace.ps1 -Stream *
```

Look for `Zone.Identifier` in the output. This alternate data stream contains information about the file's origin.

### Step 3 — Review the script

```powershell
notepad.exe .\Check-DiskSpace.ps1
```

Review the contents and verify that you trust the script before proceeding.

### Step 4 — Unblock the script

If the download marker is present and you are authorized to unblock the file, execute:

```powershell
Unblock-File .\Check-DiskSpace.ps1
```

This removes the Mark of the Web from the individual script while preserving the existing PowerShell execution policy.

No output is expected upon successful execution.

### Step 5 — Verify functionality

```powershell
.\Check-DiskSpace.ps1 -Demo
```

The simulated disk space report should now appear.

> **Security Note:** Administrator privileges are generally unnecessary. If execution is restricted by organizational policy, follow your organization's approved procedures.

### Technical Concepts Covered

- PowerShell execution policies
- Mark of the Web (MOTW)
- NTFS alternate data streams
- Digital signatures
- Script execution troubleshooting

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
