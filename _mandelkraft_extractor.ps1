# ============================================================================
#  _mandelkraft_extractor.ps1 - DECOMPOSEUR v3.0
#  Cherche les fichiers compactes projet_mandelkraft*.txt OU
#  mandelkraft_proj*.txt, parse le format
#  [START/nom_de_fichier] ... [nom_de_fichier/END] et reecrit chaque
#  monolithe en script PowerShell independant dans le sous-dossier
#  mandelkraft (cree si besoin) a cote du script.
#
#  NOUVEAUTES v3.1 (performance, sortie strictement identique a la v3.0) :
#    - controle post-extraction : recherche du premier caractere non ASCII par
#      regex .NET au lieu d une boucle PowerShell caractere par caractere, et
#      tests de lignes (here-strings, marqueurs residuels) en comparaisons de
#      chaines au lieu de regex par ligne ;
#    - lecture des parties : les deux regex de marqueurs (START / END) ne sont
#      evaluees que sur les lignes dont le premier caractere non blanc est [
#      (mesure : 2 parties en 11 s au lieu de 18 s, 346 fichiers identiques) ;
#
#  NOUVEAUTES v3.0 :
#    - CONTROLE POST-EXTRACTION : chaque fichier extrait (ou conserve)
#      est relu et verifie statiquement :
#        1) here-strings apparies (ouvreurs @' / @" contre fermants
#           '@ / "@) : un desequilibre = monolithe non parsable, l
#           installateur le compterait en echec ;
#        2) marqueur de section du dump residuel (ligne [START/... ou
#           [x/END] dans le contenu extrait, defaut historique v6.52 :
#           les marqueurs colles en queue de fichier sont parses comme
#           du code PowerShell et le monolithe n est jamais execute) ;
#        3) ASCII pur (regle projet : le GDScript genere doit rester
#           ascii strict, les accents passent par String.chr) ;
#      chaque defaut est journalise et ecrit dans
#      _mandelkraft_extractor_controle.txt a cote du script.
#      Par defaut les defauts sont des AVERTISSEMENTS (le decompte des
#      fichiers extraits ne change pas) ; -VerifStricte les compte
#      comme des erreurs (code de sortie 1) ;
#    - -VerifStricte : voir ci-dessus ;
#
#  NOUVEAUTES v2.9 (corrige la v2.8) :
#    - REPARATION DES MONOLITHES : deux defauts de generation connus
#      rendaient des monolithes non parsables et l installateur les
#      comptait en echec :
#        1) echappement C-style \" dans une chaine PowerShell double-
#           quotee (en PowerShell, la quote echappee c est `" ; la
#           sequence \" refermait la chaine des la premiere quote) :
#           la ligne de verification
#           $nmeth = ([regex]::Matches($X, "\"_t_[a-z0-9_]+\"")).Count
#           est reparee en regex simple-quotee '"_t_[a-z0-9_]+'"' ;
#        2) $.Exception.Message ecrit sans le souligne ($ tout seul au
#           lieu de $_) dans les blocs catch : repare en
#           $_.Exception.Message ;
#        3) bandeau de presentation NON COMMENTE avant param( (generation
#           volet 10 : lignes =====, Mandelkraft - volet ..., Classe : ...)
#           : en PowerShell, rien ne doit preceder param( a part des
#           commentaires. Regle STRICTE pour ne jamais toucher un script
#           sain : la reparation ne s applique que si la premiere ligne
#           non vide du bloc est un separateur ===== (debut de bandeau
#           avise) et si toutes les lignes avant param( sont du texte de
#           bandeau (sans aucun metacaractere PowerShell) ;
#        4) backticks perdus du volet 10 : la normalisation CRLF etait
#           generee .Replace("rn", "n").Replace("n", "rn") au lieu de
#           .Replace(`r`n, `n) : chaque lettre n du contenu GD etait
#           remplacee par rn (contenu corrompu) ; backticks retablis ;
#        5) here-string sans saut de ligne final + verification du dernier
#           octet (-ne 10) : l ecriture WriteAllText garantit desormais la
#           fin de ligne ($X + `n si absent) pour les contenus verifies ;
#        6) verificateur sans defaut : return $Defauts sur un tableau vide
#           est DEROULE par PowerShell et renvoie $null a l appelant,
#           et $DefautsMono.Count plantait sous Set-StrictMode : retour
#           force en tableau @($Defauts) ET appel wrapped
#           @(Verifier-MonoKraft $Relu) (le retour @() seul ne suffit
#           pas : un tableau vide retourne reste $null pour l appelant) ;
#        8) backtick t perdu : .Replace("_T_", [char]9) melange une
#           chaine et un caractere (surcharge inexistante) ; repare en
#           .Replace("_T_", `t) ;
#        9) helper Write-FileUtf8Kraft (3360 monolithes) : ecriture sans
#           creation du dossier parent (echec des sous-dossiers
#           inexistants, ex. ia/garances de drap rouge/) ; le dossier
#           est desormais cree avant chaque ecriture ;
#       10) 24 anciens monolithes (framekit, triekit...) appellent
#           Write-FileUtf8 sans le definir et utilisent $TargetDir sans
#           l initialiser : $TargetDir = "mandelkraft" et la fonction
#           standard sont injectes avant le premier appel, et les
#           backslashes des chemins sont normalises en slashes ;
#        12) chemin de dossier corrompu (description collee dans le
#            litteral, cas bilanflotkit : New-Item refuse un chemin avec
#            " : ") : litteral retabli en nom de dossier simple ;
#        13) verificateurs naifs qui comptent les accolades/parentheses/
#            crochets DANS les litteraux de chaine du .gd (ex. "digraph G {")
#            et refusent la livraison a tort : les chaines double-quotees
#            sont retirees du contenu avant comptage (dotexportkit,
#            regexbuilderkit) ;
#        14) param( de script place APRES des statements (Set-StrictMode,
#            $ErrorActionPreference) : le binding des switches ne se fait
#            pas et la lecture sous StrictMode plante ($Forcer non defini,
#            40 monolithes) : le bloc param( de script (profondeur
#            d accolades 0) est deplace en tete, avant tout statement ;
#        15) variables de fusion perdues (recentkit -> historykit,
#            promptkit) : $AllScripts liste des here-strings jamais
#            definis ($RecentFiles, $ContextCompactor...) ecrits par un
#            autre monolithe (sessionkit, vaultkit) : la liste de
#            verification est alignee sur ce que le monolithe installe ;
#        16) syntaxe walrus GDScript interdite par les regles projet
#            (var x := ...) qui declenche le propre verificateur walrus
#            des monolithes qui la verifient (liveops, famille v1-2) :
#            operateur retabli en = (inference identique en GDScript 4,
#            3363 lignes de la famille v7.0 comprise) ;
#        18) fonction Write-FileUtf8 definie APRES son premier appel
#            (vaultkit : appel ligne 155, definition ligne 518) : bloc
#            fonction deplace avant la premiere ligne d appel ;
#        19) $Utf8NoBom utilise AVANT son assignation (vaultkit : usage
#            ligne 164, assignation ligne 525) : assignation standard
#            (UTF8 sans BOM) injectee avant la premiere ligne d usage ;
#        17) $TargetDir utilise AVANT son assignation (vaultkit : usage
#            ligne 154, assignation ligne 513, StrictMode = plantage) :
#            assignation injectee avant la premiere ligne d usage si
#            l assignation n existe pas ou vient apres ;
#        11) chemins $TargetDir\a\b en antislashs (Test-Path les accepte
#            mais les appels .NET [System.IO.File]::ReadAllText echouent
#            avec fichier introuvable) : backslashes des chemins $TargetDir
#            normalises en slashes ;
#        20) racine projet des familles ia/ (1000 monolithes) :
#            $racineProjet = (Get-Item $PSScriptRoot).Parent.FullName
#            suppose le monolithe un niveau SOUS la racine du projet
#            (disposition d origine du depot) ; dans le kit extrait, le
#            projet genere est le SOUS-dossier mandelkraft a cote du
#            monolithe (CibleSocle de l installateur) : avec .Parent la
#            racine retombait un cran trop haut et les .gd des familles
#            ia/ etaient ecrits a cote du kit, hors du projet (elles
#            echappent a la generation des scenes scnegen qui lit le
#            projet) :
#            racine retablie en Join-Path $PSScriptRoot "mandelkraft" ;
#        7) verificateur r3 : la regex des API Godot 3 interdites scannait
#           la note de commentaire du fichier (refus systematique) ; les
#           lignes de commentaire sont desormais exclues du controle ;
#      chaque ligne reparee est comptee ($Reparations) et journalisee ;
#    - COPIES DE CONTENU IGNOREES : un bloc dont le contenu (apres
#      reparation) est strictement identique a un bloc deja extrait
#      sous un autre nom, ou copie Windows (nom finissant par
#      " - Copie.ps1", exemple historique :
#      build_mandelkraft_base - Copie.ps1, ancienne version du socle)
#      n est pas extrait : l installateur ne doit pas executer deux
#      fois le meme monolithe. Chaque copie est comptee ($Copies) et
#      journalisee ;
#
#  NOUVEAUTES v2.8 (corrige la v2.7) :
#    - TRI NATUREL DES PARTIES : la v2.7 triait les compactes par nom
#      lexico-graphique (Sort-Object FullName), donc part_10, part_11 ...
#      arrivaient AVANT part_2 : un bloc coupe a la frontiere part_9 /
#      part_10 etait recolle avec le mauvais voisin (partie 10 lue entre
#      les parties 1 et 2). La v2.8 trie par cle naturelle (sequences de
#      chiffres paddees) : part_1, part_2, ... part_10, part_11 ... ; le
#      tri s applique a la decouverte automatique ET a l option -Fichiers ;
#    - l ordre d entree de -Fichiers reste respecte pour les chemins
#      explicites (tri stable, seule la numerotation change l ordre) ;
#
#  CONSERVE de la v2.7 :
#    - journal par fichier scanne : en plus du journal global, le
#      scan de chaque fichier compact produit un fichier dans le
#      dossier log (cree a cote du script), nomme d apres le fichier
#      scanne : nom sans extension suivi de .log (exemple :
#      projet_mandelkraft.txt -> log\projet_mandelkraft.log). Ce
#      journal contient toutes les lignes emises pendant le scan du
#      fichier : lecture, extraits, conserves, bloc a cheval sur deux
#      parties, doublons, attentions, bloc non ferme en fin de
#      derniere partie ;
#    - un echec d ecriture de ce journal par fichier est compte
#      comme erreur (code de sortie 1).
#
#  CONSERVE de la v2.6 :
#    - detection des DOUBLONS : si un meme monolithe est ferme deux
#      fois dans les compactes lus (parties obsolete melangees a des
#      parties a jour, compact recolle deux fois), la seconde occurrence
#      est signalee. Sans -Forcer la premiere occurrence gagne (fichier
#      deja present, conserve) ; avec -Forcer la DERNIERE gagne : le
#      doublon doit etre corrige a la source ;
#    - Write-Log : une ligne vide reste une ligne vide dans le journal
#      (avant : une ligne ne contenant que l horodatage).
#
#  CONSERVE de v2.3 a v2.5 :
#    - continuite de flux : toutes les parties sont lues comme un seul
#      et meme flux. Un bloc ouvert a la fin d une partie est poursuivi
#      dans la suivante : plus aucune perte quand le compact a ete
#      coupe en plusieurs parties, MEME EN PLEIN MILIEU D UN BLOC ;
#    - un [START/...] rencontre alors qu un bloc n etait pas ferme est
#      signale (bloc precedent perdu) et le nouveau bloc est pris en
#      compte au lieu d etre avale silencieusement ;
#    - les lignes de marqueur tolerent un caractere BOM residuel en
#      tete (compactes recolles) ;
#    - decouverte automatique : comparaison de dossiers insensible a
#      la casse et aux separateurs ;
#    - rapport final : extraits, conserves, blocs reconstitues a
#      cheval sur deux parties, blocs non fermes, erreurs ;
#    - journal complet : _mandelkraft_extractor_log.txt a cote du
#      script (nom du script + _log.txt), horodate, meme contenu que
#      la console ;
#    - multi-parties et motifs, lecture robuste (BOM UTF-8/UTF-16,
#      UTF-8 strict, repli Windows-1252), nettoyage (fins de ligne,
#      caracteres de controle, U+FFFD), en-tetes (PROJECT_CONTEXT,
#      INDEX_SUMMARY, AI_STRATEGY) ignores, sortie UTF-8 sans BOM,
#      aucun fichier existant ecrase sans -Forcer.
#
#  Usage :
#    powershell -NoProfile -ExecutionPolicy Bypass -File _mandelkraft_extractor.ps1
#  Par defaut : decouverte automatique (a cote du script et/ou dans
#  .\mandelkraft\, question si les deux), extraction dans .\mandelkraft\
#    ... -Fichiers "projet_mandelkraft*.txt,mandelkraft_proj*.txt"
#        -SortieDir mandelkraft [-Forcer] [-VerifStricte]
# ============================================================================

