$product = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -eq "XCP-ng Windows Guest Tools" } |
    Select-Object -First 1

if (-not $product) { exit 0 }

$process = Start-Process msiexec.exe -ArgumentList "/x $($product.PSChildName) /qn /norestart" -Wait -PassThru
exit $process.ExitCode
