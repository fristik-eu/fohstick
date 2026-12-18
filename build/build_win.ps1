# FOHstick - build Windows package (FOHstick.exe + FOHstick.cmd)
# (c) 2026 fristik.eu - apps@fristik.eu
# Run on Windows after:  python build/gen.py [version]
# Usage:  powershell -ExecutionPolicy Bypass -File build/build_win.ps1 -Version 1.0.0
param([string]$Version = '')
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not $Version) { $Version = (Get-Content data/version.json -Raw | ConvertFrom-Json).latest }
$Version = $Version.TrimStart('v')

$out = 'build/out/win'
$dist = 'dist'
$pkg = Join-Path $dist "FOHstick-$Version-windows"
if (Test-Path $pkg) { Remove-Item $pkg -Recurse -Force }
New-Item -ItemType Directory -Path $pkg -Force | Out-Null

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
Write-Host "> csc: $csc"
& $csc /nologo /target:winexe /optimize+ /platform:anycpu `
    "/out:$pkg\FOHstick.exe" "/win32icon:$out\fohstick.ico" `
    "/resource:$out\FOHstick.ps1,FOHstick.ps1" `
    /reference:System.Windows.Forms.dll `
    "$out\launcher.cs"
if ($LASTEXITCODE -ne 0) { throw 'csc failed' }

Copy-Item "$out\FOHstick.cmd" "$pkg\FOHstick (alternative).cmd"
Copy-Item 'docs\INSTALL-windows.txt' "$pkg\README.txt"
if (Test-Path "$out\ffmpeg.exe") {
    Copy-Item "$out\ffmpeg.exe" "$pkg\ffmpeg.exe"
    New-Item -ItemType Directory -Path "$pkg\licenses" -Force | Out-Null
    Copy-Item 'licenses\FFmpeg-LGPL-2.1.txt', 'THIRD_PARTY_NOTICES.md' "$pkg\licenses\"
    Write-Host '> FFmpeg bundled'
} else { throw 'ffmpeg.exe missing in build/out/win' }

# syntax check of the generated PowerShell UI
$tokens = $null; $errs = $null
[void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path "$out\FOHstick.ps1"), [ref]$tokens, [ref]$errs)
if ($errs.Count) { $errs | ForEach-Object { Write-Host $_ }; throw 'PowerShell parse errors' }
foreach ($f in @('src\win\usbchild.ps1', 'src\win\convert.ps1')) {
    [void][System.Management.Automation.Language.Parser]::ParseInput((Get-Content $f -Raw -Encoding UTF8), [ref]$tokens, [ref]$errs)
    if ($errs.Count) { $errs | ForEach-Object { Write-Host "$f : $_" }; throw 'PowerShell parse errors' }
}
Write-Host '> PowerShell syntax OK'

$zip = Join-Path $dist "FOHstick-$Version-windows.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path "$pkg\*" -DestinationPath $zip
Write-Host "OK $zip"

# installer (Inno Setup)
$iscc = $null
foreach ($c in @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe")) { if (Test-Path $c) { $iscc = $c; break } }
if (-not $iscc) { choco install innosetup -y --no-progress | Out-Host; $iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" }
if (-not (Test-Path $iscc)) { throw 'Inno Setup not found' }
& $iscc /Qp "/DAppVersion=$Version" 'build\installer.iss'
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup failed' }
Write-Host "OK installer"
