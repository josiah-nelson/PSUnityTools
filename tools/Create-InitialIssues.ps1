<#
.SYNOPSIS
Creates the initial GitHub issue backlog for PSUnityTools.

.DESCRIPTION
Requires GitHub CLI authentication (`gh auth login`) and repository access.
#>
[CmdletBinding()]
param(
    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$Repository = 'josiah-nelson/PSUnityTools'
)

$null = & gh auth status 2>$null
if ($LASTEXITCODE -ne 0) {
    throw 'GitHub CLI is not authenticated. Run: gh auth login'
}

$requiredLabels = @(
    @{ Name = 'migration'; Color = '0E8A16'; Description = 'Script and tooling migration work' }
    @{ Name = 'documentation'; Color = '0075CA'; Description = 'Documentation improvements' }
    @{ Name = 'enhancement'; Color = 'A2EEEF'; Description = 'New capability' }
)

foreach ($label in $requiredLabels) {
    & gh label create `
        --repo $Repository `
        --name $label.Name `
        --color $label.Color `
        --description $label.Description `
        --force 2>$null
}

$issues = @(
    @{
        Title  = '[Migration] Refactor/convert josiah-nelson/UnityTools into native PowerShell modules and cmdlets'
        Labels = 'migration,enhancement'
        Body   = @'
## Source
- Repository: https://github.com/josiah-nelson/UnityTools

## Goal
Refactor and convert existing UnityTools scripts into native PowerShell module structure under PSUnityTools.

## Scope
- Inventory scripts and group by domain.
- Define verb-noun cmdlet names and parameter contracts.
- Implement public cmdlets + private helpers.
- Add complete comment-based help and markdown cmdlet docs.
- Add Pester tests.

## Acceptance Criteria
- [ ] Script inventory completed
- [ ] Initial cmdlet family map approved
- [ ] First migrated cmdlet set merged
- [ ] Documentation and examples included
- [ ] Test coverage added
'@
    }
    @{
        Title  = '[Migration] Build script inventory and migration matrix'
        Labels = 'migration'
        Body   = 'Create a normalized inventory of existing scripts/tools and map each to planned module cmdlets.'
    }
    @{
        Title  = '[Feature] Implement Connect-UnitySession and auth abstraction'
        Labels = 'enhancement'
        Body   = 'Create a reusable Unity authentication/session layer for all cmdlet families.'
    }
    @{
        Title  = '[Feature] Add camera operations cmdlets (query/update/bulk)'
        Labels = 'enhancement'
        Body   = 'Implement camera-focused cmdlets with safe defaults and bulk operation support.'
    }
    @{
        Title  = '[Compliance] Add CI checks to block proprietary artifacts from commits'
        Labels = 'enhancement'
        Body   = 'Add guardrails in CI to fail if proprietary/closed-source files are committed to this repo.'
    }
    @{
        Title  = '[Docs] Enforce cmdlet markdown docs and examples'
        Labels = 'documentation'
        Body   = 'Require markdown docs and usage examples for each public cmdlet.'
    }
    @{
        Title  = '[Build] Add semantic versioning and release workflow'
        Labels = 'enhancement'
        Body   = 'Define release/versioning workflow and automate changelog/release tasks.'
    }
)

foreach ($issue in $issues) {
    & gh issue create `
        --repo $Repository `
        --title $issue.Title `
        --label $issue.Labels `
        --body $issue.Body

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create issue: $($issue.Title)"
    }
}

Write-Host 'Initial issues created.' -ForegroundColor Green
