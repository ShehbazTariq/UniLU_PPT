<#
.SYNOPSIS
  Build one Beamer section file, or one labeled frame, in isolation into build/.

.DESCRIPTION
  Creates a temporary preview driver inside build/, loads the normal preamble
  and metadata, and inputs only the requested source file. If -FrameLabel is
  supplied, uses Beamer's \includeonlyframes. Keeps the repository root clean.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 `
    -Source Sections/03_motivation_and_model.tex

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File academic-beamer/scripts/preview.ps1 `
    -Source Sections/03_motivation_and_model.tex -FrameLabel kl-conditions
#>
param(
  [string]$Root = '',
  [Parameter(Mandatory = $true)]
  [string]$Source,
  [string]$FrameLabel = '',
  [string]$Job = '_preview',
  [string]$OutDir = 'build',
  [switch]$Open
)

$ErrorActionPreference = 'Stop'
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

Get-Process Acrobat, AcroRd32, SumatraPDF, FoxitReader, texworks -ErrorAction SilentlyContinue |
  Stop-Process -Force -ErrorAction SilentlyContinue

if ([string]::IsNullOrWhiteSpace($Root)) {
  $Root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
} else {
  $Root = (Resolve-Path -LiteralPath $Root).Path
}
Set-Location -LiteralPath $Root

$sourcePath = Join-Path $Root $Source
if (-not (Test-Path -LiteralPath $sourcePath)) {
  Write-Host "FAIL: source file not found: $sourcePath"
  exit 1
}

$buildDir = Join-Path $Root $OutDir
if (-not (Test-Path -LiteralPath $buildDir)) {
  New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
}

$sourceForTex = $Source.Replace('\', '/')
$driver = Join-Path $buildDir "$Job.tex"
$pdf = Join-Path $buildDir "$Job.pdf"
$log = Join-Path $buildDir "$Job.log"

if (Test-Path -LiteralPath $pdf) {
  Remove-Item -LiteralPath $pdf -Force -ErrorAction SilentlyContinue
}

$driverLines = @()
$driverLines += '\input{Sections/00_preamble}'
if ($FrameLabel.Trim().Length -gt 0) {
  $driverLines += "\includeonlyframes{$FrameLabel}"
}
$driverLines += '\input{Sections/01_metadata}'
$driverLines += ''
$driverLines += '\begin{document}'
$driverLines += "\input{$sourceForTex}"
$driverLines += '\end{document}'

Set-Content -LiteralPath $driver -Value $driverLines -Encoding UTF8

& pdflatex -interaction=nonstopmode -halt-on-error "-output-directory=$OutDir" $driver | Out-Null
$rc1 = $LASTEXITCODE
$rc2 = 1
if ($rc1 -eq 0) {
  & pdflatex -interaction=nonstopmode -halt-on-error "-output-directory=$OutDir" $driver | Out-Null
  $rc2 = $LASTEXITCODE
}

$stopwatch.Stop()
$elapsed = "{0:F2}s" -f $stopwatch.Elapsed.TotalSeconds
$ok = ($rc1 -eq 0) -and ($rc2 -eq 0) -and (Test-Path -LiteralPath $pdf)

if ($ok) {
  Write-Host "OK  -> $pdf (in $elapsed)"
  if ($FrameLabel.Trim().Length -gt 0) {
    Write-Host "Previewed frame label '$FrameLabel' from $Source"
  } else {
    Write-Host "Previewed source $Source"
  }
} else {
  Write-Host "FAIL: preview build failed after $elapsed (pass1=$rc1, pass2=$rc2)."
}

if (Test-Path -LiteralPath $log) {
  $lines = Get-Content -LiteralPath $log
  $fatal   = $lines | Select-String -Pattern '^!'
  $missing = $lines | Select-String -Pattern 'LaTeX Warning: File .* not found'
  if ($fatal)   { Write-Host "`n-- errors --";        $fatal   | Select-Object -First 10 | ForEach-Object { $_.Line } }
  if ($missing) { Write-Host "`n-- missing files --"; $missing | Select-Object -First 10 | ForEach-Object { $_.Line } }
  if (-not $fatal -and -not $missing) { Write-Host "No fatal errors or missing files in the preview log." }
}

if ($Open -and $ok) {
  & explorer $pdf
}

if (-not $ok) { exit 1 }
