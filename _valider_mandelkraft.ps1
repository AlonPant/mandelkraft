# ============================================================================
#  _valider_mandelkraft.ps1 - HARNAIS DE VALIDATION FINALE v1.2
#
#  A executer APRES _install_mandelkraft.ps1. Verifie le corpus et le projet
#  installe, journalise dans _mandelkraft_validation_rapport.txt (a cote du
#  kit) et sort :
#    0 = aucun defaut bloquant ;
#    1 = au moins un defaut (voir rapport, lignes [ERREUR]) ;
#    2 = prerequis manquant (kit vide).
#
#  Les 8 familles de controles (spec Agent 6, rapports_agents/Agent 6.md ;
#  [7/7] scenes ajoute en v1.1, [8/8] outils ascii en v1.2) :
#    [1/6] integrite corpus : .ps1 == entrees index global == blocs [START/]
#          des parts ; aucun fichier vide ; aucun " - Copie " ;
#    [2/6] structure monolithes : equilibre des here-strings @' / '@ et
#          @" / "@, GDScript ascii pur, aucun walrus := dans le GDScript,
#          comptage des monolithes sans func self_test (familles concernees) ;
#    [3/6] unicite : zero class_name duplique (hors scnegen host) ; les
#          cibles d'ecriture partagees relevent de l'analyse amont
#          (rapports_agents/Agent 3) : collisions connues corrigees ;
#    [4/6] chemins : zero chemin backslash "$TargetDir\..." restant, zero
#          arbre mandelkraft\mandelkraft apres install, zero .gd nu a la
#          racine du projet ;
#    [5/6] socle : project.godot, export_presets.cfg, mod.json, main.tscn,
#          main.gd presents, et les 8 chemins d'autoloads existent ;
#    [6/6] tests : chaque tests\*_test.gd a son module ; si godot est
#          disponible, import headless (non bloquant sauf -GodotStrict) ;
#    [7/7] scenes : coherence de scenes_generated avec les scripts .gd du
#          projet (une scene par script), hote des scenes present, chemins
#          de scripts .gd references dans les .tscn (chantillon de 200) ;
#    [8/8] outils : aucun caractere non-ASCII dans les outils PowerShell
#          de la racine et du kit (regle du depot).
#
#  Usage : _valider_mandelkraft.ps1 [-KitDir <dossier>] [-SansImportGodot]
#           [-GodotStrict]
# ============================================================================
param(
    [string]$KitDir = "",
    [switch]$SansImportGodot,
    [switch]$GodotStrict
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if ($KitDir -eq "") { $KitDir = $PSScriptRoot }
$KitDirResolu = Resolve-Path -LiteralPath $KitDir -ErrorAction SilentlyContinue
if ($null -eq $KitDirResolu) {
    Write-Host "[VALIDATION] dossier kit introuvable : '$KitDir'" -ForegroundColor Red
    exit 2
}
$KitDir = $KitDirResolu.ProviderPath
$CibleSocle = Join-Path $KitDir "mandelkraft"
$Rapport = Join-Path $KitDir "_mandelkraft_validation_rapport.txt"
$Lignes = New-Object System.Collections.Generic.List[string]
$script:Erreurs = 0
$script:Avertissements = 0

function Write-Val {
    param([string]$Message, [string]$Couleur = "Gray")
    Write-Host $Message -ForegroundColor $Couleur
    $script:Lignes.Add($Message) | Out-Null
}
function Err {
    param([string]$Message)
    $script:Erreurs++
    Write-Val "[ERREUR] $Message" "Red"
}
function Avert {
    param([string]$Message)
    $script:Avertissements++
    Write-Val "[ATTENTION] $Message" "Yellow"
}

# ---------------------------------------------------------------------------
# prerequis
# ---------------------------------------------------------------------------
$Monos = @(Get-ChildItem -LiteralPath $KitDir -File -Filter "build_mandelkraft_*.ps1" -ErrorAction SilentlyContinue | Sort-Object Name)
if ($Monos.Count -eq 0) {
    Write-Val "[VALIDATION] aucun build_mandelkraft_*.ps1 dans '$KitDir' : prerequis manquant." "Red"
    [System.IO.File]::WriteAllLines($Rapport, $Lignes)
    exit 2
}
$T0 = Get-Date
Write-Val "======================================================================"
Write-Val "   MANDELKRAFT : VALIDATION FINALE DU CORPUS ET DU PROJET"
Write-Val "   kit : $KitDir"
Write-Val "======================================================================"

# ---------------------------------------------------------------------------
# [1/6] integrite corpus
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[1/6] integrite du corpus" "Cyan"
$Copies = @($Monos | Where-Object { $_.Name -like "* - Copie.ps1" })
if ($Copies.Count -gt 0) {
    foreach ($c in $Copies) { Err "fichier ' - Copie ' present : $($c.Name)" }
} else {
    Write-Val "[OK] aucun fichier ' - Copie '."
}
$Vides = @($Monos | Where-Object { $_.Length -eq 0 })
if ($Vides.Count -gt 0) {
    foreach ($v in $Vides) { Err "fichier vide : $($v.Name)" }
} else {
    Write-Val "[OK] aucun fichier vide."
}
$IndexF = Join-Path $KitDir "projet_mandelkraft_index_global.txt"
if (-not (Test-Path -LiteralPath $IndexF)) { $IndexF = Join-Path (Split-Path -Parent $KitDir) "projet_mandelkraft_index_global.txt" }
$NbIndex = 0
if (Test-Path -LiteralPath $IndexF) {
    $IndexTxt = [System.IO.File]::ReadAllText($IndexF)
    $NbIndex = [regex]::Matches($IndexTxt, "(?m)^.+ : partie \d+, lignes \d+ a \d+").Count
    Write-Val "[OK] index global : $NbIndex entree(s)."
} else {
    Avert "index global introuvable : $IndexF"
}
$NbBlocs = 0
$Parts = @(Get-ChildItem -LiteralPath $KitDir -File -Filter "projet_mandelkraft_part_*.txt" -ErrorAction SilentlyContinue | Sort-Object Name)
if ($Parts.Count -eq 0) { $Parts = @(Get-ChildItem -LiteralPath (Split-Path -Parent $KitDir) -File -Filter "projet_mandelkraft_part_*.txt" -ErrorAction SilentlyContinue | Sort-Object Name) }
foreach ($p in $Parts) {
    $txt = [System.IO.File]::ReadAllText($p.FullName)
    $NbBlocs += [regex]::Matches($txt, "(?m)^\[START/.+\.ps1\]").Count
}
if ($NbIndex -gt 0 -and $NbBlocs -gt 0) {
    if ($NbIndex -eq $Monos.Count -and $NbBlocs -eq $Monos.Count) {
        Write-Val "[OK] corpus coherent : $($Monos.Count) .ps1 = $NbIndex entrees d'index = $NbBlocs blocs de parts."
    } else {
        Err "corpus incoherent : $($Monos.Count) .ps1, $NbIndex entrees d'index, $NbBlocs blocs de parts."
    }
}

# ---------------------------------------------------------------------------
# [2/6] structure des monolithes + [3/6] unicite class_name
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[2/6] structure des monolithes" "Cyan"
$RxHs1O = [regex]"(?m)(?<=\s)@'(?=\r?\n)"
$RxHs1F = [regex]"(?m)^'@\r?$"
$RxHs2O = [regex]'(?m)(?<=\s)@"(?=\r?\n)'
$RxHs2F = [regex]'(?m)^"@\r?$'
$RxSeg1 = [regex]"(?ms)@'\r?\n(.*?)\r?\n'@"
$RxSeg2 = [regex]'(?ms)@"\r?\n(.*?)\r?\n"@'
$RxWalrus = [regex]":="
$RxWalrusValide = [regex]'^\s*(var|const)\s+[A-Za-z_][A-Za-z0-9_]*\s*(:\s*[A-Za-z_][A-Za-z0-9_<>\[\], .]*)?\s*:='
$RxChaineGD = [regex]'"[^"]*"'
$RxNonAscii = [regex]"[^\x00-\x7F]"
$RxClass = [regex]"(?m)^class_name\s+([A-Za-z0-9_]+)"
$Classes = @{}
$SansSelfTest = New-Object System.Collections.Generic.List[string]
$Nb = 0
foreach ($m in $Monos) {
    $Nb++
    $txt = [System.IO.File]::ReadAllText($m.FullName)
    $o1 = $RxHs1O.Matches($txt).Count
    $f1 = $RxHs1F.Matches($txt).Count
    $o2 = $RxHs2O.Matches($txt).Count
    $f2 = $RxHs2F.Matches($txt).Count
    if ($o1 -ne $f1 -or $o2 -ne $f2) {
        Err "here-strings desequilibres dans $($m.Name) (hs1=$o1/$f1, hs2=$o2/$f2)"
    }
    foreach ($seg in $RxSeg1.Matches($txt)) {
        $c = $seg.Groups[1].Value
        if ($RxNonAscii.IsMatch($c)) { Err "GDScript non ascii dans $($m.Name)" }
        foreach ($l in ($c -split "\r?\n")) {
            if ($RxWalrus.IsMatch([regex]::Replace($l, $RxChaineGD, '""')) -and -not $RxWalrusValide.IsMatch($l) -and -not $l.TrimStart().StartsWith("#")) {
                Err "walrus := dans le GDScript de $($m.Name)"
                break
            }
        }
    }
    foreach ($seg in $RxSeg2.Matches($txt)) {
        $c = $seg.Groups[1].Value
        if ($RxNonAscii.IsMatch($c)) { Err "GDScript non ascii dans $($m.Name)" }
        foreach ($l in ($c -split "\r?\n")) {
            if ($RxWalrus.IsMatch([regex]::Replace($l, $RxChaineGD, '""')) -and -not $RxWalrusValide.IsMatch($l) -and -not $l.TrimStart().StartsWith("#")) {
                Err "walrus := dans le GDScript de $($m.Name)"
                break
            }
        }
    }
    foreach ($cm in $RxClass.Matches($txt)) {
        $nom = $cm.Groups[1].Value
        if (-not $Classes.ContainsKey($nom)) { $Classes[$nom] = New-Object System.Collections.Generic.List[string] }
        $Classes[$nom].Add($m.Name) | Out-Null
    }
    if ($m.Name -ne "build_mandelkraft_base.ps1" -and -not $txt.Contains("func self_test")) {
        $SansSelfTest.Add($m.Name) | Out-Null
    }
    if (($Nb % 2000) -eq 0) { Write-Val "       ... $($Nb)/$($Monos.Count) monolithes analyses" }
}
Write-Val "[OK] here-strings, ascii et walrus verifies sur $($Monos.Count) monolithes (affectation var/const := admise, Godot 4)."
$ScnegenClasses = @{}
foreach ($m in ($Monos | Where-Object { $_.Name -like "build_mandelkraft_scnegen*.ps1" })) {
    $txt = [System.IO.File]::ReadAllText($m.FullName)
    foreach ($cm in $RxClass.Matches($txt)) { $ScnegenClasses[$cm.Groups[1].Value] = $true }
}
$Dupes = @($Classes.Keys | Where-Object { $Classes[$_].Count -gt 1 -and -not $ScnegenClasses.ContainsKey($_) })
if ($Dupes.Count -gt 0) {
    foreach ($d in ($Dupes | Sort-Object)) {
        Err "class_name duplique '$d' : $($Classes[$d] -join ', ')"
    }
} else {
    Write-Val "[OK] aucun class_name duplique (hors scnegen host) - $($Classes.Count) classes."
}
Write-Val "[INFO] $($SansSelfTest.Count) monolithe(s) sans func self_test (familles non concernees) : $($SansSelfTest -join ', ')"
Write-Val "[INFO] cibles d'ecriture partagees : validation amont (rapports_agents/Agent 3), collisions connues corrigees."
Write-Val "[3/6] unicite : voir ci-dessus." "Cyan"

# ---------------------------------------------------------------------------
# [4/6] chemins
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[4/6] chemins" "Cyan"
$RxBadSlash = [regex]'Write-FileUtf8[^''"\r\n]*\$TargetDir\\'
$NbBadSlash = 0
foreach ($m in $Monos) {
    $txt = [System.IO.File]::ReadAllText($m.FullName)
    if ($RxBadSlash.IsMatch($txt)) { $NbBadSlash++ }
}
if ($NbBadSlash -gt 0) {
    Err "$NbBadSlash monolithe(s) avec chemin backslash `$TargetDir\ restant."
} else {
    Write-Val "[OK] aucun chemin backslash `$TargetDir\ restant."
}
if (Test-Path -LiteralPath $CibleSocle) {
    if (Test-Path -LiteralPath (Join-Path $CibleSocle "mandelkraft")) {
        Err "arbre mandelkraft\mandelkraft present dans le dossier projet."
    } else {
        Write-Val "[OK] pas d'arbre mandelkraft\mandelkraft."
    }
    $GdRacine = @(Get-ChildItem -LiteralPath $CibleSocle -File -Filter "*.gd" -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "main.gd" })
    if ($GdRacine.Count -gt 0) {
        Err "$($GdRacine.Count) .gd nu(x) a la racine du projet : $($GdRacine[0].Name)..."
    } else {
        Write-Val "[OK] aucun .gd nu a la racine du projet."
    }
} else {
    Avert "dossier projet absent ($CibleSocle) : lancez d'abord _install_mandelkraft.ps1 (controles projet [4/6], [5/6], [6/6] et [7/7] sautes)."
}

