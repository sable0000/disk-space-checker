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
## May need to perform removal of MOTW to execute 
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
