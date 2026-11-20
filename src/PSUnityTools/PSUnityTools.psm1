Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$privatePath = Join-Path -Path $PSScriptRoot -ChildPath 'Private'
$publicPath = Join-Path -Path $PSScriptRoot -ChildPath 'Public'

Get-ChildItem -Path $privatePath -Filter '*.ps1' -File | ForEach-Object {
    . $_.FullName
}

Get-ChildItem -Path $publicPath -Filter '*.ps1' -File | ForEach-Object {
    . $_.FullName
}

$publicFunctions = Get-ChildItem -Path $publicPath -Filter '*.ps1' -File |
    ForEach-Object { $_.BaseName }

Export-ModuleMember -Function $publicFunctions
