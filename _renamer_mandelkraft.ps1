# _renamer_mandelkraft.ps1  (v4)
# v4 : les compactes projet_mandelkraft.txt et projet_mandelkraft_part_*.txt
#      sont reconnus en plus des lots projet_mandelkraft_lot_*.txt ; l index
#      global projet_mandelkraft_index_global.txt reste ignore.
# ============================================================================
# Passe les monolithes de  build_<nom>.ps1  a  build_mandelkraft_<nom>.ps1
#
#   1. INVENTAIRE : releve les anciens noms a trois endroits
#        - les fichiers build_*.ps1 du disque
#        - les marqueurs de blocs des compactes projet_mandelkraft*.txt
#        - les references build_xxx.ps1 citees dans les textes (-NoRefs pour couper)
#   2. CONTENU    : corrige ces noms dans les build_*.ps1 et dans les lots
#                   (les lots sont traites meme s'il n'y a aucun .ps1)
#   3. FICHIERS   : renomme les build_*.ps1 (sauf ceux deja en build_mandelkraft_*)
#   4. CONTROLE   : relit chaque fichier modifie, ecrit un journal, annulation possible
#
# SIMULATION par defaut : aucun fichier n'est ecrit. Ajouter -Apply pour appliquer.
#
# Usage :
#   .\_renamer_mandelkraft.ps1                           simulation
#   .\_renamer_mandelkraft.ps1 -Apply                    execution reelle
#   .\_renamer_mandelkraft.ps1 -Apply -Conflit PlusGros -NoRecurse  si build_x ET build_mandelkraft_x
#                                                       existent, garde le plus gros (en octets)
#                                                       et met l'autre en sauvegarde
#   .\_renamer_mandelkraft.ps1 -Path "C:\proj" -LotsDir "D:\lots" -Apply
#   .\_renamer_mandelkraft.ps1 -Annuler "_backup_rename_20261203_101500" -Apply
#
# Options : -NoRecurse -NoBackup -NoContent -NoLots -NoRename -NoRefs -OnlyPs1
#           -Detail -Journal <fichier> -ExcludeDirs <motifs>
# Code retour : 0 = ok, 1 = au moins une erreur.
# ============================================================================

[CmdletBinding()]
param(
    [Alias("Repertoire")][string]$Path = $PSScriptRoot,
    [string]$LotsDir = "",
    [Alias("Appliquer")][switch]$Apply,
    [ValidateSet("Ignorer", "PlusGros")][string]$Conflit = "Ignorer",
    [string]$Annuler = "",
    [string]$Journal = "",
    [string[]]$ExcludeDirs = @("_backup_*", ".git", ".godot", ".import"),
    [switch]$NoRecurse,
    [switch]$NoBackup,
    [switch]$NoContent,
    [switch]$NoLots,
    [switch]$NoRename,
    [switch]$NoRefs,
    [switch]$OnlyPs1,
    [switch]$Detail,
    [switch]$Recurse    # compatibilite v1 : ignore, le scan est recursif par defaut
)

$ErrorActionPreference = "Stop"
$ScriptVersion = "v4"
$prefixNew = "build_mandelkraft_"
$stamp     = Get-Date -Format "yyyyMMdd_HHmmss"
$utf8Bom   = New-Object System.Text.UTF8Encoding($true)
$modeLabel = "SIMULATION"
if ($Apply) { $modeLabel = "EXECUTION" }
$LogBuf    = New-Object System.Collections.Generic.List[string]
$Stat      = @{ Renamed = 0; AlreadyOk = 0; Resolved = 0; Fixed = 0; FixedLots = 0; OccExt = 0; OccBare = 0; Errors = 0; BackupReady = $false }

# ============================================================================
# FONCTIONS
# ============================================================================

function Say([string]$text, [string]$color) {
    $LogBuf.Add($text)
    if ($color) { Write-Host $text -ForegroundColor $color } else { Write-Host $text }
}

function SayD([string]$text, [string]$color) {
    if ($Detail) { Say $text $color }
}

