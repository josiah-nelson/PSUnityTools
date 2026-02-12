Import-Module "$PSScriptRoot/../src/PSUnityTools/PSUnityTools.psd1" -Force

Describe 'PSUnityTools module' {
    It 'exports expected commands' {
        Get-Command -Name Get-UnityScaffoldStatus -ErrorAction Stop | Should -Not -BeNullOrEmpty
        Get-Command -Name Sync-UnityProprietaryArtifacts -ErrorAction Stop | Should -Not -BeNullOrEmpty
    }
}

Describe 'Get-UnityScaffoldStatus' {
    It 'returns required path state objects' {
        $results = Get-UnityScaffoldStatus -RepositoryRoot (Resolve-Path "$PSScriptRoot/..").Path
        $results | Should -Not -BeNullOrEmpty
        ($results | Where-Object Path -EQ 'src/PSUnityTools').Present | Should -BeTrue
    }
}
