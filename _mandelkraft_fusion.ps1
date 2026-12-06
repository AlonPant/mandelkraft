# ============================================================================
#  _mandelkraft_fusion.ps1 - FUSIONNEUR v3.4
#  Concatene les monolithes build_mandelkraft_*.ps1 en un ou plusieurs
#  fichiers compactes projet_mandelkraft*.txt au format
#  [START/nom_de_fichier] ... [nom_de_fichier/END], relisibles par
#  _mandelkraft_extractor.ps1.
#
#  NOUVEAUTES v3.4 :
#    - detection des COPIES DE CONTENU : deux monolithes de contenu
#      identique ne sont fusionnes qu une fois ; le premier garde
#      l original, les suivants sont exclus et comptabilises
#      (-InclureCopies pour les conserver avec une alerte) ;
#    - verification finale RENFORCEE (round-trip) : chaque partie est
#      relue ligne a ligne, le bloc de chaque monolithe doit se trouver
#      EXACTEMENT a la plage annoncee dans l index global ([START/...]
#      a la ligne de debut, [.../END] a la ligne de fin) ; l index
#      global ecrit est aussi relu et compare aux plages calculees ;
#    - documentation : la limite par defaut est 3,8 Mo (le texte de la
#      v3.0 annoncait 3 Mo).
#
#  NOUVEAUTES v3.3 :
#    - nettoyage elargi : les anciennes sorties des ANCIENNES versions
#      de l outil sont aussi supprimees (parties numerotees
#      <prefixe>_01.txt de la v2.1, famille mandelkraft_proj*.txt) ;
#      l extracteur relisant TOUT fichier projet_mandelkraft*.txt ou
#      mandelkraft_proj*.txt, une partie obsolete oubliee entrainait
#      la reextraction de monolithes obsoletes ;
#    - le message final de reextraction cite le bon nom de script :
#      _mandelkraft_extractor.ps1 (l extracteur a ete renomme) ;
#    - Write-Log : une ligne vide reste une ligne vide dans le journal
#      (avant : une ligne ne contenant que l horodatage).
#
#  CONSERVE de la v3.2 :
#    - index sans decalage : entre deux blocs l ecriture pose une ligne
#      vide, le curseur avance donc de 2 a partir de la fin d un bloc ;
#    - taille de partie calculee au JUSTE : en-tete + index + blocs,
#      CRLF et BOM inclus ;
#    - index enrichi : version, titre et nombre de TOOLs par monolithe ;
#    - verification finale : chaque partie relue, presence des
#      marqueurs [START/...] et [.../END] de chaque monolithe attendu,
#      le moindre manque = exit 1.
#
#  CORRECTIONS v3.0 (conservees) :
#    - arithmetique integralement en [long] explicite, sans pipeline,
#      avec des boucles for indexees (l erreur " [System.Object[]] ne
#      contient pas de methode nommee op_Addition " venait d une
#      addition sur des TABLEAUX) ;
#    - DECOUPAGE a la limite de taille (-TailleMaxMo, 3,8 Mo par defaut) :
#      coupe UNIQUEMENT a la frontiere d un bloc, un monolithe n est
#      JAMAIS coupe en deux ; un bloc plus grand que la limite part
#      seul dans sa propre partie, avec une alerte ;
#    - chaque partie recoit son propre PROJECT_CONTEXT, son propre
#      INDEX_SUMMARY (plages de lignes VALABLES POUR LA PARTIE) et son
#      AI_STRATEGY ;
#    - index global <prefixe>_index_global.txt : partie, plage de
#      lignes et taille de chaque monolithe ;
#    - les monolithes remplaces par une fusion (binpack v6.56 :
#      bitkit, crckit, runlenkit, varintkit) sont EXCLUS par defaut
#      (-InclureRemplaces pour les remettre).
#
#  Usage :
#    powershell -NoProfile -ExecutionPolicy Bypass -File _mandelkraft_fusion.ps1
#      [-MonolithesDir <dossier des build_mandelkraft_*.ps1>]
#      [-SortieDir <dossier de sortie>] [-Prefixe "projet_mandelkraft"]
#      [-TailleMaxMo 3.8] [-Exclure "bitkit,crckit,runlenkit,varintkit"]
#      [-InclureRemplaces] [-InclureCopies] [-Forcer]
#  Sortie : UTF-8 avec BOM, fins de ligne CRLF (meme forme que les
#  compactes d origine). Les anciennes sorties des deux familles de
#  noms sont supprimees avant ecriture.
# ============================================================================

