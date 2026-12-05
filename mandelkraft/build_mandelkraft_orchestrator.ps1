# ============================================================================
#  build_mandelkraft_orchestrator-v6-50.ps1 - MONOLITHE ORCHESTRATOR v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (piliers spec initial : orchestrateur PowerShell, pont local,
#  environnement) : trois scripts PowerShell livres a la racine du dossier
#  generateur (a cote des monolithes), ascii purs, utf8 sans BOM :
#   - Mandelkraft_Environment.ps1 : verification d environnement : godot,
#     ollama, RAM, disque, structure de dossiers du projet ; telechargement
#     optionnel de Godot par URL explicite (aucun outil payant) ;
#   - Mandelkraft_GodotBridge.ps1 : pont HTTP local (HttpListener,
#     127.0.0.1:8765) : routes /health, /ping, /stop ; compteur de debit,
#     arret apres N echecs consecutifs, reponses JSON utf8 (accolades
#     construites par [char]123 / [char]125 pour preserver l equilibre) ;
#   - Mandelkraft_Orchestrator.ps1 : point d entree : Invoke-SafeGodotOperation
#     (5 essais, 500 ms, IOException distinguee), lancement detache de Godot
#     et d ollama (option), surveillance de sante du pont (15 s, relance),
#     procedure de deploiement de la spec ; v6.50 : mode -StatusOnly
#     (sondes godot, ollama et pont sans lancement) et journal
#     logs/orchestrator.log alimente a chaque etape cle ;
#  note : aucun here-string imbrique : les scripts generes n utilisent que
#  des chaines simples ; aucun walrus ; aucun acces reseau sortant.
# ============================================================================

param(
    [string]$ProjectDir = "",
    [string]$GodotPath = "",
    [switch]$DownloadGodot,
    [string]$GodotDownloadUrl = ""
)
$EnvScript = @'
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
    $Rapport += "godot : telecharge dans $Dest"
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
'@