function Save-Log {
    $target = $Journal
    if ([string]::IsNullOrWhiteSpace($target)) {
        if (-not $Apply) { return }
        $target = Join-Path $Path "_renamer_mandelkraft_log.txt"
    }
    try {
        $head = "==== " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + " | " + $ScriptVersion + " | " + $modeLabel + " | " + $Path + " ===="
        $txt  = $head + "`r`n" + ($LogBuf -join "`r`n") + "`r`n"
        [System.IO.File]::AppendAllText($target, $txt, $utf8Bom)
    } catch {
        Write-Host ("Journal non ecrit : " + $_.Exception.Message) -ForegroundColor Yellow
    }
}

function Finish([int]$code) {
    Save-Log
    exit $code
}

function Show-Progress([string]$what, [int]$i, [int]$total) {
    if ($total -lt 30) { return }
    if ((($i % 25) -ne 0) -and ($i -ne $total)) { return }
    Write-Progress -Activity $what -Status ("{0} / {1}" -f $i, $total) -PercentComplete ([int](100 * $i / $total))
}

function Hide-Progress([string]$what) {
    Write-Progress -Activity $what -Completed
}

# Deja au nouveau nom : build_mandelkraft.ps1 ou build_mandelkraft_*.ps1
function Test-Skip([string]$stem) {
    return (($stem -ieq "mandelkraft") -or ($stem -like "mandelkraft_*"))
}

function Test-ExcludedDir([string]$name) {
    foreach ($pat in $ExcludeDirs) {
        if ($name -like $pat) { return $true }
    }
    return $false
}

# Parcours maison : on ne descend pas dans les dossiers exclus (_backup_*, .git, ...)
# et le motif est verifie sur le nom exact (le filtre Windows laisse passer .ps1x, .txt~ ...)
function Get-FileList([string]$root, [string]$nameRegex) {
    $out   = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push($root)
    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        try {
            foreach ($fp in [System.IO.Directory]::EnumerateFiles($dir)) {
                if ([System.IO.Path]::GetFileName($fp) -match $nameRegex) {
                    $out.Add((New-Object System.IO.FileInfo($fp)))
                }
            }
        } catch {
            Say ("ACCES     {0} : {1}" -f $dir, $_.Exception.Message) "Yellow"
        }
        if (-not $NoRecurse) {
            try {
                foreach ($sub in [System.IO.Directory]::EnumerateDirectories($dir)) {
                    $subName = [System.IO.Path]::GetFileName($sub)
                    if (-not (Test-ExcludedDir $subName)) { $stack.Push($sub) }
                }
            } catch {
                Say ("ACCES     {0} : {1}" -f $dir, $_.Exception.Message) "Yellow"
            }
        }
    }
    return @($out | Sort-Object FullName)
}