param(
    [string]$MonolithesDir = "",
    [string]$SortieDir = "",
    [string]$Prefixe = "projet_mandelkraft",
    [double]$TailleMaxMo = 3.8,
    [string]$Exclure = "bitkit,crckit,runlenkit,varintkit",
    [switch]$InclureRemplaces,
    [switch]$InclureCopies,
    [switch]$Forcer
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8Bom = New-Object System.Text.UTF8Encoding $true
$Racine = $(if ($PSScriptRoot) { $PSScriptRoot } else { "." })
if ($MonolithesDir -eq "") { $MonolithesDir = $Racine }
if ($SortieDir -eq "") { $SortieDir = $Racine }
$NomScript = $(if ($PSCommandPath) { [System.IO.Path]::GetFileNameWithoutExtension($PSCommandPath) } else { "_mandelkraft_fusion" })
$CheminLog = Join-Path $Racine ($NomScript + "_log.txt")
$TailleMax = [long]([math]::Floor($TailleMaxMo * 1048576.0))
if ($TailleMax -lt 65536) { $TailleMax = [long]65536 }   # garde-fou : jamais sous 64 Ko

# --- textes des en-tetes (partages entre le compte de taille et l ecriture) -
$TitreIndex = "=== INDEX DES FICHIERS ET PLAGES DE LIGNES (valable pour cette partie) ==="
$TitreGuide = "=== GUIDE D'ASSIMILATION POUR L'IA ==="
$Strategie = @(
    "1. Structure : ce fichier concatene les monolithes PowerShell d un projet Godot 4.7 (Mandelkrafter, clone de Google Antigravity).",
    "2. Reperage : utilisez l index ci-dessus pour cibler instantanement les plages de lignes du monolithe recherche.",
    "3. Delimiteurs : chaque fichier est encapsule entre [START/nom_de_fichier] et [nom_de_fichier/END].",
    "4. Maintenance : pour toute correction de script ou de generateur, referez-vous au monolithe source identifie dans l index.",
    "5. Parties : si l export depasse la limite de taille, il est decoupe en plusieurs parties a la frontiere des blocs ; chaque partie possede son propre en-tete et son propre index, valables pour elle seule ; un monolithe n est jamais coupe."
)

# --- journal : _mandelkraft_fusion_log.txt (console + fichier) ---------------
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

# --- liste des monolithes -----------------------------------------------------
$ListeExclusion = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($m in ($Exclure -split ",")) {
    $t = $m.Trim().ToLower()
    if ($t -ne "") { [void]$ListeExclusion.Add($t) }
}

$Candidats = @(Get-ChildItem -LiteralPath $MonolithesDir -File -Filter "build_mandelkraft_*.ps1" -ErrorAction SilentlyContinue)
if ($Candidats.Count -gt 1) {
    $ClesTri = [string[]]@($Candidats | ForEach-Object { $_.Name })
    [Array]::Sort($ClesTri, $Candidats, [System.StringComparer]::Ordinal)
    $Candidats = @($Candidats)
}
if ($Candidats.Count -eq 0) {
    Write-Log "[FUSION] aucun build_mandelkraft_*.ps1 trouve dans $MonolithesDir" "Red"
    exit 1
}

Write-Log "[FUSION] v3.4 : $($Candidats.Count) candidat(s) dans $MonolithesDir, limite $TailleMaxMo Mo par partie, journal : $CheminLog" "Cyan"

$Data = New-Object 'System.Collections.Generic.List[object]'
$Exclus = 0
$Copies = 0
$Sha256Fusion = [System.Security.Cryptography.SHA256]::Create()
foreach ($f in $Candidats) {
    $Suffixe = $f.BaseName
    if ($Suffixe.StartsWith("build_mandelkraft_")) { $Suffixe = $Suffixe.Substring(18) }
    if (-not $InclureRemplaces -and $ListeExclusion.Contains($Suffixe.ToLower())) {
        Write-Log "[FUSION] exclu (remplace par une fusion v6.56, evite la double execution) : $($f.Name)" "DarkYellow"
        $Exclus++
        continue
    }
    $Contenu = Clean-Texte (Read-TextRobuste $f.FullName)
    $Lignes = @($Contenu -split "`n")
    while ($Lignes.Length -gt 0 -and $Lignes[$Lignes.Length - 1] -eq "") {
        if ($Lignes.Length -eq 1) { $Lignes = @() } else { $Lignes = $Lignes[0..($Lignes.Length - 2)] }
    }
    if ($Lignes.Length -eq 0) {
        Write-Log "[FUSION] vide, ignore : $($f.Name)" "DarkYellow"
        $Exclus++
        continue
    }
    # version, titre et nombre de TOOLs (enrichissement restaure de la v2.1)
    $Version = ""
    $Titre = ""
    $MaxEntete = $Lignes.Length
    if ($MaxEntete -gt 15) { $MaxEntete = 15 }
    for ($j = 0; $j -lt $MaxEntete; $j++) {
        if ($Lignes[$j] -match "MONOLITHE\s+(\S.*?)\s+v([0-9][0-9.\-]*)\s*$") {
            $Titre = $Matches[1]
            $Version = $Matches[2]
            break
        }
    }
    $NbOutils = ([regex]::Matches($Contenu, "extends RefCounted")).Count
    # taille EXACTE du bloc tel qu il sera ecrit (WriteAllLines : chaque
    # ligne suivie de CRLF) : START + contenu + END + ligne vide.
    $TailleBloc = [long]([System.Text.Encoding]::UTF8.GetByteCount("[START/$($f.Name)]")) + 2
    for ($j = 0; $j -lt $Lignes.Length; $j++) {
        $TailleBloc += [long]([System.Text.Encoding]::UTF8.GetByteCount($Lignes[$j])) + 2
    }
    $TailleBloc += [long]([System.Text.Encoding]::UTF8.GetByteCount("[$($f.Name)/END]")) + 2
    $TailleBloc += [long]2
    $ContenuLignes = [string]::Join("`n", $Lignes)
    $Hachage = [System.BitConverter]::ToString($Sha256Fusion.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($ContenuLignes))).Replace("-", "")
    $Data.Add([pscustomobject]@{ Nom = $f.Name; Lignes = $Lignes; Version = $Version; Titre = $Titre; Outils = $NbOutils; TailleBloc = $TailleBloc; Hachage = $Hachage })
}

