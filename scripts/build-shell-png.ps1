<#
.SYNOPSIS
    Builds PNG shell assets from SVG sources across ghosts in this repository.

.DESCRIPTION
    Supports two modes per shell directory (e.g. <ghost>/shell/master):
    1. Master SVG mode (master.svg exists):
       Finds all top-level <g> elements whose id matches ^(surface\d+|part_.+)$
       and exports each as <id>.png using Inkscape --actions in a single batch.
       Uses the SVG width/height (or viewBox) multiplied by -Scale.
    2. Individual SVG mode (no master.svg, *.svg exists):
       Exports each *.svg to <name>.png using its own width/height (or viewBox)
       multiplied by -Scale.

.PARAMETER Target
    Optional path (relative to repo root or absolute) to a ghost or shell directory.
    If omitted, scans all shell/* directories in the repository.

.PARAMETER Scale
    Scale multiplier for exported PNG dimensions (default: 1).

.PARAMETER DryRun
    Prints planned exports without invoking Inkscape.
#>
param(
    [string]$Target = "",
    [double]$Scale = 1.0,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command inkscape -ErrorAction SilentlyContinue)) {
    throw "inkscape command not found in PATH."
}

$repoRoot = Split-Path -Parent $PSScriptRoot

function Get-SvgDimensions {
    param([string]$SvgContent)
    try {
        [xml]$xmlDoc = $SvgContent
        $svg = $xmlDoc.DocumentElement
        $wAttr = $svg.GetAttribute("width")
        $hAttr = $svg.GetAttribute("height")
        $wVal = 0.0
        $hVal = 0.0
        if ($wAttr -match '^(\d+(?:\.\d+)?)' ) { $wVal = [double]$Matches[1] }
        if ($hAttr -match '^(\d+(?:\.\d+)?)' ) { $hVal = [double]$Matches[1] }
        if ($wVal -gt 0 -and $hVal -gt 0) {
            return @{ Width = $wVal; Height = $hVal }
        }
        $vb = $svg.GetAttribute("viewBox")
        if ($vb -match '^\s*[\d\.\-]+\s+[\d\.\-]+\s+(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)') {
            return @{ Width = [double]$Matches[1]; Height = [double]$Matches[2] }
        }
    } catch {
        if ($SvgContent -match '<svg\b[^>]*\bwidth\s*=\s*["''](\d+(?:\.\d+)?)["''][^>]*\bheight\s*=\s*["''](\d+(?:\.\d+)?)["'']') {
            return @{ Width = [double]$Matches[1]; Height = [double]$Matches[2] }
        }
        if ($SvgContent -match '<svg\b[^>]*\bviewBox\s*=\s*["'']\s*[\d\.\-]+\s+[\d\.\-]+\s+(\d+(?:\.\d+)?)\s+(\d+(?:\.\d+)?)["'']') {
            return @{ Width = [double]$Matches[1]; Height = [double]$Matches[2] }
        }
    }
    throw "SVG is missing width/height and viewBox."
}

# Resolve target shell directories
$searchRoot = $repoRoot
if ($Target -ne "") {
    if ([System.IO.Path]::IsPathRooted($Target)) {
        $searchRoot = $Target
    } else {
        $searchRoot = Join-Path $repoRoot $Target
    }
    if (-not (Test-Path $searchRoot)) {
        throw "Target path not found: $searchRoot"
    }
}

$shellDirs = @()
if ((Split-Path (Split-Path $searchRoot -Parent) -Leaf) -eq "shell") {
    $shellDirs = @(Get-Item $searchRoot)
} else {
    $shellDirs = @(Get-ChildItem -Path $searchRoot -Recurse -Directory |
        Where-Object { (Split-Path $_.Parent.FullName -Leaf) -eq "shell" })
}

if ($shellDirs.Count -eq 0) {
    Write-Host "No shell directories found under $searchRoot"
    exit 0
}

$totalExported = 0

foreach ($dir in $shellDirs | Sort-Object FullName) {
    $masterSvg = Join-Path $dir.FullName "master.svg"
    $relDir = $dir.FullName.Substring($repoRoot.Length).TrimStart('\', '/')

    if (Test-Path $masterSvg) {
        $raw = Get-Content -LiteralPath $masterSvg -Encoding UTF8 -Raw
        [xml]$doc = $raw
        $dims = Get-SvgDimensions -SvgContent $raw
        $outW = [int][Math]::Round($dims.Width * $Scale)
        $outH = [int][Math]::Round($dims.Height * $Scale)

        $ids = @()
        foreach ($node in $doc.DocumentElement.ChildNodes) {
            if ($node.NodeType -eq [System.Xml.XmlNodeType]::Element -and $node.LocalName -eq "g") {
                $id = $node.GetAttribute("id")
                if ($id -match '^(surface\d+|part_.+)$') {
                    $ids += $id
                }
            }
        }

        if ($ids.Count -eq 0) {
            Write-Host "[$relDir] master.svg found, but no matching <g id='surface*|part_*'> elements."
            continue
        }

        Write-Host "[$relDir] master.svg -> $($ids.Count) PNGs (${outW}x${outH})"
        if ($DryRun) {
            foreach ($id in $ids) { Write-Host "  - $id.png" }
            continue
        }

        # Chunk actions to avoid command-line length limits
        $chunkSize = 40
        for ($i = 0; $i -lt $ids.Count; $i += $chunkSize) {
            $end = [Math]::Min($i + $chunkSize - 1, $ids.Count - 1)
            $chunk = $ids[$i..$end]
            $actionList = @()
            foreach ($id in $chunk) {
                $outPng = (Join-Path $dir.FullName "$id.png") -replace '\\', '/'
                $actionList += "export-id:$id; export-id-only; export-area-page; export-width:$outW; export-height:$outH; export-filename:$outPng; export-do"
            }
            $actions = $actionList -join "; "
            & inkscape $masterSvg --actions="$actions"
            if ($LASTEXITCODE -ne 0) {
                throw "Inkscape failed on $masterSvg (exit $LASTEXITCODE)"
            }
        }
        $totalExported += $ids.Count
    } else {
        $svgs = @(Get-ChildItem -LiteralPath $dir.FullName -Filter "*.svg" | Sort-Object Name)
        if ($svgs.Count -eq 0) {
            continue
        }

        Write-Host "[$relDir] $($svgs.Count) individual SVGs"
        foreach ($svg in $svgs) {
            $raw = Get-Content -LiteralPath $svg.FullName -Encoding UTF8 -Raw
            $dims = Get-SvgDimensions -SvgContent $raw
            $outW = [int][Math]::Round($dims.Width * $Scale)
            $outH = [int][Math]::Round($dims.Height * $Scale)
            $outPng = [System.IO.Path]::ChangeExtension($svg.FullName, ".png")
            $outPngName = [System.IO.Path]::GetFileName($outPng)

            if ($DryRun) {
                Write-Host "  - $($svg.Name) -> $outPngName (${outW}x${outH})"
                continue
            }

            & inkscape $svg.FullName --export-type=png --export-filename="$outPng" --export-width=$outW --export-height=$outH
            if ($LASTEXITCODE -ne 0) {
                throw "Inkscape failed on $($svg.FullName) (exit $LASTEXITCODE)"
            }
            $totalExported++
        }
    }
}

Write-Host "Done. Exported $totalExported PNG(s)."
