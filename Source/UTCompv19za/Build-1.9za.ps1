$ErrorActionPreference = 'Stop'
$packageRoot = $PSScriptRoot
$gameRoot = Split-Path -Parent $packageRoot
$systemRoot = Join-Path $gameRoot 'System'
if (-not (Test-Path -LiteralPath (Join-Path $systemRoot 'UCC.exe'))) {
    throw 'Place UTCompv19za beside the UT2004 System folder before building.'
}
Copy-Item -LiteralPath (Join-Path $packageRoot 'make.ini') -Destination (Join-Path $systemRoot 'UTComp19zaBuild.ini') -Force
$target = [IO.Path]::GetFullPath((Join-Path $systemRoot 'UTCompv19za.u'))
if ((Split-Path -Parent $target) -ne [IO.Path]::GetFullPath($systemRoot)) {
    throw 'Unexpected output path.'
}
if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force }
$cacheTarget = Join-Path $systemRoot 'UTCompv19za.ucl'
if (Test-Path -LiteralPath $cacheTarget) { Remove-Item -LiteralPath $cacheTarget -Force }
Push-Location $systemRoot
try {
    # Bare executable name avoids UT2004's parser issue with spaces in its path.
    cmd.exe /d /c 'UCC.exe make -ini=UTComp19zaBuild.ini'
    if ($LASTEXITCODE -ne 0) { throw 'UTComp compilation failed.' }
    cmd.exe /d /c 'UCC.exe dumpint UTCompv19za.u'
    if ($LASTEXITCODE -ne 0) { throw 'Localization export failed.' }
    cmd.exe /d /c 'UCC.exe compress UTCompv19za.u'
    if ($LASTEXITCODE -ne 0) { throw 'Redirect compression failed.' }
} finally {
    Pop-Location
}