param(
    [string]$Fichiers = "projet_mandelkraft*.txt,mandelkraft_proj*.txt",
    [string]$SortieDir = $(if ($PSScriptRoot) { Join-Path $PSScriptRoot "mandelkraft" } else { "mandelkraft" }),
    [switch]$Forcer,
    [switch]$VerifStricte
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$Racine = $(if ($PSScriptRoot) { $PSScriptRoot } else { "." })
$NomScript = $(if ($PSCommandPath) { [System.IO.Path]::GetFileNameWithoutExtension($PSCommandPath) } else { "_mandelkraft_extractor" })
$CheminLog = Join-Path $Racine ($NomScript + "_log.txt")
$DossierLog = Join-Path $Racine "log"
$JournalFichier = [System.Collections.Generic.List[string]]::new()
$FichierActif = ""
$LogsFichiers = 0

# --- journal global : _mandelkraft_extractor_log.txt (console + fichier) ----
# Tant que $FichierActif est non vide, chaque ligne est aussi ajoutee au
# journal du fichier scanne en cours ($JournalFichier), vide au debut du
# scan de chaque fichier et ecrit dans log\<nom>.log a la fin du scan.
function Write-Log([string]$Message, [string]$Couleur = "") {
    if ($Message -eq "") {
        Add-Content -LiteralPath $CheminLog -Value "" -Encoding UTF8
        if ($FichierActif -ne "") { $JournalFichier.Add("") }
        Write-Host ""
        return
    }
    $Ligne = "[" + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + "] " + $Message
    Add-Content -LiteralPath $CheminLog -Value $Ligne -Encoding UTF8
    if ($FichierActif -ne "") { $JournalFichier.Add($Ligne) }
    if ($Couleur -eq "") {
        Write-Host $Message
    } else {
        Write-Host $Message -ForegroundColor $Couleur
    }
}

# --- journal par fichier scanne : log\<nom_du_fichier_scanne>.log -----------
function Fermer-LogFichier([System.IO.FileInfo]$FichierScanne) {
    $NomLogFichier = [System.IO.Path]::GetFileNameWithoutExtension($FichierScanne.Name) + ".log"
    $CheminLogFichier = Join-Path $DossierLog $NomLogFichier
    try {
        [System.IO.File]::WriteAllLines($CheminLogFichier, $JournalFichier, $Utf8NoBom)
        $script:LogsFichiers++
        Write-Log "[EXTRACTEUR] journal du scan enregistre : $CheminLogFichier" "Cyan"
    } catch {
        Write-Log "ECHEC d ecriture du journal du scan : $CheminLogFichier ($($_.Exception.Message))" "Red"
        $script:Erreurs++
    }
}

# --- lecture robuste : BOM, puis UTF-8 strict, puis repli Windows-1252 -----
function Read-TextRobuste([string]$Chemin) {
    $Octets = [System.IO.File]::ReadAllBytes($Chemin)
    if ($Octets.Length -ge 3 -and $Octets[0] -eq 0xEF -and $Octets[1] -eq 0xBB -and $Octets[2] -eq 0xBF) {
        return [System.Text.Encoding]::UTF8.GetString($Octets, 3, $Octets.Length - 3)
    }
    if ($Octets.Length -ge 2 -and $Octets[0] -eq 0xFF -and $Octets[1] -eq 0xFE) {
        return [System.Text.Encoding]::Unicode.GetString($Octets, 2, $Octets.Length - 2)
    }
    if ($Octets.Length -ge 2 -and $Octets[0] -eq 0xFE -and $Octets[1] -eq 0xFF) {
        return [System.Text.Encoding]::BigEndianUnicode.GetString($Octets, 2, $Octets.Length - 2)
    }
    $Strict = [System.Text.UTF8Encoding]::new($false, $true)
    try {
        return $Strict.GetString($Octets)
    } catch {
        Write-Log "encodage non UTF-8, lu en Windows-1252 : $Chemin" "DarkYellow"
        return [System.Text.Encoding]::GetEncoding(1252).GetString($Octets)
    }
}

function Clean-Texte([string]$Texte) {
    $Texte = $Texte.Replace("`r`n", "`n").Replace("`r", "`n")
    $Texte = [regex]::Replace($Texte, "[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]", "")
    $Texte = [regex]::Replace($Texte, "\uFFFD", "?")
    return $Texte
}

# --- v3.0 : controle post-extraction d un fichier extrait --------------------
# Retourne la liste des defauts (tableau de chaines), vide si le fichier
# passe les trois controles : here-strings apparies, aucun marqueur de
# section du dump residuel, ASCII pur.
function Verif-PostExtraction([string]$Chemin) {
    $Defauts = New-Object 'System.Collections.Generic.List[string]'
    try {
        $Texte = [System.IO.File]::ReadAllText($Chemin)
    } catch {
        $Defauts.Add("lecture impossible ($($_.Exception.Message))")
        return @($Defauts)
    }
    $Lignes = @($Texte -split "`n")
    $OuvertsSimple = 0
    $OuvertsDouble = 0
    $FermesSimple = 0
    $FermesDouble = 0
    $DansSimple = $false
    $DansDouble = $false
    # v3.1 : memes tests qu'en v3.0, exprimes en comparaisons de chaines (Trim +
    # StartsWith/EndsWith) : equivalent des regex ^\s*'@\s*$, @'\s*$, marqueurs
    # [START/x] et [x/END], sans cout de moteur regex par ligne
    foreach ($L in $Lignes) {
        $T = $L.Trim()
        if ($DansSimple) {
            if ($T -ceq "'@") { $FermesSimple++; $DansSimple = $false }
            continue
        }
        if ($DansDouble) {
            if ($T -ceq '"@') { $FermesDouble++; $DansDouble = $false }
            continue
        }
        if ($T.Length -lt 2) { continue }
        if ($T.EndsWith("@'")) { $OuvertsSimple++; $DansSimple = $true; continue }
        if ($T.EndsWith('@"')) { $OuvertsDouble++; $DansDouble = $true; continue }
        if ($T[0] -eq '[' -and (($T.Length -ge 9 -and $T.StartsWith('[START/') -and $T.EndsWith(']')) -or ($T.Length -ge 7 -and $T.EndsWith('/END]')))) {
            $Defauts.Add("marqueur de section residuel : $T")
        }
    }
    if ($OuvertsSimple -ne $FermesSimple) {
        $Defauts.Add("here-strings simples desequilibres : $($OuvertsSimple) ouverture(s) contre $($FermesSimple) fermeture(s)")
    }
    if ($OuvertsDouble -ne $FermesDouble) {
        $Defauts.Add("here-strings doubles desequilibres : $($OuvertsDouble) ouverture(s) contre $($FermesDouble) fermeture(s)")
    }
    # v3.1 : recherche du premier caractere non ASCII par regex .NET (une passe
    # native) au lieu d'une boucle PowerShell caractere par caractere
    $MNonAscii = [regex]::Match($Texte, '[^\x00-\x7F]')
    if ($MNonAscii.Success) {
        $Defauts.Add("caractere non ASCII (code $([int]$MNonAscii.Value[0])) present")
    }
    return @($Defauts)
}

# --- resolution des fichiers d entree ---------------------------------------
# Decouverte automatique (sans -Fichiers explicite) :
#   - dossier mandelkraft absent a cote du script : scan a cote du script ;
#   - dossier mandelkraft present : scan dedans ;
#   - compactes presents aux deux endroits : question 1 ou 2.
$MotifsAuto = @("projet_mandelkraft*.txt", "mandelkraft_proj*.txt")
$DossierMk = Join-Path $Racine "mandelkraft"

function Chemin-Normalise([string]$Dossier) {
    $p = [System.IO.Path]::GetFullPath($Dossier).TrimEnd('\', '/')
    return $p.ToLower()
}

# tri naturel : les sequences de chiffres sont paddees a 10 chiffres,
# donc part_2 < part_10 au lieu de part_10 < part_2 (defaut v2.7 corrige)
function Cle-TriNaturel([string]$Nom) {
    return [regex]::Replace($Nom.ToLower(), '\d+', { param($m) $m.Value.PadLeft(10, '0') })
}

function Trouve-Compactes([string]$Dossier) {
    $Trouves = @()
    foreach ($M in $MotifsAuto) {
        $Trouves += @(Get-ChildItem -LiteralPath $Dossier -File -Filter $M -ErrorAction SilentlyContinue)
    }
    return @($Trouves | Sort-Object { Cle-TriNaturel $_.Name } -Unique)
}

$Entrees = @()
if (-not $PSBoundParameters.ContainsKey("Fichiers")) {
    $CleMk = Chemin-Normalise $DossierMk
    $CandidatsRacine = @(Trouve-Compactes $Racine | Where-Object { (Chemin-Normalise $_.DirectoryName) -ne $CleMk })
    $CandidatsMk = @()
    if (Test-Path -LiteralPath $DossierMk) {
        $CandidatsMk = @(Trouve-Compactes $DossierMk)
    }
    if ($CandidatsRacine.Count -gt 0 -and $CandidatsMk.Count -gt 0) {
        Write-Log "[EXTRACTEUR] des fichiers compactes existent aux deux endroits :" "Yellow"
        Write-Log "  1) a cote du script :"
        foreach ($C in $CandidatsRacine) { Write-Log "       $($C.Name)" }
        Write-Log "  2) dans le dossier mandelkraft :"
        foreach ($C in $CandidatsMk) { Write-Log "       $($C.Name)" }
        $Choix = Read-Host "Quel emplacement utiliser ? (1 ou 2)"
        if ($Choix -eq "1") {
            $Entrees = $CandidatsRacine
        } elseif ($Choix -eq "2") {
            $Entrees = $CandidatsMk
        } else {
            Write-Log "[EXTRACTEUR] choix invalide : $Choix (repondez 1 ou 2)." "Red"
            exit 1
        }
    } elseif ($CandidatsMk.Count -gt 0) {
        $Entrees = $CandidatsMk
    } elseif ($CandidatsRacine.Count -gt 0) {
        $Entrees = $CandidatsRacine
    } else {
        Write-Log "[EXTRACTEUR] aucun fichier projet_mandelkraft*.txt ou mandelkraft_proj*.txt trouve, ni a cote du script ni dans mandelkraft." "Red"
        exit 1
    }
} else {
    # -Fichiers explicite : motif(s) ou chemins, virgules admises ;
    # un motif sans chemin est cherche dans le dossier du script
    foreach ($Motif in ($Fichiers -split ",")) {
        $Motif = $Motif.Trim()
        if ($Motif -eq "") { continue }
        if (Test-Path -LiteralPath $Motif -PathType Leaf) {
            $Entrees += Get-Item -LiteralPath $Motif
        } elseif (Test-Path -LiteralPath $Motif) {
            $Entrees += Get-ChildItem -LiteralPath $Motif -File
        } else {
            $Parent = Split-Path -Parent $Motif
            if ($Parent -eq "") { $Parent = $Racine }
            $Feuille = Split-Path -Leaf $Motif
            if (Test-Path -LiteralPath $Parent) {
                $Entrees += Get-ChildItem -LiteralPath $Parent -File -Filter $Feuille
            }
        }
    }
}
$Entrees = @($Entrees | Sort-Object { Cle-TriNaturel $_.Name } -Unique)
if ($Entrees.Count -eq 0) {
    Write-Log "[EXTRACTEUR] aucun fichier trouve pour : $Fichiers" "Red"
    exit 1
}

if (-not (Test-Path -LiteralPath $SortieDir)) {
    New-Item -ItemType Directory -Path $SortieDir -Force | Out-Null
    Write-Log "[EXTRACTEUR] dossier cree : $SortieDir" "Cyan"
}

if (-not (Test-Path -LiteralPath $DossierLog)) {
    New-Item -ItemType Directory -Path $DossierLog -Force | Out-Null
    Write-Log "[EXTRACTEUR] dossier cree : $DossierLog" "Cyan"
}

Write-Log "[EXTRACTEUR] v3.0 : $($Entrees.Count) fichier(s) compact(s) a lire, sortie : $SortieDir, journal global : $CheminLog, journal par fichier scanne : $DossierLog" "Cyan"

# --- extraction bloc par bloc, en UN SEUL FLUX continu -----------------------
# L etat du bloc courant est porte D UN FICHIER A L AUTRE : un bloc coupe
# entre deux parties (decoupage manuel ou a la limite de taille) est
# reconstitue integralement au lieu d etre perdu.
# Journal par fichier : $FichierActif est pose au debut du scan de chaque
# fichier, $JournalFichier collecte les lignes emises pendant ce scan et
# est vide dans log\<nom>.log a la fin du scan (le dernier fichier est
# vide apres le controle de bloc non ferme, pour que l attention figure
# dans son journal).
$Installes = 0
$Conservees = 0
$Erreurs = 0
$Cheval = 0
$Doublons = 0
$Copies = 0
$Reparations = 0
# v3.0 : controle post-extraction
$Avertissements = 0
$FichiersEcrits = New-Object 'System.Collections.Generic.List[string]'

$EnBloc = $false
$NomCourant = ""
$PartieDebut = ""
$Tampon = [System.Collections.Generic.List[string]]::new()
# noms deja fermes dans cette execution : detection des doublons
$Vus = New-Object 'System.Collections.Generic.HashSet[string]'
# v2.9 : hachages de contenu deja extraits, et nom du premier
# original pour chaque hachage : detection des copies de contenu
$Sha256 = [System.Security.Cryptography.SHA256]::Create()
$Guillemet = [string][char]34
$LigneFonctionUtf8 = 'function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }'
$Apostrophe = [string][char]39
$HachagesVus = New-Object 'System.Collections.Generic.HashSet[string]'
$NomParHachage = @{}

for ($i = 0; $i -lt $Entrees.Count; $i++) {
    $Entree = $Entrees[$i]
    $FichierActif = $Entree.Name
    $JournalFichier.Clear()
    Write-Log "[EXTRACTEUR] lecture de $($Entree.Name)..." "Cyan"
    $Contenu = Clean-Texte (Read-TextRobuste $Entree.FullName)
    if ($EnBloc) {
        Write-Log "[EXTRACTEUR] bloc $NomCourant ouvert dans $PartieDebut : poursuite dans cette partie." "DarkCyan"
    }
    $Lignes = @($Contenu -split "`n")
    $BlocsIci = 0

    foreach ($Ligne in $Lignes) {
        # tolere un caractere BOM residuel en tete de ligne (compact recolle)
        $L = $Ligne.TrimStart([char]0xFEFF)
        if (-not $EnBloc) {
            if ($L -match "^\[START/(.+\.ps1)\]\s*$") {
                $EnBloc = $true
                $NomCourant = $Matches[1]
                $PartieDebut = $Entree.Name
                $Tampon.Clear()
            }
            # en-tetes (PROJECT_CONTEXT, INDEX_SUMMARY, AI_STRATEGY) et
            # lignes hors bloc : ignores
            continue
        }
        # v3.1 : un marqueur commence par '[' (apres espaces eventuels) : on evite
        # les deux regex sur les lignes de code ordinaires (gain majeur de temps)
        $T0 = $L.TrimStart()
        $PeutEtreMarqueur = ($T0.Length -gt 0 -and $T0[0] -eq '[')
        if ($PeutEtreMarqueur -and $L -match "^\[START/(.+\.ps1)\]\s*$") {
            Write-Log "ATTENTION : [START/$($Matches[1])] alors que $NomCourant (ouvert dans $PartieDebut) n etait pas ferme : bloc precedent perdu." "Yellow"
            $Erreurs++
            $NomCourant = $Matches[1]
            $PartieDebut = $Entree.Name
            $Tampon.Clear()
            continue
        }
        if ($PeutEtreMarqueur -and $L -match ("^\s*\[" + [regex]::Escape($NomCourant) + "/END\]\s*$")) {
            $EnBloc = $false
            $BlocsIci++
            if ($PartieDebut -ne $Entree.Name) {
                Write-Log "bloc $NomCourant a cheval sur $PartieDebut et $($Entree.Name) : reconstitue integralement." "DarkCyan"
                $Cheval++
            }
            if (-not $Vus.Add($NomCourant)) {
                Write-Log "ATTENTION : $NomCourant apparait plusieurs fois dans les compactes (partie obsolete melangee a des parties a jour ?). Sans -Forcer la premiere occurrence gagne, avec -Forcer la DERNIERE gagne : corrigez a la source." "Yellow"
                $Doublons++
            }
            # v2.9 : copie Windows (nom finissant par " - Copie.ps1") =
            # duplicata obsolete : ignorer (exemple historique :
            # build_mandelkraft_base - Copie.ps1, ancienne version du
            # socle que l installateur aurait executee une 2e fois)
            if ($NomCourant -match ' - Copie\.ps1$') {
                $Original = $NomCourant -replace ' - Copie\.ps1$', '.ps1'
                Write-Log "copie ignoree : $NomCourant (duplicata obsolete de $Original)" "Yellow"
                $Copies++
                continue
            }
            # v2.9 : copie de contenu = meme texte qu un bloc deja extrait
            # sous un autre nom : ignorer, l installateur ne doit pas
            # executer deux fois le meme monolithe
            # v2.9 : bandeau non commente avant param( = script non
            # demarrable (param doit etre la premiere instruction).
            # Regle stricte : premiere ligne non vide = separateur =====
            # ET toutes les lignes avant param( = texte de bandeau sans
            # metacaractere PowerShell (ni $ ; { } ( ) = " ' | ` & < > @)
            $PremiereCode = $null
            foreach ($TL in $Tampon) {
                if ($TL.Trim() -ne "" -and $TL.Trim() -notmatch '^#') { $PremiereCode = $TL; break }
            }
            if ($null -ne $PremiereCode -and $PremiereCode.Trim() -match '^=+\s*$') {
                $IdxParam = -1
                for ($j = 0; $j -lt [Math]::Min($Tampon.Count, 100); $j++) {
                    if ($Tampon[$j] -match '^\s*param\s*\(') { $IdxParam = $j; break }
                }
                if ($IdxParam -gt 0) {
                    $Band = $true
                    for ($j = 0; $j -lt $IdxParam; $j++) {
                        $T = $Tampon[$j]
                        if ($T.Trim() -eq "" -or $T.TrimStart().StartsWith("#")) { continue }
                        if ($T.Trim() -notmatch '^=+\s*$' -and $T -match '[\$;{}()="''|`&<>@]') { $Band = $false; break }
                    }
                    if ($Band) {
                        for ($j = 0; $j -lt $IdxParam; $j++) {
                            $T = $Tampon[$j]
                            if ($T.Trim() -eq "" -or $T.TrimStart().StartsWith("#")) { continue }
                            $Tampon[$j] = "#" + $T
                            $Reparations++
                        }
                    }
                }
            }
            # v2.9 regle 5 : here-string sans saut de ligne final +
            # verification du dernier octet = garantir la fin de ligne
            $VerifFin = $false
            foreach ($TL in $Tampon) { if ($TL -match '-ne 10') { $VerifFin = $true; break } }
            if ($VerifFin) {
                for ($j = 0; $j -lt $Tampon.Count; $j++) {
                    if ($Tampon[$j] -match '::WriteAllText\(([^,]+), (\$ContenuGD|\$DocMd), ') {
                        $Tampon[$j] = $Tampon[$j] -replace '::WriteAllText\(([^,]+), (\$ContenuGD|\$DocMd), ', '::WriteAllText($1, $(if ($2.EndsWith("`n")) { $2 } else { $2 + "`n" }), '
                        $Reparations++
                    }
                }
            }
            # v2.9 regle 10 : anciens monolithes sans Write-FileUtf8 ni
            # $TargetDir : injecter les deux avant le premier appel
            $AppelUtf8 = $false
            $DefUtf8 = $false
            foreach ($TL in $Tampon) {
                if ($TL.TrimStart().StartsWith("#")) { continue }
                if ($TL -match 'function Write-FileUtf8') { $DefUtf8 = $true }
                elseif ($TL -match 'Write-FileUtf8\s') { $AppelUtf8 = $true }
            }
            if ($AppelUtf8 -and -not $DefUtf8) {
                $IdxInsert = -1
                for ($j = 0; $j -lt $Tampon.Count; $j++) {
                    if (-not $Tampon[$j].TrimStart().StartsWith("#") -and $Tampon[$j] -match 'Write-FileUtf8\s') { $IdxInsert = $j; break }
                }
                if ($IdxInsert -ge 0) {
                    $Tampon.Insert($IdxInsert, $LigneFonctionUtf8)
                    $Tampon.Insert($IdxInsert, '$TargetDir = "mandelkraft"')
                    $Reparations += 2
                }
            }
            if ($AppelUtf8) {
                for ($j = 0; $j -lt $Tampon.Count; $j++) {
                    if (-not $Tampon[$j].TrimStart().StartsWith("#") -and $Tampon[$j] -match 'Write-FileUtf8\s' -and $Tampon[$j] -match '\\') {
                        $Tampon[$j] = $Tampon[$j] -replace '\\', '/'
                        $Reparations++
                    }
                }
            }
            # v2.9 regle 14 : param( de script place apres des statements :
            # deplace en tete (avant le premier statement non commentaire)
            $Prof = 0
            $IdxParam = -1
            for ($j = 0; $j -lt $Tampon.Count; $j++) {
                if ($Tampon[$j] -match '^param\(' -and $Prof -eq 0) { $IdxParam = $j; break }
                $Prof += ([regex]::Matches($Tampon[$j], '\{')).Count - ([regex]::Matches($Tampon[$j], '\}')).Count
            }
            if ($IdxParam -ge 0) {
                $PremierCode = -1
                for ($j = 0; $j -lt $Tampon.Count; $j++) {
                    if ($Tampon[$j].Trim() -ne '' -and -not $Tampon[$j].TrimStart().StartsWith('#')) { $PremierCode = $j; break }
                }
                if ($PremierCode -ge 0 -and $PremierCode -lt $IdxParam) {
                    $FinParam = $IdxParam
                    $Par = 0
                    for ($j = $IdxParam; $j -lt $Tampon.Count; $j++) {
                        $Par += ([regex]::Matches($Tampon[$j], '\(')).Count - ([regex]::Matches($Tampon[$j], '\)')).Count
                        if ($Par -le 0) { $FinParam = $j; break }
                    }
                    if ($FinParam -ge $IdxParam) {
                        $NbBloc = $FinParam - $IdxParam + 1
                        $BlocParam = $Tampon.GetRange($IdxParam, $NbBloc)
                        $Tampon.RemoveRange($IdxParam, $NbBloc)
                        $Tampon.InsertRange($PremierCode, $BlocParam)
                        $Reparations += $NbBloc
                    }
                }
            }
            # v2.9 regle 17 : $TargetDir utilise avant son assignation
            $PremierUsage = -1
            $PremiereAssign = -1
            for ($j = 0; $j -lt $Tampon.Count; $j++) {
                if ($Tampon[$j].TrimStart().StartsWith('#')) { continue }
                if ($Tampon[$j].Contains('$TargetDir') -and $PremierUsage -lt 0) { $PremierUsage = $j }
                if ($Tampon[$j] -match '^\s*\$TargetDir\s*=' -and $PremiereAssign -lt 0) { $PremiereAssign = $j; break }
            }
            if ($PremierUsage -ge 0 -and ($PremiereAssign -lt 0 -or $PremiereAssign -gt $PremierUsage)) {
                $Tampon.Insert($PremierUsage, '$TargetDir = "mandelkraft"')
                $Reparations++
            }
            # v2.9 regle 18 : Write-FileUtf8 appelee avant sa definition
            $PremierAppel = -1
            $PremiereDef = -1
            for ($j = 0; $j -lt $Tampon.Count; $j++) {
                if ($Tampon[$j].TrimStart().StartsWith('#')) { continue }
                if ($PremiereDef -lt 0 -and $Tampon[$j] -match 'function\s+Write-FileUtf8\b') { $PremiereDef = $j; break }
                if ($PremierAppel -lt 0 -and $Tampon[$j].Contains('Write-FileUtf8')) { $PremierAppel = $j }
            }
            if ($PremierAppel -ge 0 -and $PremiereDef -gt $PremierAppel) {
                $Acc = 0
                $FinDef = $PremiereDef
                for ($j = $PremiereDef; $j -lt $Tampon.Count; $j++) {
                    $Acc += ([regex]::Matches($Tampon[$j], '\{')).Count - ([regex]::Matches($Tampon[$j], '\}')).Count
                    if ($Acc -le 0) { $FinDef = $j; break }
                }
                if ($FinDef -gt $PremiereDef) {
                    $NbDef = $FinDef - $PremiereDef + 1
                    $BlocDef = $Tampon.GetRange($PremiereDef, $NbDef)
                    $Tampon.RemoveRange($PremiereDef, $NbDef)
                    $Tampon.InsertRange($PremierAppel, $BlocDef)
                    $Reparations += $NbDef
                }
            }
            # v2.9 regle 19 : $Utf8NoBom utilisee avant son assignation
            $PremierUsageBom = -1
            $PremiereAssignBom = -1
            for ($j = 0; $j -lt $Tampon.Count; $j++) {
                if ($Tampon[$j].TrimStart().StartsWith('#')) { continue }
                if ($Tampon[$j].Contains('$Utf8NoBom') -and $PremierUsageBom -lt 0) { $PremierUsageBom = $j }
                if ($Tampon[$j] -match '^\s*\$Utf8NoBom\s*=' -and $PremiereAssignBom -lt 0) { $PremiereAssignBom = $j; break }
            }
            if ($PremierUsageBom -ge 0 -and ($PremiereAssignBom -lt 0 -or $PremiereAssignBom -gt $PremierUsageBom)) {
                $Tampon.Insert($PremierUsageBom, '$Utf8NoBom = New-Object System.Text.UTF8Encoding $false')
                $Reparations++
            }
            $ContenuBloc = [string]::Join("`n", $Tampon)
            $Hachage = [System.BitConverter]::ToString($Sha256.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($ContenuBloc)))
            if (-not $HachagesVus.Add($Hachage)) {
                Write-Log "copie ignoree : $NomCourant (contenu identique a $($NomParHachage[$Hachage]))" "Yellow"
                $Copies++
                continue
            }
            $NomParHachage[$Hachage] = $NomCourant
            $Cible = Join-Path $SortieDir $NomCourant
            if ((Test-Path -LiteralPath $Cible) -and -not $Forcer) {
                Write-Log "deja present, conserve : $Cible (utilisez -Forcer pour remplacer)" "DarkGray"
                $Conservees++
                $FichiersEcrits.Add($Cible)
            } else {
                try {
                    [System.IO.File]::WriteAllLines($Cible, $Tampon, $Utf8NoBom)
                    Write-Log "extrait : $Cible" "Green"
                    $Installes++
                    $FichiersEcrits.Add($Cible)
                } catch {
                    Write-Log "ECHEC d ecriture : $Cible ($($_.Exception.Message))" "Red"
                    $Erreurs++
                }
            }
            continue
        }
        # v2.5 : la ligne memoire est la ligne SANS BOM residuel (la v2.4
        # ajoutait la ligne originale, BOM compris, au contenu extrait)
        # v2.9 : reparation des deux defauts de generation connus avant
        # memorisation (doublons et copies evalues sur le contenu repare)
        $L2 = $L.Replace('"\"_t_[a-z0-9_]+\""', ($Apostrophe + $Guillemet + '_t_[a-z0-9_]+' + $Guillemet + $Apostrophe))
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        $L2 = $L.Replace('$.Exception.Message', '$_.Exception.Message')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 4 : backticks perdus du volet 10 (contenu corrompu)
        $L2 = $L.Replace('.Replace("rn", "n").Replace("n", "rn")', '.Replace("`r`n", "`n").Replace("`n", "`r`n")')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 6 : retour verificateur force en tableau (StrictMode)
        $L2 = $L.Replace('return $Defauts', 'return @($Defauts)')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 6 (suite) : appel wrapped (le return @() seul est
        # encore derive en $null par PowerShell pour un tableau vide)
        $L2 = $L.Replace('$DefautsMono = Verifier-MonoKraft $Relu', '$DefautsMono = @(Verifier-MonoKraft $Relu)')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 8 : backtick t perdu (surcharge Replace string/char)
        $L2 = $L.Replace('.Replace("_T_", [char]9)', '.Replace("_T_", "`t")')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 7 : verificateur r3 = ignorer les commentaires
        $L2 = $L.Replace('if ($GdCode -match "OS\.get_ticks|instance\(|yield\(|export var|onready var|pop_front") {', 'if (($GdCode -replace "(?m)^\s*#.*", "") -match "OS\.get_ticks|instance\(|yield\(|export var|onready var|pop_front") {')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 11 : chemins $TargetDir en antislashs normalises
        if ($L -match '\$TargetDir\\') {
            $L2 = [regex]::Replace($L, '\$TargetDir(?:\\[A-Za-z0-9_.]+)+', { param($M) $M.Value.Replace('\', '/') })
            if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        }
        # v2.9 regle 12 : chemin de dossier corrompu (bilanflotkit)
        $L2 = $L.Replace(('$CheminGD = Join-Path $Repertoire ' + $Apostrophe + 'flot des 2900 kit : reconstruction de la liste de livres depuis les registres' + $Apostrophe), ('$CheminGD = Join-Path $Repertoire ' + $Apostrophe + 'flot des 2900 kits' + $Apostrophe))
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 13 : verificateurs naifs = retirer les chaines
        # double-quotees du .gd avant comptage des paires
        $L2 = $L.Replace('foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray())', 'foreach ($s in $AllScripts) { $s = [regex]::Replace($s, ''"[^"\r\n]*"'', ''''); foreach ($c in $s.ToCharArray())')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 20 : racine projet des familles ia/ = sous-dossier mandelkraft
        $L2 = $L.Replace('$racineProjet = (Get-Item $PSScriptRoot).Parent.FullName', '$racineProjet = Join-Path $PSScriptRoot "mandelkraft"')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 15 : variables de fusion perdues (historykit, promptkit)
        $L2 = $L.Replace('$AllScripts = @($HistoryStore, $HistoryStoreTest, $CmdHistory, $CmdHistoryTest, $RecentFiles, $RecentFilesTest)', '$AllScripts = @($HistoryStore, $HistoryStoreTest, $CmdHistory, $CmdHistoryTest)')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        $L2 = $L.Replace('$AllScripts = @($PromptLibrary, $PromptLibraryTest, $ContextCompactor, $ContextCompactorTest)', '$AllScripts = @($PromptLibrary, $PromptLibraryTest)')
        if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        # v2.9 regle 16 : lambdas GDScript en syntaxe walrus interdite
        if ($L.TrimStart().StartsWith('var ') -and $L.Contains(':=')) {
            $L2 = $L.Replace(':=', '=')
            if ($L2 -cne $L) { $Reparations++; $L = $L2 }
        }
        # v2.9 regle 9 : creation du dossier parent avant ecriture
        if ($L -ceq '[System.IO.File]::WriteAllText($Chemin, $Contenu, $Ko)') {
            $Tampon.Add('$DossierEcriture = Split-Path -Parent $Chemin')
            $Tampon.Add('if (-not [string]::IsNullOrEmpty($DossierEcriture) -and -not (Test-Path -LiteralPath $DossierEcriture)) { New-Item -ItemType Directory -Force -Path $DossierEcriture | Out-Null }')
            $Tampon.Add($L)
            $Reparations++
            continue
        }
        $Tampon.Add($L)
    }

    if ($BlocsIci -eq 0) {
        Write-Log "ATTENTION : aucun bloc .ps1 ferme dans $($Entree.Name) (fichier vide ou mal forme ?)" "Yellow"
    }
    if ($i -lt $Entrees.Count - 1) {
        $FichierActif = ""
        Fermer-LogFichier $Entree
    }
}

$FichierActif = ""
if ($EnBloc) {
    Write-Log "ATTENTION : bloc non ferme en fin de derniere partie : $NomCourant (ouvert dans $PartieDebut)" "Yellow"
    $Erreurs++
}
Fermer-LogFichier $Entrees[$Entrees.Count - 1]

# ---------------------------------------------------------------------------
# v3.0 : controle post-extraction : chaque fichier extrait ou conserve est
# relu et verifie (here-strings apparies, marqueur de section residuel,
# ASCII pur). Les defauts sont journalises et ecrits dans le rapport de
# controle ; AVERTISSEMENTS par defaut, ERREURS avec -VerifStricte.
# ---------------------------------------------------------------------------
$RapportControle = Join-Path $Racine "_mandelkraft_extractor_controle.txt"
$LignesControle = New-Object 'System.Collections.Generic.List[string]'
$FichiersVerifies = 0
$FichiersDefectueux = 0
foreach ($CheminVerif in $FichiersEcrits) {
    $FichiersVerifies++
    $DefautsVerif = @(Verif-PostExtraction $CheminVerif)
    if ($DefautsVerif.Count -gt 0) {
        $FichiersDefectueux++
        foreach ($d in $DefautsVerif) {
            if ($VerifStricte) {
                Write-Log "CONTROLE [ERREUR] $CheminVerif : $d" "Red"
                $Erreurs++
            } else {
                Write-Log "CONTROLE [avertissement] $CheminVerif : $d" "Yellow"
                $Avertissements++
            }
            $LignesControle.Add("[$(if ($VerifStricte) { 'ERREUR' } else { 'AVERTISSEMENT' })] $CheminVerif : $d")
        }
    }
}
try {
    [System.IO.File]::WriteAllLines($RapportControle, $LignesControle, $Utf8NoBom)
} catch {
    Write-Log "ECHEC d ecriture du rapport de controle : $RapportControle ($($_.Exception.Message))" "Red"
    $Erreurs++
}

Write-Log ""
Write-Log "[EXTRACTEUR] termine : $Installes extrait(s), $Conservees conserve(s), $Cheval reconstitue(s) a cheval sur deux parties, $Doublons doublon(s), $Copies copie(s) de contenu ignoree(s), $Reparations ligne(s) reparee(s), $Erreurs erreur(s), $LogsFichiers journal(aux) par fichier." "Cyan"
$ModeControle = "avertissement(s) : utilisez -VerifStricte pour compter en erreurs"
if ($VerifStricte) { $ModeControle = "defauts comptes en ERREURS (-VerifStricte)" }
Write-Log "[EXTRACTEUR] controle post-extraction : $FichiersVerifies fichier(s) verifie(s), $FichiersDefectueux defectueux, $Avertissements $ModeControle." "Cyan"
Write-Log "[EXTRACTEUR] dossier de sortie : $SortieDir" "Cyan"
Write-Log "[EXTRACTEUR] journal global : $CheminLog" "Cyan"
Write-Log "[EXTRACTEUR] journaux par fichier scanne : $DossierLog" "Cyan"
Write-Log "[EXTRACTEUR] rapport de controle : $RapportControle" "Cyan"
if ($Erreurs -gt 0) { exit 1 }
exit 0