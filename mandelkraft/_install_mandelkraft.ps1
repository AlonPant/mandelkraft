# ============================================================================
#  _install_mandelkraft.ps1 - SCRIPT DE BASE / INSTALLATEUR UNIVERSEL v3.1
#
#  REMPLACE DEFINITIVEMENT build_mandelkraft_base.ps1 comme point d entree
#  du projet. La base v6.57 est desormais un SOCLE PUR : elle ne pose plus
#  aucune question et n enchaine plus aucun monolithe. CE script fait tout
#  le reste :
#    1. il decide de la regeneration a neuf (question O/ENTREE, ou -Auto) ;
#    2. il execute le socle build_mandelkraft_base.ps1 (arborescence,
#       project.godot 8 autoloads, export_presets.cfg 4 presets, mod.json,
#       lanceur ollama, dossier logs) ;
#    3. il enchaine LUI-MEME TOUS les build_mandelkraft_*.ps1 presents,
#       par ordre alphabetique, y compris ceux que l ancienne base
#       ignorait : plus aucun monolithe "hors kit" ignore.
#
#  NOUVEAUTES v3.1 :
#    - -Purge : supprime le dossier projet cible SANS question avant
#      l installation (equivalent de la reponse O en mode non interactif,
#      pour l integration continue et les relances automatiques) ;
#    - -Liste : n execute rien : affiche uniquement les noms des monolithes
#      qui seraient executes (phase 1 standard, phase 2 scenes), un par
#      ligne, pour le diff de kit et le pipelage vers d autres outils ;
#    - controles finaux etendus : main.tscn ajoute aux fichiers cardinaux,
#      presence du dossier addons/mandelkrafter (coeur de l IDE) et des
#      10 autoloads attendus dans project.godot (alerte jaune par autoload
#      manquant, non bloquant) ;
#    - resume par famille : les durees d execution sont cumulees par
#      famille de monolithes et les familles les plus longues sont listees
#      au resume final (avec le rapport JSON durees_familles).
#
#  NOUVEAUTES v3.0 :
#    - -Silencieux : aucune question, aucune pause finale (mode completion
#      automatique, pour les scripts et l integration continue) ;
#    - -Reprendre : relit le journal precedent et saute les monolithes
#      deja marques OK : relance d une installation interrompue sans
#      refaire ce qui a deja reussi ;
#    - -VerifierSeul : n installe rien : execute uniquement les controles
#      finaux (fichiers cardinaux, scenes, socle) sur un dossier projet
#      existant, avec le meme code de sortie que l installation ;
#    - rapport JSON : _install_rapport.json ecrit a la fin (comptes,
#      durees, echecs, environnement) pour l exploitation automatique ;
#    - manifeste du kit par famille : le preflight compte les monolithes
#      par prefixe de famille (build_mandelkraft_<famille>_<nomkit>.ps1)
#      et liste les familles les plus legeres ;
#    - detection de l environnement : Godot 4.x et ollama cherches dans
#      le PATH au preflight, avertissement clair si absents (non bloquant).
#
#  NOUVEAUTES v2.6 :
#    - -Simuler : mode simulation, aucune execution : le socle et les
#      deux phases de chainage sont listes (socle present ou absent,
#      monolithes qui seraient executes ou sautes, binpack remplaces
#      compris) et le resume est affiche. Utile pour verifier un kit
#      avant de lancer une installation longue ;
#    - preflight scnegen PAR LOT : les kits de scenes attendus (lots 1 a
#      10 : build_mandelkraft_scnegen1kit.ps1 a scnegen10kit.ps1) sont
#      verifies un par un et les lots absents sont listes explicitement,
#      au lieu d un simple decompte global ;
#    - controle final des scenes durci : en plus de l alerte "aucune
#      scene generee", une couverture partielle (moins de .tscn que de
#      .gd dans le projet) est signalee avec le decompte exact ;
#    - les DEUX copies de l installateur (racine du depot et kit) sont
#      resynchronisees sur cette version : la racine etait restee en
#      v2.4 pendant que le kit passait en v2.5, une seule copie fait foi
#      desormais (contenu strictement identique) ;
#
#  NOUVEAUTES v2.5 :
#    - KitDir par defaut aligne sur l extracteur v2.9 : si aucun
#      build_mandelkraft_base.ps1 n existe a cote du script mais qu un
#      socle existe dans le dossier mandelkraft produit par l extracteur,
#      le kit est cherche dans ce dossier (avant : base introuvable des
#      le demarrage des que les monolithes etaient extraits dans
#      mandelkraft). -KitDir garde la priorite ;
#
#  NOUVEAUTES v2.4 :
#    - executable PowerShell absent des deux cotes (powershell ET pwsh) :
#      arret clair des le demarrage (avant : chaque Start-Process echouait
#      en silencieux et tout le kit etait compte en echec) ;
#    - Invoke-Mono protege par try/catch : un lancement impossible est
#      journalise comme echec du monolithe au lieu de casser le chainage ;
#    - -ProjetDir : avertissement explicite si la cible differe du dossier
#      que le socle ecrit reellement (le socle base v6.57 installe dans
#      <dossier du socle>\mandelkraft et n accepte pas de -ProjetDir) ;
#
#  NOUVEAUTES v2.3 :
#    - chainage en DEUX PHASES : phase 1 = monolithes standard, phase 2 =
#      les monolithes de scenes build_mandelkraft_scnegen*.ps1 (lots -1 a
#      -10), executes en dernier car ils lisent TOUS les scripts .gd
#      installes par les autres pour generer leurs .tscn ;
#    - -PasserScnegen : saute la phase 2 (generation des scenes) ;
#    - preflight scnegen : les monolithes de scenes sont comptes a part,
#      alerte si le kit de scenes est incomplet (10 attendus) ;
#    - controle final des scenes : nombre de .tscn dans scenes_generated
#      oppose au nombre de .gd du projet, presence de host_refcounted.gd ;
#      scenes absentes alors que des scripts existent = alerte rouge ;
#    - resume final : comptage .gd / .tscn affiche et conseil 11 (scenes).
#
#  CONSERVE de la v2.2 :
#    - controle final du socle : apres le chainage, project.godot,
#      export_presets.cfg et mod.json doivent exister dans le dossier
#      projet ; le moindre manque = alerte rouge et exit 1 AVANT la
#      banniere PROJET ASSEMBLE (fini le 'projet assemble' affiche
#      alors que le socle n a rien produit d exploitable) ;
#    - duree d execution : horodatage de debut, duree totale affichee
#      dans le resume final, duree de chaque monolithe dans le journal
#      (les lents se voient d un coup d oeil) ;
#    - Write-Log : une ligne vide reste une ligne vide dans le journal
#      (avant : une ligne ne contenant que l horodatage).
#
#  CONSERVE de la v2.1 :
#    - executable PowerShell detecte : si powershell (Windows PowerShell
#      5.1) est absent, les monolithes sont lances avec pwsh au lieu de
#      planter sur chaque Start-Process ;
#    - controle apres suppression : si l ancien dossier projet n a pas
#      pu etre supprime (dossier ouvert dans Godot ou l explorateur),
#      arret immediat au lieu de poursuivre en mode completion decale ;
#    - controle apres socle : si le socle reussit mais ne cree aucun
#      dossier projet, arret immediat (inutile d enchainer) ;
#    - arret sur -ArretPremiereErreur : les monolithes restants sont
#      explicitement signales non executes ;
#    - le fichier temporaire d entree standard vide est supprime a la
#      fin, quel que soit le chemin de sortie (Stop-Install).
#
#  CONSERVE de la v2.0 :
#    - decision de regeneration a neuf : si le dossier projet existe
#      deja, question O (supprimer et regenerer) / ENTREE (mode
#      completion) ; -Auto force le mode completion sans aucune question ;
#    - preflight du kit : nombre de monolithes complementaires trouves,
#      alerte si le kit est suspectement incomplet (moins de 10) ;
#    - alerte binpack (fusion v6.56) : bitkit, crckit, runlenkit et
#      varintkit sont sautes par defaut pour eviter une double execution
#      (-InclureRemplaces pour les executer quand meme) ;
#    - banniere finale PROJET ASSEMBLE avec les 10 conseils ;
#    - journal complet : _install_mandelkraft_log.txt a cote du script,
#      horodate, meme contenu que la console ;
#    - chaque monolithe tourne dans un processus PowerShell separe avec
#      entree standard fermee : un echec n interrompt pas la chaine ;
#    - rapport final : reussis / echecs (liste) / sautes.
#
#  Usage :
#    powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1
#      [-KitDir <dossier des monolithes>] [-ProjetDir <dossier projet>]
#      [-Exclure "bitkit,crckit,runlenkit,varintkit"] [-InclureRemplaces]
#      [-ArretPremiereErreur] [-Auto] [-PasserScnegen] [-Simuler]
#      [-Silencieux] [-Reprendre] [-VerifierSeul] [-RapportJson]
#
#  Ordre d usage conseille :
#    1. powershell -NoProfile -ExecutionPolicy Bypass -File _install_mandelkraft.ps1
#    2. ouvrez le dossier mandelkraft dans Godot 4.7 et lancez main.tscn (F5)
# ============================================================================

