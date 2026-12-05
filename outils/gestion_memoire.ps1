# ============================================================================
#  outils/gestion_memoire.ps1 - GESTIONNAIRE DE PROFILS MEMOIRE v1.0
#
#  Permet a mandelkraft de laisser de la place aux autres activites sur les
#  ordinateurs d ancienne generation (faible RAM/VRAM) : chaque profil limite
#  ce que le projet et son serveur Ollama gardent en memoire.
#
#  Knobs reels, verifies dans le code :
#    - MK_NUM_PARALLEL et MK_KEEP_ALIVE sont lus par
#      mandelkraft/mandelkraft/servers/ollama/ollama_client.gd (defaults 1 / 5m) ;
#    - OLLAMA_MAX_LOADED_MODELS et OLLAMA_MAX_QUEUE sont herites par
#      "ollama serve" lance par le projet (OS.create_process) ;
#    - MK_AUDIO=Dummy ajoute --audio-driver Dummy au lancement de Godot
#      (pilote audio muet, economie de RAM) ;
#    - MK_PRIORITE=Inferieure demarre Godot en priorite BelowNormal.
#
#  Principes :
#    - profils par defaut embarques (minimal, eco, standard, large) ;
#    - autant de profils personnalises que l on veut (ajouter-profil) ;
#    - registre persistant : outils/profils_memoire.json (hors depot) ;
#    - profil actif : outils/_profil_memoire_actif.txt (hors depot) ;
#    - appliquer genere demarrer_mandelkraft.ps1 a la racine, qui fixe les
#      variables d environnement puis lance Godot ;
#    - ascii pur, compatible PowerShell 5.1 et PowerShell 7, sans dependance.
#
#  Usage :
#    powershell -NoProfile -ExecutionPolicy Bypass -File outils/gestion_memoire.ps1 <commande> [arguments]
#
#  Commandes :
#    lister                     tableau des profils disponibles
#    montrer [-Profil <nom>]    detail d un profil (ou du profil actif)
#    recommander                suggere un profil selon la RAM totale
#    appliquer -Profil <nom> [-CheminGodot <chemin>]
#                               rend le profil actif et genere le lanceur
#    ajouter-profil -Nom <nom> -NumParallel <N> -KeepAlive <duree>
#                   [-MaxLoadedModels <N>] [-MaxQueue <N>]
#                   [-AudioDriver <Standard|Dummy>] [-Priorite <Normale|Inferieure>]
#                   [-Description <texte>]
#    supprimer-profil -Nom <nom>
#    aide
#
#  Codes de sortie : 0 = succes ; 1 = erreur.
# ============================================================================

