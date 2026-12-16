#requires -Version 3.0
<#
.SYNOPSIS
    Swap two Street Fighter 6 costume scene files and build a Fluffy Mod Manager zip.

.DESCRIPTION
    The game loads a costume's scene file (esfXXXvNN.scn.20) from the
    charparam/esf/esfXXX directory.  This script swaps the contents of two such
    scene files for one character and packages the result in the same layout as
    the existing swapC1C3forZangief.zip:

        <mod-name>/natives/stm/product/charparam/esf/<esf-code>/<two scenes>

    It only reads the source directory and never edits the source files.  The
    cmd/color files are not touched; the scene files carry the complete costume
    definition, so colors follow the swapped scene automatically.

    IMPORTANT: the scene files in -Root are treated as the originals.  If you
    already swapped a character manually in that directory, those files are no
    longer the vanilla versions.  Re-extract the original scenes before running
    the script for that character again.

.PARAMETER Root
    Directory that contains the esfXXX character folders.  Defaults to your
    current charparam folder.

.PARAMETER OutputDir
    Directory where the new mod zip is written.  Defaults to the SF6 mod folder
    that contains the existing swapC1C3forZangief.zip.

.PARAMETER Character
    Character folder/code, or a short name such as Zangief, Chun-Li, esf006.
    If omitted, the script shows a list and asks.

.PARAMETER CostumeA
    First costume number (1 = v00, 2 = v01, 3 = v02, 4 = v03, ...).

.PARAMETER CostumeB
    Second costume number.

.PARAMETER ModName
    Base name of the output zip and of the top-level folder inside it.  If
    omitted, it is auto-named like swapC1C3forZangief.

.PARAMETER Force
    Overwrite an existing output zip without asking.

.PARAMETER NoPrompt
    Fail instead of asking for missing values.  Useful from another script.

.EXAMPLE
    .\Swap-SF6-Costumes.ps1

.EXAMPLE
    .\Swap-SF6-Costumes.ps1 -Character esf006 -CostumeA 2 -CostumeB 4
