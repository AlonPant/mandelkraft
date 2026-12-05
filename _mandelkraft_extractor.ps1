# ============================================================================
#  _mandelkraft_extractor.ps1 - DECOMPOSEUR v2.8
#  Cherche les fichiers compactes projet_mandelkraft*.txt OU
#  mandelkraft_proj*.txt, parse le format
#  [START/nom_de_fichier] ... [nom_de_fichier/END] et reecrit chaque
#  monolithe en script PowerShell independant dans le sous-dossier
#  mandelkraft (cree si besoin) a cote du script.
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
#        -SortieDir mandelkraft [-Forcer]
# ============================================================================

param(
    [string]$Fichiers = "projet_mandelkraft*.txt,mandelkraft_proj*.txt",
    [string]$SortieDir = $(if ($PSScriptRoot) { Join-Path $PSScriptRoot "mandelkraft" } else { "mandelkraft" }),
    [switch]$Forcer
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
        $Trouves += @(Get-ChildItem -LiteralPath $Dossier -File -Filter $M -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike "*index_global*" })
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

Write-Log "[EXTRACTEUR] v2.8 : $($Entrees.Count) fichier(s) compact(s) a lire, sortie : $SortieDir, journal global : $CheminLog, journal par fichier scanne : $DossierLog" "Cyan"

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

$EnBloc = $false
$NomCourant = ""
$PartieDebut = ""
$Tampon = [System.Collections.Generic.List[string]]::new()
# noms deja fermes dans cette execution : detection des doublons
$Vus = New-Object 'System.Collections.Generic.HashSet[string]'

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
        if ($L -match "^\[START/(.+\.ps1)\]\s*$") {
            Write-Log "ATTENTION : [START/$($Matches[1])] alors que $NomCourant (ouvert dans $PartieDebut) n etait pas ferme : bloc precedent perdu." "Yellow"
            $Erreurs++
            $NomCourant = $Matches[1]
            $PartieDebut = $Entree.Name
            $Tampon.Clear()
            continue
        }
        $MarqueurFin = "^\s*\[" + [regex]::Escape($NomCourant) + "/END\]\s*$"
        if ($L -match $MarqueurFin) {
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
            $Cible = Join-Path $SortieDir $NomCourant
            if ((Test-Path -LiteralPath $Cible) -and -not $Forcer) {
                Write-Log "deja present, conserve : $Cible (utilisez -Forcer pour remplacer)" "DarkGray"
                $Conservees++
            } else {
                try {
                    [System.IO.File]::WriteAllLines($Cible, $Tampon, $Utf8NoBom)
                    Write-Log "extrait : $Cible" "Green"
                    $Installes++
                } catch {
                    Write-Log "ECHEC d ecriture : $Cible ($($_.Exception.Message))" "Red"
                    $Erreurs++
                }
            }
            continue
        }
        # v2.5 : la ligne memoire est la ligne SANS BOM residuel (la v2.4
        # ajoutait la ligne originale, BOM compris, au contenu extrait)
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

Write-Log ""
Write-Log "[EXTRACTEUR] termine : $Installes extrait(s), $Conservees conserve(s), $Cheval reconstitue(s) a cheval sur deux parties, $Doublons doublon(s), $Erreurs erreur(s), $LogsFichiers journal(aux) par fichier." "Cyan"
Write-Log "[EXTRACTEUR] dossier de sortie : $SortieDir" "Cyan"
Write-Log "[EXTRACTEUR] journal global : $CheminLog" "Cyan"
Write-Log "[EXTRACTEUR] journaux par fichier scanne : $DossierLog" "Cyan"
if ($Erreurs -gt 0) { exit 1 }
exit 0