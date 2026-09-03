

# Installs standard apps
function InstallApps {

    echo "Installing applications..."

    # Git
    winget install --id Git.Git -e --source winget

    # VS Code
    winget install -e --id Microsoft.VisualStudioCode --custom '/MERGETASKS="addcontextmenufiles,addcontextmenufolders"' --source winget

    # Visual Studio
    winget install --id Microsoft.VisualStudio.2022.Community --custom "--wait --add Microsoft.VisualStudio.Workload.NativeGame --includeRecommended" --source winget

    # WizTree
    winget install --id AntibodySoftware.WizTree --source winget

    # Perforce
    winget install -e --id Perforce.P4V --installer-type exe --silent --accept-package-agreements --accept-source-agreements --custom "REMOVEAPPS=P4ADMIN" --source winget

    # VNC
    
    $vncParams = New-Object System.Collections.ArrayList
    # Just install the server component, don't need the client
    $vncParams.Add('ADDLOCAL="Server"') > $null

    $vncParams.Add('SET_USEVNCAUTHENTICATION=1') > $null
    $vncParams.Add('VALUE_OF_USEVNCAUTHENTICATION=0') > $null
    $vncParams.Add('SET_PASSWORD=0') > $null
    $vncParams.Add('SET_USECONTROLAUTHENTICATION=1') > $null
    $vncParams.Add('VALUE_OF_USECONTROLAUTHENTICATION=0') > $null
    $vncParams.Add('SET_CONTROLPASSWORD=0') > $null
    $vncParams.Add('VIEWER_ASSOCIATE_VNC_EXTENSION=0') > $null

    $vncParams = $vncParams -join ' '

    winget install --id GlavSoft.TightVNC -e --override "/qn /norestart $vncParams"
   winget install --id RealVNC.VNCConnect.Viewer -e --source winget

    # Chrome 
    winget install --id Google.Chrome --source winget

    # Chrome 
    winget install --id EpicGames.EpicGamesLauncher --source winget

    echo "Done :)"
}


# Uninstalls apps that are not needed
function UninstallApps {

    echo "Uninstalling applications..."

    $apps = New-Object System.Collections.ArrayList

    $apps.Add('Clipchamp.Clipchamp') > $null
    $apps.Add('Microsoft.BingNews') > $null
    $apps.Add('Microsoft.BingWeather') > $null
    $apps.Add('Microsoft.ZuneVideo') > $null
    $apps.Add('Microsoft.ZuneMusic') > $null
    $apps.Add('SpotifyAB.SpotifyMusic') > $null
    $apps.Add('Microsoft.MicrosoftOfficeHub') > $null
    $apps.Add('Microsoft.MicrosoftSolitaireCollection') > $null
    $apps.Add('Microsoft.OutlookForWindows') > $null
    $apps.Add('Microsoft.YourPhone') > $null
    $apps.Add('Microsoft.People') > $null
    $apps.Add('Microsoft.Todos') > $null
    $apps.Add('Microsoft.WindowsCamera') > $null
    $apps.Add('Microsoft.WindowsMaps') > $null
    $apps.Add('Microsoft.WindowsSoundRecorder') > $null
    $apps.Add('Microsoft.PowerAutomateDesktop') > $null
    $apps.Add('Microsoft.Windows.Ai.Copilot.Provider') > $null
    $apps.Add('Microsoft.WindowsAlarms') > $null
    $apps.Add('Microsoft.MicrosoftEdge.Stable') > $null
    $apps.Add('MicrosoftWindows.Client.WebExperience') > $null
    $apps.Add('microsoft.windowscommunicationsapps') > $null
    $apps.Add('Microsoft.Getstarted') > $null
    $apps.Add('Microsoft.WindowsFeedbackHub') > $null
    $apps.Add('Microsoft.GetHelp') > $null
    

    function GetPackageFullName{
        Param
        (
            [Parameter(Mandatory=$true, Position=0)]
            [string] $Name
        )

        $Package = Get-AppxPackage -Name $Name
        $Line = $Package | findstr /r "PackageFullName +: .+"
        $Line -replace 'PackageFullName +: ', ''
    }


    foreach ($app in $apps) 
    {
        Write-Host "Uninstalling: " $app
        $package = GetPackageFullName $app
        Remove-AppxPackage -Package $package

        # Stop it from re-installing
        New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore\Deprovisioned\${app}_8wekyb3d8bbwe" -Force

    }


    # Uninstall OneDrive
    Write-Host "Uninstalling: Microsoft OneDrive"
    winget uninstall "Microsoft OneDrive"

    echo "Done :)"
}


