# Makes dist/Jibiki, a folder that runs anywhere: the app plus the data it needs.
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\.."
$out = "$root\dist\Jibiki"
New-Item -ItemType Directory -Force "$out\data\fonts" | Out-Null
& powershell -NoProfile -File "$PSScriptRoot\b.ps1" build jibiki.main --release -o dist/Jibiki.new.exe
if ($LASTEXITCODE) { exit $LASTEXITCODE }
# The compiler only makes console programs. This marks it as a window program, so no black box opens with it.
$b = [IO.File]::ReadAllBytes("$root\dist\Jibiki.new.exe")
$b[[BitConverter]::ToInt32($b, 0x3c) + 92] = 2
# A running copy can't be overwritten, but it can be moved out of the way while it keeps going.
if (Test-Path "$out\Jibiki.exe") { Move-Item "$out\Jibiki.exe" "$root\dist\Jibiki.old-$(Get-Date -Format HHmmss).exe" }
Get-ChildItem "$root\dist\Jibiki.old*.exe" | Remove-Item -ErrorAction SilentlyContinue
[IO.File]::WriteAllBytes("$out\Jibiki.exe", $b)
Copy-Item "$root\data\words.tsv", "$root\data\words-credit.txt" "$out\data"
Copy-Item "$root\data\fonts\*" "$out\data\fonts"
Copy-Item "$root\LICENSE" $out
"{0:N1} MB in {1}" -f ((Get-ChildItem $out -Recurse -File | Measure-Object Length -Sum).Sum / 1MB), $out
