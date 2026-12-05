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
$GodotLance = $false
$GodotCmd = Get-Command $GodotPath -CommandType Application -ErrorAction SilentlyContinue
if ($GodotCmd -ne $null) {
    $GodotLance = Invoke-SafeGodotOperation -Operation {
        Start-Process -FilePath $GodotCmd.Source -ArgumentList "--path", $ProjectDir
        return $true
    }
} else {
    Write-Host "[ORCH] godot introuvable ($GodotPath) : lancement ignore." -ForegroundColor Red
    Write-OrchLog "godot introuvable ($GodotPath) : lancement ignore"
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
            if ($BridgeProc -ne $null -and -not $BridgeProc.HasExited) {
                try { $BridgeProc.Kill() } catch { }
            }
            Write-Host "[ORCH] relance du pont." -ForegroundColor Yellow
            $BridgeArgs2 = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $BridgePath, "-Port", $BridgePort)
            $BridgeProc = Start-Process -FilePath "powershell" -ArgumentList $BridgeArgs2 -PassThru -WindowStyle Hidden
            $Manques = 0
        }
    }
}
Write-Host "[ORCH] fin de la surveillance ($WatchMinutes min). godot et le pont restent actives." -ForegroundColor Green
Write-OrchLog "fin de la surveillance ($WatchMinutes min)"