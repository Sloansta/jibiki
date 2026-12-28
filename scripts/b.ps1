# Runs a blood command with the toolchain loaded, e.g. scripts/b.ps1 test
$ErrorActionPreference = 'Continue'
. "$PSScriptRoot\env.ps1"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Set-Location "$PSScriptRoot\.."
cmd /c "blood $args 2>&1"
exit $LASTEXITCODE
