# Proprietary Artifact Integration

## Policy

This repository does not store proprietary or closed-source third-party code.

When proprietary assets are required, they must be fetched from the private repository:

- `https://github.com/josiah-nelson/Artifacts`

Access is restricted to authorized parties. This separation is required to comply with applicable copyright law.

## How It Works

1. Define source-to-destination mappings in `tools/proprietary-map.psd1`.
2. Run:

```powershell
./tools/Sync-ProprietaryArtifacts.ps1
```

3. The script fetches from the private Artifacts repository and copies only mapped files.

## Example Mapping

```powershell
@{
  Items = @(
    @{ SourcePath = 'UnityCore/PrivateApi.dll'; DestinationPath = 'external/proprietary/UnityCore/PrivateApi.dll' }
  )
}
```

## Notes for Contributors and Agents

- Never commit proprietary assets after sync.
- Add `.gitignore` rules for any local proprietary output directories.
- Document proprietary dependency requirements in PR descriptions.
