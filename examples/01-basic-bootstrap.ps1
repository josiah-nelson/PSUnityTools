Import-Module "$PSScriptRoot/../src/PSUnityTools/PSUnityTools.psd1" -Force

# Validate scaffold integrity.
Get-UnityScaffoldStatus | Format-Table -AutoSize

# Optional: pull proprietary assets for authorized contributors.
# Sync-UnityProprietaryArtifacts -Verbose
