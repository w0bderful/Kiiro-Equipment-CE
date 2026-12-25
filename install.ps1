param([string]$GameDir='D:/SteamLibrary/steamapps/common/RimWorld',[string]$ConfigDir="$env:USERPROFILE/AppData/LocalLow/Ludeon Studios/RimWorld by Ludeon Studios/Config")
$ErrorActionPreference='Stop'
if(Get-Process RimWorld -ErrorAction SilentlyContinue){throw 'Close RimWorld before installing.'}
$backup=Join-Path $env:LOCALAPPDATA ('Kiiro-Equipment-CE/backups/'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $backup -Force | Out-Null
$mods=[IO.Path]::GetFullPath((Join-Path $GameDir 'Mods'))
$target=[IO.Path]::GetFullPath((Join-Path $mods 'Kiiro-Equipment-CE'))
if([IO.Path]::GetDirectoryName($target) -ne $mods){throw 'Invalid installation path'}
if(Test-Path -LiteralPath $target){Move-Item -LiteralPath $target -Destination "$backup/Kiiro-Equipment-CE"}
New-Item -ItemType Directory -Path $target | Out-Null
foreach($part in @('1.7','About','Defs','Patches','Textures','README.md')){Copy-Item -LiteralPath "$PSScriptRoot/$part" -Destination $target -Recurse -Force}
$config=Join-Path $ConfigDir 'ModsConfig.xml'
[xml]$doc=Get-Content -LiteralPath $config -Raw
$list=$doc.SelectSingleNode('/ModsConfigData/activeMods')
if(!@($list.SelectNodes('li') | Where-Object {$_.InnerText -eq 'w0bderful.kiiroequipmentce'}).Count){
 Copy-Item -LiteralPath $config -Destination "$backup/ModsConfig.xml"
 $node=$doc.CreateElement('li');$node.InnerText='w0bderful.kiiroequipmentce'
 $after=@($list.SelectNodes('li') | Where-Object {$_.InnerText -eq 'noflag.kiiroexpansion'})[0]
 if($after){[void]$list.InsertAfter($node,$after)}else{[void]$list.AppendChild($node)}
 $doc.Save($config)
}
Write-Output "Installed and enabled Kiiro Equipment Expansion CE. Backup: $backup"
