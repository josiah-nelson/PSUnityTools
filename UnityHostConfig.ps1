$existing = Get-PackageProvider -ListAvailable -Name NuGet -ErrorAction SilentlyContinue |
            Sort-Object Version -Descending | Select-Object -First 1
 
if ($existing -and $existing.Version -ge [version]'2.8.5.201') {
    Write-Host "NuGet provider already installed: $($existing.Version)" -ForegroundColor Green
} else {
    Write-Host 'Installing NuGet provider...' -ForegroundColor Cyan
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope AllUsers | Out-Null
    Import-PackageProvider -Name NuGet -Force | Out-Null
    $installed = Get-PackageProvider -Name NuGet
    Write-Host "Installed NuGet provider: $($installed.Version)" -ForegroundColor Green
}
 
# Trust PSGallery so Install-Module doesn't prompt
if ((Get-PSRepository -Name PSGallery).InstallationPolicy -ne 'Trusted') {
    Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
    Write-Host 'PSGallery set to Trusted.' -ForegroundColor Cyan
}
 
# --- Optional: update PowerShellGet (the 1.0.0.1 version shipped with 2016 is very old) ---
if ($UpdatePowerShellGet) {
    Write-Host 'Updating PowerShellGet and PackageManagement...' -ForegroundColor Cyan
    Install-Module -Name PackageManagement -Force -AllowClobber -Scope AllUsers
    Install-Module -Name PowerShellGet     -Force -AllowClobber -Scope AllUsers
    Write-Host 'PSGet updated.' -ForegroundColor Green
}

Set-NetFirewallProfile -All -Enabled False -ErrorAction SilentlyContinue
Enable-PSRemoting -Force -SkipNetworkProfileCheck
Set-ExecutionPolicy -ExecutionPolicy Bypass -Force
Set-Item WSMan:\localhost\Client\TrustedHosts -Value '*' -Force
Enable-WSManCredSSP -Role Server -Force

Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Start-Service sshd
Set-Service -Name sshd -StartupType 'Automatic'
Set-Service -Name RemoteRegistry -StartupType Automatic
Set-Service -Name ssh-agent -StartupType Automatic
Set-Service -Name WinRM -StartupType Automatic
Set-Service -Name WSearch -StartupType Automatic
Set-Service -Name LanmanServer -StartupType Automatic
########################################
## Network List Manager 
########################################

## Disable unused Adapters 
Get-NetAdapter | Where-Object {$_.Status -ne "Up"} | Disable-NetAdapter -Confirm:$false

## Disable DNS registratrion on all adapters except KO:

## Set currently active Adapters to Private 
Get-NetConnectionProfile | Where-Object { $_.NetworkCategory -match "Public" } | Set-NetConnectionProfile -NetworkCategory Private

## Set Adapters to Private by default

# Define the registry path
$registryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles"

# Get the list of all subkeys
$subKeys = Get-ChildItem -Path $registryPath

foreach ($subKey in $subKeys) {
    # Get the full path of the subkey
    $subKeyPath = $subKey.PSPath

    # Get the current value of the "Category" DWORD
    $categoryValue = Get-ItemProperty -Path $subKeyPath -Name "Category" -ErrorAction SilentlyContinue

    if ($categoryValue -ne $null) {
        if ($categoryValue.Category -eq 0) {
            # Set the "Category" DWORD value to 1
            Set-ItemProperty -Path $subKeyPath -Name "Category" -Value 1
            Write-Host "Updated Category value to 1 for profile $subKeyPath" #Remove colon to avoid unexpected term
        } else {
            Write-Host "Category value is not 0 for profile $subKeyPath. Current value $($categoryValue.Category)" #Remove colon to avoid unexpected term /2 
        }
    } else {
        Write-Host "Category value not found for profile $subKeyPath" #Remove colon to avoid unexpected term
    }
}

