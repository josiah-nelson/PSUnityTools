# Contributing to PSUnityTools

## Contribution Requirements

- Pull requests are required for all changes.
- Direct commits to `main` are not allowed.
- Every PR must reference at least one issue.
- Every PR must pass CI checks before merge.

## Workflow

1. Create or select an issue.
2. Create a branch from `main` using the pattern: `feature/<short-name>` or `fix/<short-name>`.
3. Implement changes with tests and documentation updates.
4. Run local validation.
5. Open a PR using `.github/pull_request_template.md`.

## Local Validation

```powershell
Import-Module ./src/PSUnityTools/PSUnityTools.psd1 -Force
Invoke-Pester ./tests
```

## Code Standards

- Use approved PowerShell verb-noun naming.
- Keep public cmdlets documented with comment-based help.
- Add concise inline comments only where logic is not immediately obvious.
- Add or update markdown docs under `docs/cmdlets` for user-facing cmdlets.

## Proprietary and Third-Party Code Policy

- Do not commit closed-source or proprietary third-party code into this repository.
- If proprietary components are required for runtime, use the authorized fetch path in `tools/Sync-ProprietaryArtifacts.ps1`.
- Reference proprietary dependencies in documentation and mapping files, not committed binaries/source.
- Store Unity architecture/functionality discovery notes in `.artifacts/discovery-notes/` and manually transfer them to the private artifacts repository.
- Contributors must complete the “third-party/proprietary scan” checklist in every PR.

## Security and Compliance Checklist

Before opening a PR, confirm:

- [ ] No closed-source code or binaries were committed.
- [ ] License/source for all newly added dependencies is documented.
- [ ] Proprietary dependencies (if any) are fetched via `tools/Sync-ProprietaryArtifacts.ps1`.
- [ ] No secrets, tokens, certificates, or internal endpoints were committed.

## Reporting

Use GitHub issues for bugs, migration work, and enhancement proposals.
