# FOHstick – audio > WAV conversion via bundled ffmpeg.exe. (c) 2026 fristik.eu
function Get-FfmpegPath {
    $cands = @()
    if ($env:K48) { $cands += (Join-Path (Split-Path -Parent $env:K48) 'ffmpeg.exe') }
    if ($PSScriptRoot) { $cands += (Join-Path $PSScriptRoot 'ffmpeg.exe') }
    foreach ($c in $cands) { if ($c -and (Test-Path -LiteralPath $c)) { return $c } }
    return $null
}

function Get-OutPath([string]$in, [int]$rate) {
    $suf = switch ($rate) { 44100 { '_44k1' } 96000 { '_96k' } default { '_48k' } }
    $dir  = [IO.Path]::GetDirectoryName($in)
    $name = [IO.Path]::GetFileNameWithoutExtension($in)
    $out  = Join-Path $dir ($name + $suf + '.wav')
    $n = 2
    while (Test-Path -LiteralPath $out) { $out = Join-Path $dir ($name + $suf + '_' + $n + '.wav'); $n++ }
    return $out
}

function Quote-Arg([string]$s) { return '"' + ($s -replace '"', '\"') + '"' }

function Convert-One([string]$in, [int]$ch, [int]$bits, [int]$rate) {
    $ff = Get-FfmpegPath
    if (-not $ff) { return @{ ok = $false; err = (T 'ffmpeg_missing') } }
    if ($ch -ne 1) { $ch = 2 }
    if ($bits -ne 16) { $bits = 24 }
    $out = Get-OutPath $in $rate
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $ff
    $psi.Arguments = '-nostdin -hide_banner -loglevel error -i ' + (Quote-Arg $in) +
                     ' -vn -map 0:a:0 -af aresample=resampler=swr:filter_size=32:dither_method=triangular' +
                     ' -ac ' + $ch + ' -ar ' + $rate + ' -c:a pcm_s' + $bits + 'le -f wav ' + (Quote-Arg $out)
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardError = $true
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    $p = [System.Diagnostics.Process]::Start($psi)
    $errTask = $p.StandardError.ReadToEndAsync()
    while (-not $p.HasExited) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 40 }
    $p.WaitForExit()
    $err = $errTask.Result
    if ($p.ExitCode -eq 0 -and (Test-Path -LiteralPath $out) -and (Get-Item -LiteralPath $out).Length -gt 44) {
        return @{ ok = $true; out = $out }
    }
    if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue }
    $msg = ($err -split "`r?`n" | Where-Object { $_ } | Select-Object -Last 1)
    if (-not $msg) { $msg = 'ffmpeg exit code ' + $p.ExitCode }
    return @{ ok = $false; err = $msg }
}
