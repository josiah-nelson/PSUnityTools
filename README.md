# PSUnityTools

PowerShell modules and utilities for Avigilon Unity VMS operations.

## Goals

- Consolidate scattered scripts into reusable, testable PowerShell modules.
- Build highly specialized operational tooling for Avigilon Unity Video workflows.
- Keep proprietary/closed-source code out of this repository while preserving integration paths.
- Enforce a pull-request-first contribution workflow.

## Repository Layout

- `src/PSUnityTools`: Primary PowerShell module source.
- `tests`: Pester test suite.
- `docs`: Architecture, migration notes, and cmdlet documentation.
- `tools`: Utility scripts (including proprietary artifact sync).
- `.github`: CI, issue templates, and pull request template.

## Quick Start

```powershell
# From repository root
Import-Module ./src/PSUnityTools/PSUnityTools.psd1 -Force
Get-UnityScaffoldStatus
```

## Proprietary Artifact Policy

This repository must not contain third-party closed-source or proprietary code.

If a cmdlet requires proprietary artifacts, use the private artifact sync path documented in:

- `tools/Sync-ProprietaryArtifacts.ps1`
- `docs/proprietary-artifacts.md`

Authorized users can source redacted/private assets from:

- `https://github.com/josiah-nelson/Artifacts`

For offline/air-gap packaging, keep a local mirror at `.artifacts/Artifacts` that matches the private repository structure.

## Migration Plan (Initial)

1. Inventory current scripts and classify by domain (API, camera ops, user/device admin, reporting).
2. Define cmdlet families and nouns.
3. Wrap scripts into `Public` cmdlets + `Private` helpers.
4. Add comment-based help and markdown docs for each cmdlet.
5. Add Pester coverage for behavior and error handling.
6. Retire one-off scripts as module equivalents reach parity.

## Contributing

See `CONTRIBUTING.md` for branch, PR, testing, and code policy requirements.

## Initial Issue Bootstrap

After authenticating GitHub CLI, create the planned issue backlog with:

```powershell
./tools/Create-InitialIssues.ps1
```