param(
    [Parameter(Position = 0)]
    [string]$Commande = "aide",
    [string]$Profil = "",
    [string]$Nom = "",
    [string]$CheminGodot = "",
    [int]$NumParallel = -1,
    [string]$KeepAlive = "",
    [int]$MaxLoadedModels = -1,
    [int]$MaxQueue = -1,
    [string]$AudioDriver = "",
    [string]$Priorite = "",
    [string]$Description = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Racine = $(if ($PSScriptRoot) { Split-Path $PSScriptRoot -Parent } else { "." })
$CheminRegistre = Join-Path $PSScriptRoot "profils_memoire.json"
$CheminActif = Join-Path $PSScriptRoot "_profil_memoire_actif.txt"
$CheminLanceur = Join-Path $Racine "demarrer_mandelkraft.ps1"

function Echec([string]$Message, [int]$Code = 1) {
    Write-Host "[ERREUR] $Message" -ForegroundColor Red
    exit $Code
}
function Info([string]$Message) { Write-Host $Message -ForegroundColor Gray }
function Ok([string]$Message) { Write-Host "[OK] $Message" -ForegroundColor Green }

# --- profils par defaut -------------------------------------------------------
function Profils-Defaut {
    return @(
        [pscustomobject]@{
            nom = "minimal" ; description = "machine ancienne : <= 6 Go RAM / VRAM <= 2 Go"
            num_parallel = 1 ; keep_alive = "0" ; max_loaded_models = 1 ; max_queue = 2
            audio_driver = "Dummy" ; priorite = "Inferieure"
        },
        [pscustomobject]@{
            nom = "eco" ; description = "machine modeste : 8 Go RAM (profil eco de start_ollama.bat)"
            num_parallel = 1 ; keep_alive = "5m" ; max_loaded_models = 1 ; max_queue = 4
            audio_driver = "Standard" ; priorite = "Inferieure"
        },
        [pscustomobject]@{
            nom = "standard" ; description = "machine courante : 16 Go RAM"
            num_parallel = 2 ; keep_alive = "20m" ; max_loaded_models = 2 ; max_queue = 8
            audio_driver = "Standard" ; priorite = "Normale"
        },
        [pscustomobject]@{
            nom = "large" ; description = "machine developpeur : 32 Go RAM et plus"
            num_parallel = 4 ; keep_alive = "1h" ; max_loaded_models = 4 ; max_queue = 16
            audio_driver = "Standard" ; priorite = "Normale"
        }
    )
}

# --- registre -----------------------------------------------------------------
function Lire-Registre {
    if (Test-Path -LiteralPath $CheminRegistre) {
        return @(Get-Content -LiteralPath $CheminRegistre -Raw -Encoding UTF8 | ConvertFrom-Json)
    }
    return @(Profils-Defaut)
}
function Ecrire-Registre($Profils) {
    ConvertTo-Json -InputObject @($Profils) -Depth 5 | Set-Content -LiteralPath $CheminRegistre -Encoding UTF8
}
function Trouver-Profil($Profils, [string]$NomProfil) {
    foreach ($p in $Profils) { if ($p.nom -eq $NomProfil) { return $p } }
    return $null
}
function Profil-Actif-Nom {
    if (Test-Path -LiteralPath $CheminActif) {
        return (Get-Content -LiteralPath $CheminActif -Raw -Encoding UTF8).Trim()
    }
    return ""
}

# --- ram totale ----------------------------------------------------------------
function Ram-Total-Go {
    try {
        $octets = (Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory
        return [math]::Round($octets / 1073741824.0)
    } catch {
        if (Test-Path "/proc/meminfo") {
            $ligne = Get-Content "/proc/meminfo" | Where-Object { $_ -like "MemTotal:*" } | Select-Object -First 1
            if ($ligne -match "(\d+)") { return [math]::Round([long]$Matches[1] / 1048576.0) }
        }
    }
    return 0
}

function Profil-Recommande([double]$Go) {
    if ($Go -gt 0 -and $Go -le 6) { return "minimal" }
    if ($Go -gt 0 -and $Go -le 10) { return "eco" }
    if ($Go -gt 0 -and $Go -le 20) { return "standard" }
    if ($Go -gt 0) { return "large" }
    return "eco"
}

# --- lanceur -------------------------------------------------------------------
function Ecrire-Lanceur($ProfilChoisi) {
    $dummy = $(if ($ProfilChoisi.audio_driver -eq "Dummy") { $true } else { $false })
    $basse = $(if ($ProfilChoisi.priorite -eq "Inferieure") { $true } else { $false })
    $lignes = @(
        "# demarrer_mandelkraft.ps1 - genere par outils/gestion_memoire.ps1"
        ("# profil actif : {0} ({1})" -f $ProfilChoisi.nom, $ProfilChoisi.description)
        "# relancez la commande appliquer pour regenerer ce fichier."
        ""
        "param([string]`$CheminGodot = """")"
        "if (`$CheminGodot -eq """") { `$CheminGodot = ""godot"" }"
        ("`$Env:MK_NUM_PARALLEL = ""{0}""" -f $ProfilChoisi.num_parallel)
        ("`$Env:MK_KEEP_ALIVE = ""{0}""" -f $ProfilChoisi.keep_alive)
        ("`$Env:OLLAMA_MAX_LOADED_MODELS = ""{0}""" -f $ProfilChoisi.max_loaded_models)
        ("`$Env:OLLAMA_MAX_QUEUE = ""{0}""" -f $ProfilChoisi.max_queue)
        ""
        "`$Projet = Join-Path `$PSScriptRoot ""mandelkraft\mandelkraft"""
        "if (-not (Test-Path -LiteralPath `$Projet)) { `$Projet = Join-Path `$PSScriptRoot ""mandelkraft/mandelkraft"" }"
        "`$Arguments = @(""--path"", `$Projet)"
        $(if ($dummy) { "`$Arguments += @(""--audio-driver"", ""Dummy"")" } else { "" })
        "`$Processus = Start-Process -FilePath `$CheminGodot -ArgumentList `$Arguments -PassThru"
        $(if ($basse) { "`$Processus.PriorityClass = ""BelowNormal""" } else { "" })
        ""
        ('Write-Host ("mandelkraft demarre : profil ' + $ProfilChoisi.nom + ', priorite ' + $ProfilChoisi.priorite + ', pid "'
            + '$Processus.Id)')
    )
    [System.IO.File]::WriteAllLines($CheminLanceur, $lignes, (New-Object System.Text.UTF8Encoding $false))
}

# --- commandes -------------------------------------------------------------------
switch ($Commande.ToLower()) {

    "aide" {
        Write-Host "gestion_memoire - profils memoire pour laisser de la place aux autres activites"
        Write-Host "Commandes : lister, montrer, recommander, appliquer, ajouter-profil, supprimer-profil, aide"
        Write-Host "Exemples :"
        Write-Host "  .\outils\gestion_memoire.ps1 recommander"
        Write-Host "  .\outils\gestion_memoire.ps1 appliquer -Profil minimal"
        Write-Host "  .\outils\gestion_memoire.ps1 ajouter-profil -Nom perso -NumParallel 1 -KeepAlive 2m -MaxLoadedModels 1 -MaxQueue 2 -AudioDriver Dummy -Priorite Inferieure -Description ""ma config"""
        Write-Host "appliquer genere demarrer_mandelkraft.ps1 (variables MK_* / OLLAMA_* + lancement Godot)."
    }

    "lister" {
        $Profils = @(Lire-Registre)
        $Actif = Profil-Actif-Nom
        foreach ($p in $Profils) {
            $marque = $(if ($p.nom -eq $Actif) { " [ACTIF]" } else { "" })
            Info ("{0}{1}  parallel:{2}  keep_alive:{3}  modeles_charges_max:{4}  file_max:{5}  audio:{6}  priorite:{7}  {8}" -f $p.nom, $marque, $p.num_parallel, $p.keep_alive, $p.max_loaded_models, $p.max_queue, $p.audio_driver, $p.priorite, $p.description)
        }
        if ($Actif -eq "") { Info "aucun profil actif (utilisez appliquer)" }
    }

    "montrer" {
        $NomCible = $Profil
        if ($NomCible -eq "") { $NomCible = Profil-Actif-Nom }
        if ($NomCible -eq "") { Echec "montrer : -Profil obligatoire (ou appliquez d'abord un profil)" }
        $p = Trouver-Profil @(Lire-Registre) $NomCible
        if ($null -eq $p) { Echec "profil inconnu : $NomCible" }
        Info ("profil        : {0}" -f $p.nom)
        Info ("description   : {0}" -f $p.description)
        Info ("parallel      : {0} (MK_NUM_PARALLEL : requetes ollama simultanees)" -f $p.num_parallel)
        Info ("keep_alive    : {0} (MK_KEEP_ALIVE : duree de garde du modele en memoire, 0 = decharge immediat)" -f $p.keep_alive)
        Info ("modeles max   : {0} (OLLAMA_MAX_LOADED_MODELS)" -f $p.max_loaded_models)
        Info ("file max      : {0} (OLLAMA_MAX_QUEUE)" -f $p.max_queue)
        Info ("audio         : {0} (Standard ou Dummy = pilote muet)" -f $p.audio_driver)
        Info ("priorite      : {0} (priorite du processus Godot)" -f $p.priorite)
    }

    "recommander" {
        $go = Ram-Total-Go
        if ($go -eq 0) {
            Info "RAM totale indeterminable (ni Win32_ComputerSystem ni /proc/meminfo) ; profil par defaut suggere :"
            Info "eco"
            exit 0
        }
        $suggestion = Profil-Recommande $go
        Info ("RAM totale detectee : {0} Go ; profil conseille : {1}" -f $go, $suggestion)
        $p = Trouver-Profil @(Lire-Registre) $suggestion
        Info ("  {0} : {1}" -f $p.nom, $p.description)
        Info ("appliquez avec : .\outils\gestion_memoire.ps1 appliquer -Profil {0}" -f $suggestion)
    }

    "appliquer" {
        if ($Profil -eq "") { Echec "appliquer : -Profil obligatoire (voir lister)" }
        $p = Trouver-Profil @(Lire-Registre) $Profil
        if ($null -eq $p) { Echec "profil inconnu : $Profil" }
        Set-Content -LiteralPath $CheminActif -Value $p.nom -Encoding ASCII
        Ecrire-Lanceur $p
        Ok ("profil actif : {0} ; lanceur genere : {1}" -f $p.nom, $CheminLanceur)
        if ($p.audio_driver -eq "Dummy") { Info "note : audio desactive dans le lanceur (--audio-driver Dummy), le TTS local sera muet." }
        if ($p.priorite -eq "Inferieure") { Info "note : Godot demarrera en priorite BelowNormal (laisse la main aux autres activites)." }
    }

    "ajouter-profil" {
        if ($Nom -eq "") { Echec "ajouter-profil : -Nom obligatoire" }
        if ($NumParallel -lt 1) { Echec "ajouter-profil : -NumParallel obligatoire (>= 1)" }
        if ($KeepAlive -eq "") { Echec "ajouter-profil : -KeepAlive obligatoire (duree ollama : 0, 5m, 20m, 1h...)" }
        $audio = $(if ($AudioDriver -ne "") { $AudioDriver } else { "Standard" })
        if ($audio -ne "Standard" -and $audio -ne "Dummy") { Echec "ajouter-profil : -AudioDriver doit valoir Standard ou Dummy" }
        $prio = $(if ($Priorite -ne "") { $Priorite } else { "Normale" })
        if ($prio -ne "Normale" -and $prio -ne "Inferieure") { Echec "ajouter-profil : -Priorite doit valoir Normale ou Inferieure" }
        $Profils = @(Lire-Registre)
        if ($null -ne (Trouver-Profil $Profils $Nom)) { Echec "profil deja present : $Nom" }
        $modeles = $(if ($MaxLoadedModels -ge 1) { $MaxLoadedModels } else { 1 })
        $file = $(if ($MaxQueue -ge 1) { $MaxQueue } else { 4 })
        $Profils += [pscustomobject]@{
            nom = $Nom ; description = $Description
            num_parallel = $NumParallel ; keep_alive = $KeepAlive
            max_loaded_models = $modeles ; max_queue = $file
            audio_driver = $audio ; priorite = $prio
        }
        Ecrire-Registre $Profils
        Ok ("profil ajoute : $Nom")
    }

    "supprimer-profil" {
        if ($Nom -eq "") { Echec "supprimer-profil : -Nom obligatoire" }
        $Profils = @(Lire-Registre)
        $Restants = @($Profils | Where-Object { $_.nom -ne $Nom })
        if ($Restants.Count -eq $Profils.Count) { Echec "profil inconnu : $Nom" }
        Ecrire-Registre $Restants
        if ((Profil-Actif-Nom) -eq $Nom) { Remove-Item -LiteralPath $CheminActif -ErrorAction SilentlyContinue }
        Ok "profil supprime : $Nom"
    }

    default {
        Echec "commande inconnue : $Commande (voir aide)"
    }
}
