function Get-UnityScaffoldStatus {
    <#
    .SYNOPSIS
    Returns a health view of the PSUnityTools scaffold.

    .DESCRIPTION
    Inspects key repository paths and files used by the module scaffold,
    migration workflow, and proprietary artifact controls. This command is
    intended as a fast validation step before development, testing, or CI runs.

    .PARAMETER RepositoryRoot
    Root path of the PSUnityTools repository. Defaults to the current location.

    .EXAMPLE
    Get-UnityScaffoldStatus

    Validates required paths from the current directory.

    .EXAMPLE
    Get-UnityScaffoldStatus -RepositoryRoot 'C:\Repos\PSUnityTools'

    Validates required paths for a specific repository clone.

    .OUTPUTS
    [pscustomobject] with `Path`, `Type`, and `Present` fields.
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$RepositoryRoot = (Get-Location).Path
    )

    $requiredPaths = @(
        @{ Path = 'src/PSUnityTools'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'src/PSUnityTools/Public'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'src/PSUnityTools/Private'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'tests'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'docs'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'tools'; Type = 'Directory'; PathType = 'Container' }
        @{ Path = 'CONTRIBUTING.md'; Type = 'File'; PathType = 'Leaf' }
        @{ Path = 'AGENTS.md'; Type = 'File'; PathType = 'Leaf' }
        @{ Path = 'tools/proprietary-map.psd1'; Type = 'File'; PathType = 'Leaf' }
    )

    foreach ($item in $requiredPaths) {
        $fullPath = Join-Path -Path $RepositoryRoot -ChildPath $item.Path
        [pscustomobject]@{
            Path    = $item.Path
            Type    = $item.Type
            Present = Test-Path -LiteralPath $fullPath -PathType $item.PathType
        }
    }
}
