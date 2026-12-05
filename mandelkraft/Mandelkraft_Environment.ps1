param(
    [string]$GodotPath = "",
    [string]$GodotDownloadUrl = "",
    [switch]$DownloadGodot,
    [string]$ProjectDir = ""
)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "======================================================================"
Write-Host "   MANDELKRAFT ENVIRONMENT : verification de l environnement"
Write-Host "======================================================================"

$Rapport = @()

# 1. godot
$GodotTrouve = $false
if ($GodotPath -ne "" -and (Test-Path -LiteralPath $GodotPath)) {
    $GodotTrouve = $true
    $Rapport += "godot : $GodotPath"
} else {
    $Candidats = @("godot", "godot4", "C:\Program Files\Godot\godot.exe")
    foreach ($c in $Candidats) {
        $cmd = Get-Command $c -ErrorAction SilentlyContinue
        if ($cmd -ne $null) {
            $GodotTrouve = $true
            $GodotPath = $cmd.Source
            $Rapport += "godot : $($cmd.Source)"
            break
        }
    }
}
if (-not $GodotTrouve -and $DownloadGodot -and $GodotDownloadUrl -ne "") {
    $Dest = Join-Path $PSScriptRoot "godot_engine"
    New-Item -ItemType Directory -Path $Dest -Force | Out-Null
    $Zip = Join-Path $Dest "godot.zip"
    Write-Host "telechargement de godot depuis l URL explicite..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $GodotDownloadUrl -OutFile $Zip
    Expand-Archive -Path $Zip -DestinationPath $Dest -Force
    $Exe = @(Get-ChildItem -LiteralPath $Dest -Recurse -Filter "godot*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($Exe.Count -gt 0) {
        $GodotTrouve = $true
        $GodotPath = $Exe[0].FullName
        $Rapport += "godot : telecharge et extrait dans $Dest ($($Exe[0].Name))"
    } else {
        $Rapport += "godot : telecharge dans $Dest (executable introuvable dans l archive)"
    }
}
if (-not $GodotTrouve) {
    $Rapport += "godot : ABSENT (passez -GodotPath ou -DownloadGodot -GodotDownloadUrl)"
}

# 2. ollama
$OllamaCmd = Get-Command ollama -ErrorAction SilentlyContinue
if ($OllamaCmd -ne $null) {
    $Rapport += "ollama : $($OllamaCmd.Source)"
} else {
    $Rapport += "ollama : ABSENT (l ide fonctionne sans, mais sans ia locale)"
}

# 3. ram et disque
try {
    $Os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    $RamGo = [math]::Round($Os.TotalVisibleMemorySize / 1MB, 1)
    $RamLibreGo = [math]::Round($Os.FreePhysicalMemory / 1MB, 1)
    $Rapport += "ram : $RamLibreGo Go libres / $RamGo Go"
} catch {
    $Rapport += "ram : information indisponible"
}
try {
    $Drive = Get-PSDrive -Name ($PSScriptRoot.Substring(0, 1)) -ErrorAction Stop
    $DisqueGo = [math]::Round($Drive.Free / 1GB, 1)
    $Rapport += "disque : $DisqueGo Go libres"
} catch {
    $Rapport += "disque : information indisponible"
}

# 4. structure du projet
if ($ProjectDir -eq "") {
    $ProjectDir = Join-Path $PSScriptRoot "mandelkraft"
}
if (-not (Test-Path -LiteralPath $ProjectDir)) {
    Write-Host "projet absent : lancez d abord build_mandelkraft_base.ps1" -ForegroundColor Yellow
} else {
    foreach ($Sous in @("logs", "addons", "tests")) {
        $D = Join-Path $ProjectDir $Sous
        if (-not (Test-Path -LiteralPath $D)) {
            New-Item -ItemType Directory -Path $D -Force | Out-Null
            $Rapport += "dossier cree : $D"
        }
    }
}

Write-Host ""
foreach ($l in $Rapport) {
    Write-Host " - $l"
}
Write-Host ""
Write-Host "verification d environnement terminee." -ForegroundColor Green
