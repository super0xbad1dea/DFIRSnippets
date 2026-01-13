<#
.Synopsis
   Get-BrowserExtensions
.DESCRIPTION
   This script gets installed Browser Extensions in Edge and Chrome. 
   Output per Browser Extension
        User = User, where Browser Extension is installed
        Browser = Edge or Chrome
        Category = There are three categories: KnownGood, VPN and unknown. KnownGood and VPN are manually maintained lists in this script.
        ExtensionID = Extension ID of the Extension. ATTENTION: The same plugin has different IDs in Edge and Chrome.
        ExtensionName = Extension Name, crafted of manifest.json OR localization file
        ExtensionVersion = Extension Version, crafted of manifest.json
        ExtensionInstallDate = Installation date of extension, based on file system information.
        ExtensionVersionInstallDate = Installation date of extension version(!), based on file system information. 
        ExtensionPath = File system path of extension
    At the end of a script run you get, besides the extensions, a statistics of number of warnings and how many extensions have been found. 
    To get an overview of all warnings, please scroll upwards to the start of the script.
.EXAMPLE
   # Windows Defender Live Response
   # Get unknown and known VPN Browser Extensions
   run Get-BrowserExtensions.ps1
.EXAMPLE
   # Windows Defender Live Response
   # Get all Browser Extensions (KnownGood, Unknown)
   run Get-BrowserExtensions.ps1 "-showallextensions"
.NOTES
   no notes
#>

[CmdletBinding()]
param (
    [switch]$ShowAllExtensions = $False
)

$global:FoundExtension = @()
$global:CounterWarning = 0

$BrowserEnginesAndPathes = @{
    Edge   = "Microsoft\Edge"  # C:\Users\%user%\AppData\Local\Microsoft\Edge\User Data\*\Extensions\
    Chrome = "Google\Chrome" # C:\Users\%user%\AppData\Local\Google\Chrome\User Data\*\Extensions\
}

$KnownExtensions = @{
    "KnownGood" = @(
        "gamjhjfeblghkihfjdpmbpajhlpmobbp";
        "maafgiompdekodanheihhgilkjchcakm";
        "ghbmnnjooekpmoecnnnilnnbdlolhkhi";
        "jdhdjbcalnfbmfdpfggcogaegfcjdcfp";
        "jmjflgjpcpepeafmmgdpfkogkghcpiha";
        "kfbdpdaobnofkbopebjglnaadopfikhh";
        "odfafepnkmbhccpbejgmiehpchacaeak";
        "cjpalhdlnbpafiamejdnhcphjbkeiagm";
        "pdffhmdngciaglkoonimfcmckehcpafo";
        "jlhmfgmfgeifomenelglieieghnjghma";
        "aapocclcgogkmnckokdopfmhonfmgoek";
        "aohghmighlieiainnegkcijnfilokake";
        "apdfllckaahabafndbhieahigkjlhalf";
        "felcaaldnbdncclmgdcncolpebgiejap";
        "pjkljhegncpnkpknbcohdijeoejaedia";
        "pkedcjkdefgpdelpbcmbmeomcjbeemfm";
        "nmmhkkegccagdldgiimedpiccmgmieda";
        "blpcfgokakmgnkcojhhkbfbldkacnbeo";
        "mhjfbmdgcfjbbpaeojofohoefgiehjai";
        "gighmmpiobklfepjocnamgkkbiglidom";
        "cfhdojbkjhnklbpkdaibdccddilifddb";
        "epcnnfbjfcgphgdmggkamkmgojdagdnn";
        "mlomiejdfkolichcflejclcbmpeaniij";
        "pkehgijcmpdhfbdbbnkijodmdjhbjlgp";
        "jeoacafpbcihiomhlakheieifhpjdfeo";
        "gcbommkclmclpchllfjekcdonpmejbdp";
        "efaidnbmnnnibpcajpcglclefindmkaj";
        "cifnddnffldieaamihfkhkdgnbhfmaci";
        "aapbdbdomjkkjkaonfhkkikfgjllcleb";
        "bkdgflcldnnnapblkhphbgpggdiikppg";
        "fdpohaocaechififmbbbbbknoalclacl";
        "bhghoamapcdpbohphigoooaddinpkbai";
        "jgaodbdddndbaijmcljdbglhpdhnjobg";
        "ifbmcpbgkhlpfcodhjhdbllhiaomkdej";
        "ndjpnladcallmjemlbaebfadecfhkepb";
        "edllcgchknhokighleffpipdedmpgiln";
        "gbkeegbaiigmenfmjfclcdgdpimamgkj";
        "joephgegnilhnnnocnkigpmmamgghage";
        "oaienfpdbimabhlgjlbdpocbogaijnam";
    );
   
}