# --- detection des copies de contenu (v3.4) -----------------------------------
# Deux monolithes de contenu identique produiraient deux blocs identiques
# dans les compactes ; le premier garde l original, les suivants sont
# exclus (comptabilises dans $Copies, -InclureCopies pour les conserver
# avec une alerte).
$HachagesVus = @{}
$DataUniques = New-Object 'System.Collections.Generic.List[object]'
for ($j = 0; $j -lt $Data.Count; $j++) {
    $d = $Data[$j]
    if ($HachagesVus.ContainsKey($d.Hachage)) {
        if ($InclureCopies) {
            Write-Log "[FUSION] ATTENTION copie de contenu de $($HachagesVus[$d.Hachage]), conservee (-InclureCopies) : $($d.Nom)" "DarkYellow"
            $DataUniques.Add($d)
        } else {
            Write-Log "[FUSION] copie de contenu de $($HachagesVus[$d.Hachage]), ignoree : $($d.Nom)" "DarkYellow"
            $Copies++
        }
    } else {
        $HachagesVus[$d.Hachage] = $d.Nom
        $DataUniques.Add($d)
    }
}
$Data = $DataUniques

if ($Data.Count -eq 0) {
    Write-Log "[FUSION] aucun monolithe exploitable." "Red"
    exit 1
}