param(
    [string]$KitDir = "",
    [string]$ProjetDir = "",
    [string]$Exclure = "bitkit,crckit,runlenkit,varintkit",
    [switch]$InclureRemplaces,
    [switch]$ArretPremiereErreur,
    [switch]$Auto,
    [switch]$PasserScnegen,
    [switch]$Simuler,
    [switch]$Liste,
    [switch]$Purge,
    [switch]$Silencieux,
    [switch]$Reprendre,
    [switch]$VerifierSeul,
    [switch]$RapportJson
)

$ErrorActionPreference = "Continue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Racine = $(if ($PSScriptRoot) { $PSScriptRoot } else { "." })
if ($KitDir -eq "") {
    $KitDir = $Racine
    # v2.5 : kit absent a cote du script mais present dans le dossier
    # mandelkraft produit par l extracteur : utiliser ce dossier
    if (-not (Test-Path -LiteralPath (Join-Path $Racine "build_mandelkraft_base.ps1"))) {
        $KitExtrait = Join-Path $Racine "mandelkraft"
        if (Test-Path -LiteralPath (Join-Path $KitExtrait "build_mandelkraft_base.ps1")) {
            $KitDir = $KitExtrait
        }
    }
}
# v2.2 : -ProjetDir est desormais effectif (ignore en v2.1) : cible du
# socle = dossier projet explicite, sinon <KitDir>\mandelkraft
$CibleSocle = $(if ($ProjetDir -ne "") { $ProjetDir } else { Join-Path $KitDir "mandelkraft" })
$NomScript = $(if ($PSCommandPath) { [System.IO.Path]::GetFileNameWithoutExtension($PSCommandPath) } else { "_install_mandelkraft" })
$CheminLog = Join-Path $Racine ($NomScript + "_log.txt")
$Debut = Get-Date
# socle attendu dans le kit (utilise par le preflight -Simuler et l etape [1/2])
$Base = Join-Path $KitDir "build_mandelkraft_base.ps1"

