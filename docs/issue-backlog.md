# Initial GitHub Issue Backlog

Use these with `gh issue create` once authenticated.

## 1. Refactor josiah-nelson/UnityTools into native PowerShell modules and cmdlets

- **Title**: `[Migration] Refactor/convert josiah-nelson/UnityTools into native PowerShell modules and cmdlets`
- **Labels**: `migration,enhancement`
- **Body**:

```markdown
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
```

## 2. Script inventory and migration matrix

- **Title**: `[Migration] Build script inventory and migration matrix`
- **Labels**: `migration`

## 3. Establish Avigilon Unity connection/auth layer

- **Title**: `[Feature] Implement Connect-UnitySession and auth abstraction`
- **Labels**: `enhancement`

## 4. Camera operations cmdlet family

- **Title**: `[Feature] Add camera operations cmdlets (query/update/bulk)`
- **Labels**: `enhancement`

## 5. Proprietary dependency boundary validation in CI

- **Title**: `[Compliance] Add CI checks to block proprietary artifacts from commits`
- **Labels**: `enhancement`

## 6. Documentation hardening for every public cmdlet

- **Title**: `[Docs] Enforce cmdlet markdown docs and examples`
- **Labels**: `documentation`

## 7. Module packaging and release workflow

- **Title**: `[Build] Add semantic versioning and release workflow`
- **Labels**: `enhancement`
