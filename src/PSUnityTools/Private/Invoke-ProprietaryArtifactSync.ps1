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

    $tempRoot = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath 'psunitytools-artifacts'
    $artifactCheckoutPath = Join-Path -Path $tempRoot -ChildPath 'Artifacts'

    if (-not (Test-Path -LiteralPath $artifactCheckoutPath -PathType Container)) {
        New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
        & git clone $ArtifactsRepository $artifactCheckoutPath | Out-Null
    }
    else {
        & git -C $artifactCheckoutPath pull --ff-only | Out-Null
    }

    $results = foreach ($item in $items) {
        if (-not $item.SourcePath -or -not $item.DestinationPath) {
            throw 'Each map item must include SourcePath and DestinationPath.'
        }

        $source = Join-Path -Path $artifactCheckoutPath -ChildPath $item.SourcePath
        $destination = Join-Path -Path $RepositoryRoot -ChildPath $item.DestinationPath

        if (-not (Test-Path -LiteralPath $source)) {
            throw "Configured proprietary source not found: $source"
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
        }
    }

    return $results
}