# --- journal : _install_mandelkraft_log.txt (console + fichier) --------------
function Write-Log([string]$Message, [string]$Couleur = "") {
    if ($Message -eq "") {
        Add-Content -LiteralPath $CheminLog -Value "" -Encoding UTF8
        Write-Host ""
        return
    }
    $Ligne = "[" + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + "] " + $Message
    Add-Content -LiteralPath $CheminLog -Value $Ligne -Encoding UTF8
    if ($Couleur -eq "") {
        Write-Host $Message
    } else {
        Write-Host $Message -ForegroundColor $Couleur
    }
}

# --- duree lisible entre deux horodatages ------------------------------------
function Duree([datetime]$De, [datetime]$A) {
    $S = [int]([math]::Round(($A - $De).TotalSeconds))
    return ("{0:d2}:{1:d2}:{2:d2}" -f [int][math]::Floor($S / 3600), [int][math]::Floor(($S % 3600) / 60), ($S % 60))
}

# entree standard vide : chaque processus enfant repond seul aux invites
# v3.1 : TEMP absent sous Linux/macOS : TMPDIR puis le temp .NET en repli.
$RepTemp = $env:TEMP
if ([string]::IsNullOrEmpty($RepTemp)) { $RepTemp = $env:TMPDIR }
if ([string]::IsNullOrEmpty($RepTemp)) { $RepTemp = [System.IO.Path]::GetTempPath() }
$Vide = Join-Path $RepTemp "mandelkraft_install_stdin.txt"
Set-Content -LiteralPath $Vide -Value "" -Encoding ASCII

# --- sortie propre : supprime le fichier temporaire puis quitte --------------
function Stop-Install([int]$Code) {
    Remove-Item -LiteralPath $Vide -Force -ErrorAction SilentlyContinue
    exit $Code
}

# --- executable PowerShell pour les processus enfants ------------------------
# v2.1 : si powershell (Windows PowerShell 5.1) est absent, bascule sur pwsh
# au lieu de planter sur chaque Start-Process.
$PsExe = "powershell"
if ($null -eq (Get-Command powershell -ErrorAction SilentlyContinue)) {
    $PsExe = "pwsh"
    Write-Log "[INSTALL] powershell introuvable : les monolithes seront executes avec pwsh." "DarkYellow"
}
if ($null -eq (Get-Command $PsExe -ErrorAction SilentlyContinue)) {
    Write-Log "[INSTALL] [ECHEC] ni powershell ni pwsh ne sont disponibles : impossible d executer les monolithes." "Red"
    Write-Log "[INSTALL] installez Windows PowerShell 5.1 ou PowerShell 7 (pwsh) puis relancez." "Red"
    Stop-Install 1
}

$ListeExclusion = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($m in ($Exclure -split ",")) {
    $t = $m.Trim().ToLower()
    if ($t -ne "") { [void]$ListeExclusion.Add($t) }
}

function Invoke-Mono([string]$Chemin) {
    try {
        $p = Start-Process -FilePath $PsExe `
            -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $Chemin) `
            -Wait -PassThru -NoNewWindow -RedirectStandardInput $Vide
        return $p.ExitCode
    } catch {
        Write-Log "[INSTALL] lancement impossible ($($_.Exception.Message)) : $Chemin" "Red"
        return 1
    }
}