#>
[CmdletBinding()]
param(
    [string]$Root = 'C:\Users\GODOPO\Desktop\my\game\mod\SF6\natives\stm\product\charparam\esf',
    [string]$OutputDir = 'C:\Users\GODOPO\Desktop\my\game\mod\SF6',
    [string]$Character = '',
    [int]$CostumeA = 0,
    [int]$CostumeB = 0,
    [string]$ModName = '',
    [switch]$Force,
    [switch]$NoPrompt
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

# Internal code -> names.  Unknown codes fall back to the code itself.
$charInfo = @{
    'esf001' = @{ Display = 'Ryu'; Short = 'Ryu' }
    'esf002' = @{ Display = 'Luke'; Short = 'Luke' }
    'esf003' = @{ Display = 'Kimberly'; Short = 'Kimberly' }
    'esf004' = @{ Display = 'Chun-Li'; Short = 'ChunLi' }
    'esf005' = @{ Display = 'Manon'; Short = 'Manon' }
    'esf006' = @{ Display = 'Zangief'; Short = 'Zangief' }
    'esf007' = @{ Display = 'JP'; Short = 'JP' }
    'esf008' = @{ Display = 'Dhalsim'; Short = 'Dhalsim' }
    'esf009' = @{ Display = 'Cammy'; Short = 'Cammy' }
    'esf010' = @{ Display = 'Ken'; Short = 'Ken' }
    'esf011' = @{ Display = 'Dee Jay'; Short = 'DeeJay' }
    'esf012' = @{ Display = 'Lily'; Short = 'Lily' }
    'esf013' = @{ Display = 'A.K.I.'; Short = 'AKI' }
    'esf014' = @{ Display = 'Rashid'; Short = 'Rashid' }
    'esf015' = @{ Display = 'Blanka'; Short = 'Blanka' }
    'esf016' = @{ Display = 'Juri'; Short = 'Juri' }
    'esf017' = @{ Display = 'Marisa'; Short = 'Marisa' }
    'esf018' = @{ Display = 'Guile'; Short = 'Guile' }
    'esf019' = @{ Display = 'Ed'; Short = 'Ed' }
    'esf020' = @{ Display = 'E. Honda'; Short = 'EHonda' }
    'esf021' = @{ Display = 'Jamie'; Short = 'Jamie' }
    'esf022' = @{ Display = 'Akuma'; Short = 'Akuma' }
    'esf025' = @{ Display = 'Sagat'; Short = 'Sagat' }
    'esf026' = @{ Display = 'M. Bison'; Short = 'MBison' }
    'esf027' = @{ Display = 'Terry'; Short = 'Terry' }
    'esf028' = @{ Display = 'Mai'; Short = 'Mai' }
    'esf029' = @{ Display = 'Elena'; Short = 'Elena' }
    'esf030' = @{ Display = 'C. Viper'; Short = 'CViper' }
    'esf031' = @{ Display = 'Alex'; Short = 'Alex' }
    'esf032' = @{ Display = 'Ingrid'; Short = 'Ingrid' }
    'esf101' = @{ Display = 'Akuma (Boss)'; Short = 'AkumaBoss' }
    'esf102' = @{ Display = 'M. Bison (Boss)'; Short = 'MBisonBoss' }
    'esf103' = @{ Display = 'Ingrid (Boss)'; Short = 'IngridBoss' }
}

function Get-CharInfo {
    param([string]$Code)
    if ($charInfo.ContainsKey($Code)) {
        return $charInfo[$Code]
    }
    return @{ Display = $Code; Short = $Code }
}

function Get-CostumeScenes {
    param(
        [string]$Dir,
        [string]$Code
    )

    $rx = '^' + [regex]::Escape($Code) + 'v(\d{2})\.scn\.20$'
    $result = @()
    foreach ($file in Get-ChildItem -LiteralPath $Dir -File -ErrorAction SilentlyContinue) {
        $m = [regex]::Match(
            $file.Name,
            $rx,
            [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
        )
        if ($m.Success) {
            $result += [pscustomobject]@{
                Costume = [int]$m.Groups[1].Value + 1
                File = $file
            }
        }
    }
    return @($result | Sort-Object Costume)
}

function Read-CostumeNumber {
    param(
        [string]$Prompt,
        [object[]]$Scenes
    )

    $valid = @($Scenes | ForEach-Object { $_.Costume })
    while ($true) {
        $text = Read-Host $Prompt
        $n = 0
        if ([int]::TryParse($text.Trim(), [ref]$n) -and ($valid -contains $n)) {
            return $n
        }
        Write-Host ("Please enter one of: " + ($valid -join ', '))
    }
}

function Show-SwapWarning {
    param(
        [System.IO.FileInfo]$File,
        [string]$Code,
        [int]$OtherCostume
    )

    $vm = [regex]::Match(
        $File.Name,
        'v(\d{2})\.scn\.20$',
        [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    )
    if (-not $vm.Success) {
        return
    }

    $ownCostume = [int]$vm.Groups[1].Value + 1
    $bytes = [System.IO.File]::ReadAllBytes($File.FullName)
    # Scene path strings are UTF-16LE.
    $text = [System.Text.Encoding]::Unicode.GetString($bytes)

    $ownRef = 'Product/Model/esf/' + $Code + '/' + $ownCostume.ToString('000')
    $otherRef = 'Product/Model/esf/' + $Code + '/' + $OtherCostume.ToString('000')
    $hasOwn = $text.IndexOf($ownRef, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
    $hasOther = $text.IndexOf($otherRef, [System.StringComparison]::OrdinalIgnoreCase) -ge 0

    if ((-not $hasOwn) -and $hasOther) {
        $message = (
            "{0} does not reference its own costume folder {1}; it references {2}. " +
            "The source may already be swapped, so this run would swap it back."
        ) -f $File.Name, $ownRef, $otherRef
        Write-Warning $message
    }
}

if (-not (Test-Path -LiteralPath $Root -PathType Container)) {
    throw "Character folder not found: $Root"
}
if (-not (Test-Path -LiteralPath $OutputDir -PathType Container)) {
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
}

$charDirs = @(
    Get-ChildItem -LiteralPath $Root -Directory |
        Where-Object { $_.Name -match '^esf\d+$' } |
        Sort-Object Name
)
if ($charDirs.Count -eq 0) {
    throw "No esfXXX folders found in: $Root"
}

if ([string]::IsNullOrWhiteSpace($Character)) {
    if ($NoPrompt) {
        throw 'Character is required when -NoPrompt is used.'
    }

    Write-Host ''
    Write-Host 'Characters with at least two v scenes:'
    foreach ($dir in $charDirs) {
        $info = Get-CharInfo $dir.Name
        $scenes = @(Get-CostumeScenes $dir.FullName $dir.Name)
        if ($scenes.Count -ge 2) {
            $labels = @($scenes | ForEach-Object { 'C' + $_.Costume }) -join ', '
            Write-Host ('  {0,-7} {1,-16} {2}' -f $dir.Name, $info.Display, $labels)
        }
    }
    Write-Host ''
    $Character = Read-Host 'Enter character code or name (for example: esf006 or Zangief)'
}

$requested = $Character.Trim()
$charDir = $null
foreach ($dir in $charDirs) {
    $info = Get-CharInfo $dir.Name
    if (($dir.Name -ieq $requested) -or
        ($info.Display -ieq $requested) -or
        ($info.Short -ieq $requested)) {
        $charDir = $dir
        break
    }
}
if ((-not $charDir) -and ($requested -match '^\d{1,3}$')) {
    $guess = 'esf' + ([int]$requested).ToString('000')
    $charDir = $charDirs | Where-Object { $_.Name -ieq $guess } | Select-Object -First 1
}
if (-not $charDir) {
    throw "Character not found: $Character (use a folder name such as esf006)"
}

$code = $charDir.Name
$info = Get-CharInfo $code
$scenes = @(Get-CostumeScenes $charDir.FullName $code)
if ($scenes.Count -lt 2) {
    $found = @($scenes | ForEach-Object { 'C' + $_.Costume }) -join ', '
    throw "Only these v scenes were found for ${code}: $found. At least two are needed."
}

if ($CostumeA -le 0) {
    if ($NoPrompt) {
        throw 'CostumeA is required when -NoPrompt is used.'
    }
    Write-Host ''
    Write-Host ("Available costumes for {0} ({1}):" -f $info.Display, $code)
    foreach ($scene in $scenes) {
        Write-Host ('  C{0} -> {1}' -f $scene.Costume, $scene.File.Name)
    }
    $CostumeA = Read-CostumeNumber -Prompt 'First costume number' -Scenes $scenes
}
if ($CostumeB -le 0) {
    if ($NoPrompt) {
        throw 'CostumeB is required when -NoPrompt is used.'
    }
    $CostumeB = Read-CostumeNumber -Prompt 'Second costume number' -Scenes $scenes
}

$available = @($scenes | ForEach-Object { $_.Costume })
if ($available -notcontains $CostumeA) {
    throw ("Costume {0} is not available for {1}. Available: {2}" -f $CostumeA, $code, ($available -join ', '))
}
if ($available -notcontains $CostumeB) {
    throw ("Costume {0} is not available for {1}. Available: {2}" -f $CostumeB, $code, ($available -join ', '))
}
if ($CostumeA -eq $CostumeB) {
    throw 'CostumeA and CostumeB must be different.'
}

$sceneA = ($scenes | Where-Object { $_.Costume -eq $CostumeA } | Select-Object -First 1).File
$sceneB = ($scenes | Where-Object { $_.Costume -eq $CostumeB } | Select-Object -First 1).File

Show-SwapWarning -File $sceneA -Code $code -OtherCostume $CostumeB
Show-SwapWarning -File $sceneB -Code $code -OtherCostume $CostumeA

$lowCostume = [Math]::Min($CostumeA, $CostumeB)
$highCostume = [Math]::Max($CostumeA, $CostumeB)
if ([string]::IsNullOrWhiteSpace($ModName)) {
    $ModName = 'swap_{2}_C{0}C{1}' -f $lowCostume, $highCostume, $info.Short
}

$zipBase = $ModName.Trim()
if ($zipBase.EndsWith('.zip', [System.StringComparison]::OrdinalIgnoreCase)) {
    $zipBase = $zipBase.Substring(0, $zipBase.Length - 4)
}
foreach ($ch in [System.IO.Path]::GetInvalidFileNameChars()) {
    $zipBase = $zipBase.Replace([string]$ch, '_')
}
$zipBase = $zipBase.Trim()
if ([string]::IsNullOrWhiteSpace($zipBase)) {
    throw 'The mod name is empty.'
}

$zipPath = Join-Path $OutputDir ($zipBase + '.zip')
if (Test-Path -LiteralPath $zipPath) {
    $overwrite = [bool]$Force
    if ((-not $overwrite) -and (-not $NoPrompt)) {
        $answer = Read-Host ("{0}.zip already exists. Overwrite? [y/N]" -f $zipBase)
        $overwrite = $answer -match '^(y|yes)$'
    }
    if (-not $overwrite) {
        throw "Cancelled: output already exists: $zipPath"
    }
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('sf6-swap-' + [guid]::NewGuid().ToString('N'))
$stageMod = Join-Path $tempRoot $zipBase
$stageDir = Join-Path $stageMod ('natives\stm\product\charparam\esf\' + $code)
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

try {
    # Target file A receives B's content, and target file B receives A's content.
    Copy-Item -LiteralPath $sceneB.FullName -Destination (Join-Path $stageDir $sceneA.Name) -Force
    Copy-Item -LiteralPath $sceneA.FullName -Destination (Join-Path $stageDir $sceneB.Name) -Force

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $tempZip = Join-Path $tempRoot ($zipBase + '.zip')
    # Create the archive manually so entry names always use forward slashes,
    # including on Windows PowerShell/.NET Framework.
    $zipStream = [System.IO.File]::Open($tempZip, [System.IO.FileMode]::CreateNew)
    $archive = New-Object -TypeName System.IO.Compression.ZipArchive -ArgumentList @(
        $zipStream,
        [System.IO.Compression.ZipArchiveMode]::Create
    )
    try {
        $baseLength = $stageMod.Length

        # FMM detects the mod root from directory entries.  If the zip only has
        # file entries, FMM can treat the top-level folder as part of the mod
        # path and deploy "swap.../natives/..." under an extra folder instead of
        # stripping "swap..." as the mod's root.  Add the directory entries so
        # the zip matches the known-working swapC1C3forZangief.zip layout.
        $directories = @($stageMod) + @(
            Get-ChildItem -LiteralPath $stageMod -Recurse -Directory |
                ForEach-Object { $_.FullName }
        )
        foreach ($directory in $directories) {
            if ($directory -eq $stageMod) {
                $entryName = $zipBase + '/'
            }
            else {
                $relDir = $directory.Substring($baseLength + 1).Replace('\', '/')
                $entryName = $zipBase + '/' + $relDir + '/'
            }
            [void]$archive.CreateEntry($entryName)
        }

        foreach ($file in Get-ChildItem -LiteralPath $stageMod -Recurse -File) {
            $rel = $file.FullName.Substring($baseLength + 1).Replace('\', '/')
            $entryName = $zipBase + '/' + $rel
            $entry = $archive.CreateEntry(
                $entryName,
                [System.IO.Compression.CompressionLevel]::Optimal
            )
            $entryStream = $entry.Open()
            $fileStream = [System.IO.File]::OpenRead($file.FullName)
            try {
                $fileStream.CopyTo($entryStream)
            }
            finally {
                $fileStream.Dispose()
                $entryStream.Dispose()
            }
        }
    }
    finally {
        $archive.Dispose()
        $zipStream.Dispose()
    }

    # Check the two required entries exist before putting the zip in place.
    $zip = [System.IO.Compression.ZipFile]::OpenRead($tempZip)
    try {
        $entryNames = @($zip.Entries | ForEach-Object { $_.FullName.Replace('\', '/') })
        $expected = @(
            ($zipBase + '/'),
            ($zipBase + '/natives/'),
            ('{0}/natives/stm/product/charparam/esf/{1}/' -f $zipBase, $code),
            ('{0}/natives/stm/product/charparam/esf/{1}/{2}' -f $zipBase, $code, $sceneA.Name),
            ('{0}/natives/stm/product/charparam/esf/{1}/{2}' -f $zipBase, $code, $sceneB.Name)
        )
        foreach ($name in $expected) {
            if ($entryNames -notcontains $name) {
                throw "Zip verification failed: missing $name"
            }
        }
    }
    finally {
        $zip.Dispose()
    }

    if (Test-Path -LiteralPath $zipPath) {
        Remove-Item -LiteralPath $zipPath -Force
    }
    Move-Item -LiteralPath $tempZip -Destination $zipPath -Force
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ''
Write-Host ('Mod created: ' + $zipPath)
Write-Host ('Character: {0} ({1})' -f $info.Display, $code)
Write-Host ('Swapped: C{0} ({1}) <-> C{2} ({3})' -f $CostumeA, $sceneA.Name, $CostumeB, $sceneB.Name)
Write-Host 'Source files were NOT modified. cmd/color files were NOT changed.'
