param(
    [Parameter(Mandatory=$True)][string]$Version,
    [Parameter(Mandatory=$True)][string]$Tag,
    [Parameter(Mandatory=$True)][string]$Sha256,
    [string]$BaseUrl = "https://github.com/xcp-ng/win-pv-drivers/releases/download",
    [switch]$ApplyHotfix
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12

$workDir = "$env:TEMP\salt-xcp-ng-tools"
$logFile = "$env:SystemRoot\Temp\xcp-ng-tools-install.log"

function Get-VerifiedFile($Url, $Path, $Hash) {
    (New-Object System.Net.WebClient).DownloadFile($Url, $Path)
    if ((Get-FileHash -Path $Path -Algorithm SHA256).Hash -ne $Hash) {
        throw "Checksum mismatch for $Url"
    }
}

function Get-InstalledVersion {
    Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -eq "XCP-ng Windows Guest Tools" } |
        Select-Object -ExpandProperty DisplayVersion -First 1
}

if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }
New-Item -Path $workDir -ItemType Directory | Out-Null

$name = "xcpng-winpv-$Version-Release-x64"
Get-VerifiedFile "$BaseUrl/$Tag/$name.zip" "$workDir\$name.zip" $Sha256
Expand-Archive -Path "$workDir\$name.zip" -DestinationPath $workDir -Force

# 9.2.350 blocks upgrades until the 9.2.351 compatibility patch is applied.
if ((Get-InstalledVersion) -eq "9.2.350.0") {
    if (-not $ApplyHotfix) {
        Write-Output "9.2.350 needs the 9.2.351 hotfix before it can be upgraded; rerun with -ApplyHotfix."
        exit 1
    }

    $patch = "$workDir\XenTools-fix-9.2.351.msp"
    Get-VerifiedFile "$BaseUrl/v9.2.385/XenTools-fix-9.2.351.msp" $patch "9f0eeabc79810530d5e0f6301e160a0cf79cf941a0379bcaa854fa6ecf5eec28"
    $process = Start-Process msiexec.exe -ArgumentList "/p `"$patch`" /qn /norestart" -Wait -PassThru
    if ($process.ExitCode -notin 0, 3010) { exit $process.ExitCode }
}

$msi = "$workDir\$name\package\XenTools-x64.msi"
$process = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart /log `"$logFile`"" -Wait -PassThru

Remove-Item $workDir -Recurse -Force -ErrorAction SilentlyContinue
exit $process.ExitCode