function Get-Rel([string]$full) {
    if ($full.StartsWith($Path + "\", [System.StringComparison]::OrdinalIgnoreCase)) {
        return $full.Substring($Path.Length + 1)
    }
    return [System.IO.Path]::GetFileName($full)
}

# Lecture tolerante : BOM UTF-8 / UTF-16, sinon UTF-8 strict, sinon Windows-1252.
# On garde l'encodage et le BOM d'origine pour reecrire a l'identique.
function Read-Txt([string]$file) {
    $b   = [System.IO.File]::ReadAllBytes($file)
    $pre = [byte[]]@()
    $off = 0
    $enc = $null
    if (($b.Length -ge 3) -and ($b[0] -eq 0xEF) -and ($b[1] -eq 0xBB) -and ($b[2] -eq 0xBF)) {
        $pre = [byte[]]@(0xEF, 0xBB, 0xBF)
        $off = 3
        $enc = New-Object System.Text.UTF8Encoding($false)
    } elseif (($b.Length -ge 2) -and ($b[0] -eq 0xFF) -and ($b[1] -eq 0xFE)) {
        $pre = [byte[]]@(0xFF, 0xFE)
        $off = 2
        $enc = New-Object System.Text.UnicodeEncoding($false, $false)
    } elseif (($b.Length -ge 2) -and ($b[0] -eq 0xFE) -and ($b[1] -eq 0xFF)) {
        $pre = [byte[]]@(0xFE, 0xFF)
        $off = 2
        $enc = New-Object System.Text.UnicodeEncoding($true, $false)
    }
    if ($null -ne $enc) {
        $text = $enc.GetString($b, $off, $b.Length - $off)
    } else {
        try {
            $strict = New-Object System.Text.UTF8Encoding($false, $true)
            $text   = $strict.GetString($b)
            $enc    = New-Object System.Text.UTF8Encoding($false)
        } catch {
            $enc  = [System.Text.Encoding]::GetEncoding(1252)
            $text = $enc.GetString($b)
        }
    }
    return [pscustomobject]@{ Text = $text; Encoding = $enc; Preamble = $pre }
}

function Clear-RO([string]$file) {
    try {
        $attr = [System.IO.File]::GetAttributes($file)
        if (($attr -band [System.IO.FileAttributes]::ReadOnly) -ne 0) {
            [System.IO.File]::SetAttributes($file, ($attr -bxor [System.IO.FileAttributes]::ReadOnly))
        }
    } catch { }
}

# Ecriture via fichier temporaire puis remplacement
function Write-Txt([string]$file, $info, [string]$text) {
    $data = $info.Encoding.GetBytes($text)
    $tmp  = $file + ".tmp_rename"
    try {
        $fs = [System.IO.File]::Open($tmp, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
        try {
            if ($info.Preamble.Length -gt 0) { $fs.Write($info.Preamble, 0, $info.Preamble.Length) }
            $fs.Write($data, 0, $data.Length)
        } finally {
            $fs.Dispose()
        }
        Clear-RO $file
        try {
            [System.IO.File]::Replace($tmp, $file, $null)
        } catch {
            # repli : certains volumes ne gerent pas Replace
            [System.IO.File]::Delete($file)
            [System.IO.File]::Move($tmp, $file)
        }
    } catch {
        if ([System.IO.File]::Exists($tmp) -and [System.IO.File]::Exists($file)) { [System.IO.File]::Delete($tmp) }
        throw
    }
}

function Move-File([string]$src, [string]$dst) {
    Clear-RO $src
    [System.IO.File]::Move($src, $dst)
}

function Ensure-Backup {
    if (-not $Stat.BackupReady) {
        [void][System.IO.Directory]::CreateDirectory($backupDir)
        [System.IO.File]::AppendAllText($manifestFile, ("# manifeste " + $ScriptVersion + " | " + $stamp + "`r`n"), $utf8Bom)
        $Stat.BackupReady = $true
    }
}

function Add-Manifest([string]$action, [string]$first, [string]$second) {
    Ensure-Backup
    [System.IO.File]::AppendAllText($manifestFile, ($action + "|" + $first + "|" + $second + "`r`n"), $utf8Bom)
}

function New-BackupPath([string]$sub, [string]$full) {
    $base = Join-Path (Join-Path $backupDir $sub) (Get-Rel $full)
    $dest = $base
    $n = 1
    while ([System.IO.File]::Exists($dest)) {
        $dest = $base + "." + $n
        $n++
    }
    return $dest
}

# Remplacement en un seul passage : chaque jeton build_<nom> est compare entier a la liste
# des noms actifs (jamais de remplacement partiel : build_foo ne touche pas build_foo_bar).
function Convert-Names([string]$text) {
    $ms = $rxTok.Matches($text)
    if ($ms.Count -eq 0) { return $null }
    $sb = $null
    $pos = 0
    $nExt = 0
    $nBare = 0
    foreach ($mm in $ms) {
        $stem = $mm.Groups[1].Value
        if (-not $active.Contains($stem)) { continue }
        if ($null -eq $sb) { $sb = New-Object System.Text.StringBuilder ($text.Length + 65536) }
        [void]$sb.Append($text, $pos, $mm.Index - $pos)
        [void]$sb.Append($prefixNew)
        [void]$sb.Append($stem)
        $pos = $mm.Index + $mm.Length
        if (($pos + 4 -le $text.Length) -and ([string]::Compare($text, $pos, ".ps1", 0, 4, [System.StringComparison]::OrdinalIgnoreCase) -eq 0)) {
            $nExt++
        } else {
            $nBare++
        }
    }
    if ($null -eq $sb) { return $null }
    [void]$sb.Append($text, $pos, $text.Length - $pos)
    return [pscustomobject]@{ Text = $sb.ToString(); Ext = $nExt; Bare = $nBare }
}

function Add-Stem($set, [string]$stem) {
    if (-not (Test-Skip $stem)) { [void]$set.Add($stem) }
}

# Inventaire des anciens noms contenus dans un texte
function Scan-Names([string]$text, [bool]$isLot) {
    if ($isLot) {
        foreach ($mm in $rxStart.Matches($text)) {
            $full = $mm.Groups[1].Value
            [void]$lotBlocks.Add($full)
            $stem = $full.Substring(6, $full.Length - 10)
            Add-Stem $stLot $stem
        }
        foreach ($mm in $rxMarkBare.Matches($text)) {
            $stem = $mm.Groups[1].Value
            Add-Stem $stLot $stem
        }
    }
    if (-not $NoRefs) {
        foreach ($mm in $rxRef.Matches($text)) {
            $stem = $mm.Groups[1].Value
            Add-Stem $stRef $stem
        }
    }
}

function Fix-File($fi, [bool]$isLot) {
    $rel = Get-Rel $fi.FullName
    try {
        $info = Read-Txt $fi.FullName
        $res  = Convert-Names $info.Text
        if ($null -eq $res) { return }
        $kind = "ps1"
        if ($isLot) { $kind = "lot" }
        Say ("CONTENU   [{0}] {1}  ({2} avec .ps1, {3} noms nus)" -f $kind, $rel, $res.Ext, $res.Bare) "Green"
        if ($Apply) {
            if (-not $NoBackup) {
                $bak = New-BackupPath "contenu" $fi.FullName
                Ensure-Backup
                [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($bak))
                [System.IO.File]::Copy($fi.FullName, $bak, $true)
                Add-Manifest "CONTENU" $fi.FullName $bak
            }
            Write-Txt $fi.FullName $info $res.Text
            $chk = Read-Txt $fi.FullName
            if ($null -ne (Convert-Names $chk.Text)) { throw "controle : anciens noms encore presents apres ecriture" }
            if ($chk.Preamble.Length -ne $info.Preamble.Length) { throw "controle : BOM modifie" }
        }
        if ($isLot) { $Stat.FixedLots++ } else { $Stat.Fixed++ }
        $Stat.OccExt  += $res.Ext
        $Stat.OccBare += $res.Bare
    } catch {
        Say ("ERREUR    {0} : {1}" -f $fi.FullName, $_.Exception.Message) "Red"
        $Stat.Errors++
    }
}

function Invoke-Plan($item) {
    $old     = $item.Old
    $oldRel  = Get-Rel $old.FullName
    $newName = [System.IO.Path]::GetFileName($item.Target)
    try {
        if ($item.Type -eq "Renommer") {
            Say ("RENOMME   {0} -> {1}" -f $oldRel, $newName) "Green"
            if ($Apply) {
                Move-File $old.FullName $item.Target
                Add-Manifest "RENOMME" $old.FullName $item.Target
            }
            $Stat.Renamed++
        }
        elseif ($item.Type -eq "Remplacer") {
            Say ("REMPLACE  {0} ({1} octets) prend la place de {2} ({3} octets, mis en sauvegarde)" -f $oldRel, $item.OldLen, $newName, $item.TgtLen) "Green"
            if ($Apply) {
                $bak = New-BackupPath "conflits" $item.Target
                Ensure-Backup
                [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($bak))
                Move-File $item.Target $bak
                Add-Manifest "CONFLIT" $item.Target $bak
                Move-File $old.FullName $item.Target
                Add-Manifest "RENOMME" $old.FullName $item.Target
            }
            $Stat.Renamed++
            $Stat.Resolved++
        }
        elseif ($item.Type -eq "Ecarter") {
            Say ("ECARTE    {0} ({1} octets) <= {2} ({3} octets) : mis en sauvegarde" -f $oldRel, $item.OldLen, $newName, $item.TgtLen) "Green"
            if ($Apply) {
                $bak = New-BackupPath "conflits" $old.FullName
                Ensure-Backup
                [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($bak))
                Move-File $old.FullName $bak
                Add-Manifest "CONFLIT" $old.FullName $bak
            }
            $Stat.Resolved++
        }
        if ($Apply -and ($item.Type -ne "Ecarter")) {
            if (-not [System.IO.File]::Exists($item.Target)) { throw "controle : cible absente apres renommage" }
            if ([System.IO.File]::Exists($old.FullName)) { throw "controle : l'ancien fichier est toujours present" }
        }
    } catch {
        Say ("ERREUR    {0} : {1}" -f $old.FullName, $_.Exception.Message) "Red"
        $Stat.Errors++
    }
}

# ============================================================================
# DOSSIERS
# ============================================================================

if ([string]::IsNullOrWhiteSpace($Path)) { $Path = (Get-Location).Path }
if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    Write-Host ("Dossier introuvable : " + $Path) -ForegroundColor Red
    exit 1
}
$Path = (Resolve-Path -LiteralPath $Path).Path
if ($Path.Length -gt 3) { $Path = $Path.TrimEnd('\') }

if ([string]::IsNullOrWhiteSpace($LotsDir)) { $LotsDir = $Path }
if (-not (Test-Path -LiteralPath $LotsDir -PathType Container)) {
    Write-Host ("Dossier des lots introuvable : " + $LotsDir) -ForegroundColor Red
    exit 1
}
$LotsDir = (Resolve-Path -LiteralPath $LotsDir).Path
if ($LotsDir.Length -gt 3) { $LotsDir = $LotsDir.TrimEnd('\') }

$backupDir    = Join-Path $Path ("_backup_rename_" + $stamp)
$manifestFile = Join-Path $backupDir "manifest.txt"

$headColor = "Cyan"
if ($Apply) { $headColor = "Yellow" }
Say ("_renamer_mandelkraft " + $ScriptVersion + " | mode " + $modeLabel) $headColor
Say ("Dossier : " + $Path)
Say ("Lots    : " + $LotsDir)
if ($NoRecurse) { Say "Scan    : dossier seul (sans sous-dossiers)" } else { Say "Scan    : avec sous-dossiers" }
if (-not $Apply) { Say "Aucun fichier ne sera ecrit (ajoute -Apply pour appliquer)." "Cyan" }
Say ""

# ============================================================================
# ANNULATION  (-Annuler <dossier de sauvegarde ou manifest.txt>)
# ============================================================================

if (-not [string]::IsNullOrWhiteSpace($Annuler)) {
    $man = $Annuler
    if (-not [System.IO.Path]::IsPathRooted($man)) {
        $try1 = Join-Path $Path $man
        if (Test-Path -LiteralPath $try1) { $man = $try1 }
    }
    if (Test-Path -LiteralPath $man -PathType Container) { $man = Join-Path $man "manifest.txt" }
    if (-not (Test-Path -LiteralPath $man -PathType Leaf)) {
        Say ("Manifeste introuvable : " + $man) "Red"
        Finish 1
    }
    Say ("ANNULATION d'apres : " + $man) "Yellow"
    $lines = [System.IO.File]::ReadAllLines($man)
    [array]::Reverse($lines)
    $nUndo = 0
    $nWarn = 0
    foreach ($ln in $lines) {
        if ([string]::IsNullOrWhiteSpace($ln) -or $ln.StartsWith("#")) { continue }
        $parts = $ln.Split([char]'|')
        if ($parts.Count -lt 3) { continue }
        $act = $parts[0]
        $one = $parts[1]
        $two = $parts[2]
        try {
            if ($act -eq "RENOMME") {
                if ([System.IO.File]::Exists($two) -and (-not [System.IO.File]::Exists($one))) {
                    Say ("ANNULE    renommage : {0} -> {1}" -f $two, $one) "Green"
                    if ($Apply) { Move-File $two $one }
                    $nUndo++
                } else {
                    Say ("IGNORE    renommage : etat inattendu pour {0}" -f $one) "Yellow"
                    $nWarn++
                }
            }
            elseif ($act -eq "CONFLIT") {
                if ([System.IO.File]::Exists($two) -and (-not [System.IO.File]::Exists($one))) {
                    Say ("ANNULE    conflit : retour de {0}" -f $one) "Green"
                    if ($Apply) { Move-File $two $one }
                    $nUndo++
                } else {
                    Say ("IGNORE    conflit : etat inattendu pour {0}" -f $one) "Yellow"
                    $nWarn++
                }
            }
            elseif ($act -eq "CONTENU") {
                if ([System.IO.File]::Exists($two) -and [System.IO.File]::Exists($one)) {
                    Say ("ANNULE    contenu : {0}" -f $one) "Green"
                    if ($Apply) {
                        Clear-RO $one
                        [System.IO.File]::Copy($two, $one, $true)
                    }
                    $nUndo++
                } else {
                    Say ("IGNORE    contenu : fichier ou sauvegarde absent pour {0}" -f $one) "Yellow"
                    $nWarn++
                }
            }
        } catch {
            Say ("ERREUR    {0} : {1}" -f $one, $_.Exception.Message) "Red"
            $nWarn++
        }
    }
    $verbeUndo = "prevues"
    if ($Apply) { $verbeUndo = "effectuees" }
    Say ""
    Say ("Annulations {0} : {1} | Ignorees ou en erreur : {2}" -f $verbeUndo, $nUndo, $nWarn)
    if ($nWarn -gt 0) { Finish 1 }
    Finish 0
}

# ============================================================================
# EXPRESSIONS REGULIERES
# ============================================================================

$ro = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::CultureInvariant -bor [System.Text.RegularExpressions.RegexOptions]::Compiled

# jeton entier build_<nom> : pas de lettre, chiffre, _ ou $ juste avant (evite rebuild_x, $build_x)
$lead   = '(?<![A-Za-z0-9_$])build_([A-Za-z0-9_]+)'
$endExt = '(?=\.ps1(?![A-Za-z0-9_]))'

$tokPattern = $lead
if ($OnlyPs1) { $tokPattern = $lead + '(?=\.ps1(?![A-Za-z0-9_])|\]|/END\])' }

$rxTok      = New-Object System.Text.RegularExpressions.Regex -ArgumentList @($tokPattern, $ro)
$rxRef      = New-Object System.Text.RegularExpressions.Regex -ArgumentList @(($lead + $endExt), $ro)
$rxStart    = New-Object System.Text.RegularExpressions.Regex -ArgumentList @('\[START/(build_[A-Za-z0-9_]+\.ps1)\]', $ro)
$rxMarkBare = New-Object System.Text.RegularExpressions.Regex -ArgumentList @('\[(?:START/)?build_([A-Za-z0-9_]+)(?:/END)?\]', $ro)

# ============================================================================
# 1. INVENTAIRE
# ============================================================================

$buildFiles = @(Get-FileList $Path '^build_.+\.ps1$')
$lotFiles   = @()
if (-not $NoLots) {
    $lotFiles = @(Get-FileList $Path '^projet_mandelkraft(_part_[0-9]+|_lot_.+)?\.txt$')
    if ($LotsDir -ine $Path) {
        $lotFiles = @($lotFiles) + @(Get-FileList $LotsDir '^projet_mandelkraft(_part_[0-9]+|_lot_.+)?\.txt$')
    }
    $lotFiles = @($lotFiles | Sort-Object FullName -Unique)
}

Say ("Trouves : {0} fichier(s) build_*.ps1 | {1} compacte(s) projet_mandelkraft*.txt" -f $buildFiles.Count, $lotFiles.Count)
if (($buildFiles.Count -eq 0) -and ($lotFiles.Count -gt 0)) {
    Say "Aucun build_*.ps1 : seuls les lots seront traites." "Cyan"
}
if (($buildFiles.Count -eq 0) -and ($lotFiles.Count -eq 0)) {
    Say "Rien a traiter dans ce dossier." "Yellow"
    Finish 0
}

$stDisk    = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$stLot     = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$stRef     = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$lotBlocks = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

foreach ($f in $buildFiles) {
    $stem = $f.Name.Substring(6, $f.Name.Length - 10)
    if (Test-Skip $stem) {
        $Stat.AlreadyOk++
        SayD ("deja ok   {0}" -f (Get-Rel $f.FullName)) "DarkGray"
        continue
    }
    [void]$stDisk.Add($stem)
    if ($stem -notmatch '^[A-Za-z0-9_]+$') {
        Say ("ATYPIQUE  {0} : caracteres speciaux, les references a ce nom dans les textes ne seront pas corrigees" -f (Get-Rel $f.FullName)) "Yellow"
    }
}

# lecture des textes pour relever marqueurs de blocs et references
$scanTotal = $lotFiles.Count
if (-not $NoRefs) { $scanTotal = $scanTotal + $buildFiles.Count }
$scanDone = 0
if (-not $NoRefs) {
    foreach ($f in $buildFiles) {
        $scanDone++
        Show-Progress "Inventaire des noms" $scanDone $scanTotal
        try {
            $info = Read-Txt $f.FullName
            Scan-Names $info.Text $false
        } catch {
            Say ("ERREUR    {0} : {1}" -f $f.FullName, $_.Exception.Message) "Red"
            $Stat.Errors++
        }
    }
}
foreach ($f in $lotFiles) {
    $scanDone++
    Show-Progress "Inventaire des noms" $scanDone $scanTotal
    try {
        $info = Read-Txt $f.FullName
        Scan-Names $info.Text $true
        SayD ("lot       {0}" -f (Get-Rel $f.FullName)) "DarkGray"
    } catch {
        Say ("ERREUR    {0} : {1}" -f $f.FullName, $_.Exception.Message) "Red"
        $Stat.Errors++
    }
}
Hide-Progress "Inventaire des noms"

$all = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$all.UnionWith($stDisk)
$all.UnionWith($stLot)
$all.UnionWith($stRef)

$refOnly = New-Object System.Collections.Generic.List[string]
foreach ($nm in $stRef) {
    if ((-not $stDisk.Contains($nm)) -and (-not $stLot.Contains($nm))) { $refOnly.Add($nm) }
}

Say ("Anciens noms detectes : {0} (disque {1}, blocs de lots {2}, references seules {3})" -f $all.Count, $stDisk.Count, $stLot.Count, $refOnly.Count)
if ($refOnly.Count -gt 0) {
    $show = (@($refOnly | Sort-Object | Select-Object -First 20)) -join ", "
    $more = ""
    if ($refOnly.Count -gt 20) { $more = " ..." }
    Say ("REFERENCES SEULES : {0}{1}" -f $show, $more) "Yellow"
    Say "   (ni fichier ni bloc de lot : corriges quand meme, -NoRefs pour les ignorer)" "Yellow"
}

# ============================================================================
# CONFLITS ET PLAN
# ============================================================================

$blocked = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$losers  = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$plan    = New-Object System.Collections.Generic.List[object]

# conflit dans les lots : build_x.ps1 ET build_mandelkraft_x.ps1 ont chacun un bloc
foreach ($nm in $all) {
    if ($lotBlocks.Contains("build_" + $nm + ".ps1") -and $lotBlocks.Contains($prefixNew + $nm + ".ps1")) {
        [void]$blocked.Add($nm)
        Say ("CONFLIT   lots : build_{0}.ps1 et {1}{0}.ps1 ont chacun un bloc, nom ignore" -f $nm, $prefixNew) "Yellow"
    }
}

# conflit sur disque : meme dossier, ancien et nouveau nom presents
if (-not $NoRename) {
    if ($Conflit -eq "Ignorer") {
        foreach ($f in $buildFiles) {
            $stem = $f.Name.Substring(6, $f.Name.Length - 10)
            if (Test-Skip $stem) { continue }
            $tgt = Join-Path $f.DirectoryName ($prefixNew + $stem + ".ps1")
            if ([System.IO.File]::Exists($tgt)) {
                [void]$blocked.Add($stem)
                Say ("CONFLIT   {0} : {1}{2}.ps1 existe deja, nom ignore (-Conflit PlusGros pour trancher)" -f (Get-Rel $f.FullName), $prefixNew, $stem) "Yellow"
            }
        }
    }
    foreach ($f in $buildFiles) {
        $stem = $f.Name.Substring(6, $f.Name.Length - 10)
        if (Test-Skip $stem) { continue }
        if ($blocked.Contains($stem)) { continue }
        $tgt = Join-Path $f.DirectoryName ($prefixNew + $stem + ".ps1")
        if ([System.IO.File]::Exists($tgt)) {
            $tgtLen = (New-Object System.IO.FileInfo($tgt)).Length
            if ($f.Length -gt $tgtLen) {
                $plan.Add(@{ Type = "Remplacer"; Old = $f; Target = $tgt; OldLen = $f.Length; TgtLen = $tgtLen })
                [void]$losers.Add($tgt)
            } else {
                $plan.Add(@{ Type = "Ecarter"; Old = $f; Target = $tgt; OldLen = $f.Length; TgtLen = $tgtLen })
                [void]$losers.Add($f.FullName)
            }
        } else {
            $plan.Add(@{ Type = "Renommer"; Old = $f; Target = $tgt; OldLen = $f.Length; TgtLen = 0 })
        }
    }
}

# noms dont on remplace les occurrences
$active = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($nm in $all) {
    if (-not $blocked.Contains($nm)) { [void]$active.Add($nm) }
}

if ($Detail) {
    Say "--- anciens noms (D=disque L=bloc de lot R=reference) ---"
    foreach ($nm in ($all | Sort-Object)) {
        $flags = ""
        if ($stDisk.Contains($nm)) { $flags += "D" } else { $flags += "-" }
        if ($stLot.Contains($nm))  { $flags += "L" } else { $flags += "-" }
        if ($stRef.Contains($nm))  { $flags += "R" } else { $flags += "-" }
        $state = "actif"
        if ($blocked.Contains($nm)) { $state = "bloque" }
        Say ("  {0}  {1,-7} {2}" -f $flags, $state, $nm)
    }
}
Say ("Noms actifs : {0} | bloques par un conflit : {1}" -f $active.Count, $blocked.Count)
Say ""

# ============================================================================
# 2. CONTENU
# ============================================================================

if ((-not $NoContent) -and ($active.Count -gt 0)) {
    $contentTotal = $buildFiles.Count + $lotFiles.Count
    $contentDone  = 0
    foreach ($f in $buildFiles) {
        $contentDone++
        Show-Progress "Correction des contenus" $contentDone $contentTotal
        if ($losers.Contains($f.FullName)) { continue }
        Fix-File $f $false
    }
    foreach ($f in $lotFiles) {
        $contentDone++
        Show-Progress "Correction des contenus" $contentDone $contentTotal
        Fix-File $f $true
    }
    Hide-Progress "Correction des contenus"
    Say ""
}

# ============================================================================
# 3. FICHIERS
# ============================================================================

if (-not $NoRename) {
    foreach ($item in $plan) { Invoke-Plan $item }
    Say ""
}

# ============================================================================
# RESUME
# ============================================================================

$verbe = "prevus"
if ($Apply) { $verbe = "effectues" }
Say ("=== RESUME ({0}) ===" -f $modeLabel) "Cyan"
Say ("Fichiers build_*.ps1 : {0} trouves, dont {1} deja en build_mandelkraft_" -f $buildFiles.Count, $Stat.AlreadyOk)
Say ("Renommages {0} : {1} | conflits tranches : {2}" -f $verbe, $Stat.Renamed, $Stat.Resolved)
Say ("Contenus corriges ({0}) : {1} fichier(s) .ps1 + {2} lot(s) | {3} occurrence(s) dont {4} avec .ps1 et {5} noms nus" -f $verbe, $Stat.Fixed, $Stat.FixedLots, ($Stat.OccExt + $Stat.OccBare), $Stat.OccExt, $Stat.OccBare)
Say ("Erreurs : {0}" -f $Stat.Errors)
if ($Apply -and $Stat.BackupReady) {
    Say ("Sauvegardes et manifeste : " + $backupDir)
    Say ('Pour annuler : .\_renamer_mandelkraft.ps1 -Annuler "' + $backupDir + '" -Apply')
}
if (-not $Apply) {
    Say "Simulation terminee : rien n'a ete modifie. Relance avec -Apply pour appliquer." "Cyan"
}

if ($Stat.Errors -gt 0) { Finish 1 }
Finish 0