#Check if the key exists
if (!(Test-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"))

{
    # Create the key if it does not exist
    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"
}

Set-ItemProperty -Path HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments -Name "SaveZoneInformation" -Value 1 -Type DWord

#Check if the key exists
if (!(Test-Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"))

{
    # Create the key if it does not exist
    New-Item -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"
}

Set-ItemProperty -Path HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments -Name "SaveZoneInformation" -Value 1 -Type DWord

# Configure UAC for Admins
Set-ItemProperty -Path HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System -Name "ConsentPromptBehaviorAdmin" -Value 0 -Type Dword

########################################
## DSC Items
########################################



# Time set
Start-Service -Name W32Time -ErrorAction SilentlyContinue
Set-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\TimeProviders\NtpClient -Name SpecialPollInterval -Value 900 -Type DWord
w32tm /config /manualpeerlist:"10.9.6.79" /update
w32tm /resync
w32tm /query /status

# Function to check if Microsoft Edge WebView2 Runtime is installed and install it if not
function Ensure-WebView2Installed {
    try {
        # Get the list of installed packages with WebView in their name
        $packages = Get-Package -Name "*WebView*" -ErrorAction SilentlyContinue

        $isInstalled = $false
        if ($packages) {
            foreach ($package in $packages) {
                if ($package.Name -like "*WebView2*") {
                    Write-Output "Microsoft Edge WebView2 Runtime is installed: $($package.Name) - Version: $($package.Version)"
                    $isInstalled = $true
                    break
                }
            }
        }

        if (-not $isInstalled) {
            Write-Output "Microsoft Edge WebView2 Runtime is not installed. Downloading and installing..."

            # Run the original installation script
            [Net.ServicePointManager]::SecurityProtocol = "tls12, tls11, tls"
            $installerPath = "C:\Avigilon\MicrosoftEdgeWebview2Setup.exe"
            Invoke-WebRequest "https://go.microsoft.com/fwlink/p/?LinkId=2124703" -OutFile $installerPath
            Start-Sleep -Seconds 10
            Start-Process $installerPath -ArgumentList "/silent","/install" -Wait
            Remove-Item $installerPath -Force
            
            Write-Output "Microsoft Edge WebView2 Runtime has been installed successfully."
        }
    } catch {
        Write-Output "An error occurred: $_"
    }
}

# Run the check and install if necessary
Ensure-WebView2Installed


Install-Module AdminToolbox.EndpointManagement -Force -AllowClobber -SkipPublisherCheck
Install-Module AdminToolbox.FileManagement -Force -AllowClobber -SkipPublisherCheck
Install-Module AdminToolbox.Networking -Force -AllowClobber -SkipPublisherCheck
Install-Module AdminToolbox.Remoting -Force -AllowClobber -SkipPublisherCheck


# Define the path to the file and the lines to append
$filePath = "C:\ProgramData\Avigilon\WebEndpoint Config\WebEndpoint.config.yaml"
$linesToAppend = @(
    "enableAllRoutes: true",
    "enableWebRtc: true"
)

# Read the content of the file
$content = Get-Content -Path $filePath

# Iterate over each line to append
foreach ($line in $linesToAppend) {
    # Check if the file already contains the line
    if ($content -notcontains $line) {
        # If the line was not found in the file, append it
        Add-Content -Path $filePath -Value $line
    }
}

Restart-Service -Name AvigilonUnityWebEndpointService

##################################
## Install PowerShell 7 ##

Enable-PSRemoting -Force -SkipNetworkProfileCheck
Set-ExecutionPolicy -ExecutionPolicy Bypass -Force
Set-Item WSMan:\localhost\Client\TrustedHosts -Value '*.na.ko.com' -Force

# Check current PowerShell version
if ($PSVersionTable.PSVersion.Major -ge 7) {
    Write-Host "PowerShell 7 or later is already installed." -ForegroundColor Yellow
    exit 0
}
[Net.ServicePointManager]::SecurityProtocol = "tls12, tls11, tls"
# Define variables
$downloadUrl = ""
$installerPath = "$env:TEMP\PowerShell-7-installer.msi"

# Use GitHub API to fetch the latest release of PowerShell 7
try {
    Write-Host "Fetching the latest PowerShell 7 release information..." 
    $releaseInfo = Invoke-RestMethod -Uri "https://api.github.com/repos/PowerShell/PowerShell/releases/latest" `
        -Headers @{ "User-Agent" = "Windows PowerShell Script" }
    
    if ($releaseInfo -and $releaseInfo.assets) {
        # Extract download URL for Windows MSI file
        $downloadUrl = $releaseInfo.assets | Where-Object { $_.name -match "win-x64.msi$" } | Select-Object -ExpandProperty browser_download_url

        if (-not $downloadUrl) {
            Write-Host "Failed to locate the Windows x64 MSI installer in the latest release." 
            exit 1
        }
    } else {
        Write-Host "Could not fetch release information from GitHub." 
        exit 1
    }
} catch {
    Write-Host "Error fetching release information: $_" 
    exit 1
}

# Download the installer
try {
    Write-Host "Downloading PowerShell 7 installer from: $downloadUrl" 
    [Net.ServicePointManager]::SecurityProtocol = "tls12, tls11, tls"
    Invoke-WebRequest -Uri $downloadUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "Download complete. Installer saved to: $installerPath" 
} catch {
    Write-Host "Error downloading the installer: $_" 
    exit 1
}

# Install PowerShell 7
try {
    Write-Host "Installing PowerShell 7..." 
    Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$installerPath`" /quiet /norestart ENABLE_PSREMOTING=1 REGISTER_MANIFEST=1 USE_MU=1 ENABLE_MU=1 ADD_PATH=1" -Wait
    Write-Host "PowerShell 7 installation complete!" 
} catch {
    Write-Host "Error during the installation process: $_" 
    exit 1
}

# Confirm installation
$installedPath = "$env:ProgramFiles\PowerShell\7\pwsh.exe"
if (Test-Path $installedPath) {
    Write-Host "PowerShell 7 was successfully installed. You can run it using the following path:" 
    Write-Host $installedPath 
} else {
    Write-Host "PowerShell 7 installation completed, but the executable was not found in the expected location." 
}

Add-MpPreference -ExclusionProcess "C:\Program Files\Avigilon\Avigilon Unity Server\VmsAdminPanel.exe",
"C:\Program Files\Avigilon\Avigilon Unity Server\VmsAdminPanelLauncher.exe",
"C:\Program Files\Avigilon\Avigilon Unity Server\VmsDaemonService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Daemon\VmsDaemon.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\VmsCore.exe",
"C:\Program Files\Avigilon\Avigilon Unity Server\VmsUpgraderApp.exe",
"C:\Program Files\Avigilon\Avigilon Unity Server\LPR6\LprDaemonApp.exe",
"C:\Program Files\Avigilon\Avigilon Unity Device Management\VmsDeviceManagement.exe",
"C:\Program Files\Avigilon\Avigilon Unity Analytics Add-on\AnalyticsDaemonService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Client\VmsClientApp.exe",
"C:\Program Files\Avigilon\Avigilon Unity Client Framework\AvigilonUnityClientFramework.exe",
"C:\Program Files\Avigilon\Avigilon Unity Web Endpoint\WebEndpointService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Web Endpoint\node.exe",
"C:\Program Files\Avigilon\Avigilon Unity API Gateway\VmsApiGateway.exe",
"C:\Program Files\Avigilon\Avigilon Unity Cloud Bridge\VmsCloudBridge.exe",
"C:\Program Files\Avigilon\Avigilon Unity Orchestrator Service\VmsOrchestratorService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Virtual Matrix\VmsVirtualMatrixApp.exe",
"C:\Program Files\Avigilon\Avigilon Unity Software Manager\Service\VmsLocalUpdaterService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Player\VmsPlayerApp.exe",
"C:\Program Files (x86)\Avigilon\Avigilon Unity Player\VmsPlayerApp.exe",
"C:\Program Files\Avigilon\Avigilon Unity Analytics Service\AnalyticsDaemonService.exe",
"C:\Program Files\Avigilon\Avigilon Unity Client\CefSharp.BrowserSubprocess.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgbouncer\pgbouncer.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\clusterdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\createdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\createuser.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\dropdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\dropuser.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\ecpg.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\initdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\isolationtester.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\libpq_pipeline.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\libpq_testclient.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\libpq_uri_regress.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\oid2name.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pgbench.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_amcheck.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_archivecleanup.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_basebackup.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_checksums.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_config.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_controldata.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_ctl.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_dump.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_dumpall.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_isolation_regress.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_isready.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_receivewal.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_recvlogical.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_regress.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_regress_ecpg.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_resetwal.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_restore.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_rewind.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_test_fsync.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_test_timing.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_upgrade.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_verifybackup.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\pg_waldump.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\postgres.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\psql.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\reindexdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\psql.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\reindexdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\vacuumdb.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\vacuumlo.exe",
"C:\Program Files\Avigilon\Avigilon Unity Core\bin\pgsql\bin\zic.exe",
"C:\Program Files\Avigilon\Avigilon Unity Player\CefSharp.BrowserSubprocess.exe",
"C:\Program Files\Avigilon\Avigilon Unity VirtualbMatrix\CefSharp.BrowserSubprocess.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Server\VmsAdminPanel.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Server\VmsAdminPanelLauncher.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Server\VmsDaemonService.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Server\VmsUpgraderApp.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Server\LPR6\LprDaemonApp.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Analytics Service\AnalyticsDaemonService.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Client\VmsClientApp.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Web Endpoint\WebEndpointService.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Web Endpoint\node.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Gateway\VmsWebGateway.exe",
"C:\Program Files\Avigilon\Avigilon Control Center Virtual Matrix\VmsVirtualMatrixApp.exe",
"C:\Program Files\Avigilon\Avigilon Player\VmsPlayerApp.exe",
"C:\Program Files (x86)\Avigilon\Avigilon Control Center Player\VmsPlayerApp.exe",
"C:\Program Files\Avigilon\Avigilon Platform Monitor Service\AvigilonPlatformMonitorService.exe"
Add-MpPreference -ExclusionExtension ".avd"
Add-MpPreference -ExclusionPath "$Env:programdata\Avigilon",
"$Env:appdata\Avigilon",
"$Env:localappdata\Avigilon",
"C:\Program Files\Avigilon",
"D:\AvigilonData",
"E:\AvigilonData",
"D:\AvigilonConfig",
"C:\AvigilonConfig"




# Show Hidden Files
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Hidden /t REG_DWORD /d 1 /f

function Set-RegValue {
    param(
        [Parameter(Mandatory)][string]$Path,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)]$Value,
        [ValidateSet('DWord', 'String', 'QWord', 'ExpandString', 'MultiString', 'Binary')]
        [string]$Type = 'DWord'
    )
    # Guarded: New-Item -Force on an existing key would wipe its values.
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    New-ItemProperty -LiteralPath $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function Remove-RegKey {
    param([Parameter(Mandatory)][string]$Path)
    if (Test-Path -LiteralPath $Path) {
        Remove-Item -LiteralPath $Path -Recurse -Force
    }
}

# --- Network list: set network signature category (1 = Private) ---
Set-RegValue -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\NetworkList\Signatures\010103000F0000F0010000000F0000F0C967A3643C3AD745950DA7859209176EF5B87C875FA20DF21951640E807D7C24' `
             -Name 'Category' -Value 1

# --- Attachment Manager: don't preserve zone info (Mark of the Web) ---
Set-RegValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Attachments' -Name 'SaveZoneInformation' -Value 1
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments' -Name 'SaveZoneInformation' -Value 1

# --- IE/legacy download signature checks ---
Set-RegValue -Path 'HKCU:\Software\Microsoft\Internet Explorer\Download' -Name 'CheckExeSignatures'   -Value 'no' -Type String
Set-RegValue -Path 'HKCU:\Software\Microsoft\Internet Explorer\Download' -Name 'RunInvalidSignatures' -Value 1

# --- Low-risk file types ---
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations' `
             -Name 'LowRiskFileTypes' `
             -Value '.zip;.rar;.nfo;.txt;.exe;.bat;.ps1;.cmd;.reg;.msi;.htm;.html;.fp;.xos;.bin;.ini;.psm1;.psd1' `
             -Type String

# --- UAC: elevate admins without prompting ---
Set-RegValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name 'ConsentPromptBehaviorAdmin' -Value 0

# --- Shutdown Event Tracker off ---
Set-RegValue -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Reliability' -Name 'ShutdownReasonOn' -Value 0
Remove-RegKey -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Reliability\ShutdownReasonUI'
Remove-RegKey -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power\ShutdownReasonUI'
Remove-RegKey -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power\ShutdownReasons'

# --- Explorer ---
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'Hidden'             -Value 1
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'ShowTaskViewButton' -Value 0

# --- Notifications / balloon tips / toasts ---
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'TaskbarNoNotification' -Value 1
Set-RegValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' -Name 'TaskbarNoNotification' -Value 0

Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'EnableBalloonTips' -Value 0
Set-RegValue -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name 'EnableBalloonTips' -Value 0

Set-RegValue -Path 'HKCU:\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications' -Name 'NoToastApplicationNotification'    -Value 1
Set-RegValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings'      -Name 'NOC_GLOBAL_SETTING_TOASTS_ENABLED' -Value 0


# Apply default Account Picture to all users (W11):

REG LOAD HKLM\Default C:\Users\Default\NTUSER.DAT
 
# Removes Widgets from the Taskbar
New-itemproperty "HKLM:\Default\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value "0" -PropertyType Dword
 
# Removes Chat from the Taskbar
New-itemproperty "HKLM:\Default\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Value "0" -PropertyType Dword
 
# Default StartMenu alignment 0=Left
New-itemproperty "HKLM:\Default\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value "0" -PropertyType Dword
 
REG UNLOAD HKLM\Default
