# Module Layout

## Structure

- `src/PSUnityTools/Public`: User-facing cmdlets.
- `src/PSUnityTools/Private`: Internal helper functions.
- `src/PSUnityTools/PSUnityTools.psm1`: Module loader/export surface.
- `src/PSUnityTools/PSUnityTools.psd1`: Module metadata and exports.

## Design Principles

- Public cmdlets stay task-focused and strongly documented.
- Private helpers handle shared mechanics (API calls, validation, mapping).
- Proprietary integrations are represented by explicit sync points, not committed source.

## Planned Module Families

- `Connection`: Unity auth/session helpers.
- `Camera`: Camera query and bulk update tools.
- `UserAccess`: User/role workflows.
- `Export`: Reporting and data extraction.
- `Ops`: Health checks, drift detection, maintenance automation.

## Migration Strategy

- Port one legacy script domain at a time.
- Keep legacy script behavior parity with tests.
- Deprecate old script entry points only after module parity is validated.