#  Modifies various registy values to disable Windows features that are not needed
function ApplyRegEdits {


    echo "Applying registry edits..."

    # Disable edge swipe
    New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\default\LockDown\AllowEdgeSwipe" -Force 
    New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\default\LockDown\AllowEdgeSwipe" -Name "value" -Value 0 -PropertyType DWORD -Force 

    # Disable web results in Start menu
    New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Force
    New-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1 -PropertyType DWORD -Force

    # Disable notifications
    New-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableNotificationCenter" -Value 1 -PropertyType DWORD -Force 

    # Removes Task View from the Taskbar
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Value "0" -PropertyType Dword -Force

    # Removes Widgets from the Taskbar
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value "0" -PropertyType Dword -Force
    New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\PolicyManager\default\NewsAndInterests\AllowNewsAndInterests" -Name "value" -Value 0 -PropertyType DWORD -Force
    New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -Value 0 -PropertyType DWORD -Force

    # Removes Chat from the Taskbar
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Value "0" -PropertyType Dword -Force

    # Default StartMenu alignment 0=Left
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value "0" -PropertyType Dword -Force

    # Removes search from the Taskbar
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode"  -Value "0" -PropertyType Dword -Force

    # Disable Copilot
    New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Force
    New-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot"  -Value "1" -PropertyType Dword -Force


    # Prevent apps from re-installing themselves
    New-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SilentInstalledAppsEnabled"  -Value 0 -PropertyType Dword -Force

    echo "Done :)"

}

# Sets required environment variables
function SetEnvs{
    echo "Settings environment variables"

    [System.Environment]::SetEnvironmentVariable("UE-ZenSharedDataCacheHost", "Domus:8558", [System.EnvironmentVariableTarget]::Machine)

    echo "Done :)"
}

# Sets the computers power settings
function SetPowerPlan {


    echo "Setting power settings"

    # Set power plan to high performance
    $plans = powercfg /l 
    $plans = $plans -join "`n"
    $plan = $plans | findstr /r "High performance"
    $plan -match "........-....-....-....-............"
    $guid = $matches[0]

    powercfg /s $guid

    # Prevent the computer from sleeping or turning off the monitor automatically
    powercfg /Change monitor-timeout-ac 0
    powercfg /Change monitor-timeout-dc 0
    powercfg /Change standby-timeout-ac 0
    powercfg /Change standby-timeout-dc 0

    echo "Done :)"
}

