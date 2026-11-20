function Invoke-ProprietaryArtifactSync {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$RepositoryRoot,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$ArtifactsRepository,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$MapPath,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OfflineArtifactsPath,

        [Parameter()]
        [switch]$Force
    )

    if (-not (Test-Path -LiteralPath $MapPath -PathType Leaf)) {
        throw "Map file not found: $MapPath"
    }

    $map = Import-PowerShellDataFile -Path $MapPath
    $items = @($map.Items)

    if ($items.Count -eq 0) {
        Write-Verbose 'No proprietary artifacts are configured in tools/proprietary-map.psd1.'
        return @()
    }

    if (-not $OfflineArtifactsPath) {
        $OfflineArtifactsPath = Join-Path -Path $RepositoryRoot -ChildPath '.artifacts/Artifacts'
    }

    $tempRoot = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath 'psunitytools-artifacts'
    $remoteCheckoutPath = Join-Path -Path $tempRoot -ChildPath 'Artifacts'
    $artifactSourcePath = $null
    $artifactSourceMode = $null
    $remoteFetchSucceeded = $false

    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

    try {
        if (-not (Test-Path -LiteralPath $remoteCheckoutPath -PathType Container)) {
            & git clone $ArtifactsRepository $remoteCheckoutPath | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw "git clone failed with exit code $LASTEXITCODE"
            }
        }
        else {
            & git -C $remoteCheckoutPath pull --ff-only | Out-Null
            if ($LASTEXITCODE -ne 0) {
                throw "git pull failed with exit code $LASTEXITCODE"
            }
        }

        $remoteFetchSucceeded = $true
        $artifactSourcePath = $remoteCheckoutPath
        $artifactSourceMode = 'Remote'
    }
    catch {
        Write-Warning "Unable to refresh artifacts from '$ArtifactsRepository'. Attempting offline fallback at '$OfflineArtifactsPath'."
    }

    if (-not $remoteFetchSucceeded) {
        if (Test-Path -LiteralPath $OfflineArtifactsPath -PathType Container) {
            # Air-gap path: assume .artifacts contains a full mirror matching Artifacts repository layout.
            $artifactSourcePath = $OfflineArtifactsPath
            $artifactSourceMode = 'Offline'
        }
        else {
            throw "Unable to retrieve proprietary artifacts from '$ArtifactsRepository' and no offline mirror found at '$OfflineArtifactsPath'."
        }
    }

    $results = foreach ($item in $items) {
        if (-not $item.SourcePath -or -not $item.DestinationPath) {
            throw 'Each map item must include SourcePath and DestinationPath.'
        }

        $source = Join-Path -Path $artifactSourcePath -ChildPath $item.SourcePath
        $destination = Join-Path -Path $RepositoryRoot -ChildPath $item.DestinationPath

        if (-not (Test-Path -LiteralPath $source)) {
            throw "Configured proprietary source not found in $artifactSourceMode mirror: $source"
        }

        $destinationParent = Split-Path -Path $destination -Parent
        if (-not (Test-Path -LiteralPath $destinationParent -PathType Container)) {
            New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
        }

        # Copy from the authorized private artifacts repository into a local checkout.
        Copy-Item -Path $source -Destination $destination -Recurse -Force:$Force.IsPresent

        [pscustomobject]@{
            SourcePath      = $item.SourcePath
            DestinationPath = $item.DestinationPath
            Updated         = $true
            SourceMode      = $artifactSourceMode
        }
    }

    return $results
}
