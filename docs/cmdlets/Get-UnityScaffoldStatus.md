# Get-UnityScaffoldStatus

## Summary

Checks whether core scaffold directories and files are present in a PSUnityTools repository checkout.

## Syntax

```powershell
Get-UnityScaffoldStatus [[-RepositoryRoot] <string>]
```

## Parameters

- `RepositoryRoot`: Repository path to validate. Defaults to current working directory.

## Example

```powershell
Get-UnityScaffoldStatus -RepositoryRoot 'C:\Repos\PSUnityTools'
```

## Output

Returns objects with:

- `Path`: Relative required path.
- `Type`: `Directory` or `File`.
- `Present`: Boolean status.
