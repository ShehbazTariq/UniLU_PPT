<#
.SYNOPSIS
  Build the UniLU/SnT Beamer deck cleanly into build/.

.DESCRIPTION
  - Closes PDF viewers that lock the output file.
  - Compiles auxiliary files and the output PDF into build/ (keeps root clean).
  - Runs two pdflatex passes (mandatory for TikZ remember picture & TOC targets),
    failing fast on pass 1 errors.
  - Optional -Biber runs biber between passes when \usetheme[biblatex]{blei} is enabled.
  - Reports elapsed build time and surfaces TeX errors, missing files, font
    substitutions, and large overfull boxes.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1
  powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1 -Job example -Open
  powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/build.ps1 -Biber
#>
param(
  [string]$Root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path,
  [string]$Job  = 'example',
  [string]$OutDir = 'build',
  [switch]$Biber,
  [switch]$Open,
  [switch]$Clean
)

$ErrorActionPreference = 'Stop'
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# 1. Release locked PDF viewers.
Get-Process Acrobat, AcroRd32, SumatraPDF, FoxitReader, texworks -ErrorAction SilentlyContinue |
  Stop-Process -Force -ErrorAction SilentlyContinue

$rootPath = (Resolve-Path -LiteralPath $Root).Path
Push-Location -LiteralPath $rootPath
try {

$buildDir = Join-Path $rootPath $OutDir
if ($Clean -and (Test-Path -LiteralPath $buildDir)) {
  Remove-Item -LiteralPath $buildDir -Recurse -Force
}
if (-not (Test-Path -LiteralPath $buildDir)) {
  New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
}

$texFile = Join-Path $rootPath "$Job.tex"
if (-not (Test-Path -LiteralPath $texFile)) {
  Write-Host "FAIL: TeX source not found: $texFile"
  exit 1
}

$pdf = Join-Path $buildDir "$Job.pdf"
$log = Join-Path $buildDir "$Job.log"
if (Test-Path -LiteralPath $pdf) {
  Remove-Item -LiteralPath $pdf -Force -ErrorAction SilentlyContinue
}

function Invoke-PdfLatexPass {
  param([string]$InputTex, [string]$OutputDirectory)
  & pdflatex -interaction=nonstopmode -halt-on-error "-output-directory=$OutputDirectory" $InputTex | Out-Null
  return $LASTEXITCODE
}

# 2. Pass 1 (fail fast if syntax/package error occurs).
$rc1 = Invoke-PdfLatexPass -InputTex "$Job.tex" -OutputDirectory $OutDir
if ($rc1 -ne 0) {
  Write-Host "FAIL: pass 1 exited with code $rc1."
} else {
  if ($Biber) {
    & biber (Join-Path $OutDir $Job) | Out-Null
    if ($LASTEXITCODE -ne 0) {
      Write-Host "WARN: biber exited with code $LASTEXITCODE."
    }
    $rcMid = Invoke-PdfLatexPass -InputTex "$Job.tex" -OutputDirectory $OutDir
    if ($rcMid -ne 0) { Write-Host "FAIL: post-biber pass exited with code $rcMid." }
  }
  $rc2 = Invoke-PdfLatexPass -InputTex "$Job.tex" -OutputDirectory $OutDir
}

$stopwatch.Stop()
$elapsed = "{0:F2}s" -f $stopwatch.Elapsed.TotalSeconds
$ok = ($rc1 -eq 0) -and ($rc2 -eq 0) -and (Test-Path -LiteralPath $pdf)

if ($ok) {
  $sizeKb = [math]::Round((Get-Item -LiteralPath $pdf).Length / 1KB, 1)
  Write-Host "OK  -> $pdf ($sizeKb KB in $elapsed)"
} else {
  Write-Host "FAIL: build failed after $elapsed (pass1=$rc1, pass2=$rc2)."
}

# 3. Concise log diagnostics.
if (Test-Path -LiteralPath $log) {
  $lines = Get-Content -LiteralPath $log
  $fatal    = $lines | Select-String -Pattern '^!'
  $missing  = $lines | Select-String -Pattern 'LaTeX Warning: File .* not found'
  $fonts    = $lines | Select-String -Pattern 'LaTeX Font Warning:.*undefined'
  $overfull = $lines | Select-String -Pattern 'Overfull \\[hv]box'

  if ($fatal)    { Write-Host "`n-- errors --";        $fatal    | Select-Object -First 10 | ForEach-Object { $_.Line } }
  if ($missing)  { Write-Host "`n-- missing files --"; $missing  | Select-Object -First 10 | ForEach-Object { $_.Line } }
  if ($fonts)    { Write-Host "`n-- font warnings --"; $fonts    | Select-Object -First 5  | ForEach-Object { $_.Line } }
  if ($overfull) { Write-Host "`n-- overfull boxes ($($overfull.Count)) --"; $overfull | Select-Object -First 8 | ForEach-Object { $_.Line } }
  if (-not $fatal -and -not $missing -and -not $fonts -and -not $overfull) {
    Write-Host "Log clean: 0 errors, 0 missing files, 0 font warnings, 0 overfull boxes."
  }
}

if ($Open -and $ok) {
  & explorer $pdf
}

} finally {
  Pop-Location
}

if (-not $ok) { exit 1 }
