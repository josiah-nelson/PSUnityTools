# Sync-UnityProprietaryArtifacts

## Summary

Synchronizes authorized proprietary/redacted files from the private Artifacts repository into a local checkout.

## Syntax

```powershell
Sync-UnityProprietaryArtifacts [[-RepositoryRoot] <string>] [[-ArtifactsRepository] <string>] [[-MapPath] <string>] [-Force]
```

## Parameters

- `RepositoryRoot`: Target checkout root.
- `ArtifactsRepository`: Source private repository URL.
- `MapPath`: Path to mapping data file.
- `Force`: Overwrite local destination files.

## Example

```powershell
Import-Module ./src/PSUnityTools/PSUnityTools.psd1 -Force
Sync-UnityProprietaryArtifacts -Force -Verbose
```

## Important

This cmdlet is for authorized contributors only. Proprietary code is not committed to this repository and is referenced externally for copyright compliance.