function Get-BrowserExtensions ([string[]]$fBrowserEngine,[string[]]$fUser) {
    $BrowserPath = "C:\Users\$fUser\AppData\Local\$($BrowserEnginesAndPathes[$fBrowserEngine])\User Data\"
    if(Test-Path -Path $BrowserPath) {
        $BrowserFolders = (Get-ChildItem -Path $BrowserPath -Directory).Name
        Foreach ($Folder in $BrowserFolders) {
            if(Test-Path -Path "C:\Users\$fUser\AppData\Local\$($BrowserEnginesAndPathes[$fBrowserEngine])\User Data\$Folder\Extensions") {
                $Extensions = (Get-ChildItem -Path "C:\Users\$fUser\AppData\Local\$($BrowserEnginesAndPathes[$fBrowserEngine])\User Data\$Folder\Extensions" -Directory -Exclude "Temp") # Get all extension folders
                Foreach ($Extension in $Extensions) {

                    ForEach ($tExtensionCategory in $KnownExtensions.Keys) {
                        if($KnownExtensions[$tExtensionCategory] -contains $Extension.Name) {
                            $ExtensionCategory = $tExtensionCategory
                        } else {
                            $ExtensionCategory = "Unknown"
                        }
                    }

                    $tExtensionVersions = Get-ChildItem -Path $Extension.FullName -Directory
                    if ($tExtensionVersions.Count -gt 1) {
                        $global:CounterWarning++
                        Write-Warning "$($Extension.Name): Extension has more than one installed version"    
                    } 
                    Foreach ($tExtensionVersion in $tExtensionVersions) {
                        if (Test-Path "$($Extension.FullName)\$tExtensionVersion\manifest.json") {
                            $ExtensionManifest = Get-Content "$($Extension.FullName)\$tExtensionVersion\manifest.json" | ConvertFrom-Json
                            if($ExtensionManifest.name.StartsWith("__")) {
                                $tExtensionManifestName = ($ExtensionManifest.name | Select-String -Pattern '^__MSG_(.*)__$').Matches.Groups[1].Value
                                if (Test-Path "$($Extension.FullName)\$tExtensionVersion\_locales\en\messages.json") {
                                    $tExtensionName = Get-Content "$($Extension.FullName)\$tExtensionVersion\_locales\en\messages.json" | ConvertFrom-Json
                                    $ExtensionName = $tExtensionName.$($tExtensionManifestName).message
                                } else {
                                    $ExtensionName = "MISSING"
                                    $global:CounterWarning++
                                    Write-Warning "$($Extension.Name): Browser Extension Name not found because of missing localization file"
                                }  
                            } else {
                                $ExtensionName =$ExtensionManifest.name
                            }
                        } else {
                            $ExtensionName = "MISSING"
                            $global:CounterWarning++
                            Write-Warning "$($Extension.Name): Browser Extension Name not found because of missing manifest.json"
                        }                        

                        $global:FoundExtension  += [PSCustomObject] @{
                            User = ($fUser | Out-String).Trim()
                            Browser = ($fBrowserEngine | Out-String).Trim()
                            Category = ($ExtensionCategory | Out-String).Trim()
                            ExtensionID = ($Extension.Name | Out-String).Trim()
                            ExtensionName = ($ExtensionName| Out-String).Trim()
                            ExtensionVersion = ($ExtensionManifest.version| Out-String).Trim()
                            ExtensionInstallDate = ($Extension.CreationTime | Get-Date -f "yyyy-MM-dd HH:mm").Trim()
                            ExtensionVersionInstallDate = ($tExtensionVersion.CreationTime | Get-Date -f "yyyy-MM-dd HH:mm").Trim()
                            ExtensionPath = ($Extension.Fullname | Out-String).Trim()
                        }
                    }                
                }                
            }            
        }
    }
}

Write-Output "===================================================="
Write-Output "Browser Extension Scanner"
Write-Output "===================================================="
$Users = (Get-ChildItem -Path "C:\Users" -Directory -Exclude "*$").Name
Foreach ($User in $Users) {
    Get-BrowserExtensions "Edge" $User
    Get-BrowserExtensions "Chrome" $User
}
if ($FoundExtension.Category -contains "Unknown") {
    Write-Output "Unknown Extensions"
    Write-Output "----------------------------------------------------"
    $FoundExtension | where {$_.Category -eq "Unknown"} | fl
}
if(!$ShowAllExtensions) {
    Write-Output "If you also want to see well-known extensions, run this script with parameter '-ShowAllExtensions'"
} else {
    Write-Output "Well-known Extensions"
    Write-Output "----------------------------------------------------"
    $FoundExtension | where {$_.Category -eq "KnownGood"} | fl
}

Write-Output "===================================================="
Write-Output "Statistics"
Write-Output "----------------------------------------------------"
Write-Output "Warnings: $($CounterWarning)"
Write-Output "----------------------------------------------------"
Write-Output "Extensions:"
$FoundExtension.Category | Group-Object -NoElement
Write-Output "----------------------------------------------------"
if(!(Test-Path $ATPResultsFolder)) {
    New-Item -ItemType Directory -Path $ATPResultsFolder | Out-Null
}
