# Agent Instructions for PSUnityTools

This file defines repository-specific rules for autonomous LLM/code agents.

## Primary Goal

Build and maintain PowerShell modules and utilities for Avigilon Unity workflows while keeping this repository free of closed-source third-party code.

## Required Workflow

1. Work from a branch and open a pull request for every change.
2. Update tests and docs in the same PR when behavior changes.
3. Run a dedicated compliance pass before finalizing work.

## Mandatory Compliance Pass (Do Not Skip)

Before opening or updating a PR, perform and document a dedicated pass to verify:

- No third-party closed-source code has been added.
- No proprietary binaries/source files have been committed.
- No license-incompatible snippets were copied into this repository.
- Any proprietary dependency is only referenced and fetched from authorized private storage.

If any questionable content is found, stop and flag it in the PR notes.

## Proprietary Code Handling Rules

- Proprietary/closed-source code must not be committed to this repository.
- Proprietary artifacts may be referenced through:
  - `tools/proprietary-map.psd1`
  - `tools/Sync-ProprietaryArtifacts.ps1`
- Maintain an offline/air-gap mirror at `.artifacts/Artifacts` when needed.
- Authorized source repository: `https://github.com/josiah-nelson/Artifacts`
- Include a clear note when a feature depends on proprietary code and state that access is limited to authorized parties to comply with copyright law.

## Unity Discovery Notes (Required)

- Document key discoveries about Unity architecture, proprietary logic, or implementation behavior in `.artifacts/discovery-notes/`.
- Discovery notes in `.artifacts` are for manual transfer to the private artifacts repository and must not be committed to this repository.
- When GitHub artifact sync is unavailable, agents should assume `.artifacts/Artifacts` contains a full mirror with the same structure as `josiah-nelson/Artifacts`.

## Coding Expectations

- Use PowerShell verb-noun naming for public functions.
- Add complete comment-based help for public cmdlets.
- Keep inline comments concise and focused on non-obvious logic.
- Favor small, composable private helper functions.

## Output Expectations

- Include migration notes when replacing legacy scripts.
- Call out any unresolved dependency on proprietary artifacts.
- Keep PR descriptions explicit about scope, testing, and compliance checks.
