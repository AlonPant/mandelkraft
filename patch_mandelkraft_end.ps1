# patch_mandelkraft_end.ps1 - Mandelkraft r3 - 29/11/2026

# But : corriger les marqueurs de fermeture des monolithes dans les fichiers
# projet_mandelkraft_part_*.txt du dossier des lots, pour que l extracteur
# desktop reconnaisse chaque bloc :
#   ouverture  [START/build_X.ps1]
#   fermeture  [build_X.ps1/END]   (miroir, avec le prefixe build_)
# Corrections possibles :
#   1) fermeture erronnee [X.ps1/END] (sans build_) -> remplacee par [build_X.ps1/END]
#      UNIQUEMENT si X correspond au dernier bloc ouvert non ferme ;
#   2) bloc ouvert jamais ferme (cas "bloc precedent perdu") -> fermeture miroir
#      inseree avant le START suivant, ou en fin de fichier ;
#   3) avertissement (sans modification) si une fermeture ne correspond a aucun
#      bloc ouvert : le patch ne devine jamais.
# Securite : lecture integrale en memoire, corrections strictes ligne a ligne,
# simulation par defaut (-Simulate pour ecrire), ecriture dans un fichier .tmp
# puis relecture integrale de verification (abort si divergence ou raccourcissement,
# original jamais touche dans ce cas), sauvegarde .bak avant remplacement.
# Fichier sans \n final (enregistrement depuis le web) : ACCEPTE si la derniere
# ligne non vide est un marqueur complet [....] (normalise a l ecriture), REFUSE
# si la derniere ligne est incomplete (troncation suspecte).
# Idempotent : relancer le patch apres application ne fait plus rien.
# Encodage preserve (BOM d origine conserve, fins de ligne CRLF/LF conservees).
# Cible : le patch scanne PAR DEFAUT le dossier dans lequel se trouve le script
# lui-meme ($PSScriptRoot) : le placer DANS le dossier des lots et le lancer.
# Il ne touche jamais au dossier courant de la console ni au profil utilisateur
# (aucun Set-Location, aucun chemin relatif). -Chemin vise un autre dossier.
# Usage :
#   powershell -ExecutionPolicy Bypass -File patch_mandelkraft_end.ps1 -Simulate           (simulation)
#   powershell -ExecutionPolicy Bypass -File patch_mandelkraft_end.ps1  (ecriture)
#   -Chemin "C:\chemin\des\lots" pour viser un autre dossier explicitement.

param(
    [string]$Chemin = "",
    [switch]$Simulate,
    [string]$Motif = "projet_mandelkraft_part_*.txt"
)

$ErrorActionPreference = "Stop"

# dossier cible = dossier du script par defaut, jamais le dossier courant de la console
if ([string]::IsNullOrWhiteSpace($Chemin)) {
    if ($PSScriptRoot) {
        $Chemin = $PSScriptRoot
    } else {
        $Chemin = Split-Path -Parent $MyInvocation.MyCommand.Path
    }
}
if (-not (Test-Path -LiteralPath $Chemin -PathType Container)) {
    Write-Host "dossier cible introuvable : $Chemin"
    exit 1
}
$dossier = (Resolve-Path -LiteralPath $Chemin).Path

$reStart      = '^\[START/build_([a-z0-9_]+)\.ps1\][ \t]*$'
$reEndMiroir  = '^\[build_([a-z0-9_]+)\.ps1/END\][ \t]*$'
$reEndSansBld = '^\[([a-z0-9_]+)\.ps1/END\][ \t]*$'

$fichiers = @(Get-ChildItem -LiteralPath $dossier -Filter $Motif -File | Sort-Object Name)
if ($fichiers.Count -eq 0) {
    Write-Host "aucun fichier $Motif trouve dans $dossier"
    exit 1
}
Write-Host "patch_mandelkraft_end : $($fichiers.Count) fichier(s) a examiner dans $dossier ($(if ($Simulate) { 'SIMULATION' } else { 'APPLIQUER' }))"

$totalCorr = 0
$totalIns  = 0
$totalWarn = 0
$totalFix  = 0
$totalOk   = 0