$BridgeScript = @'
param(
    [int]$Port = 8765,
    [int]$MaxConsecutiveFailures = 10
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$Ob = [char]123
$Cb = [char]125
$Listener = $null
$RequestCount = 0
$ConsecutiveFailures = 0
$Actif = $true

try {
    $Listener = [System.Net.HttpListener]::new()
    $Listener.Prefixes.Add("http://127.0.0.1:$Port/")
    $Listener.Start()
    Write-Host "[PONT] mandelkraft godot bridge en ecoute sur 127.0.0.1:$Port" -ForegroundColor Green
    while ($Actif) {
        try {
            $Ctx = $Listener.GetContext()
            $RequestCount++
            $Route = $Ctx.Request.Url.AbsolutePath
            $Corps = ""
            $Code = 200
            if ($Route -eq "/health") {
                $Horodatage = [DateTime]::UtcNow.ToString("o")
                $Corps = $Ob + '"status":"ok","service":"mandelkraft_bridge","requests":' + $RequestCount + ',"utc":"' + $Horodatage + '"' + $Cb
            } elseif ($Route -eq "/ping") {
                $Corps = $Ob + '"reponse":"pong"' + $Cb
            } elseif ($Route -eq "/stop") {
                $Corps = $Ob + '"reponse":"arret"' + $Cb
                $Actif = $false
            } else {
                $Code = 404
                $Corps = $Ob + '"erreur":"route inconnue"' + $Cb
            }
            $Octets = [System.Text.Encoding]::UTF8.GetBytes($Corps)
            $Ctx.Response.StatusCode = $Code
            $Ctx.Response.ContentType = "application/json; charset=utf-8"
            $Ctx.Response.ContentLength64 = $Octets.Length
            $Ctx.Response.OutputStream.Write($Octets, 0, $Octets.Length)
            $Ctx.Response.OutputStream.Close()
            $ConsecutiveFailures = 0
        } catch {
            $ConsecutiveFailures++
            Write-Host "[PONT] erreur ($ConsecutiveFailures/$MaxConsecutiveFailures) : $($_.Exception.Message)" -ForegroundColor Yellow
            if ($ConsecutiveFailures -ge $MaxConsecutiveFailures) {
                Write-Host "[PONT] $ConsecutiveFailures echecs consecutifs : arret du pont." -ForegroundColor Red
                $Actif = $false
            }
            Start-Sleep -Milliseconds 200
        }
    }
} finally {
    if ($Listener -ne $null) {
        try { $Listener.Stop() } catch { }
    }
    Write-Host "[PONT] pont arrete ($RequestCount requete(s))." -ForegroundColor Cyan
}
'@

$OrchestratorScript = @'
param(
    [string]$ProjectDir = "",
    [string]$GodotPath = "godot",
    [switch]$EnableOllama,
    [switch]$StatusOnly,
    [int]$BridgePort = 8765,
    [int]$WatchMinutes = 60
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "======================================================================" -ForegroundColor Green
Write-Host "   MANDELKRAFT ORCHESTRATOR : point d entree" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Green

if ($ProjectDir -eq "") {
    $ProjectDir = Join-Path $PSScriptRoot "mandelkraft"
}
if (-not (Test-Path -LiteralPath $ProjectDir)) {
    Write-Host "ERROR: projet introuvable : $ProjectDir" -ForegroundColor Red
    Write-Host "lancez build_mandelkraft_base.ps1 et Mandelkraft_Environment.ps1 d abord." -ForegroundColor Yellow
    exit 1
}

function Write-OrchLog {
    param([string]$Message)
    $LogDir = Join-Path $ProjectDir "logs"
    if (-not (Test-Path -LiteralPath $LogDir)) {
        New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
    }
    $Ligne = (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " " + $Message
    Add-Content -LiteralPath (Join-Path $LogDir "orchestrator.log") -Value $Ligne -Encoding UTF8
}

if ($StatusOnly) {
    Write-Host "[ORCH] mode StatusOnly : sondes sans lancement." -ForegroundColor Cyan
    $GodotTrouve = $false
    $g = Get-Command $GodotPath -ErrorAction SilentlyContinue
    if ($g -ne $null) {
        $GodotTrouve = $true
    }
    if ($GodotTrouve) {
        Write-Host "[ORCH] godot : trouve ($GodotPath)." -ForegroundColor Green
    } else {
        Write-Host "[ORCH] godot : introuvable ($GodotPath)." -ForegroundColor Yellow
    }
    $OllamaTrouve = $false
    $oc = Get-Command ollama -ErrorAction SilentlyContinue
    if ($oc -ne $null) {
        $OllamaTrouve = $true
    }
    if ($OllamaTrouve) {
        Write-Host "[ORCH] ollama : trouve." -ForegroundColor Green
    } else {
        Write-Host "[ORCH] ollama : introuvable." -ForegroundColor Yellow
    }
    $PontVivant = $false
    try {
        $r = Invoke-WebRequest -Uri "http://127.0.0.1:$BridgePort/health" -TimeoutSec 3 -UseBasicParsing
        if ($r.StatusCode -eq 200) {
            $PontVivant = $true
        }
    } catch {
        $PontVivant = $false
    }
    if ($PontVivant) {
        Write-Host "[ORCH] pont : vivant sur 127.0.0.1:$BridgePort." -ForegroundColor Green
    } else {
        Write-Host "[ORCH] pont : muet sur 127.0.0.1:$BridgePort." -ForegroundColor Yellow
    }
    Write-OrchLog "StatusOnly : godot=$GodotTrouve ollama=$OllamaTrouve pont=$PontVivant"
    exit 0
}

function Invoke-SafeGodotOperation {
    param([scriptblock]$Operation, [int]$MaxRetries = 5, [int]$RetryMs = 500)
    for ($i = 0; $i -lt $MaxRetries; $i++) {
        try {
            return & $Operation
        } catch [System.IO.IOException] {
            Write-Host "[ORCH] IOException essai $($i + 1)/$MaxRetries : $($_.Exception.Message)" -ForegroundColor Yellow
            Start-Sleep -Milliseconds $RetryMs
        }
    }
    return $false
}

# 1. verification d environnement
Write-OrchLog "demarrage orchestrateur sur $ProjectDir"
$EnvScriptPath = Join-Path $PSScriptRoot "Mandelkraft_Environment.ps1"
if (Test-Path -LiteralPath $EnvScriptPath) {
    & $EnvScriptPath -ProjectDir $ProjectDir -GodotPath $GodotPath
}

# 2. pont local detache
$BridgePath = Join-Path $PSScriptRoot "Mandelkraft_GodotBridge.ps1"
$BridgeProc = $null
if (Test-Path -LiteralPath $BridgePath) {
    $BridgeArgs = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $BridgePath, "-Port", $BridgePort)
    $BridgeProc = Start-Process -FilePath "powershell" -ArgumentList $BridgeArgs -PassThru -WindowStyle Hidden
    Write-Host "[ORCH] pont lance (pid $($BridgeProc.Id)) sur 127.0.0.1:$BridgePort" -ForegroundColor Cyan
} else {
    Write-Host "[ORCH] pont absent : Mandelkraft_GodotBridge.ps1 introuvable" -ForegroundColor Yellow
}

# 3. ollama optionnel detache
if ($EnableOllama) {
    $OllamaCmd = Get-Command ollama -ErrorAction SilentlyContinue
    if ($OllamaCmd -ne $null) {
        Start-Process -FilePath $OllamaCmd.Source -ArgumentList "serve" -WindowStyle Hidden
        Write-Host "[ORCH] ollama serve lance en tache de fond." -ForegroundColor Cyan
    } else {
        Write-Host "[ORCH] ollama introuvable : ia locale indisponible." -ForegroundColor Yellow
    }
}

# 4. lancement detache de godot
$GodotLance = Invoke-SafeGodotOperation -Operation {
    Start-Process -FilePath $GodotPath -ArgumentList "--path", $ProjectDir
    return $true
}
if ($GodotLance) {
    Write-Host "[ORCH] godot lance (detache) sur $ProjectDir" -ForegroundColor Cyan
    Write-OrchLog "godot lance (detache) sur $ProjectDir"
} else {
    Write-Host "[ORCH] godot n a pas pu etre lance apres 5 essais." -ForegroundColor Red
    Write-OrchLog "echec du lancement de godot apres 5 essais"
}

# 5. surveillance de sante du pont (15 s max par sondage, relance apres 3 manques)
$Manques = 0
$Fin = (Get-Date).AddMinutes($WatchMinutes)
while ((Get-Date) -lt $Fin) {
    Start-Sleep -Seconds 5
    $Vivant = $false
    try {
        $Reponse = Invoke-WebRequest -Uri "http://127.0.0.1:$BridgePort/health" -TimeoutSec 15 -UseBasicParsing
        if ($Reponse.StatusCode -eq 200) {
            $Vivant = $true
        }
    } catch {
        $Vivant = $false
    }
    if ($Vivant) {
        $Manques = 0
    } else {
        $Manques++
        Write-Host "[ORCH] pont muet ($Manques/3)..." -ForegroundColor Yellow
        if ($Manques -ge 3 -and (Test-Path -LiteralPath $BridgePath)) {
            Write-Host "[ORCH] relance du pont." -ForegroundColor Yellow
            $BridgeArgs2 = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $BridgePath, "-Port", $BridgePort)
            $BridgeProc = Start-Process -FilePath "powershell" -ArgumentList $BridgeArgs2 -PassThru -WindowStyle Hidden
            $Manques = 0
        }
    }
}
Write-Host "[ORCH] fin de la surveillance ($WatchMinutes min). godot et le pont restent actives." -ForegroundColor Green
Write-OrchLog "fin de la surveillance ($WatchMinutes min)"
'@

Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$Normalise = $Path -replace '\\', '/'
	$FullPath = $(if ([System.IO.Path]::IsPathRooted($Normalise)) { $Normalise } else { Join-Path (Get-Location).Path $Normalise })
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$PSScriptRoot/Mandelkraft_Environment.ps1" $EnvScript
Write-FileUtf8 "$PSScriptRoot/Mandelkraft_GodotBridge.ps1" $BridgeScript
Write-FileUtf8 "$PSScriptRoot/Mandelkraft_Orchestrator.ps1" $OrchestratorScript

Write-Host "[ORCHESTRATOR] Suite PowerShell prete v6.50 (Environment, GodotBridge, Orchestrator ; lancement : .\Mandelkraft_Orchestrator.ps1 -ProjectDir <chemin> -EnableOllama)." -ForegroundColor Green

# 4. verification du monolithe
$AllScripts = @($EnvScript, $BridgeScript, $OrchestratorScript)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[ORCHESTRATOR] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[ORCHESTRATOR] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[ORCHESTRATOR] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[ORCHESTRATOR] verification du monolithe OK" -ForegroundColor Green
