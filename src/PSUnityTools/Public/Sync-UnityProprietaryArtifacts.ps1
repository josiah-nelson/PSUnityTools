function Sync-UnityProprietaryArtifacts {
    <#
    .SYNOPSIS
    Pulls approved proprietary artifacts from a private repository.

    .DESCRIPTION
    Synchronizes local, redacted, or proprietary components required by this
    project without committing closed-source code into this repository.

    The sync source defaults to:
    `https://github.com/josiah-nelson/Artifacts`

    This command is only for authorized contributors with access rights to the
    private artifacts repository.

    .PARAMETER RepositoryRoot
    Root path for the PSUnityTools checkout where artifacts should be copied.

    .PARAMETER ArtifactsRepository
    Git URL for the private artifacts source repository.

    .PARAMETER MapPath
    Path to the `.psd1` mapping file that defines source and destination paths.

    .PARAMETER OfflineArtifactsPath
    Local fallback path used for offline/air-gap packaging when the private
    GitHub repository cannot be reached. Defaults to `.artifacts/Artifacts`
    under the repository root.

    .PARAMETER Force
    Overwrites existing destination files during copy operations.

    .EXAMPLE
    Sync-UnityProprietaryArtifacts

    Pulls and applies proprietary artifacts based on the default map file.

    .EXAMPLE
    Sync-UnityProprietaryArtifacts -Force -Verbose

    Pulls artifacts and force-overwrites local destinations with verbose output.

    .NOTES
    Proprietary code remains external by design. This repository only contains
    integration points and fetch logic to comply with applicable copyright law.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$RepositoryRoot = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).Path,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$ArtifactsRepository = 'https://github.com/josiah-nelson/Artifacts',

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$MapPath = (Join-Path -Path (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).Path -ChildPath 'tools/proprietary-map.psd1'),

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OfflineArtifactsPath = (Join-Path -Path (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).Path -ChildPath '.artifacts/Artifacts'),

        [Parameter()]
        [switch]$Force
    )

    Invoke-ProprietaryArtifactSync `
        -RepositoryRoot $RepositoryRoot `
        -ArtifactsRepository $ArtifactsRepository `
        -MapPath $MapPath `
        -OfflineArtifactsPath $OfflineArtifactsPath `
        -Force:$Force.IsPresent
}
