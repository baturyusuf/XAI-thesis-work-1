# Build the LaTeX submission for Computational Statistics.
#
#   powershell -ExecutionPolicy Bypass -File build_latex.ps1          check, package and compile
#   powershell -ExecutionPolicy Bypass -File build_latex.ps1 -Zip     ... and write compstat_latex_upload.zip
#   powershell -ExecutionPolicy Bypass -File build_latex.ps1 -Clean   remove compiled and auxiliary files
#
# Steps: analysis/check_and_package.py writes the flat submission/ and supplement_package/ folders;
# submission/main.tex is compiled with pdflatex + BibTeX (Springer Nature template sn-jnl.cls,
# sn-basic.bst) and supplement_package/supplement.tex with pdflatex (Online Resource 1).
# Requires Python 3 and a TeX distribution with pdflatex and bibtex (tested with MiKTeX 25.12).
param(
    [string]$Python = '',
    [switch]$Zip,
    [switch]$Clean
)
$ErrorActionPreference = 'Stop'
$ms = $PSScriptRoot
$sub = Join-Path $ms 'submission'
$sup = Join-Path $ms 'supplement_package'
$zipPath = Join-Path $ms 'compstat_latex_upload.zip'
$auxPatterns = '*.aux', '*.log', '*.out', '*.blg', '*.toc', '*.fls', '*.fdb_latexmk', '*.synctex.gz'

if ($Clean) {
    foreach ($d in $sub, $sup) {
        foreach ($p in $auxPatterns + @('main.pdf', 'main.bbl', 'supplement.pdf')) {
            Get-ChildItem -Path $d -Filter $p -File -ErrorAction SilentlyContinue | Remove-Item -Force
        }
    }
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Write-Host 'Compiled and auxiliary files removed.'
    return
}

# A MiKTeX user installation may not be on PATH in shells opened before it was installed.
$miktexBin = Join-Path $env:LOCALAPPDATA 'Programs\MiKTeX\miktex\bin\x64'
if (-not (Get-Command pdflatex -ErrorAction SilentlyContinue) -and (Test-Path $miktexBin)) {
    $env:Path = "$miktexBin;$env:Path"
}
foreach ($tool in 'pdflatex', 'bibtex') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool not found; install a TeX distribution (e.g. winget install MiKTeX.MiKTeX)" }
}
if (-not $Python) {
    $Python = if (Get-Command py -ErrorAction SilentlyContinue) { 'py' } else { 'python' }
}

& $Python -B (Join-Path $ms 'analysis\check_and_package.py') $ms
if ($LASTEXITCODE) { throw 'check_and_package.py reported problems' }

function Invoke-Tex([string]$Exe, [string[]]$TexArgs, [string]$Dir) {
    Push-Location $Dir
    try {
        & $Exe @TexArgs | Out-Null
        if ($LASTEXITCODE -ne 0) {
            $name = [IO.Path]::GetFileNameWithoutExtension($TexArgs[-1])
            $log = if ($Exe -eq 'bibtex') { "$name.blg" } else { "$name.log" }
            Write-Host "$Exe failed; last lines of $log :" -ForegroundColor Red
            if (Test-Path $log) { Get-Content $log -Tail 25 | Write-Host }
            throw "$Exe failed in $Dir"
        }
    } finally { Pop-Location }
}

function Build-Document([string]$Dir, [string]$Name, [bool]$WithBib) {
    $opts = '-interaction=nonstopmode', '-halt-on-error', '-file-line-error'
    Invoke-Tex 'pdflatex' ($opts + "$Name.tex") $Dir
    if ($WithBib) { Invoke-Tex 'bibtex' @($Name) $Dir }
    Invoke-Tex 'pdflatex' ($opts + "$Name.tex") $Dir
    Invoke-Tex 'pdflatex' ($opts + "$Name.tex") $Dir
    # Floats moved to rotated pages can shift labels once more; rerun until they settle.
    for ($i = 0; $i -lt 2 -and (Select-String -Path (Join-Path $Dir "$Name.log") -Pattern 'Rerun to get' -Quiet); $i++) {
        Invoke-Tex 'pdflatex' ($opts + "$Name.tex") $Dir
    }
    $log = Get-Content (Join-Path $Dir "$Name.log")
    $warn = $log | Select-String -Pattern 'undefined|Overfull \\hbox|Float too large|Rerun to get'
    if ($warn) {
        Write-Host "Warnings in $Name.log:" -ForegroundColor Yellow
        $warn | ForEach-Object { Write-Host "  $($_.Line)" }
    }
    $pages = ($log | Select-String -Pattern 'Output written on .*\((\d+) pages').Matches.Groups[1].Value
    Write-Host "OK: $(Join-Path $Dir "$Name.pdf") ($pages pages)" -ForegroundColor Green
}

Build-Document $sub 'main' $true
Build-Document $sup 'supplement' $false
foreach ($d in $sub, $sup) {
    foreach ($p in $auxPatterns) { Get-ChildItem -Path $d -Filter $p -File | Remove-Item -Force }
}

if ($Zip) {
    # Flat upload set: source, template files, figures, .bbl, compiled PDF and Online Resource 1.
    $stage = Join-Path ([IO.Path]::GetTempPath()) ('compstat_upload_' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $stage | Out-Null
    try {
        Copy-Item (Join-Path $sub '*') $stage
        Copy-Item (Join-Path $sup 'supplement.pdf') (Join-Path $stage 'Online_Resource_1.pdf')
        if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
        Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath
    } finally { Remove-Item $stage -Recurse -Force }
    Write-Host "Zip: $zipPath" -ForegroundColor Green
}