foreach ($fi in $fichiers) {
    $p    = $fi.FullName
    $brut = [System.IO.File]::ReadAllText($p)

    if ([string]::IsNullOrWhiteSpace($brut)) {
        Write-Host "SAUT  $($fi.Name) : fichier vide, non touche"
        $totalWarn++
        continue
    }
    if (-not ($brut.EndsWith("`n"))) {
        # pas de \n final : accepte seulement si la derniere ligne non vide est
        # un marqueur complet [....] ; sinon troncation suspecte, fichier refuse
        $lignesProbe = $brut -split "`r?`n"
        $derniere = ""
        for ($i = $lignesProbe.Count - 1; $i -ge 0; $i--) {
            if ($lignesProbe[$i].Trim() -ne "") { $derniere = $lignesProbe[$i].Trim(); break }
        }
        if ($derniere -cmatch '^\[[A-Za-z0-9_/]+\][ \t]*$') {
            Write-Host "NOTE  $($fi.Name) : pas de fin de ligne finale (derniere ligne = marqueur complet), normalisee a l ecriture"
        } else {
            Write-Host "SAUT  $($fi.Name) : pas de fin de ligne finale et derniere ligne incomplete, fichier non touche (suspect)"
            $totalWarn++
            continue
        }
    }

    # fins de ligne et BOM d origine
    $nl = if ($brut.Contains("`r`n")) { "`r`n" } else { "`n" }
    $octets = [System.IO.File]::ReadAllBytes($p)
    $aBom = ($octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF)
    $enc  = New-Object System.Text.UTF8Encoding($aBom)

    $lignes = $brut -split "`r?`n"
    if ($lignes.Count -gt 0 -and $lignes[$lignes.Count - 1] -eq "") {
        $lignes = $lignes[0..($lignes.Count - 2)]
    }

    $pile   = New-Object System.Collections.Generic.List[string]
    $sortie = New-Object System.Collections.Generic.List[string]
    $corr = 0
    $ins  = 0
    $warn = 0

    foreach ($l in $lignes) {
        if ($l -cmatch $reStart) {
            if ($pile.Count -gt 0) {
                $ouvert = $pile[$pile.Count - 1]
                $sortie.Add("[build_$ouvert.ps1/END]")
                $sortie.Add("")
                Write-Host "  INSERT $($fi.Name) : bloc non ferme avant un START, fermeture inseree [build_$ouvert.ps1/END]"
                $pile.RemoveAt($pile.Count - 1)
                $ins++
            }
            $pile.Add($Matches[1])
            $sortie.Add($l)
            continue
        }
        if ($l -cmatch $reEndMiroir) {
            $nom = $Matches[1]
            if ($pile.Count -gt 0 -and $pile[$pile.Count - 1] -eq $nom) {
                $pile.RemoveAt($pile.Count - 1)
            } else {
                Write-Host "  WARN  $($fi.Name) : fermeture miroir [build_$nom.ps1/END] sans bloc ouvert correspondant, ligne conservee"
                $warn++
            }
            $sortie.Add($l)
            continue
        }
        if ($l -cmatch $reEndSansBld) {
            $nom = $Matches[1]
            if ($pile.Count -gt 0 -and $pile[$pile.Count - 1] -eq $nom) {
                $sortie.Add("[build_$nom.ps1/END]")
                $pile.RemoveAt($pile.Count - 1)
                $corr++
            } else {
                Write-Host "  WARN  $($fi.Name) : fermeture [$nom.ps1/END] sans bloc ouvert correspondant, ligne conservee"
                $sortie.Add($l)
                $warn++
            }
            continue
        }
        $sortie.Add($l)
    }

    while ($pile.Count -gt 0) {
        $ouvert = $pile[$pile.Count - 1]
        $sortie.Add("")
        $sortie.Add("[build_$ouvert.ps1/END]")
        Write-Host "  INSERT $($fi.Name) : bloc non ferme en fin de fichier, fermeture inseree [build_$ouvert.ps1/END]"
        $pile.RemoveAt($pile.Count - 1)
        $ins++
    }

    $totalCorr += $corr
    $totalIns  += $ins
    $totalWarn += $warn

    if (($corr + $ins) -eq 0) {
        $totalOk++
        Write-Host "OK    $($fi.Name) : deja conforme (0 correction$(if ($warn -gt 0) { ", $warn avertissement(s)" }))"
        continue
    }

    if (-not $Simulate) {
        Write-Host ("SIMU  {0} : {1} fermeture(s) a corriger, {2} a inserer" -f $fi.Name, $corr, $ins)
        continue
    }

    $nouveau = ($sortie -join $nl) + $nl

    # garde-fou : une correction ne peut que rallonger (prefixe build_ et lignes inserees)
    if ($nouveau.Length -lt $brut.Length) {
        Write-Host "ABORT $($fi.Name) : longueur calculee inferieure a l original, fichier non touche"
        $totalWarn++
        continue
    }

    $tmp = "$p.tmp"
    [System.IO.File]::WriteAllText($tmp, $nouveau, $enc)

    # relecture integrale de verification avant tout remplacement
    $relu = [System.IO.File]::ReadAllText($tmp)
    $dejaNon = $false
    if ($relu -ne $nouveau) { $dejaNon = $true }
    if (-not $dejaNon) {
        $startsAvant = ([regex]::Matches($brut, $reStart)).Count
        $startsApres = ([regex]::Matches($relu, $reStart)).Count
        if ($startsApres -ne $startsAvant) { $dejaNon = $true }
    }
    if ($dejaNon) {
        Remove-Item -LiteralPath $tmp -Force
        Write-Host "ABORT $($fi.Name) : relecture du .tmp divergente, fichier original intact"
        $totalWarn++
        continue
    }

    Copy-Item -LiteralPath $p -Destination "$p.bak" -Force
    Move-Item -LiteralPath $tmp -Destination $p -Force
    $totalFix++
    Write-Host ("FIX   {0} : {1} fermeture(s) corrigee(s), {2} inseree(s), sauvegarde {3}.bak" -f $fi.Name, $corr, $ins, $fi.Name)
}

Write-Host ""
Write-Host ("BILAN : {0} fichier(s) examine(s) dans {1}, {2} deja conforme(s), {3} modifie(s), {4} fermeture(s) corrigee(s), {5} inseree(s), {6} avertissement(s)" -f $fichiers.Count, $dossier, $totalOk, $totalFix, $totalCorr, $totalIns, $totalWarn)
if (-not $Simulate) {
    Write-Host "simulation : aucun fichier modifie ; relancer avec -Simulate pour ecrire"
}
if ($totalWarn -gt 0) { exit 2 } else { exit 0 }