<#
.SYNOPSIS
Synchronizes proprietary artifacts from a private repository.

.DESCRIPTION
This script provides a repository-level patch for authorized contributors to pull
proprietary or redacted files from the private Artifacts repository instead of
committing closed-source material into this public/internal codebase.

This script does not bypass authorization. Contributors must have explicit access
permissions for https://github.com/josiah-nelson/Artifacts.
#>
[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$RepositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$ArtifactsRepository = 'https://github.com/josiah-nelson/Artifacts',

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$MapPath = (Join-Path $PSScriptRoot 'proprietary-map.psd1'),

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$OfflineArtifactsPath = (Join-Path $RepositoryRoot '.artifacts/Artifacts'),

    [Parameter()]
    [switch]$Force
)

Import-Module (Join-Path $RepositoryRoot 'src/PSUnityTools/PSUnityTools.psd1') -Force

$syncParams = @{
    RepositoryRoot     = $RepositoryRoot
    ArtifactsRepository = $ArtifactsRepository
    MapPath            = $MapPath
    OfflineArtifactsPath = $OfflineArtifactsPath
    Force              = $Force.IsPresent
    Verbose            = $true
}

Sync-UnityProprietaryArtifacts @syncParams