# --- taille EXACTE d une partie (en-tete + index + blocs, BOM inclus) ---------
# Meme formule de curseur que l ecriture : en-tete de 18 + n lignes,
# premier bloc a la ligne 19 + n, ligne vide entre deux blocs.
function Taille-PartieParIndices([int[]]$Indices) {
    $Octets = [long]0
    $n = $Indices.Length
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[START/PROJECT_CONTEXT]")) + 2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("Projet : Godot 4.7 Mandelkrafter (clone Antigravity de Google)")) + 2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("Nombre total de fichiers .ps1 parses dans cette partie : $n")) + 2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[PROJECT_CONTEXT/END]")) + 2
    $Octets += [long]2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[START/INDEX_SUMMARY]")) + 2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount($TitreIndex)) + 2
    $curseur = [long](19 + $n)
    for ($k = 0; $k -lt $n; $k++) {
        $d = $Data[$Indices[$k]]
        $fin = [long]($curseur + [long]$d.Lignes.Length + [long]1)
        $desc = "$($d.Nom) : lignes $curseur a $fin"
        if ($d.Version -ne "") { $desc += " (v$($d.Version) - $($d.Titre) - $($d.Outils) TOOL(s))" }
        $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount($desc)) + 2
        $curseur = [long]($fin + [long]2)
    }
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[INDEX_SUMMARY/END]")) + 2
    $Octets += [long]2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[START/AI_STRATEGY]")) + 2
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount($TitreGuide)) + 2
    for ($k = 0; $k -lt $Strategie.Length; $k++) {
        $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount($Strategie[$k])) + 2
    }
    $Octets += [long]([System.Text.Encoding]::UTF8.GetByteCount("[AI_STRATEGY/END]")) + 2
    $Octets += [long]2
    for ($k = 0; $k -lt $n; $k++) { $Octets += [long]$Data[$Indices[$k]].TailleBloc }
    $Octets += [long]3   # BOM
    return $Octets
}

# --- decoupage intelligent : jamais de bloc coupe -----------------------------
$Parts = New-Object 'System.Collections.Generic.List[object]'
$PartCourante = New-Object 'System.Collections.Generic.List[int]'
$Seuls = 0

for ($i = 0; $i -lt $Data.Count; $i++) {
    $d = $Data[$i]
    $TailleSeul = Taille-PartieParIndices @([int]$i)
    if ($TailleSeul -gt $TailleMax) {
        if ($PartCourante.Count -gt 0) {
            $Parts.Add($PartCourante)
            $PartCourante = New-Object 'System.Collections.Generic.List[int]'
        }
        $Solo = New-Object 'System.Collections.Generic.List[int]'
        $Solo.Add($i)
        $Parts.Add($Solo)
        Write-Log "[FUSION] ATTENTION : $($d.Nom) depasse la limite ($([math]::Round($TailleSeul / 1048576.0, 2)) Mo > $TailleMaxMo Mo) : partie seule, bloc NON coupe." "Yellow"
        $Seuls++
        continue
    }
    if ($PartCourante.Count -gt 0) {
        $Candidat = New-Object 'System.Collections.Generic.List[int]'
        for ($k = 0; $k -lt $PartCourante.Count; $k++) { $Candidat.Add($PartCourante[$k]) }
        $Candidat.Add($i)
        if ((Taille-PartieParIndices $Candidat.ToArray()) -gt $TailleMax) {
            $Parts.Add($PartCourante)
            $PartCourante = New-Object 'System.Collections.Generic.List[int]'
        }
    }
    $PartCourante.Add($i)
}
if ($PartCourante.Count -gt 0) { $Parts.Add($PartCourante) }

# --- nettoyage des anciennes sorties (les deux familles de noms) ---------------
# v3.3 : couvre aussi les parties numerotees <prefixe>_01.txt (v2.1) et la
# famille mandelkraft_proj*.txt que l extracteur sait toujours lire.
$MotifSorties = "^(" + [regex]::Escape($Prefixe) + "(_part_\d+|_\d+)?|mandelkraft_proj\w*)\.txt$"
Get-ChildItem -LiteralPath $SortieDir -File -ErrorAction SilentlyContinue | Where-Object {
    ($_.Name -match $MotifSorties) -or ($_.Name -eq ($Prefixe + "_index_global.txt"))
} | ForEach-Object {
    Write-Log "[FUSION] ancienne sortie supprimee : $($_.Name)" "DarkGray"
    Remove-Item -LiteralPath $_.FullName -Force
}

