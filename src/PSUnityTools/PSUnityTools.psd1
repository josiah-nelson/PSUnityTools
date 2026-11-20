@{
    RootModule           = 'PSUnityTools.psm1'
    ModuleVersion        = '0.1.0'
    GUID                 = 'f14622e5-2078-4104-b658-638b518634da'
    Author               = 'Josiah Nelson'
    CompanyName          = 'Community'
    Copyright            = '(c) Josiah Nelson. All rights reserved.'
    Description          = 'PowerShell tooling for Avigilon Unity Video operations and automation.'
    PowerShellVersion    = '7.2'
    FunctionsToExport    = @('Get-UnityScaffoldStatus', 'Sync-UnityProprietaryArtifacts')
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @('PowerShell', 'Avigilon', 'Unity', 'VMS', 'Security')
            LicenseUri   = 'https://github.com/josiah-nelson/PSUnityTools/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/josiah-nelson/PSUnityTools'
            ReleaseNotes = 'Initial scaffold for module migration and proprietary artifact controls.'
        }
    }
}
