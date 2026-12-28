# Loads the C toolchain Blood needs on Windows into this shell only.
# Override the paths with BLOOD_CC / VCVARS if yours live somewhere else.
if (-not $env:VCVARS) {
    $where = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    $root = & $where -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    $env:VCVARS = "$root\VC\Auxiliary\Build\vcvars64.bat"
}
if (-not (Test-Path $env:VCVARS)) { throw "No Visual Studio C++ tools found (looked for $env:VCVARS)" }
cmd /c "`"$env:VCVARS`" >nul 2>&1 && set" | ForEach-Object {
    if ($_ -match '^(INCLUDE|LIB|LIBPATH|PATH|WindowsSdkDir|WindowsSDKVersion|VCToolsInstallDir)=(.*)$') {
        Set-Item "env:$($matches[1])" $matches[2]
    }
}
if (-not $env:BLOOD_CC -and (Test-Path 'C:\dev\tools\llvm\bin\clang.exe')) {
    $env:BLOOD_CC = 'C:\dev\tools\llvm\bin\clang.exe'
    $env:PATH = "C:\dev\tools\llvm\bin;$env:PATH"
}
