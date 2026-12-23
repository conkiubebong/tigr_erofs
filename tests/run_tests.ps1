# Runs every test of tigr_erofs from a clean checkout.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai PATH]
# The on-disk test needs tigr_fs and tigr_win32; they are installed into a scratch project under work\.
param([string]$Daomai = 'daomai')
$root = Split-Path $PSScriptRoot -Parent
$work = Join-Path $root 'work'
$out = Join-Path $work ('scratch-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $out | Out-Null
$failed = 0

# In-memory API (reader, writer, LZ4, LZ4HC, DEFLATE): runs in the interpreter (a few minutes; build natively for speed).
foreach ($t in 'test_hand.tg', 'test_mkfs.tg', 'test_zimages.tg', 'test_lz4_rules.tg') {
    & $Daomai run --path $root (Join-Path $PSScriptRoot $t)
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED $t"; $failed++ }
}

# On-disk API and the DEFLATE cross-check against tigr_deflate: need the file system module and a native build. The test reads work\ relative to the repository.
Push-Location $out
try {
    & $Daomai install tigr_fs-0.2.2
    & $Daomai install tigr_win32-0.2.2
    & $Daomai install -y tigr_deflate
    & $Daomai install -y tigr_bytesutil
    if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED installing dependencies'; $failed++ }
    else {
        $oracle = Join-Path $out 'test_oracle_deflate.exe'
        & $Daomai build (Join-Path $PSScriptRoot 'test_oracle_deflate.tg') --path $root --path (Join-Path $out 'modules\tigr_deflate') --path (Join-Path $out 'modules\tigr_bytesutil') --target=windows -o $oracle
        if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_oracle_deflate (build)'; $failed++ }
        else {
            & $oracle
            if ($LASTEXITCODE -ne 0) { Write-Host "FAILED test_oracle_deflate (exit $LASTEXITCODE)"; $failed++ }
        }
        $exe = Join-Path $out 'test_files.exe'
        & $Daomai build (Join-Path $PSScriptRoot 'test_files.tg') --path $root --path (Join-Path $out 'modules\tigr_fs') --path (Join-Path $out 'modules\tigr_win32') --target=windows -o $exe
        if ($LASTEXITCODE -ne 0) { Write-Host 'FAILED test_files (build)'; $failed++ }
        else {
            Push-Location $root
            try {
                & $exe
                if ($LASTEXITCODE -ne 0) { Write-Host "FAILED test_files (exit $LASTEXITCODE)"; $failed++ }
            } finally { Pop-Location }
        }
    }
} finally { Pop-Location }

Remove-Item -Recurse -Force $out
if ($failed -gt 0) { Write-Host "FAILED: $failed step(s)"; exit 1 }
Write-Host 'ALL TEST FILES PASSED'
exit 0