# Create Windows Defender exclusions Unreal, VS, etc
function DefenderExclusions {

    echo "Adding Windows Defender exclusions..."

    $userPath = $env:USERPROFILE
    $pathExclusions = New-Object System.Collections.ArrayList
    $processExclusions = New-Object System.Collections.ArrayList
    $extensionExclusions = New-Object System.Collections.ArrayList

    $pathExclusions.Add('C:\P4V') > $null
    $pathExclusions.Add('C:\P4S') > $null
    $pathExclusions.Add('C:\P4P') > $null
    $pathExclusions.Add('C:\Orka') > $null

    $pathExclusions.Add($userPath + '\.dotnet') > $null
    $pathExclusions.Add($userPath + '\.librarymanager') > $null

    $pathExclusions.Add($userPath + '\AppData\Local\Microsoft\VisualStudio') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\Microsoft\VisualStudio Services') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\GitCredentialManager') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\GitHubVisualStudio') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\Microsoft\dotnet') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\Microsoft\VSApplicationInsights') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\Microsoft\VSCommon') > $null
    $pathExclusions.Add($userPath + '\AppData\Local\Temp\VSFeedbackIntelliCodeLogs') > $null

    $pathExclusions.Add($userPath + '\AppData\Roaming\Microsoft\VisualStudio') > $null
    $pathExclusions.Add($userPath + '\AppData\Roaming\NuGet') > $null
    $pathExclusions.Add($userPath + '\AppData\Roaming\Visual Studio Setup') > $null
    $pathExclusions.Add($userPath + '\AppData\Roaming\vstelemetry') > $null
    $pathExclusions.Add($userPath + '\AppData\Roaming\HeidiSQL') > $null

    $pathExclusions.Add('C:\ProgramData\Microsoft\VisualStudio') > $null
    $pathExclusions.Add('C:\ProgramData\Microsoft Visual Studio') > $null

    $pathExclusions.Add('C:\Program Files\Microsoft Visual Studio') > $null
    $pathExclusions.Add('C:\Program Files\Epic Games') > $null
    $pathExclusions.Add('C:\Program Files\Perforce') > $null

    $pathExclusions.Add('C:\Program Files (x86)\Microsoft Visual Studio') > $null


    $processExclusions.Add('ServiceHub.SettingsHost.exe') > $null
    $processExclusions.Add('ServiceHub.IdentityHost.exe') > $null
    $processExclusions.Add('ServiceHub.VSDetouredHost.exe') > $null
    $processExclusions.Add('ServiceHub.Host.CLR.x86.exe') > $null
    $processExclusions.Add('Microsoft.ServiceHub.Controller.exe') > $null
    $processExclusions.Add('PerfWatson2.exe') > $null
    $processExclusions.Add('sqlwriter.exe') > $null
    $processExclusions.Add('cl.exe') > $null
    $processExclusions.Add('link.exe') > $null
    $processExclusions.Add('cl-filter.exe') > $null
    $processExclusions.Add('link-filter.exe') > $null
    $processExclusions.Add('devenv.exe') > $null
    $processExclusions.Add('jp2launcher.exe') > $null
    $processExclusions.Add('vcpkgsrv.exe') > $null
    $processExclusions.Add('vctip.exe') > $null
    $processExclusions.Add('VcxprojReader.exe') > $null
    $processExclusions.Add('VaCodeInspectionsServer.exe') > $null
    $processExclusions.Add('VaDbMtx64.exe') > $null
    $processExclusions.Add('dotnet.exe') > $null
    $processExclusions.Add('MSBuild.exe') > $null
    $processExclusions.Add('UE4Editor.exe') > $null
    $processExclusions.Add('UnrealEditor.exe') > $null
    $processExclusions.Add('UnrealBuildTool.exe') > $null
    $processExclusions.Add('UnrealHeaderTool.exe') > $null
    $processExclusions.Add('UnrealPak.exe') > $null
    $processExclusions.Add('AutomationTool.exe') > $null
    $processExclusions.Add('ShaderCompileWorker.exe') > $null
    $processExclusions.Add('p4ps.exe') > $null


    $extensionExclusions.Add('.c') > $null
    $extensionExclusions.Add('.cpp') > $null
    $extensionExclusions.Add('.cs') > $null
    $extensionExclusions.Add('.h') > $null
    $extensionExclusions.Add('.hpp') > $null
    $extensionExclusions.Add('.o') > $null
    $extensionExclusions.Add('.pdb') > $null
    $extensionExclusions.Add('.db') > $null
    $extensionExclusions.Add('.sln') > $null
    $extensionExclusions.Add('.vcxproj') > $null
    $extensionExclusions.Add('.user') > $null
    $extensionExclusions.Add('.uproject') > $null

    $extensionExclusions.Add('.ini') > $null
    $extensionExclusions.Add('.log') > $null
    $extensionExclusions.Add('.ucas') > $null
    $extensionExclusions.Add('.utoc') > $null
    $extensionExclusions.Add('.pak') > $null


    Write-Host "This script will create Windows Defender exclusions for common Visual Studio 2022 folders and processes."
    Write-Host ""


    foreach ($exclusion in $pathExclusions) 
    {
        Write-Host "Adding Path Exclusion: " $exclusion
        Add-MpPreference -ExclusionPath $exclusion
    }

    foreach ($exclusion in $processExclusions)
    {
        Write-Host "Adding Process Exclusion: " $exclusion
        Add-MpPreference -ExclusionProcess $exclusion
    }

    foreach ($exclusion in $extensionExclusions)
    {
        Write-Host "Adding Extension Exclusion: " $exclusion
        Add-MpPreference -ExclusionExtension $exclusion
    }

   echo "Done :)"
}


SetPowerPlan
DefenderExclusions
ApplyRegEdits
SetEnvs
InstallApps
UninstallApps

echo "Setup complete :)"