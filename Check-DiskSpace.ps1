param([switch]$Demo)

if ($Demo) {
    # Sample sizes let you test both cutoffs without filling a drive.
    $disks = @(
        [pscustomobject]@{ DeviceID = 'C:'; Size = 100GB; FreeSpace = 4GB }
        [pscustomobject]@{ DeviceID = 'D:'; Size = 200GB; FreeSpace = 10GB }
        [pscustomobject]@{ DeviceID = 'E:'; Size = 100GB; FreeSpace = 14GB }
        [pscustomobject]@{ DeviceID = 'F:'; Size = 200GB; FreeSpace = 30GB }
    )
} else {
    # DriveType 3 selects local fixed disks.
    $disks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' -ErrorAction Stop
}

foreach ($disk in $disks) {
    if ($disk.Size -le 0 -or $null -eq $disk.FreeSpace) {
        Write-Warning "No capacity data for $($disk.DeviceID). Skipping this drive."
        continue
    }

    $freePercent = 100.0 * $disk.FreeSpace / $disk.Size

    # TODO: Add a CRITICAL status below 5% free.
    if ($freePercent -lt 15) {
        $status = 'LOW'
    } else {
        $status = 'OK'
    }

    [pscustomobject]@{
        Drive       = $disk.DeviceID
        FreeGiB     = [math]::Round($disk.FreeSpace / 1GB, 2)
        FreePercent = [math]::Round($freePercent, 2)
        Status      = $status
    }
}