# --- ecriture des parties ------------------------------------------------------
$Numero = 0
$IndexGlobal = New-Object 'System.Collections.Generic.List[string]'
$IndexGlobal.Add("=== INDEX GLOBAL DES MONOLITHES (_mandelkraft_fusion v3.4) ===")
$IndexGlobal.Add("limite par partie : $TailleMaxMo Mo ; decoupage a la frontiere des blocs, aucun monolithe coupe.")
$IndexGlobal.Add("")
$Attendus = @{}

foreach ($part in $Parts) {
    $Numero++
    if ($Parts.Count -eq 1) { $NomPartie = "$Prefixe.txt" } else { $NomPartie = "${Prefixe}_part_$Numero.txt" }
    $n = $part.Count

    # plages de lignes : l en-tete d une partie fait exactement 18 + n lignes,
    # le premier bloc commence donc a la ligne 19 + n ; un bloc fait
    # 1 + contenu + 1 lignes, suivi d UNE ligne vide de separation
    # (le curseur avance donc de 2 a partir de la fin d un bloc).
    $curseur = 19 + $n
    $Ranges = New-Object 'System.Collections.Generic.List[string]'
    foreach ($i in $part) {
        $d = $Data[$i]
        $debut = $curseur
        $fin = $debut + [long]$d.Lignes.Length + 1
        $desc = "$($d.Nom) : lignes $debut a $fin"
        if ($d.Version -ne "") { $desc += " (v$($d.Version) - $($d.Titre) - $($d.Outils) TOOL(s))" }
        $Ranges.Add($desc)
        $IndexGlobal.Add("$($d.Nom) : partie $Numero, lignes $debut a $fin, $([math]::Round($d.TailleBloc / 1024.0, 1)) Ko")
        $Attendus[$d.Nom] = @{ Partie = $Numero; Debut = $debut; Fin = $fin }
        $curseur = $fin + 2
    }

    $Sortie = New-Object 'System.Collections.Generic.List[string]'
    $Sortie.Add("[START/PROJECT_CONTEXT]")
    $Sortie.Add("Projet : Godot 4.7 Mandelkrafter (clone Antigravity de Google)")
    $Sortie.Add("Nombre total de fichiers .ps1 parses dans cette partie : $n")
    $Sortie.Add("[PROJECT_CONTEXT/END]")
    $Sortie.Add("")
    $Sortie.Add("[START/INDEX_SUMMARY]")
    $Sortie.Add($TitreIndex)
    foreach ($r in $Ranges) { $Sortie.Add($r) }
    $Sortie.Add("[INDEX_SUMMARY/END]")
    $Sortie.Add("")
    $Sortie.Add("[START/AI_STRATEGY]")
    $Sortie.Add($TitreGuide)
    for ($k = 0; $k -lt $Strategie.Length; $k++) { $Sortie.Add($Strategie[$k]) }
    $Sortie.Add("[AI_STRATEGY/END]")
    $Sortie.Add("")
    foreach ($i in $part) {
        $d = $Data[$i]
        $Sortie.Add("[START/$($d.Nom)]")
        for ($j = 0; $j -lt $d.Lignes.Length; $j++) { $Sortie.Add($d.Lignes[$j]) }
        $Sortie.Add("[$($d.Nom)/END]")
        $Sortie.Add("")
    }

    $Chemin = Join-Path $SortieDir $NomPartie
    if ((Test-Path -LiteralPath $Chemin) -and -not $Forcer) {
        Write-Log "[FUSION] deja present, conserve : $Chemin (utilisez -Forcer pour remplacer)" "DarkGray"
    } else {
        [System.IO.File]::WriteAllLines($Chemin, $Sortie, $Utf8Bom)
        $Mo = [math]::Round((New-Object System.IO.FileInfo -ArgumentList $Chemin).Length / 1048576.0, 2)
        Write-Log "[FUSION] partie ecrite : $Chemin ($n monolithe(s), $Mo Mo)" "Green"
    }
}