Write-Log "======================================================================" "Green"
Write-Log "   MANDELKRAFT INSTALL v3.1 : SCRIPT DE BASE, TOUS les monolithes" "Green"
Write-Log "======================================================================" "Green"
Write-Log "[INSTALL] v3.1 : kit = $KitDir, cible du socle = $CibleSocle, journal : $CheminLog" "Cyan"
# v2.4 : le socle base v6.57 installe dans son propre dossier (<dossier du
# socle>\mandelkraft) et n accepte pas de -ProjetDir ; prevenir si la cible
# demandee ne correspond pas a ce que le socle produira reellement.
function Chemin-egal([string]$A, [string]$B) {
    $na = [System.IO.Path]::GetFullPath($A).TrimEnd('\', '/').ToLower()
    $nb = [System.IO.Path]::GetFullPath($B).TrimEnd('\', '/').ToLower()
    return ($na -eq $nb)
}
if ($ProjetDir -ne "") {
    $AttenduSocle = Join-Path $KitDir "mandelkraft"
    if ((Chemin-egal $ProjetDir $AttenduSocle) -eq $false) {
        Write-Log "[INSTALL] [ATTENTION] -ProjetDir=$ProjetDir differe de la cible reelle du socle ($AttenduSocle)." "Yellow"
        Write-Log "[INSTALL] le socle installe dans son propre dossier ; le controle final portera sur la cible demandee." "Yellow"
    }
}

# ---------------------------------------------------------------------------
# preflight du kit (deplace AVANT le socle et la decision de regeneration
# pour que -Simuler liste tout sans rien executer) : inventaire des
# monolithes complementaires, alerte si kit suspectement incomplet,
# alerte binpack (remplacements fusion v6.56).
# ---------------------------------------------------------------------------
$Monos = @(Get-ChildItem -LiteralPath $KitDir -File -Filter "build_mandelkraft_*.ps1" -ErrorAction SilentlyContinue | Sort-Object Name)
$Candidats = @($Monos | Where-Object { $_.Name -ine "build_mandelkraft_base.ps1" })
# v2.3 : les monolithes de scenes scnegen (lots -1 a -10) sont chaines en
# phase 2, apres tous les autres, car ils lisent les .gd que les autres
# monolithes installent pour generer les .tscn correspondants.
$CandidatsScnegen = @($Candidats | Where-Object { $_.Name -like "build_mandelkraft_scnegen*.ps1" })
$CandidatsNoyau = @($Candidats | Where-Object { $_.Name -notlike "build_mandelkraft_scnegen*.ps1" })
Write-Log "[INSTALL] preflight du kit : $($CandidatsNoyau.Count) monolithe(s) standard et $($CandidatsScnegen.Count) monolithe(s) de scenes scnegen trouves dans $KitDir." "Cyan"
if ($CandidatsNoyau.Count -lt 10) {
    Write-Log "[INSTALL] [ATTENTION] kit suspectement incomplet (moins de 10 monolithes standard)." "Yellow"
}
# v2.6 : verification scnegen PAR LOT : les 10 kits de scenes attendus
# sont compares un par un, les lots absents sont listes explicitement.
$LotsPresents = New-Object 'System.Collections.Generic.List[int]'
foreach ($m in $CandidatsScnegen) {
    if ($m.BaseName -match '^build_mandelkraft_scnegen(\d+)kit$') {
        [void]$LotsPresents.Add([int]$Matches[1])
    }
}
$LotsAbsents = New-Object 'System.Collections.Generic.List[int]'
foreach ($n in 1..10) {
    if (-not $LotsPresents.Contains($n)) { [void]$LotsAbsents.Add($n) }
}
if ($CandidatsScnegen.Count -gt 0 -and $LotsAbsents.Count -gt 0) {
    Write-Log "[INSTALL] [ATTENTION] kit de scenes scnegen incomplet : 10 lots attendus, lots absents : $($LotsAbsents -join ', ')." "Yellow"
}
if ($PasserScnegen -and $CandidatsScnegen.Count -gt 0) {
    Write-Log "[INSTALL] -PasserScnegen : la generation des scenes sera sautee." "DarkYellow"
}
if (-not $InclureRemplaces) {
    foreach ($vieux in @("bitkit", "crckit", "runlenkit", "varintkit")) {
        if ((Test-Path -LiteralPath (Join-Path $KitDir "build_mandelkraft_binpack.ps1")) -and (Test-Path -LiteralPath (Join-Path $KitDir ("build_mandelkraft_" + $vieux + ".ps1")))) {
            Write-Log "[INSTALL] [ATTENTION] binpack remplace $vieux (fusion v6.56) : il sera saute (-InclureRemplaces pour l executer)." "DarkYellow"
        }
    }
}

# v3.0 : manifeste du kit par famille + detection de l environnement.
$ManifesteFamilles = New-Object 'System.Collections.Generic.SortedList[string,int]'
foreach ($m in $Candidats) {
    $NomSansPrefixe = $m.BaseName
    if ($NomSansPrefixe.StartsWith("build_mandelkraft_")) { $NomSansPrefixe = $NomSansPrefixe.Substring(18) }
    $Morceaux = $NomSansPrefixe -split "_"
    $Famille = $(if ($Morceaux.Count -gt 1) { $Morceaux[0] } else { "(sans famille)" })
    if ($ManifesteFamilles.ContainsKey($Famille)) {
        $ManifesteFamilles[$Famille] = $ManifesteFamilles[$Famille] + 1
    } else {
        $ManifesteFamilles[$Famille] = 1
    }
}
Write-Log "[INSTALL] manifeste du kit : $($ManifesteFamilles.Count) famille(s)." "Cyan"
foreach ($cle in $ManifesteFamilles.Keys) {
    Write-Log "[INSTALL]   famille $cle : $($ManifesteFamilles[$cle]) monolithe(s)."
}
$GodotTrouve = $null -ne (Get-Command godot -ErrorAction SilentlyContinue)
$OllamaTrouve = $null -ne (Get-Command ollama -ErrorAction SilentlyContinue)
if (-not $GodotTrouve) {
    Write-Log "[INSTALL] [ATTENTION] godot introuvable dans le PATH : le projet s ouvrira via l editeur Godot 4.7 installe localement." "Yellow"
}
if (-not $OllamaTrouve) {
    Write-Log "[INSTALL] [ATTENTION] ollama introuvable dans le PATH : l IDE le lancera toute seule au premier demarrage." "Yellow"
}

# v3.0 : -Reprendre relit le journal precedent et marque les OK.
$DejaReussis = New-Object 'System.Collections.Generic.HashSet[string]'
if ($Reprendre -and (Test-Path -LiteralPath $CheminLog)) {
    foreach ($ligne in (Get-Content -LiteralPath $CheminLog -ErrorAction SilentlyContinue)) {
        if ($ligne -match "\[INSTALL\] OK : (\S+)") {
            [void]$DejaReussis.Add($Matches[1])
        }
    }
    if ($DejaReussis.Count -gt 0) {
        Write-Log "[INSTALL] -Reprendre : $($DejaReussis.Count) monolithe(s) deja reussi(s) dans le journal precedent seront sautes." "Cyan"
    } else {
        Write-Log "[INSTALL] -Reprendre : aucun monolithe deja reussi dans le journal precedent : installation complete." "Cyan"
    }
}

# ---------------------------------------------------------------------------
# -Liste (v3.1) : n execute rien : affiche uniquement les noms des monolithes
# qui seraient executes, un par ligne, dans l ordre reel de chainage.
# ---------------------------------------------------------------------------
if ($Liste) {
    foreach ($m in $CandidatsNoyau) {
        $SuffixeListe = $m.BaseName
        if ($SuffixeListe.StartsWith("build_mandelkraft_")) { $SuffixeListe = $SuffixeListe.Substring(18) }
        if (-not $InclureRemplaces -and $ListeExclusion.Contains($SuffixeListe.ToLower())) { continue }
        Write-Log "phase1 $($m.Name)"
    }
    if (-not $PasserScnegen) {
        foreach ($m in $CandidatsScnegen) { Write-Log "phase2 $($m.Name)" }
    }
    Stop-Install 0
}

# ---------------------------------------------------------------------------
# -Simuler (v2.6) : liste ce que ferait l installation, n execute RIEN.
# ---------------------------------------------------------------------------
if ($Simuler) {
    Write-Log "[INSTALL] -Simuler : mode simulation, aucun monolithe ne sera execute." "Cyan"
    if (Test-Path -LiteralPath $Base) {
        Write-Log "[INSTALL] simulation socle : build_mandelkraft_base.ps1 (present)."
    } else {
        Write-Log "[INSTALL] simulation socle : build_mandelkraft_base.ps1 ABSENT de $KitDir : l installation echouerait a l etape [1/2]." "Red"
    }
    $SimExecutes = 0
    $SimSautes = 0
    foreach ($m in $CandidatsNoyau) {
        $SuffixeSim = $m.BaseName
        if ($SuffixeSim.StartsWith("build_mandelkraft_")) { $SuffixeSim = $SuffixeSim.Substring(18) }
        if (-not $InclureRemplaces -and $ListeExclusion.Contains($SuffixeSim.ToLower())) {
            Write-Log "[INSTALL] simulation phase 1 : saute (remplace par une fusion v6.56) : $($m.Name)" "DarkYellow"
            $SimSautes++
        } else {
            Write-Log "[INSTALL] simulation phase 1 : $($m.Name)"
            $SimExecutes++
        }
    }
    if ($PasserScnegen) {
        foreach ($m in $CandidatsScnegen) {
            Write-Log "[INSTALL] simulation phase 2 : NON execute (-PasserScnegen) : $($m.Name)" "DarkYellow"
            $SimSautes++
        }
    } else {
        foreach ($m in $CandidatsScnegen) {
            Write-Log "[INSTALL] simulation phase 2 (scenes) : $($m.Name)"
            $SimExecutes++
        }
    }
    Write-Log "[INSTALL] simulation terminee : 1 socle + $SimExecutes monolithe(s) serait(ent) execute(s), $SimSautes saute(s)." "Green"
    Stop-Install 0
}

# ---------------------------------------------------------------------------
# rapport JSON (v3.0) : _install_rapport.json ecrit systematiquement a cote
# du journal, quel que soit le chemin de sortie (installation, verification,
# echec). Les switches -RapportJson / -Silencieux documentent ce comportement.
# ---------------------------------------------------------------------------
function Ecrire-RapportJson([int]$Code) {
    $EchecsJson = @()
    if ($null -ne $script:Echecs) { $EchecsJson = @($script:Echecs) }
    $DureesJson = @{}
    if ($null -ne $script:DureesFamilles) {
        foreach ($k in $script:DureesFamilles.Keys) { $DureesJson[$k] = $script:DureesFamilles[$k] }
    }
    $CheminRapport = Join-Path $Racine ($NomScript + "_rapport.json")
    $Rapport = [ordered]@{
        version = "3.1"
        horodatage = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        kit = $KitDir
        cible = $CibleSocle
        code = $Code
        total = $script:Total
        reussis = $script:Reussis
        echecs = $EchecsJson
        sautes = $script:Sautes
        duree = (Duree $Debut (Get-Date))
        scripts_gd = $script:NbScriptsProjet
        scenes_tscn = $script:NbScenesProjet
        godot_trouve = [bool]$GodotTrouve
        ollama_trouve = [bool]$OllamaTrouve
        durees_familles = $DureesJson
    }
    [System.IO.File]::WriteAllText($CheminRapport, ($Rapport | ConvertTo-Json) + [Environment]::NewLine)
    Write-Log "[INSTALL] rapport JSON : $CheminRapport" "Cyan"
}

# ---------------------------------------------------------------------------
# controle final (refonte v3.0 en fonction, pour -VerifierSeul) :
#   1. fichiers cardinaux (v2.2) : project.godot, export_presets.cfg et
#      mod.json doivent exister dans le dossier projet. Le moindre manque =
#      alerte rouge et faux (le projet n est pas exploitable) ;
#   2. scenes (v2.3) : les monolithes scnegen doivent avoir produit une
#      scene .tscn par script .gd du projet ; host_refcounted.gd absent =
#      scenes hote muettes. Alertes (rouge/jaune) mais non bloquantes.
# Renvoie $true si le projet est exploitable, $false sinon. Positionne
# $script:NbScriptsProjet et $script:NbScenesProjet pour le resume.
# ---------------------------------------------------------------------------
function Invoke-ControlesFinaux {
    $Manquants = New-Object 'System.Collections.Generic.List[string]'
    foreach ($f in @("project.godot", "export_presets.cfg", "mod.json", "main.tscn")) {
        if (-not (Test-Path -LiteralPath (Join-Path $CibleSocle $f))) { $Manquants.Add($f) }
    }
    if ($Manquants.Count -gt 0) {
        Write-Log "[INSTALL] [ECHEC] fichiers cardinaux absents du dossier projet : $($Manquants -join ', ')." "Red"
        Write-Log "[INSTALL] le socle ou un monolithe a supprime/deplace la configuration : corrigez avant d utiliser le projet." "Red"
        return $false
    }
    if (-not (Test-Path -LiteralPath (Join-Path $CibleSocle "addons\mandelkrafter"))) {
        Write-Log "[INSTALL] [ECHEC] dossier addons/mandelkrafter absent : le coeur de l IDE (v6.24+) n a pas ete installe." "Red"
        return $false
    }
    # v3.1 : autoloads attendus dans project.godot (liste = EXPECTED_AUTOLOADS
    # du module debug v6) : un autoload manquant = l IDE demarrera degrade.
    $CheminProjetGodot = Join-Path $CibleSocle "project.godot"
    $TexteProjetGodot = [System.IO.File]::ReadAllText($CheminProjetGodot)
    foreach ($a in @("AIDebogger", "AIMemoryStore", "OllamaClient", "SagaClient", "TTSService", "ExportManager", "AIAgentManager", "MissionControl", "AgentEventBus", "MemoryIndex")) {
        if (-not $TexteProjetGodot.Contains($a + "=")) {
            Write-Log "[INSTALL] [ATTENTION] autoload manquant dans project.godot : $a (l IDE demarrera degrade)." "Yellow"
        }
    }
    $TousScriptsGd = @(Get-ChildItem -LiteralPath $CibleSocle -Recurse -File -Filter "*.gd" -ErrorAction SilentlyContinue)
    $script:NbScriptsProjet = $TousScriptsGd.Count
    $script:NbScenesProjet = 0
    $DossierScenes = Join-Path $CibleSocle "scenes_generated"
    if (Test-Path -LiteralPath $DossierScenes) {
        $script:NbScenesProjet = @(Get-ChildItem -LiteralPath $DossierScenes -Recurse -File -Filter "*.tscn" -ErrorAction SilentlyContinue).Count
    }
    $HoteScenesPresent = Test-Path -LiteralPath (Join-Path $CibleSocle "addons\mandelkrafter\scnegen\host_refcounted.gd")
    if (-not $PasserScnegen) {
        Write-Log "[INSTALL] scenes : $($script:NbScenesProjet) .tscn dans scenes_generated pour $($script:NbScriptsProjet) .gd dans le projet." "Cyan"
        if ($script:NbScriptsProjet -gt 0 -and $script:NbScenesProjet -eq 0) {
            Write-Log "[INSTALL] [ATTENTION] aucune scene generee alors que le projet contient $($script:NbScriptsProjet) script(s) .gd : les monolithes scnegen (lots -1 a -10) sont-ils presents dans le kit ?" "Red"
        }
        if ($script:NbScenesProjet -gt 0 -and -not $HoteScenesPresent) {
            Write-Log "[INSTALL] [ATTENTION] scenes presentes mais addons\mandelkrafter\scnegen\host_refcounted.gd absent : les scenes hote ne s executeront pas." "Red"
        }
        # v2.6 : couverture partielle : moins de .tscn que de .gd dans le
        # projet = des scripts n ont pas leur scene (le scnegen vise une
        # scene par script). Signale en jaune, non bloquant.
        if ($script:NbScenesProjet -gt 0 -and $script:NbScriptsProjet -gt 0 -and $script:NbScenesProjet -lt $script:NbScriptsProjet) {
            Write-Log "[INSTALL] [ATTENTION] couverture partielle des scenes : $($script:NbScenesProjet) .tscn pour $($script:NbScriptsProjet) .gd : certains scripts n ont pas leur scene (monolithes scnegen en echec ou kit incomplet ?)." "Yellow"
        }
    }
    return $true
}

# ---------------------------------------------------------------------------
# -VerifierSeul (v3.0) : n installe rien : execute uniquement les controles
# finaux sur le dossier projet existant, avec le meme code de sortie que
# l installation. Utile en integration continue apres une installation.
# ---------------------------------------------------------------------------
if ($VerifierSeul) {
    Write-Log "[INSTALL] -VerifierSeul : aucune installation, controles finaux uniquement sur '$CibleSocle'." "Cyan"
    if (-not (Test-Path -LiteralPath $CibleSocle)) {
        Write-Log "[INSTALL] [ECHEC] dossier projet absent : $CibleSocle (lancez d abord l installation)." "Red"
        Ecrire-RapportJson 1
        Stop-Install 1
    }
    $Total = 0
    $Reussis = 0
    $Sautes = 0
    $NbScriptsProjet = 0
    $NbScenesProjet = 0
    $Echecs = New-Object 'System.Collections.Generic.List[string]'
    if (Invoke-ControlesFinaux) {
        Ecrire-RapportJson 0
        Stop-Install 0
    }
    Ecrire-RapportJson 1
    Stop-Install 1
}


# ---------------------------------------------------------------------------
# -Purge (v3.1) : suppression silencieuse du dossier projet cible AVANT la
# decision de regeneration : aucune question, relance automatique propre.
# ---------------------------------------------------------------------------
if ($Purge -and (Test-Path -LiteralPath $CibleSocle)) {
    Remove-Item -LiteralPath $CibleSocle -Recurse -Force
    if (Test-Path -LiteralPath $CibleSocle) {
        Write-Log "[INSTALL] [ECHEC] -Purge : impossible de supprimer '$CibleSocle' (dossier ouvert dans Godot ou l explorateur ?). Fermez-le et relancez." "Red"
        Stop-Install 1
    }
    Write-Log "[INSTALL] -Purge : dossier projet supprime, installation a neuf." "Cyan"
}

# ---------------------------------------------------------------------------
# [0/2] decision de regeneration a neuf (reprise de l ancienne base).
#       -Auto : mode completion sans question. Sinon : O = supprimer et
#       regenerer a neuf, ENTREE = mode completion (rien n est ecrase).
# ---------------------------------------------------------------------------
if (Test-Path -LiteralPath $CibleSocle) {
    if ($Auto -or $Silencieux) {
        if ($Silencieux -and -not $Auto) {
            Write-Log "[INSTALL] -Silencieux : mode completion automatique, aucun fichier existant ne sera ecrase." "Cyan"
        } else {
            Write-Log "[INSTALL] -Auto : mode completion, aucun fichier existant ne sera ecrase." "Cyan"
        }
    } else {
        Write-Log "[ATTENTION] le dossier projet '$CibleSocle' existe deja." "Yellow"
        Write-Log "O = supprimer le dossier et regenerer a neuf." "Yellow"
        Write-Log "ENTREE = mode completion : uniquement les fichiers manquants sont crees." "Yellow"
        $Choice = Read-Host "votre choix"
        if ($Choice -eq "O" -or $Choice -eq "o") {
            Remove-Item -LiteralPath $CibleSocle -Recurse -Force
            if (Test-Path -LiteralPath $CibleSocle) {
                Write-Log "[INSTALL] [ECHEC] impossible de supprimer '$CibleSocle' (dossier ouvert dans Godot ou l explorateur ?). Fermez-le et relancez." "Red"
                Stop-Install 1
            }
            Write-Log "[INSTALL] [OK] ancien dossier supprime, regeneration a neuf." "Green"
        } else {
            Write-Log "[INSTALL] mode completion : aucun fichier existant ne sera ecrase." "Cyan"
        }
    }
}

# ---------------------------------------------------------------------------
# [1/2] socle : build_mandelkraft_base.ps1 (v6.57, socle pur, sans question
#       ni chainage). echec du socle = arret (inutile d enchainer).
# ---------------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $Base)) {
    Write-Log "[INSTALL] base introuvable : $Base" "Red"
    Stop-Install 1
}

Write-Log "[INSTALL] [1/2] socle : build_mandelkraft_base.ps1 (arborescence + configurations)..." "Cyan"
$T0 = Get-Date
$CodeBase = Invoke-Mono $Base
Write-Log "[INSTALL] socle termine en $(Duree $T0 (Get-Date))."
if ($CodeBase -ne 0) {
    Write-Log "[INSTALL] le socle a echoue (code $CodeBase) : inutile d enchainer, corrigez la base." "Red"
    Stop-Install 1
}
if (-not (Test-Path -LiteralPath $CibleSocle)) {
    Write-Log "[INSTALL] le socle a reussi mais n a cree aucun dossier '$CibleSocle' : inutile d enchainer." "Red"
    Stop-Install 1
}
Write-Log "[INSTALL] socle OK."

# ---------------------------------------------------------------------------
# [2/2] chainage des monolithes complementaires (v2.3 : deux phases dans une
#       seule fonction). Phase 1 = standard, phase 2 = scenes scnegen.
#       Ordre alphabetique dans chaque phase, processus separe par monolithe,
#       echec non fatal (sauf -ArretPremiereErreur).
# ---------------------------------------------------------------------------
$Total = 0
$Reussis = 0
$Sautes = 0
$Echecs = New-Object 'System.Collections.Generic.List[string]'
# v3.1 : durees cumulees par famille de monolithes (resume final + rapport JSON).
$script:DureesFamilles = New-Object 'System.Collections.Generic.SortedList[string,int]'

function Invoke-ChaineMonos($Liste) {
    foreach ($m in $Liste) {
        $Suffixe = $m.BaseName
        if ($Suffixe.StartsWith("build_mandelkraft_")) { $Suffixe = $Suffixe.Substring(18) }
        if ($Reprendre -and $DejaReussis.Contains($m.Name)) {
            Write-Log "[INSTALL] saute (deja reussi, -Reprendre) : $($m.Name)" "DarkYellow"
            $script:Sautes++
            continue
        }
        if (-not $InclureRemplaces -and $ListeExclusion.Contains($Suffixe.ToLower())) {
            Write-Log "[INSTALL] saute (remplace par une fusion v6.56) : $($m.Name)" "DarkYellow"
            $script:Sautes++
            continue
        }
        $script:Total++
        Write-Log "[INSTALL] execution : $($m.Name)" "Cyan"
        $T0 = Get-Date
        $Code = Invoke-Mono $m.FullName
        $DureeSecondes = [int]([math]::Round(((Get-Date) - $T0).TotalSeconds))
        Write-Log "[INSTALL] duree : $($m.Name) : $(Duree $T0 (Get-Date))."
        $FamilleCourante = $Suffixe
        if ($FamilleCourante.Contains("_")) { $FamilleCourante = $FamilleCourante.Substring(0, $FamilleCourante.IndexOf("_")) }
        if ($script:DureesFamilles.ContainsKey($FamilleCourante)) {
            $script:DureesFamilles[$FamilleCourante] = $script:DureesFamilles[$FamilleCourante] + $DureeSecondes
        } else {
            $script:DureesFamilles[$FamilleCourante] = $DureeSecondes
        }
        if ($Code -eq 0) {
            $script:Reussis++
            Write-Log "[INSTALL] OK : $($m.Name)" "Green"
        } else {
            $script:Echecs.Add($m.Name)
            Write-Log "[INSTALL] ECHEC (code $Code) : $($m.Name)" "Red"
            if ($ArretPremiereErreur) {
                Write-Log "[INSTALL] arret sur premiere erreur : monolithes restants NON executes." "Yellow"
                return $false
            }
        }
    }
    return $true
}

Write-Log "[INSTALL] [2/2] chainage des monolithes complementaires ($($Candidats.Count) candidats, phase 1 standard puis phase 2 scenes)..." "Cyan"
if (-not (Invoke-ChaineMonos $CandidatsNoyau)) { Stop-Install 1 }
if ($PasserScnegen) {
    if ($CandidatsScnegen.Count -gt 0) {
        Write-Log "[INSTALL] -PasserScnegen : $($CandidatsScnegen.Count) monolithe(s) de scenes scnegen NON executes." "DarkYellow"
    }
} elseif (-not (Invoke-ChaineMonos $CandidatsScnegen)) {
    Stop-Install 1
}


# ---------------------------------------------------------------------------
# controles finaux (fichiers cardinaux + scenes) : voir la fonction
# Invoke-ControlesFinaux ci-dessus (refonte v3.0, partagee avec -VerifierSeul).
# ---------------------------------------------------------------------------
$Total = $(if ($null -eq $Total) { 0 } else { $Total })
$Reussis = $(if ($null -eq $Reussis) { 0 } else { $Reussis })
$Sautes = $(if ($null -eq $Sautes) { 0 } else { $Sautes })
$NbScriptsProjet = $(if ($null -eq $NbScriptsProjet) { 0 } else { $NbScriptsProjet })
$NbScenesProjet = $(if ($null -eq $NbScenesProjet) { 0 } else { $NbScenesProjet })
if (-not (Invoke-ControlesFinaux)) {
    Ecrire-RapportJson 1
    Stop-Install 1
}

Write-Log ""
Write-Log "======================================================================" "Green"
Ecrire-RapportJson $(if ($Echecs.Count -gt 0) { 1 } else { 0 })
Write-Log "   INSTALL TERMINEE : $Reussis reussi(s) / $Total execute(s), $($Echecs.Count) echec(s), $Sautes saute(s)" "Green"
Write-Log "   duree totale : $(Duree $Debut (Get-Date))" "Green"
Write-Log "   scenes : $NbScenesProjet .tscn pour $NbScriptsProjet .gd" "Green"
# v3.1 : familles les plus longues (8 premieres par duree decroissante).
$FamillesTriees = $script:DureesFamilles.GetEnumerator() | Sort-Object -Property Value -Descending
foreach ($f in ($FamillesTriees | Select-Object -First 8)) {
    $NomFamille = $f.Key
    if ($NomFamille -eq "") { $NomFamille = "(sans famille)" }
    $Sf = [int]$f.Value
    $DureeFamille = ("{0:d2}:{1:d2}:{2:d2}" -f [int][math]::Floor($Sf / 3600), [int][math]::Floor(($Sf % 3600) / 60), ($Sf % 60))
    Write-Log "   famille $NomFamille : $DureeFamille" "Cyan"
}
Write-Log "======================================================================" "Green"
if ($Echecs.Count -gt 0) {
    Write-Log "monolithes en echec :" "Yellow"
    foreach ($e in $Echecs) { Write-Log "  - $e" "Yellow" }
}
Write-Log "journal : $CheminLog" "Cyan"
if ($Echecs.Count -gt 0) { Stop-Install 1 }

# ---------------------------------------------------------------------------
# banniere finale PROJET ASSEMBLE + 10 conseils (reprise de l ancienne
# base v6.56, qui ne l affiche plus depuis v6.57).
# ---------------------------------------------------------------------------
Write-Log "======================================================================" "Green"
Write-Log "   MANDELKRAFT v6 : PROJET ASSEMBLE                                  " "Green"
Write-Log "======================================================================" "Green"
Write-Log "projet assemble dans le dossier : $CibleSocle" "Cyan"
Write-Log "1. lancez start_ollama.bat SEULEMENT si vous voulez lancer ollama a la" "Yellow"
Write-Log "   main : l ide lance ollama toute seule s il ne repond pas." "Yellow"
Write-Log "2. ouvrez le dossier $CibleSocle dans godot 4.7 et lancez main.tscn (f5)." "Yellow"
Write-Log "3. le statut doit passer a : ollama en ligne (lie au projet)." "Yellow"
Write-Log "4. agent : 60 tours par defaut (plafond 15250), /turns 500 pour changer." "Yellow"
Write-Log "5. missions multi-agents : onglet mission ou /mission <objectif>" "Yellow"
Write-Log "   (architecte decoupe, codeurs en parallele, testeur valide)." "Yellow"
Write-Log "6. cloud : /saga <cle> puis /model gemini-2.0-flash pour basculer." "Yellow"
Write-Log "7. tests : /tests ou TOOL run_tests (banc headless de res://tests/)." "Yellow"
Write-Log "8. memoire persistante : onglet memoire (contexte permanent, bilans)." "Yellow"
Write-Log "9. export preset project : zip independant ouvrable dans godot" "Yellow"
Write-Log "   (export_builds/project/mandelkraft_project.zip)." "Yellow"
Write-Log "10. diagnostics : final_log.txt + project_final_log.txt a la racine." "Yellow"
Write-Log "11. scenes auto-generees : scenes_generated/<chemin>/<script>.tscn contient" "Yellow"
Write-Log "    et utilise chaque script .gd du projet ; ouvrez-en une pour charger" "Yellow"
Write-Log "    le module lie (noeud direct, hote instanciant le script, ou contenu)." "Yellow"
Write-Log "aucun fichier existant n est ecrase : supprimez le dossier pour tout regenerer." "Yellow"
Write-Log "tous les monolithes presents ont ete executes (phase 1 standard, phase 2 scenes scnegen) :" "Cyan"
Write-Log "plus aucun monolithe hors kit ignore." "Cyan"
if (-not $Auto -and -not $Silencieux) { Read-Host "appuyez sur Entree pour quitter..." | Out-Null }
Stop-Install 0
