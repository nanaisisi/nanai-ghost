# SVG to PNG batch converter using Inkscape
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

$svgs = Get-ChildItem -Path $dir -Filter '*.svg' | Sort-Object Name
foreach ($svg in $svgs) {
    $png = [System.IO.Path]::ChangeExtension($svg.FullName, '.png')
    Write-Host "Exporting $($svg.Name) -> $([System.IO.Path]::GetFileName($png))"
    & inkscape $svg.FullName --export-type=png --export-filename="$png" --export-width=320 --export-height=440
    if ($LASTEXITCODE -ne 0) {
        throw "Inkscape failed on $($svg.Name) (exit $LASTEXITCODE)"
    }
}
Write-Host "Done ($($svgs.Count) files)."