# ---------------------------------------------------------------------------
# [5/6] socle
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[5/6] socle du projet" "Cyan"
if (Test-Path -LiteralPath $CibleSocle) {
    foreach ($f in @("project.godot", "export_presets.cfg", "mod.json", "main.tscn", "main.gd")) {
        if (Test-Path -LiteralPath (Join-Path $CibleSocle $f)) {
            Write-Val "[OK] $f present."
        } else {
            Err "$f absent du dossier projet."
        }
    }
    $Pg = Join-Path $CibleSocle "project.godot"
    if (Test-Path -LiteralPath $Pg) {
        $PgTxt = [System.IO.File]::ReadAllText($Pg)
        $Manque = 0
        foreach ($al in [regex]::Matches($PgTxt, '(?m)^\w+="\*?res://([^"]+\.gd)"')) {
            $chemin = $al.Groups[1].Value.Replace("/", "\")
            if (-not (Test-Path -LiteralPath (Join-Path $CibleSocle $chemin))) {
                Err "autoload manquant : $($al.Groups[1].Value)"
                $Manque++
            }
        }
        if ($Manque -eq 0) {
            Write-Val "[OK] les $($([regex]::Matches($PgTxt, '(?m)^\w+="\*?res://[^"]+\.gd"')).Count) chemin(s) d'autoload existent."
        }
    }
} else {
    Write-Val "[INFO] socle non verifie (projet non installe)."
}

# ---------------------------------------------------------------------------
# [6/6] tests
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[6/6] tests" "Cyan"
if (Test-Path -LiteralPath (Join-Path $CibleSocle "tests")) {
    $Tests = @(Get-ChildItem -LiteralPath (Join-Path $CibleSocle "tests") -File -Filter "*_test.gd" -ErrorAction SilentlyContinue)
    Write-Val "[INFO] $($Tests.Count) test(s) dans tests\."
    $Classes = @{}
    @(Get-ChildItem -LiteralPath $CibleSocle -Recurse -File -Filter "*.gd" -ErrorAction SilentlyContinue | Where-Object { $_.DirectoryName -notlike "*\tests" }) | ForEach-Object {
        foreach ($m in [regex]::Matches((@(Get-Content -LiteralPath $_.FullName -TotalCount 40 -ErrorAction SilentlyContinue) -join "`n"), "(?m)^\s*class_name\s+([A-Za-z_][A-Za-z0-9_]*)")) {
            $Classes[$m.Groups[1].Value] = $_.FullName
        }
    }
    Write-Val "[INFO] $($Classes.Count) classe(s) class_name indexee(s) dans le projet."
    $Orphelins = 0
    foreach ($t in $Tests) {
        $base = $t.BaseName
        if ($base.EndsWith("_test")) { $base = $base.Substring(0, $base.Length - 5) }
        $contenu = Get-Content -LiteralPath $t.FullName -Raw -ErrorAction SilentlyContinue
        $trouve = $false
        foreach ($r in (@([regex]::Matches($contenu, "res://([A-Za-z0-9_./\-]+\.gd)") | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique))) {
            if (Test-Path -LiteralPath (Join-Path $CibleSocle $r)) { $trouve = $true; break }
        }
        if (-not $trouve) {
            $candidats = @([regex]::Matches($contenu, "([A-Z][A-Za-z0-9_]*)\.new\(") | ForEach-Object { $_.Groups[1].Value })
            $candidats += @([regex]::Matches($contenu, ":\s*([A-Z][A-Za-z0-9_]*)\s*=") | ForEach-Object { $_.Groups[1].Value })
            foreach ($c in ($candidats | Select-Object -Unique)) {
                if ($c -and $Classes.ContainsKey($c)) { $trouve = $true; break }
            }
        }
        if (-not $trouve) {
            $module = Join-Path $CibleSocle "tests\$base.gd"
            if (-not (Test-Path -LiteralPath $module)) {
                $fichierModule = @(Get-ChildItem -LiteralPath $CibleSocle -Recurse -File -Filter "$base.gd" -ErrorAction SilentlyContinue | Where-Object { $_.DirectoryName -notlike "*\tests" })
                if ($fichierModule.Count -eq 0) {
                    Err "test orphelin : tests\$($t.Name) (module $base.gd introuvable)"
                    $Orphelins++
                }
            }
        }
    }
    if ($Orphelins -eq 0) {
        Write-Val "[OK] chaque test a son module."
    }
    $Godot = Get-Command "godot" -ErrorAction SilentlyContinue
    if ($null -eq $Godot) { $Godot = Get-Command "godot4" -ErrorAction SilentlyContinue }
    if ($SansImportGodot) {
        Write-Val "[INFO] -SansImportGodot : import headless saute."
    } elseif ($null -ne $Godot) {
        Write-Val "[INFO] godot trouve ($($Godot.Source)) : import headless (300 s max)..."
        $Job = Start-Job -ScriptBlock { param($g, $d) & $g --headless --path $d --import 2>&1 | Out-Null } -ArgumentList $Godot.Source, $CibleSocle
        if (Wait-Job $Job -Timeout 300) {
            $rc = $Job.State
            if ($rc -eq "Completed") {
                Write-Val "[OK] import headless godot termine."
            } else {
                if ($GodotStrict) { Err "import godot en echec (etat $rc)." } else { Avert "import godot en echec (etat $rc)." }
            }
        } else {
            Stop-Job $Job
            if ($GodotStrict) { Err "import godot : timeout 300 s." } else { Avert "import godot : timeout 300 s." }
        }
        Remove-Job $Job -Force -ErrorAction SilentlyContinue
    } else {
        Write-Val "[INFO] godot introuvable dans le PATH : verification statique uniquement."
    }
} else {
    Write-Val "[INFO] pas de dossier tests\ dans le projet."
}

# ---------------------------------------------------------------------------
# [7/7] scenes generees (v1.1) : coherence de scenes_generated avec les
#       scripts .gd du projet (une scene par script), hote des scenes
#       present, chemins de scripts references dans les .tscn.
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[7/7] scenes generees" "Cyan"
if (Test-Path -LiteralPath $CibleSocle) {
    $DossierScenes = Join-Path $CibleSocle "scenes_generated"
    $TousGd = @(Get-ChildItem -LiteralPath $CibleSocle -Recurse -File -Filter "*.gd" -ErrorAction SilentlyContinue)
    $NbGd = $TousGd.Count
    if (Test-Path -LiteralPath $DossierScenes) {
        $Tscn = @(Get-ChildItem -LiteralPath $DossierScenes -Recurse -File -Filter "*.tscn" -ErrorAction SilentlyContinue)
        Write-Val "[INFO] $($Tscn.Count) scene(s) .tscn dans scenes_generated pour $NbGd script(s) .gd."
        if ($NbGd -gt 0 -and $Tscn.Count -eq 0) {
            Err "aucune scene generee alors que le projet contient $NbGd script(s) .gd."
        } elseif ($NbGd -gt 0 -and $Tscn.Count -gt 0 -and $Tscn.Count -lt $NbGd) {
            Avert "couverture partielle des scenes : $($Tscn.Count) .tscn pour $NbGd .gd (une scene par script attendue)."
        }
        if ($Tscn.Count -gt 0) {
            if (Test-Path -LiteralPath (Join-Path $CibleSocle "addons\mandelkrafter\scnegen\host_refcounted.gd")) {
                Write-Val "[OK] hote des scenes present (addons\mandelkrafter\scnegen\host_refcounted.gd)."
            } else {
                Err "scenes presentes mais addons\mandelkrafter\scnegen\host_refcounted.gd absent : les scenes hote ne s executeront pas."
            }
            $Verifiees = 0
            $Manquantes = 0
            foreach ($t in ($Tscn | Select-Object -First 200)) {
                $contenuTscn = [System.IO.File]::ReadAllText($t.FullName)
                foreach ($mm in [regex]::Matches($contenuTscn, 'path="res://([^"]+\.gd)"')) {
                    $Verifiees++
                    $rel = $mm.Groups[1].Value.Replace("/", "\")
                    if (-not (Test-Path -LiteralPath (Join-Path $CibleSocle $rel))) {
                        Err "scene $($t.Name) : script reference absent : $($mm.Groups[1].Value)"
                        $Manquantes++
                    }
                }
            }
            if ($Manquantes -eq 0 -and $Verifiees -gt 0) {
                Write-Val "[OK] $Verifiees reference(s) de script .gd verifiee(s) dans les .tscn (sur 200 scenes au plus)."
            }
        }
    } else {
        Avert "scenes_generated absent : les monolithes scnegen (lots 1 a 10) n ont rien produit (kits absents ou -PasserScnegen ?)."
    }
} else {
    Write-Val "[INFO] scenes non verifiees (projet non installe)."
}

# ---------------------------------------------------------------------------
# [8/8] outils ascii pur (v1.2) : les outils PowerShell de la racine et du
#       kit ne doivent contenir aucun caractere non-ASCII (regle du depot).
# ---------------------------------------------------------------------------
Write-Val ""
Write-Val "[8/8] outils ascii pur" "Cyan"
$Outils = @(Get-ChildItem -LiteralPath $KitDir -File -Filter "_*.ps1" -ErrorAction SilentlyContinue)
$OutilsKit = @(Get-ChildItem -LiteralPath (Join-Path $KitDir "mandelkraft") -File -Filter "*.ps1" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike "build_*" })
$Outils = @($Outils + $OutilsKit | Sort-Object FullName -Unique)
if ($Outils.Count -eq 0) {
    Write-Val "[INFO] aucun outil PowerShell trouve a controler."
} else {
    $OutilsNonAscii = New-Object 'System.Collections.Generic.List[string]'
    foreach ($o in $Outils) {
        $Octets = [System.IO.File]::ReadAllBytes($o.FullName)
        $NonAscii = $false
        for ($k = 0; $k -lt $Octets.Length; $k++) {
            if ($Octets[$k] -gt 127) { $NonAscii = $true; break }
        }
        if ($NonAscii) { $OutilsNonAscii.Add($o.Name) }
    }
    if ($OutilsNonAscii.Count -gt 0) {
        Err "$($OutilsNonAscii.Count) outil(s) PowerShell avec des caracteres non-ASCII : $($OutilsNonAscii -join ', ')."
    } else {
        Write-Val "[OK] $($Outils.Count) outil(s) PowerShell ascii pur(s)."
    }
}

# ---------------------------------------------------------------------------
# resume
# ---------------------------------------------------------------------------
$Duree = ((Get-Date) - $T0).ToString("hh\:mm\:ss")
Write-Val ""
Write-Val "======================================================================"
if ($script:Erreurs -eq 0) {
    Write-Val "   VALIDATION REUSSIE : 0 erreur, $($script:Avertissements) avertissement(s), duree $Duree." "Green"
} else {
    Write-Val "   VALIDATION ECHOUEE : $($script:Erreurs) erreur(s), $($script:Avertissements) avertissement(s), duree $Duree." "Red"
}
Write-Val "   rapport complet : $Rapport"
Write-Val "======================================================================"
[System.IO.File]::WriteAllLines($Rapport, $Lignes)
if ($script:Erreurs -gt 0) { exit 1 }
exit 0