$CheminIndex = Join-Path $SortieDir ($Prefixe + "_index_global.txt")
if ((Test-Path -LiteralPath $CheminIndex) -and -not $Forcer) {
    Write-Log "[FUSION] deja present, conserve : $CheminIndex (utilisez -Forcer pour remplacer)" "DarkGray"
} else {
    [System.IO.File]::WriteAllLines($CheminIndex, $IndexGlobal, $Utf8Bom)
    Write-Log "[FUSION] index global ecrit : $CheminIndex" "Green"
}

# --- verification finale v3.4 (round-trip) : chaque partie relue ligne a -----
# ligne ; le bloc de chaque monolithe doit se trouver EXACTEMENT a la plage
# annoncee par l index global ([START/...] a la ligne de debut, [.../END] a la
# ligne de fin). L index global ecrit est aussi relu et compare aux plages.
$VerifKo = 0
if ($Attendus.Count -ne $Data.Count) {
    Write-Log "[FUSION] VERIFICATION ECHEC : plages enregistrees incompletes ($($Attendus.Count) pour $($Data.Count) monolithe(s))." "Red"
    $VerifKo++
}
foreach ($nom in $Attendus.Keys) {
    $a = $Attendus[$nom]
    if ($Parts.Count -eq 1) { $NomPartie = "$Prefixe.txt" } else { $NomPartie = "${Prefixe}_part_$($a.Partie).txt" }
    $Chemin = Join-Path $SortieDir $NomPartie
    $LignesPartie = @((Read-TextRobuste $Chemin) -split "`n")
    $OkDeb = $false
    $OkFin = $false
    if ($a.Debut -ge 1 -and $a.Debut -le $LignesPartie.Length) { $OkDeb = $LignesPartie[$a.Debut - 1].Trim() -eq "[START/$nom]" }
    if ($a.Fin -ge 1 -and $a.Fin -le $LignesPartie.Length) { $OkFin = $LignesPartie[$a.Fin - 1].Trim() -eq "[$nom/END]" }
    if (-not ($OkDeb -and $OkFin)) {
        Write-Log "[FUSION] VERIFICATION ECHEC : bloc de $nom absent ou hors plage (lignes $($a.Debut) a $($a.Fin)) dans $NomPartie" "Red"
        $VerifKo++
    }
}
$LignesIndex = @((Read-TextRobuste $CheminIndex) -split "`n")
foreach ($li in $LignesIndex) {
    if ($li -match "^([^\r\n ].*\.ps1) : partie ([0-9]+), lignes ([0-9]+) a ([0-9]+), ") {
        if ($Attendus.ContainsKey($Matches[1])) {
            $a = $Attendus[$Matches[1]]
            if ([long]$Matches[2] -ne [long]$a.Partie -or [long]$Matches[3] -ne [long]$a.Debut -or [long]$Matches[4] -ne [long]$a.Fin) {
                Write-Log "[FUSION] VERIFICATION ECHEC : index global incoherent pour $($Matches[1]) (annonce : partie $($Matches[2]), lignes $($Matches[3]) a $($Matches[4]) ; attendu : partie $($a.Partie), lignes $($a.Debut) a $($a.Fin))" "Red"
                $VerifKo++
            }
        }
    }
}
if ($VerifKo -gt 0) {
    Write-Log "[FUSION] $VerifKo verification(s) en echec : sortie INUTILISABLE." "Red"
    exit 1
}
Write-Log "[FUSION] verification finale OK : $Numero partie(s) et index global coherents ($($Data.Count) plage(s) verifiee(s))." "Green"

Write-Log ""
Write-Log "[FUSION] termine : $($Data.Count) monolithe(s) fusionne(s) en $Numero partie(s) ($Exclus exclu(s) comme remplaces ou vides, $Copies copie(s) de contenu ignoree(s), $Seuls en partie seule car plus grand que la limite)." "Cyan"
Write-Log "[FUSION] pour reextraire : powershell -NoProfile -ExecutionPolicy Bypass -File _mandelkraft_extractor.ps1 -Fichiers ""$Prefixe*.txt"" -SortieDir mandelkraft" "Cyan"
Write-Log "[FUSION] journal : $CheminLog" "Cyan"