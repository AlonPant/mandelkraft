<#
 Diagnostic-Mandelkraft.ps1 - diagnostic approfondi du projet Mandelkraft

 Produit un rapport structure, fait pour etre lu par une IA :
   - DIAGNOSTIC_A_ENVOYER.txt : a me transmettre (un seul fichier, taille plafonnee)
   - findings.csv             : tous les constats (une ligne par constat)
   - RAPPORT.md               : meme synthese, lisible
 Rien n'est modifie dans vos dossiers. Seules exceptions : un dossier temporaire
 _diag_tmp (dans le projet, supprime a la fin) pour le test dynamique, et des
 dossiers temporaires du systeme pour l'execution isolee des monolithes en echec.

 Sections (option -Sections "env,ps,gdmono,projet,orphelins,godot,dynamique,echecs") :
   env        machine, PowerShell, Godot, Ollama, ports, droits, chemins longs
   ps         chaque monolithe .ps1 : analyseur PowerShell officiel + 10 regles
   gdmono     GDScript EXTRAIT des monolithes (ce que le generateur produira)
   projet     projet Godot genere : project.godot, autoloads, presets, GDScript installe
   orphelins  scripts et fonctions jamais references ; monolithes en trop ou manquants
   godot      import Godot headless + demarrage, erreurs groupees par type
   dynamique  charge chaque script GDScript, appelle self_test() (avec -TestDynamique)
   echecs     execute en isolation quelques monolithes en echec pour capturer leur
              VRAI message d'erreur (avec -JournalInstall et -ExecuterEchecs N)

 Exemple complet :
  powershell -NoProfile -ExecutionPolicy Bypass -File .\Diagnostic-Mandelkraft.ps1 `
    -Monolithes "C:\...\mandelkraft_monolithes" -Projet "C:\...\mandelkraft" `
    -Godot "C:\...\godot.exe" -JournalInstall "C:\...\_install_mandelkraft_log.txt" `
    -ExecuterEchecs 30 -TestDynamique -Sortie "C:\...\diagnostic"
 Chaque section est isolee : si l'une echoue, les autres continuent et l'erreur est
 consignee dans le rapport. NON EXECUTE par l'auteur : en cas d'erreur, copier la sortie.
#>
param(
    [string]$Monolithes = '',
    [string]$Projet = '',
    [string]$Godot = '',
    [string]$JournalInstall = '',
    [string]$JournalGodot = '',
    [string]$Sortie = '.\diagnostic',
    [string[]]$Sections = @(),
    [switch]$TestDynamique,
    [int]$ExecuterEchecs = 0,
    [int]$MaxEchantillons = 3,
    [int]$DelaiGodotSec = 900,
    [int]$TailleLot = 100,
    [int]$DelaiLotSec = 180
)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$debutGlobal = Get-Date
$Sections = @($Sections | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ -ne '' })
function Actif([string]$n) { return (($Sections.Count -eq 0) -or ($Sections -contains $n)) }
function Chemin-Existant([string]$p, [string]$nom) {
    if ($p -eq '') { return '' }
    if (-not (Test-Path -LiteralPath $p)) { throw ($nom + ' introuvable : ' + $p) }
    return (Resolve-Path -LiteralPath $p).Path
}
$Monolithes = Chemin-Existant $Monolithes 'dossier des monolithes'
$Projet = Chemin-Existant $Projet 'projet'
$Godot = Chemin-Existant $Godot 'godot'
$JournalInstall = Chemin-Existant $JournalInstall 'journal installateur'
$JournalGodot = Chemin-Existant $JournalGodot 'journal godot'
if (-not (Test-Path -LiteralPath $Sortie)) { New-Item -ItemType Directory -Force -Path $Sortie | Out-Null }
$Sortie = (Resolve-Path -LiteralPath $Sortie).Path

# ------------------------------------------------------------------ catalogue des regles
$cat = @{
 'E001' = @('majeur', 'Godot introuvable ou non executable')
 'E002' = @('majeur', 'Ollama ne repond pas sur 127.0.0.1:11434')
 'E003' = @('avertissement', 'Chemins longs Windows non actives alors que des chemins depassent 240 caracteres')
 'E004' = @('majeur', 'RAM libre inferieure a 1,5 Go')
 'E005' = @('majeur', 'Espace disque libre inferieur a 5 Go')
 'E006' = @('info', 'Port du projet deja occupe')
 'P001' = @('bloquant', 'Erreur de syntaxe PowerShell (analyseur officiel)')
 'P002' = @('majeur', 'Caracteres non ASCII dans le monolithe')
 'P003' = @('bloquant', 'Frontmatter YAML colle en tete du .ps1')
 'P004' = @('bloquant', 'Here-strings @'' / ''@ non apparies')
 'P005' = @('bloquant', 'D1 : gabarit socle v6.0 sans garde de fin de ligne finale (la verification exige un dernier octet 10)')
 'P006' = @('bloquant', 'D2 : Write-FileUtf8 ou $TargetDir utilise sans etre defini dans le monolithe')
 'P007' = @('majeur', 'Monolithe plus grand que 1 024 000 octets')
 'P008' = @('mineur', 'Aucun exit 1 : le monolithe ne signale pas ses echecs')
 'P009' = @('mineur', 'ErrorActionPreference absent')
 'P010' = @('avertissement', 'Set-Location sans SetCurrentDirectory (piege .NET du repertoire courant)')
 'G001' = @('majeur', 'GDScript : caracteres non ASCII')
 'G002' = @('majeur', 'GDScript : inference avec le walrus (interdit, y compris dans les chaines)')
 'G003' = @('majeur', 'GDScript : indentation par espaces (tabulations obligatoires)')
 'G004' = @('bloquant', 'GDScript : indentation mixte tabulations et espaces')
 'G005' = @('bloquant', 'GDScript : corps de bloc vide ou indentation perdue (Expected indented block)')
 'G006' = @('bloquant', 'GDScript : guillemets non apparies sur une ligne')
 'G007' = @('bloquant', 'GDScript : parentheses, crochets ou accolades desequilibres')
 'G008' = @('bloquant', 'GDScript : fonction declaree deux fois')
 'G009' = @('bloquant', 'GDScript : appel statique a une fonction non definie (garde has_method insuffisante)')
 'G010' = @('bloquant', 'GDScript : appel a une fonction privee _xxx() non definie dans le fichier')
 'G011' = @('bloquant', 'GDScript : membre ou constante utilise sans declaration')
 'G012' = @('bloquant', 'GDScript : arguments nommes (param=valeur) interdits par le projet et invalides')
 'G013' = @('majeur', 'GDScript : API inexistante ou deprecee en Godot 4.7')
 'G014' = @('majeur', 'GDScript : variable sans type (typage strict exige)')
 'G015' = @('majeur', 'GDScript : fonction sans type de retour')
 'G016' = @('majeur', 'GDScript : self_test() absent (convention des kits)')
 'G018' = @('bloquant', 'GDScript : mot-cle (pass, new, class, self) utilise comme nom de variable')
 'G019' = @('majeur', 'GDScript : lambda multi-lignes (interdit par le projet)')
 'G020' = @('majeur', 'GDScript : attente active (delay_msec, boucle infinie sans sortie)')
 'G021' = @('mineur', 'GDScript : localhost au lieu de 127.0.0.1')
 'G022' = @('info', 'GDScript : appel bloquant OS.execute')
 'G024' = @('avertissement', 'GDScript : constructeur String(valeur) (preferer str())')
 'R001' = @('bloquant', 'project.godot absent')
 'R002' = @('bloquant', 'Fichier d autoload ou scene principale absent')
 'R003' = @('majeur', 'project.godot : config/features ne verrouille pas 4.7')
 'R004' = @('majeur', 'project.godot : rendu different de gl_compatibility')
 'R005' = @('majeur', 'export_presets.cfg : preset sans options ou sans chemin de sortie')
 'R006' = @('majeur', 'mod.json absent ou JSON invalide')
 'R007' = @('bloquant', 'class_name declare dans plusieurs fichiers')
 'R008' = @('bloquant', 'class_name identique a un autoload')
 'R009' = @('majeur', 'Dossier attendu absent du projet')
 'R010' = @('info', 'Dossier .godot absent : lancer --import avant les tests')
 'R011' = @('avertissement', 'Chemin de fichier de plus de 240 caracteres')
 'O001' = @('mineur', 'Script jamais reference par un autre fichier non test')
 'O002' = @('mineur', 'Fonctions definies mais citees nulle part')
 'O003' = @('mineur', 'Monolithe present dans le dossier mais absent de la derniere serie')
 'O004' = @('majeur', 'Monolithe cite dans le journal mais absent du dossier')
 'I001' = @('bloquant', 'Monolithe en echec dans la derniere serie d installation')
 'I002' = @('info', 'Message reel capture en executant le monolithe en isolation')
 'L001' = @('bloquant', 'Godot : Parse Error racine')
 'L002' = @('majeur', 'Godot : SCRIPT ERROR')
 'L003' = @('bloquant', 'Godot : fichier introuvable')
 'L004' = @('bloquant', 'Godot : autoload non cree')
 'L005' = @('majeur', 'Godot : ERROR divers')
 'L006' = @('bloquant', 'Godot : delai depasse (processus coupe)')
 'T001' = @('bloquant', 'Test dynamique : script impossible a charger ou a parser')
 'T002' = @('majeur', 'Test dynamique : self_test() renvoie ok=false')
 'T003' = @('majeur', 'Test dynamique : script non instanciable')
 'T004' = @('bloquant', 'Test dynamique : blocage ou plantage de Godot')
 'T005' = @('mineur', 'Test dynamique : pas de self_test()')
 'T006' = @('majeur', 'Test dynamique : self_test() ne renvoie pas un Dictionary')
}
$script:findings = New-Object System.Collections.Generic.List[object]
function Ajouter([string]$section, [string]$regle, [string]$fichier, [int]$ligne, [string]$message, [string]$extrait = '', [string]$gravite = '') {
    if ($gravite -eq '') { if ($cat.ContainsKey($regle)) { $gravite = $cat[$regle][0] } else { $gravite = 'majeur' } }
    if ($extrait.Length -gt 160) { $extrait = $extrait.Substring(0, 160) }
    $script:findings.Add([pscustomobject]@{
        id = ($script:findings.Count + 1); section = $section; regle = $regle; gravite = $gravite
        fichier = $fichier; ligne = $ligne; message = $message; extrait = $extrait })
}
$statuts = New-Object System.Collections.Generic.List[object]
$ctx = @{ env = (New-Object System.Collections.Specialized.OrderedDictionary); classes = @{}; autoloads = @{}; vus = @{}; echecs = (New-Object System.Collections.Generic.List[string]); stats = @{} }
function Executer-Section([string]$nom, [string]$prerequis, [bool]$force, [scriptblock]$bloc) {
    if (-not $force -and -not (Actif $nom)) { return }
    if ($prerequis -ne '' -and $Sections.Count -eq 0) {
        $statuts.Add([pscustomobject]@{ section = $nom; etat = 'ignoree'; secondes = 0; detail = $prerequis })
        return
    }
    Write-Host ('=== section : ' + $nom)
    $t0 = Get-Date
    try {
        & $bloc
        $statuts.Add([pscustomobject]@{ section = $nom; etat = 'ok'; secondes = [int]((Get-Date) - $t0).TotalSeconds; detail = '' })
    } catch {
        $statuts.Add([pscustomobject]@{ section = $nom; etat = 'ERREUR'; secondes = [int]((Get-Date) - $t0).TotalSeconds; detail = ($_.Exception.Message + ' | ligne du script ' + $_.InvocationInfo.ScriptLineNumber) })
        Write-Host ('   ERREUR dans la section ' + $nom + ' : ' + $_.Exception.Message) -ForegroundColor Red
    }
}
function Lancer-Processus([string]$exe, [string]$arguments, [string]$base, [int]$delaiSec, [string]$dossier = '') {
    $o = $base + '.out.txt'; $e = $base + '.err.txt'
    if ($dossier -ne '') {
        $p = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory $dossier -NoNewWindow -PassThru -RedirectStandardOutput $o -RedirectStandardError $e
    } else {
        $p = Start-Process -FilePath $exe -ArgumentList $arguments -NoNewWindow -PassThru -RedirectStandardOutput $o -RedirectStandardError $e
    }
    if (-not $p.WaitForExit($delaiSec * 1000)) { try { $p.Kill() } catch { }; return -999 }
    return $p.ExitCode
}
function Lire-Sortie([string]$base) {
    $t = ''
    foreach ($s in @('.out.txt', '.err.txt')) {
        $f = $base + $s
        if (Test-Path -LiteralPath $f) { $t += [System.IO.File]::ReadAllText($f, $utf8) + "`n" }
    }
    return $t
}

# ------------------------------------------------------------------ outils d'analyse GDScript
$opt = [System.Text.RegularExpressions.RegexOptions]::Compiled
function Rx([string]$p) { return (New-Object System.Text.RegularExpressions.Regex($p, $opt)) }
$rxNonAscii = Rx '[^\x00-\x7F]'
$rxStr = Rx '"(?:[^"\\]|\\.)*"|''(?:[^''\\]|\\.)*'''
$rxCom = Rx '#.*$'
$rxBloc = Rx '^\s*(?:static\s+)?(?:func|if|elif|else|for|while|match|class)\b[^\r\n]*:\s*$'
$rxFunc = Rx '^\s*(?:static\s+)?func\s+(\w+)\s*\('
$rxFuncSansRet = Rx '^\s*(?:static\s+)?func\s+(?!_init\b)\w+\s*\(.*\)\s*:\s*$'
$rxStmt0 = Rx '^(if|elif|else|for|while|return|match|await|break|continue)\b'
$rxNamed = Rx '[,(]\s*[A-Za-z_]\w*\s*=(?!=)'
$rxVarSansType = Rx '^\s*(?:static\s+)?var\s+\w+\s*=(?!=)'
$rxMotCle = Rx '\b(?:var|const)\s+(?:pass|new|class|self)\b|[(,]\s*(?:pass|new|class|self)\s*[:,)=]'
$rxLambda = Rx '[=(,]\s*func\s*\(.*\)\s*(?:->\s*\w+\s*)?:\s*$'
$rxPriv = Rx '(?<![\w.])(_[A-Za-z]\w*)\s*\('
$rxHasM = Rx 'has_method\("(\w+)"\)'
$rxDecl = Rx '^\s*(?:static\s+)?(?:var|const|signal|enum)\s+(\w+)|^\s*class_name\s+(\w+)'
$rxEnumLine = Rx '^\s*enum\b.*$'
$rxParam = Rx '(\w+)\s*(?::|,|\)|=)'
$rxUpper = Rx '(?<![\w.])([A-Z][A-Z0-9_]{2,})\b'
$rxBuiltinUp = Rx '^(PI|TAU|INF|NAN|OK|FAILED|ERR_\w+|KEY_\w+|TYPE_\w+|NOTIFICATION_\w+|HASH_\w+|MOUSE_\w+|PROCESS_\w+|FILE_\w+|TRANSFER_\w+|ALIGNMENT_\w+|AUTOWRAP_\w+|HORIZONTAL_\w+|VERTICAL_\w+|LINE_\w+|SIZE_\w+|PRESET_\w+|CONNECT_\w+|NODE_\w+|MODE_\w+|FORMAT_\w+|SORT_\w+|JSON|NULL|THREAD_\w+|OBJECT_\w+|MEMORY_\w+|TIME_\w+|READ|WRITE|READ_WRITE|WRITE_READ|ALIGNMENT\w*)$'
$rxClassName = Rx '(?m)^class_name[ \t]+([A-Za-z_]\w*)'
$callbacks = @('_init', '_ready', '_process', '_physics_process', '_input', '_unhandled_input', '_notification', '_enter_tree', '_exit_tree', '_draw', '_gui_input', '_to_string', '_get', '_set', '_get_property_list', '_initialize', '_finalize', '_unhandled_key_input', '_shortcut_input', '_get_configuration_warnings')
$apiMauvaises = @(
 @{ rx = (Rx '\.fromCharCode\('); g = 'majeur'; m = 'String.fromCharCode n existe pas : utiliser char(code)' },
 @{ rx = (Rx '\.pop_front\(\)'); g = 'avertissement'; m = 'regle du projet : preferer pop_at(0) (a verifier selon le type de tableau)' },
 @{ rx = (Rx '\.sha256_text\(\)'); g = 'avertissement'; m = 'PackedByteArray n a pas sha256_text (String oui) : HashingContext' },
 @{ rx = (Rx 'Thread\.get_caller_id'); g = 'majeur'; m = 'utiliser OS.get_thread_caller_id()' },
 @{ rx = (Rx 'Performance\.(NODE_COUNT|ORPHAN_NODE_COUNT)\b'); g = 'majeur'; m = 'constantes : OBJECT_NODE_COUNT / OBJECT_ORPHAN_NODE_COUNT' },
 @{ rx = (Rx '\.(string_color|comment_color)\b'); g = 'majeur'; m = 'CodeHighlighter Godot 4 : add_color_region' },
 @{ rx = (Rx '\.(pad_end|pad_right)\('); g = 'majeur'; m = 'String : rpad' },
 @{ rx = (Rx 'Image\.create\('); g = 'avertissement'; m = 'Image.create deprecie : Image.create_empty' },
 @{ rx = (Rx 'remove_control_from_dock\('); g = 'majeur'; m = 'EditorPlugin : remove_control_from_docks' },
 @{ rx = (Rx '(?<![\w.])yield\s*\('); g = 'majeur'; m = 'syntaxe Godot 3 : await' },
 @{ rx = (Rx '^\s*(onready|export)\s+var\b|\bsetget\b'); g = 'majeur'; m = 'syntaxe Godot 3 : @onready / @export / accesseurs' },
 @{ rx = (Rx 'OS\.get_ticks_msec|OS\.get_ticks_usec'); g = 'majeur'; m = 'Godot 4 : Time.get_ticks_msec / _usec' },
 @{ rx = (Rx '\.empty\(\)'); g = 'majeur'; m = 'Godot 4 : is_empty()' },
 @{ rx = (Rx '\bPool(String|Byte|Int|Real|Vector2|Vector3|Color)Array\b'); g = 'majeur'; m = 'Godot 3 : utiliser les Packed*Array' },
 @{ rx = (Rx '\.instance\(\)'); g = 'majeur'; m = 'Godot 4 : instantiate()' },
 @{ rx = (Rx '(?<![\w.])preload\s*\(\s*[^"''\s]'); g = 'majeur'; m = 'preload exige un chemin litteral' }
)

function Note($agg, [string]$regle, [int]$num, [string]$ext, [string]$msg = '') {
    if (-not $agg.ContainsKey($regle)) { $agg[$regle] = @{ n = 0; ligne = $num; ext = $ext; msg = $msg } }
    $agg[$regle].n = $agg[$regle].n + 1
}

function Lint-Gd([string]$texte, [string]$section, [string]$fichier, [int]$decalage, [bool]$estTest) {
    $agg = @{}
    $lignes = $texte -split "`r?`n"
    $funcs = @{}; $privAppelees = @{}; $hasM = @{}; $declares = @{}
    $enAttente = $false; $indentFunc = 0
    $codeTotal = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $lignes.Length; $i++) {
        $l = $lignes[$i]; $num = $i + 1 + $decalage
        if ($l.Trim() -eq '') { continue }
        if ($rxNonAscii.IsMatch($l)) { Note $agg 'G001' $num $l }
        if ($l.Contains(':=')) { Note $agg 'G002' $num $l }
        if ($l -match '^\t+ +\S|^ +\t') { Note $agg 'G004' $num $l }
        elseif ($l -match '^ +\S') { Note $agg 'G003' $num $l }
        if ($l.Contains('"""')) { continue }
        $x = $rxStr.Replace($l, '""')
        $x = $rxCom.Replace($x, '')
        $reste = $x.Replace('""', '')
        if ($reste.Contains('"') -or $reste.Contains("'")) { Note $agg 'G006' $num $l }
        if ($x.Trim() -eq '') { continue }
        [void]$codeTotal.AppendLine($x)
        $indent = $l.Length - $l.TrimStart().Length
        if ($enAttente) {
            if ($indent -le $indentFunc) { Note $agg 'G005' $num $l }
            $enAttente = $false
        }
        if ($rxStmt0.IsMatch($x)) { Note $agg 'G005' $num $l 'instruction a la colonne 0 hors de toute fonction' }
        $mf = $rxFunc.Match($x)
        $estFunc = $mf.Success
        if ($estFunc) {
            $nf = $mf.Groups[1].Value
            if (-not $funcs.ContainsKey($nf)) { $funcs[$nf] = New-Object System.Collections.Generic.List[int] }
            $funcs[$nf].Add($num)
            if ($rxFuncSansRet.IsMatch($x) -and $x -notmatch '->') { Note $agg 'G015' $num $l }
            $pm = [regex]::Match($x, '\((.*)\)')
            if ($pm.Success) { foreach ($pp in $rxParam.Matches($pm.Groups[1].Value)) { $declares[$pp.Groups[1].Value] = $true } }
        }
        if ($rxBloc.IsMatch($x)) { $enAttente = $true; $indentFunc = $indent }
        $md = $rxDecl.Match($x)
        if ($md.Success) { if ($md.Groups[1].Success) { $declares[$md.Groups[1].Value] = $true } else { $declares[$md.Groups[2].Value] = $true } }
        if ($rxEnumLine.IsMatch($x)) { foreach ($w in [regex]::Matches($x, '[A-Za-z_]\w*')) { $declares[$w.Value] = $true } }
        $mfor = [regex]::Match($x, '^\s*for\s+(\w+)')
        if ($mfor.Success) { $declares[$mfor.Groups[1].Value] = $true }
        if (-not $estFunc -and $rxNamed.IsMatch($x)) { Note $agg 'G012' $num $l }
        if ($rxVarSansType.IsMatch($x)) { Note $agg 'G014' $num $l }
        if ($rxMotCle.IsMatch($x)) { Note $agg 'G018' $num $l }
        if ($rxLambda.IsMatch($x)) { Note $agg 'G019' $num $l }
        if ($x -match 'OS\.delay_(msec|usec)') { Note $agg 'G020' $num $l 'OS.delay_msec / delay_usec' }
        if ($l -match 'localhost') { Note $agg 'G021' $num $l }
        if ($x -match 'OS\.execute\(') { Note $agg 'G022' $num $l }
        if ($x -match '(?<![\w.])String\s*\(') { Note $agg 'G024' $num $l }
        foreach ($ap in $apiMauvaises) { if ($ap.rx.IsMatch($x)) { Note $agg 'G013' $num $l $ap.m } }
        foreach ($pc in $rxPriv.Matches($x)) { $pn = $pc.Groups[1].Value; if (-not $estFunc -and -not $privAppelees.ContainsKey($pn)) { $privAppelees[$pn] = @{ ligne = $num; ext = $l } } }
        foreach ($hm in $rxHasM.Matches($l)) { $hn = $hm.Groups[1].Value; if (-not $hasM.ContainsKey($hn)) { $hasM[$hn] = @{ ligne = $num; ext = $l } } }
    }
    foreach ($nf in $funcs.Keys) { if ($funcs[$nf].Count -gt 1) { Note $agg 'G008' $funcs[$nf][1] $nf ('fonction ' + $nf + ' declaree ' + $funcs[$nf].Count + ' fois (lignes ' + ($funcs[$nf] -join ',') + ')') } }
    foreach ($pn in $privAppelees.Keys) {
        if (-not $funcs.ContainsKey($pn) -and -not $declares.ContainsKey($pn) -and ($callbacks -notcontains $pn)) {
            Note $agg 'G010' $privAppelees[$pn].ligne $privAppelees[$pn].ext ('appel de ' + $pn + '() sans definition')
        }
    }
    foreach ($hn in $hasM.Keys) {
        if (-not $funcs.ContainsKey($hn) -and -not $hn.StartsWith('_')) {
            if ([regex]::IsMatch($codeTotal.ToString(), '(?<![\w.])' + [regex]::Escape($hn) + '\s*\(')) { Note $agg 'G009' $hasM[$hn].ligne $hasM[$hn].ext ('appel statique de ' + $hn + '() non defini') }
        }
    }
    $ct = $codeTotal.ToString()
    if ([regex]::IsMatch($ct, '(?<![\w.])horloge\b') -and -not $declares.ContainsKey('horloge')) { Note $agg 'G011' 0 'horloge' 'membre horloge utilise mais jamais declare' }
    foreach ($mu in $rxUpper.Matches($ct)) {
        $nu = $mu.Groups[1].Value
        if (-not $declares.ContainsKey($nu) -and -not $rxBuiltinUp.IsMatch($nu)) { Note $agg 'G011' 0 $nu ('constante ' + $nu + ' utilisee sans declaration (heuristique)') ; break }
    }
    $bal = @(($ct.Split('(').Length - $ct.Split(')').Length), ($ct.Split('[').Length - $ct.Split(']').Length), ($ct.Split('{').Length - $ct.Split('}').Length))
    if ($bal[0] -ne 0 -or $bal[1] -ne 0 -or $bal[2] -ne 0) { Note $agg 'G007' 0 ('() ' + $bal[0] + ' [] ' + $bal[1] + ' {} ' + $bal[2]) 'ecarts parentheses, crochets, accolades' }
    if (-not $estTest -and $texte -notmatch '(?m)^\s*func\s+self_test\s*\(' -and $texte -match '(?m)^class_name\s') { Note $agg 'G016' 0 '' }
    foreach ($r in $agg.Keys) {
        $a = $agg[$r]
        $msg = [string]$a.msg
        if ($msg -eq '') { $msg = [string]$a.n + ' occurrence(s)' } else { $msg = $msg + ' (' + $a.n + ' occurrence(s))' }
        Ajouter $section $r $fichier ([int]$a.ligne) $msg ([string]$a.ext)
    }
    $mc = $rxClassName.Match($texte)
    if ($mc.Success) { return $mc.Groups[1].Value }
    return ''
}

# ------------------------------------------------------------------ 1. environnement
Executer-Section 'env' '' $false {
    $e = $ctx.env
    $e['date'] = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    $e['powershell'] = $PSVersionTable.PSVersion.ToString()
    $e['hote'] = $env:COMPUTERNAME
    try { $os = Get-CimInstance Win32_OperatingSystem; $e['os'] = $os.Caption + ' ' + $os.Version; $e['ram_totale_mo'] = [int]($os.TotalVisibleMemorySize / 1024); $e['ram_libre_mo'] = [int]($os.FreePhysicalMemory / 1024)
        if ($e['ram_libre_mo'] -lt 1536) { Ajouter 'env' 'E004' '' 0 ('RAM libre ' + $e['ram_libre_mo'] + ' Mo') '' } } catch { $e['os'] = 'inconnu : ' + $_.Exception.Message }
    try { $e['cpu'] = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name } catch { }
    try { $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1; $e['gpu'] = $gpu.Name + ' pilote ' + $gpu.DriverVersion + ' (AdapterRAM ' + [int]($gpu.AdapterRAM / 1MB) + ' Mo, valeur parfois plafonnee a 4 Go)' } catch { }
    try { $lecteur = (Get-Item -LiteralPath $Sortie).PSDrive; $e['disque_libre_go'] = [int]($lecteur.Free / 1GB); if ($e['disque_libre_go'] -lt 5) { Ajouter 'env' 'E005' '' 0 ('disque libre ' + $e['disque_libre_go'] + ' Go') '' } } catch { }
    try { $e['execution_policy'] = ((Get-ExecutionPolicy -List | ForEach-Object { $_.Scope.ToString() + '=' + $_.ExecutionPolicy.ToString() }) -join ' ; ') } catch { }
    try { $lp = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name LongPathsEnabled -ErrorAction Stop; $e['chemins_longs_actives'] = [string]$lp.LongPathsEnabled } catch { $e['chemins_longs_actives'] = 'inconnu' }
    $e['culture'] = (Get-Culture).Name
    $e['encodage_console'] = [Console]::OutputEncoding.WebName
    if ($Godot -ne '') {
        try { $vb = Join-Path $Sortie 'godot_version'; $c = Lancer-Processus $Godot '--version' $vb 30; $e['godot_version'] = ((Lire-Sortie $vb).Trim() -split "`n")[0] } catch { Ajouter 'env' 'E001' $Godot 0 $_.Exception.Message '' }
    } else { $e['godot_version'] = 'non fourni (-Godot)' }
    $oll = Get-Command ollama -ErrorAction SilentlyContinue
    if ($oll) { $e['ollama_exe'] = $oll.Source } else { $e['ollama_exe'] = 'introuvable dans le PATH' }
    try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:11434/api/tags' -UseBasicParsing -TimeoutSec 3; $j = $r.Content | ConvertFrom-Json; $e['ollama_modeles'] = (@($j.models | ForEach-Object { $_.name }) -join ', ') }
    catch { $e['ollama_modeles'] = 'pas de reponse'; Ajouter 'env' 'E002' '' 0 'aucune reponse sur http://127.0.0.1:11434/api/tags' '' }
    try { $pts = @(Get-NetTCPConnection -State Listen -ErrorAction Stop | Where-Object { @(8765, 8080, 8079, 11434) -contains $_.LocalPort }); $e['ports_ecoute'] = ((@($pts | ForEach-Object { [string]$_.LocalPort + '/pid' + $_.OwningProcess }) | Sort-Object -Unique) -join ', ') } catch { $e['ports_ecoute'] = 'non mesure' }
}

# ------------------------------------------------------------------ 2. monolithes PowerShell
$fichiersPs = @()
if ($Monolithes -ne '') { $fichiersPs = @(Get-ChildItem -LiteralPath $Monolithes -Filter 'build_mandelkraft_*.ps1' -File | Sort-Object Name) }
function Lint-Ps([string]$chemin, [bool]$avecPs, [bool]$avecGd) {
    $nom = [System.IO.Path]::GetFileName($chemin)
    $octets = [System.IO.File]::ReadAllBytes($chemin)
    if ($avecPs -and $octets.Length -gt 1024000) { Ajouter 'ps' 'P007' $nom 0 ('taille ' + $octets.Length + ' octets') '' }
    $t = [System.Text.Encoding]::UTF8.GetString($octets)
    if ($t.Length -gt 0 -and [int]$t[0] -eq 65279) { $t = $t.Substring(1) }
    if ($avecPs) {
        $m = $rxNonAscii.Match($t)
        if ($m.Success) { $ln = ($t.Substring(0, $m.Index) -split "`n").Length; Ajouter 'ps' 'P002' $nom $ln 'premier caractere non ASCII' (($t -split "`n")[$ln - 1]) }
        $debut = ($t -split "`n" | Where-Object { $_.Trim() -ne '' } | Select-Object -First 1)
        if ($debut -and $debut.Trim().StartsWith('---')) { Ajouter 'ps' 'P003' $nom 1 'le fichier commence par ---' $debut }
        $tok = $null; $err = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($chemin, [ref]$tok, [ref]$err)
        if ($err) { foreach ($er in ($err | Select-Object -First 3)) { Ajouter 'ps' 'P001' $nom $er.Extent.StartLineNumber $er.Message $er.Extent.Text } }
        $ouv = [regex]::Matches($t, "(?m)@'[ \t]*\r?$").Count
        $fer = [regex]::Matches($t, "(?m)^'@").Count
        if ($ouv -ne $fer) { Ajouter 'ps' 'P004' $nom 0 ('ouvertures ' + $ouv + ' contre fermetures ' + $fer) '' }
        if ($t.Contains('$ContenuGD = @''') -and $t.Contains('-ne 10') -and -not $t.Contains('EndsWith("`n")')) { Ajouter 'ps' 'P005' $nom 0 'ContenuGD sans garde EndsWith ; verification du dernier octet 10' '' }
        if ($t -match 'Write-FileUtf8' -and $t -notmatch 'function\s+Write-FileUtf8') { Ajouter 'ps' 'P006' $nom 0 'Write-FileUtf8 appele mais non defini' '' }
        if ($t -match '\$TargetDir' -and $t -notmatch '\$TargetDir\s*=') { Ajouter 'ps' 'P006' $nom 0 '$TargetDir utilise mais jamais affecte' '' }
        if ($t -notmatch '\bexit\s+1\b') { Ajouter 'ps' 'P008' $nom 0 'pas de exit 1' '' }
        if ($t -notmatch 'ErrorActionPreference') { Ajouter 'ps' 'P009' $nom 0 'ErrorActionPreference non defini' '' }
        if ($t -match 'Set-Location' -and $t -match 'WriteAllText' -and $t -notmatch 'SetCurrentDirectory') { Ajouter 'ps' 'P010' $nom 0 'Set-Location sans SetCurrentDirectory' '' }
    }
    if ($avecGd) {
        foreach ($hs in [regex]::Matches($t, "(?s)@'\r?\n(.*?)\r?\n'@")) {
            $corps = $hs.Groups[1].Value
            if ($corps -match '(?m)^(extends |class_name |func )') {
                $dec = ($t.Substring(0, $hs.Index) -split "`n").Length
                [void](Lint-Gd $corps 'gdmono' $nom $dec $false)
            }
        }
    }
}
$pPs = ''; if ($Monolithes -eq '') { $pPs = 'pas de -Monolithes' }
Executer-Section 'ps' $pPs ((Actif 'ps') -or (Actif 'gdmono')) {
    if ($fichiersPs.Count -eq 0) { throw 'aucun monolithe : renseigner -Monolithes' }
    $k = 0
    $faitPs = Actif 'ps'; $faitGd = Actif 'gdmono'
    foreach ($f in $fichiersPs) { Lint-Ps $f.FullName $faitPs $faitGd; $k++; if (($k % 200) -eq 0) { Write-Host ('   ' + $k + ' / ' + $fichiersPs.Count) } }
    $ctx.stats['monolithes_lus'] = $fichiersPs.Count
}

# ------------------------------------------------------------------ 3. journal installateur + echecs
if ($JournalInstall -ne '') {
    try {
        $lg = [System.IO.File]::ReadAllLines($JournalInstall, $utf8)
        $deb = 0
        for ($i = 0; $i -lt $lg.Length; $i++) { if ($lg[$i] -match 'MANDELKRAFT INSTALL') { $deb = $i } }
        for ($i = $deb; $i -lt $lg.Length; $i++) {
            if ($lg[$i] -match '(OK|ECHEC \(code (\d+)\)) : build_mandelkraft_([a-z0-9_]+)\.ps1') {
                $ctx.vus[$Matches[3]] = $Matches[1]
                if ($Matches[1] -ne 'OK') { $ctx.echecs.Add($Matches[3]); Ajouter 'installateur' 'I001' ('build_mandelkraft_' + $Matches[3] + '.ps1') 0 ('code de sortie ' + $Matches[2]) '' }
            }
        }
        $ctx.stats['install_ok'] = @($ctx.vus.Values | Where-Object { $_ -eq 'OK' }).Count
        $ctx.stats['install_echec'] = $ctx.echecs.Count
    } catch { $statuts.Add([pscustomobject]@{ section = 'journal_install'; etat = 'ERREUR'; secondes = 0; detail = $_.Exception.Message }) }
}
$pEch = ''; if ($ExecuterEchecs -le 0) { $pEch = 'pas de -ExecuterEchecs' } elseif ($JournalInstall -eq '') { $pEch = 'pas de -JournalInstall' }
Executer-Section 'echecs' $pEch $false {
    if ($ExecuterEchecs -le 0) { throw 'passer -ExecuterEchecs N (N > 0) pour activer cette section' }
    if ($ctx.echecs.Count -eq 0) { throw 'aucun echec connu : fournir -JournalInstall' }
    if ($Monolithes -eq '') { throw 'renseigner -Monolithes' }
    $pas = [Math]::Max(1, [int][Math]::Floor($ctx.echecs.Count / $ExecuterEchecs))
    $choisis = New-Object System.Collections.Generic.List[string]
    $liste = @($ctx.echecs | Sort-Object)
    for ($i = 0; $i -lt $liste.Count -and $choisis.Count -lt $ExecuterEchecs; $i += $pas) { $choisis.Add($liste[$i]) }
    $shell = 'powershell.exe'
    foreach ($nm in $choisis) {
        $src = Join-Path $Monolithes ('build_mandelkraft_' + $nm + '.ps1')
        if (-not (Test-Path -LiteralPath $src)) { continue }
        $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('diag_' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        try {
            Copy-Item -LiteralPath $src -Destination $tmp
            $dest = Join-Path $tmp ('build_mandelkraft_' + $nm + '.ps1')
            $base = Join-Path $tmp 'sortie'
            $code = Lancer-Processus $shell ('-NoProfile -ExecutionPolicy Bypass -File "' + $dest + '"') $base 60 $tmp
            $sortieTxt = (Lire-Sortie $base).Trim()
            $dernieres = (($sortieTxt -split "`r?`n" | Where-Object { $_.Trim() -ne '' } | Select-Object -Last 12) -join ' || ')
            Ajouter 'echecs' 'I002' ('build_mandelkraft_' + $nm + '.ps1') 0 ('code ' + $code + ' ; dernieres lignes : ' + $dernieres) '' 'info'
        } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
    }
    $ctx.stats['echecs_executes'] = $choisis.Count
}

# ------------------------------------------------------------------ 4. projet Godot genere
$fichiersGdProjet = @()
$pPr = ''; if ($Projet -eq '') { $pPr = 'pas de -Projet' }
Executer-Section 'projet' $pPr $false {
    if ($Projet -eq '') { throw 'renseigner -Projet' }
    $pg = Join-Path $Projet 'project.godot'
    if (-not (Test-Path -LiteralPath $pg)) { Ajouter 'projet' 'R001' 'project.godot' 0 'absent' '' }
    else {
        $lg = [System.IO.File]::ReadAllLines($pg, $utf8)
        $inAuto = $false; $f47 = $false; $gl = $false
        foreach ($l in $lg) {
            if ($l -match '^\[(.+)\]\s*$') { $inAuto = ($Matches[1] -eq 'autoload'); continue }
            if ($inAuto -and $l -match '^(\w+)="\*?(res://[^"]+)"') {
                $nA = $Matches[1]; $rA = $Matches[2]; $ctx.autoloads[$nA] = $rA
                if (-not (Test-Path -LiteralPath (Join-Path $Projet ($rA.Substring(6).Replace('/', '\'))))) { Ajouter 'projet' 'R002' $rA 0 ('autoload ' + $nA + ' : fichier absent') '' }
            }
            if ($l -match '^run/main_scene="(res://[^"]+)"') { $rM = $Matches[1]; if (-not (Test-Path -LiteralPath (Join-Path $Projet ($rM.Substring(6).Replace('/', '\'))))) { Ajouter 'projet' 'R002' $rM 0 'scene principale absente' '' } }
            if ($l -match 'config/features=.*"4\.7"') { $f47 = $true }
            if ($l -match 'rendering_method="gl_compatibility"') { $gl = $true }
        }
        if (-not $f47) { Ajouter 'projet' 'R003' 'project.godot' 0 'config/features sans "4.7"' '' }
        if (-not $gl) { Ajouter 'projet' 'R004' 'project.godot' 0 'rendering_method gl_compatibility absent' '' }
    }
    $ep = Join-Path $Projet 'export_presets.cfg'
    if (Test-Path -LiteralPath $ep) {
        $presets = @{}; $opts = @{}; $courant = ''
        foreach ($l in [System.IO.File]::ReadAllLines($ep, $utf8)) {
            if ($l -match '^\[preset\.(\d+)\]') { $courant = $Matches[1]; $presets[$courant] = @{ chemin = $false; nom = '' } }
            elseif ($l -match '^\[preset\.(\d+)\.options\]') { $courant = 'o' + $Matches[1]; $opts[$Matches[1]] = 0 }
            elseif ($l -match '^\[') { $courant = '' }
            elseif ($courant -match '^o\d+$' -and $l -match '^\S+=') { $io = $courant.Substring(1); $opts[$io] = $opts[$io] + 1 }
            elseif ($courant -ne '' -and $presets.ContainsKey($courant)) {
                if ($l -match '^export_path="[^"]+"') { $presets[$courant].chemin = $true }
                if ($l -match '^name="([^"]*)"') { $presets[$courant].nom = $Matches[1] }
            }
        }
        foreach ($k in $presets.Keys) {
            if (-not $opts.ContainsKey($k) -or $opts[$k] -eq 0) { Ajouter 'projet' 'R005' 'export_presets.cfg' 0 ('preset ' + $k + ' (' + $presets[$k].nom + ') sans cles dans [preset.' + $k + '.options]') '' }
            if (-not $presets[$k].chemin) { Ajouter 'projet' 'R005' 'export_presets.cfg' 0 ('preset ' + $k + ' (' + $presets[$k].nom + ') sans export_path') '' }
        }
        $ctx.stats['presets'] = $presets.Count
    } else { Ajouter 'projet' 'R005' 'export_presets.cfg' 0 'fichier absent' '' }
    $mj = Join-Path $Projet 'mod.json'
    if (-not (Test-Path -LiteralPath $mj)) { Ajouter 'projet' 'R006' 'mod.json' 0 'absent' '' }
    else { try { [void](Get-Content -LiteralPath $mj -Raw | ConvertFrom-Json) } catch { Ajouter 'projet' 'R006' 'mod.json' 0 ('JSON invalide : ' + $_.Exception.Message) '' } }
    foreach ($d in @('addons\mandelkrafter\ai\core', 'addons\mandelkrafter\ai\net', 'addons\mandelkrafter\ai\tools', 'addons\mandelkrafter\ai\ui', 'servers', 'tests', 'logs')) {
        if (-not (Test-Path -LiteralPath (Join-Path $Projet $d))) { Ajouter 'projet' 'R009' $d 0 'dossier absent' '' }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $Projet '.godot'))) { Ajouter 'projet' 'R010' '.godot' 0 'absent' '' }
    $tous = @(Get-ChildItem -LiteralPath $Projet -Recurse -File | Where-Object { $_.FullName -notmatch '\\(\.godot|_diag_tmp)\\' })
    $longs = @($tous | Where-Object { $_.FullName.Length -gt 240 })
    foreach ($lf in ($longs | Select-Object -First 20)) { Ajouter 'projet' 'R011' $lf.FullName.Substring($Projet.Length) 0 ('longueur ' + $lf.FullName.Length) '' }
    if ($longs.Count -gt 0 -and $ctx.env['chemins_longs_actives'] -ne '1') { Ajouter 'env' 'E003' '' 0 ($longs.Count + ' chemin(s) > 240 caracteres') '' }
    $script:gdProjet = @($tous | Where-Object { $_.Extension -eq '.gd' })
    Write-Host ('   scripts .gd installes : ' + $script:gdProjet.Count)
    $k = 0
    foreach ($f in $script:gdProjet) {
        $rel = $f.FullName.Substring($Projet.Length).TrimStart('\')
        $estTest = ($rel -match '(^|\\)tests\\') -or ($f.Name -like '*_test.gd')
        $t = [System.IO.File]::ReadAllText($f.FullName, $utf8)
        $cn = Lint-Gd $t 'gdprojet' $rel 0 $estTest
        if ($cn -ne '' -and -not $estTest) { if (-not $ctx.classes.ContainsKey($cn)) { $ctx.classes[$cn] = New-Object System.Collections.Generic.List[string] }; $ctx.classes[$cn].Add($rel) }
        $k++; if (($k % 500) -eq 0) { Write-Host ('   ' + $k + ' / ' + $script:gdProjet.Count) }
    }
    foreach ($cn in $ctx.classes.Keys) {
        if ($ctx.classes[$cn].Count -gt 1) { Ajouter 'projet' 'R007' ($ctx.classes[$cn] -join ' ; ') 0 ('class_name ' + $cn + ' declare ' + $ctx.classes[$cn].Count + ' fois') '' }
        if ($ctx.autoloads.ContainsKey($cn)) { Ajouter 'projet' 'R008' ($ctx.classes[$cn] -join ' ; ') 0 ('class_name ' + $cn + ' identique a l autoload du meme nom') '' }
    }
    $ctx.stats['gd_installes'] = $script:gdProjet.Count
    $ctx.stats['gd_tests'] = @($script:gdProjet | Where-Object { $_.FullName -match '\\tests\\' }).Count
}

# ------------------------------------------------------------------ 5. orphelins
$cs = @'
using System;
using System.Collections.Generic;
public class MkIdx {
    public Dictionary<string,int> NbFichiersNonTest = new Dictionary<string,int>();
    public Dictionary<string,int> OccTotal = new Dictionary<string,int>();
    public HashSet<string> Ajouter(string t, bool estTest) {
        HashSet<string> s = new HashSet<string>();
        int n = t.Length; int i = 0;
        while (i < n) {
            char c = t[i];
            if (char.IsLetter(c) || c == '_') {
                int j = i + 1;
                while (j < n && (char.IsLetterOrDigit(t[j]) || t[j] == '_')) j++;
                string tok = t.Substring(i, j - i);
                int k; OccTotal.TryGetValue(tok, out k); OccTotal[tok] = k + 1;
                s.Add(tok);
                i = j;
            } else { i++; }
        }
        if (!estTest) {
            foreach (string tk in s) { int q; NbFichiersNonTest.TryGetValue(tk, out q); NbFichiersNonTest[tk] = q + 1; }
        }
        return s;
    }
    public int Occ(string tok) { int k; OccTotal.TryGetValue(tok, out k); return k; }
    public int Nb(string tok) { int k; NbFichiersNonTest.TryGetValue(tok, out k); return k; }
}
'@
$pOr = ''; if ($Projet -eq '' -and $Monolithes -eq '') { $pOr = 'ni -Projet ni -Monolithes' }
Executer-Section 'orphelins' $pOr $false {
    if ($Projet -ne '') {
        if (-not ('MkIdx' -as [type])) { Add-Type -TypeDefinition $cs -Language CSharp }
        $idx = New-Object MkIdx
        $ext = @('.gd', '.tscn', '.tres', '.cfg', '.json', '.godot')
        $fich = @(Get-ChildItem -LiteralPath $Projet -Recurse -File | Where-Object { $_.FullName -notmatch '\\(\.godot|_diag_tmp)\\' -and ($ext -contains $_.Extension.ToLower()) })
        $ens = New-Object 'System.Collections.Generic.List[object]'
        $infos = New-Object 'System.Collections.Generic.List[object]'
        foreach ($f in $fich) {
            $t = [System.IO.File]::ReadAllText($f.FullName, $utf8)
            $rel = $f.FullName.Substring($Projet.Length).TrimStart('\')
            $estTest = ($rel -match '(^|\\)tests\\') -or ($f.Name -like '*_test.gd')
            $ens.Add($idx.Ajouter($t, $estTest))
            $infos.Add([pscustomobject]@{ rel = $rel; nom = $f.Name; ext = $f.Extension.ToLower(); test = $estTest; texte = $(if ($f.Extension -eq '.gd' -and -not $estTest) { $t } else { '' }) })
        }
        $nOrph = 0; $nFo = 0
        for ($i = 0; $i -lt $infos.Count; $i++) {
            $inf = $infos[$i]
            if ($inf.ext -ne '.gd' -or $inf.test) { continue }
            $base = [System.IO.Path]::GetFileNameWithoutExtension($inf.nom)
            $nbBase = $idx.Nb($base); if ($ens[$i].Contains($base)) { $nbBase = $nbBase - 1 }
            $nbCl = 0
            $mc = $rxClassName.Match($inf.texte)
            if ($mc.Success) { $cn = $mc.Groups[1].Value; $nbCl = $idx.Nb($cn); if ($ens[$i].Contains($cn)) { $nbCl = $nbCl - 1 } }
            if ($nbBase -le 0 -and $nbCl -le 0) { Ajouter 'orphelins' 'O001' $inf.rel 0 'aucune reference (chemin, nom de fichier ou class_name) dans les autres fichiers non test' ''; $nOrph++ }
            $morts = New-Object System.Collections.Generic.List[string]
            foreach ($mf in $rxFunc.Matches($inf.texte)) {
                $fn = $mf.Groups[1].Value
                if (($callbacks -notcontains $fn) -and $fn -ne 'run' -and $fn -ne 'self_test' -and $idx.Occ($fn) -le 1) { $morts.Add($fn) }
            }
            if ($morts.Count -gt 0) { Ajouter 'orphelins' 'O002' $inf.rel 0 ([string]$morts.Count + ' fonction(s) : ' + (($morts | Select-Object -First 8) -join ', ')) ''; $nFo++ }
        }
        $ctx.stats['scripts_orphelins'] = $nOrph
        $ctx.stats['fichiers_avec_fonctions_orphelines'] = $nFo
    }
    if ($Monolithes -ne '' -and $ctx.vus.Count -gt 0) {
        $presents = @{}
        foreach ($m in $fichiersPs) {
            $nm = $m.Name.Substring('build_mandelkraft_'.Length); $nm = $nm.Substring(0, $nm.Length - 4)
            $presents[$nm] = $true
            if (-not $ctx.vus.ContainsKey($nm) -and $nm -ne 'base') { Ajouter 'orphelins' 'O003' $m.Name 0 'absent de la derniere serie d installation' '' }
        }
        foreach ($nm in $ctx.vus.Keys) { if (-not $presents.ContainsKey($nm)) { Ajouter 'orphelins' 'O004' ('build_mandelkraft_' + $nm + '.ps1') 0 'cite dans le journal, absent du dossier' '' } }
    }
}

# ------------------------------------------------------------------ 6. Godot : import, demarrage, journal
$pGo = ''; if ($JournalGodot -eq '' -and ($Godot -eq '' -or $Projet -eq '')) { $pGo = 'ni -JournalGodot ni (-Godot et -Projet)' }
Executer-Section 'godot' $pGo $false {
    $jg = $JournalGodot
    if ($Godot -ne '' -and $Projet -ne '' -and $jg -eq '') {
        $b1 = Join-Path $Sortie 'godot_import'
        $c1 = Lancer-Processus $Godot ('--headless --path "' + $Projet + '" --import') $b1 $DelaiGodotSec
        if ($c1 -eq -999) { Ajouter 'godot' 'L006' '' 0 ('import coupe apres ' + $DelaiGodotSec + ' s') '' }
        $b2 = Join-Path $Sortie 'godot_demarrage'
        $c2 = Lancer-Processus $Godot ('--headless --path "' + $Projet + '" --quit-after 300 res://main.tscn') $b2 300
        if ($c2 -eq -999) { Ajouter 'godot' 'L006' '' 0 'demarrage coupe apres 300 s' '' }
        $jg = Join-Path $Sortie 'godot_complet.log.txt'
        [System.IO.File]::WriteAllText($jg, ((Lire-Sortie $b1) + "`n" + (Lire-Sortie $b2)), $utf8)
    }
    if ($jg -eq '') { throw 'fournir -Godot et -Projet, ou -JournalGodot' }
    $groupes = @{}
    function Groupe([string]$regle, [string]$msg, [string]$fichier, [int]$ligne) {
        $cle = $regle + '|' + $msg
        if (-not $groupes.ContainsKey($cle)) { $groupes[$cle] = @{ regle = $regle; msg = $msg; n = 0; f = $fichier; l = $ligne } }
        $groupes[$cle].n = $groupes[$cle].n + 1
    }
    $cascade = 0
    foreach ($l in [System.IO.File]::ReadAllLines($jg, $utf8)) {
        if ($l -match '(res://\S+?):(\d+) - Parse Error: (.*)$') {
            $f = $Matches[1]; $n = [int]$Matches[2]; $msg = $Matches[3]
            if ($msg -match 'Could not parse global class|Could not resolve class') { $cascade++ }
            else { $norm = ([regex]::Replace($msg, '"[^"]*"', '"X"')) -replace '\(at line \d+\)', ''; Groupe 'L001' $norm $f $n }
        } elseif ($l -match "Cannot open file '([^']+)'|Attempt to open script '([^']+)' resulted in error 'File not found'") { Groupe 'L003' 'fichier introuvable' $(if ($Matches[1]) { $Matches[1] } else { $Matches[2] }) 0 }
        elseif ($l -match 'Failed to create an autoload|autoload.*(error|failed)') { Groupe 'L004' ($l.Trim()) '' 0 }
        elseif ($l -match 'SCRIPT ERROR: (.*)$') { Groupe 'L002' ([regex]::Replace($Matches[1], '"[^"]*"', '"X"')) '' 0 }
        elseif ($l -match '^\s*ERROR: (.*)$') { Groupe 'L005' ([regex]::Replace($Matches[1], '"[^"]*"|\d+', 'X')) '' 0 }
    }
    foreach ($g in $groupes.Values) { Ajouter 'godot' $g.regle $g.f $g.l ([string]$g.n + ' x ' + $g.msg) '' }
    $ctx.stats['godot_cascade_ignorees'] = $cascade
}

# ------------------------------------------------------------------ 7. test dynamique
$runner = @'
extends SceneTree

func _initialize() -> void:
<T>var liste_chemin: String = ""
<T>var sortie_chemin: String = ""
<T>for arg: String in OS.get_cmdline_user_args():
<T><T>if arg.begins_with("--liste="):
<T><T><T>liste_chemin = arg.substr(8)
<T><T>elif arg.begins_with("--sortie="):
<T><T><T>sortie_chemin = arg.substr(9)
<T>if liste_chemin == "" or sortie_chemin == "":
<T><T>quit(2)
<T><T>return
<T>var fl: FileAccess = FileAccess.open(liste_chemin, FileAccess.READ)
<T>if fl == null:
<T><T>quit(3)
<T><T>return
<T>var chemins: PackedStringArray = PackedStringArray()
<T>while not fl.eof_reached():
<T><T>var ligne: String = fl.get_line().strip_edges()
<T><T>if ligne != "":
<T><T><T>chemins.append(ligne)
<T>fl.close()
<T>var fo: FileAccess = FileAccess.open(sortie_chemin, FileAccess.WRITE)
<T>if fo == null:
<T><T>quit(4)
<T><T>return
<T>for chemin: String in chemins:
<T><T>var res: Dictionary = _tester(chemin)
<T><T>fo.store_line(JSON.stringify(res))
<T><T>fo.flush()
<T>fo.close()
<T>quit(0)

func _tester(chemin: String) -> Dictionary:
<T>var out: Dictionary = {"fichier": chemin, "etat": "ok", "detail": ""}
<T>if not ResourceLoader.exists(chemin):
<T><T>out["etat"] = "absent"
<T><T>return out
<T>var ressource: Resource = load(chemin)
<T>if ressource == null or not (ressource is GDScript):
<T><T>out["etat"] = "parse_ou_chargement"
<T><T>return out
<T>var scr: GDScript = ressource as GDScript
<T>if not scr.can_instantiate():
<T><T>out["etat"] = "non_instanciable"
<T><T>return out
<T>var instance: Variant = scr.new()
<T>if instance == null:
<T><T>out["etat"] = "non_instanciable"
<T><T>return out
<T>var objet: Object = instance as Object
<T>if not objet.has_method("self_test"):
<T><T>out["etat"] = "sans_self_test"
<T>else:
<T><T>var retour: Variant = objet.call("self_test")
<T><T>if retour is Dictionary:
<T><T><T>var rd: Dictionary = retour as Dictionary
<T><T><T>if not bool(rd.get("ok", false)):
<T><T><T><T>out["etat"] = "self_test_echec"
<T><T><T><T>out["detail"] = str(rd).substr(0, 300)
<T><T>else:
<T><T><T>out["etat"] = "self_test_type"
<T>if objet is Node:
<T><T>(objet as Node).free()
<T>return out
'@
$pDy = ''; if (-not $TestDynamique) { $pDy = 'pas de -TestDynamique' } elseif ($Godot -eq '' -or $Projet -eq '') { $pDy = 'il faut -Godot et -Projet' }
Executer-Section 'dynamique' $pDy $false {
    if (-not $TestDynamique) { throw 'passer -TestDynamique pour activer cette section' }
    if ($Godot -eq '' -or $Projet -eq '') { throw 'fournir -Godot et -Projet' }
    $tmp = Join-Path $Projet '_diag_tmp'
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        [System.IO.File]::WriteAllText((Join-Path $tmp 'runner.gd'), $runner.Replace('<T>', "`t"), $utf8)
        $aTester = New-Object System.Collections.Generic.List[string]
        foreach ($f in @(Get-ChildItem -LiteralPath $Projet -Recurse -File -Filter '*.gd' | Where-Object { $_.FullName -notmatch '\\(\.godot|_diag_tmp|tests)\\' -and $_.Name -notlike '*_test.gd' })) {
            $aTester.Add('res://' + $f.FullName.Substring($Projet.Length).TrimStart('\').Replace('\', '/'))
        }
        $res = @{}; $nLot = 0
        for ($debut = 0; $debut -lt $aTester.Count; $debut += $TailleLot) {
            $fin = [Math]::Min($debut + $TailleLot, $aTester.Count)
            $restant = New-Object System.Collections.Generic.List[string]
            for ($j = $debut; $j -lt $fin; $j++) { $restant.Add($aTester[$j]) }
            $tent = 0
            while ($restant.Count -gt 0 -and $tent -lt ($TailleLot + 5)) {
                $tent++
                $fl = Join-Path $tmp ('liste_' + $nLot + '_' + $tent + '.txt'); $fo = Join-Path $tmp ('sortie_' + $nLot + '_' + $tent + '.jsonl')
                [System.IO.File]::WriteAllLines($fl, $restant.ToArray(), $utf8)
                $args2 = '--headless --path "' + $Projet + '" --script res://_diag_tmp/runner.gd -- "--liste=' + $fl + '" "--sortie=' + $fo + '"'
                $code = Lancer-Processus $Godot $args2 (Join-Path $Sortie ('godot_test_' + $nLot + '_' + $tent)) $DelaiLotSec
                $faits = @{}
                if (Test-Path -LiteralPath $fo) { foreach ($ln in [System.IO.File]::ReadAllLines($fo, $utf8)) { if ($ln.Trim() -ne '') { try { $o = $ln | ConvertFrom-Json; $faits[$o.fichier] = $o } catch { } } } }
                foreach ($key in $faits.Keys) { $res[$key] = $faits[$key] }
                $suite = New-Object System.Collections.Generic.List[string]
                foreach ($c in $restant) { if (-not $faits.ContainsKey($c)) { $suite.Add($c) } }
                if ($suite.Count -gt 0) { $res[$suite[0]] = [pscustomobject]@{ fichier = $suite[0]; etat = 'blocage_ou_plantage'; detail = ('code ' + $code) }; $suite.RemoveAt(0) }
                $restant = $suite
            }
            $nLot++; Write-Host ('   lot ' + $nLot + ' : ' + $res.Count + ' scripts testes')
        }
        $ctx.stats['scripts_testes'] = $res.Count
        $carte = @{ parse_ou_chargement = 'T001'; self_test_echec = 'T002'; non_instanciable = 'T003'; blocage_ou_plantage = 'T004'; sans_self_test = 'T005'; self_test_type = 'T006'; absent = 'T001' }
        $ok = 0
        foreach ($key in $res.Keys) {
            $r = $res[$key]
            if ($r.etat -eq 'ok') { $ok++; continue }
            Ajouter 'dynamique' $carte[$r.etat] $key.Substring(6) 0 ([string]$r.detail) ''
        }
        $ctx.stats['self_test_ok'] = $ok
    } finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force } }
}

# ------------------------------------------------------------------ rapport
Write-Host '=== ecriture du rapport...'
$csv = Join-Path $Sortie 'findings.csv'
$script:findings | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
$sb = New-Object System.Text.StringBuilder
function L([string]$s) { [void]$sb.AppendLine($s) }
L '# DIAGNOSTIC MANDELKRAFT'
L ('script Diagnostic-Mandelkraft.ps1 ; duree ' + [int]((Get-Date) - $debutGlobal).TotalSeconds + ' s')
L ('parametres : Monolithes=' + $Monolithes + ' | Projet=' + $Projet + ' | Godot=' + $Godot + ' | JournalInstall=' + $JournalInstall + ' | ExecuterEchecs=' + $ExecuterEchecs + ' | TestDynamique=' + [bool]$TestDynamique)
L ''
L '## 1. Environnement'
foreach ($k in $ctx.env.Keys) { L ('- ' + $k + ' : ' + $ctx.env[$k]) }
L ''
L '## 2. Etat des sections'
foreach ($s in $statuts) { L ('- ' + $s.section + ' : ' + $s.etat + ' (' + $s.secondes + ' s) ' + $s.detail) }
L ''
L '## 3. Compteurs'
foreach ($k in ($ctx.stats.Keys | Sort-Object)) { L ('- ' + $k + ' : ' + $ctx.stats[$k]) }
L ('- constats au total : ' + $script:findings.Count)
foreach ($g in ($script:findings | Group-Object gravite | Sort-Object Count -Descending)) { L ('  - gravite ' + $g.Name + ' : ' + $g.Count) }
L ''
L '## 4. Regles declenchees (par nombre de fichiers touches)'
L 'regle | gravite | fichiers | description'
$parRegle = @($script:findings | Group-Object regle)
foreach ($g in ($parRegle | Sort-Object Count -Descending)) {
    $d = ''; $gr = ''
    if ($cat.ContainsKey($g.Name)) { $d = $cat[$g.Name][1]; $gr = $cat[$g.Name][0] }
    $nf = @($g.Group | Select-Object -ExpandProperty fichier -Unique).Count
    L ($g.Name + ' | ' + $gr + ' | ' + $nf + ' | ' + $d)
}
L ''
L ('## 5. Echantillons (' + $MaxEchantillons + ' par regle) : fichier:ligne - message - extrait')
foreach ($g in ($parRegle | Sort-Object Name)) {
    L ('### ' + $g.Name)
    foreach ($f in ($g.Group | Select-Object -First $MaxEchantillons)) { L ('- ' + $f.fichier + ':' + $f.ligne + ' - ' + $f.message + ' - ' + $f.extrait) }
}
L ''
if ($ctx.echecs.Count -gt 0) {
    L '## 6. Monolithes en echec : causes statiques probables (regles bloquantes trouvees dans leur fichier)'
    $parFichier = @{}
    foreach ($f in $script:findings) { if ($f.gravite -eq 'bloquant' -and $f.section -in @('ps', 'gdmono')) { if (-not $parFichier.ContainsKey($f.fichier)) { $parFichier[$f.fichier] = New-Object System.Collections.Generic.List[string] }; if (-not $parFichier[$f.fichier].Contains($f.regle)) { $parFichier[$f.fichier].Add($f.regle) } } }
    $signatures = @{}
    $sansCause = New-Object System.Collections.Generic.List[string]
    foreach ($nm in ($ctx.echecs | Sort-Object)) {
        $fn = 'build_mandelkraft_' + $nm + '.ps1'
        if ($parFichier.ContainsKey($fn)) { $sig = (($parFichier[$fn] | Sort-Object) -join '+'); if (-not $signatures.ContainsKey($sig)) { $signatures[$sig] = New-Object System.Collections.Generic.List[string] }; $signatures[$sig].Add($nm) }
        else { $sansCause.Add($nm) }
    }
    foreach ($sig in ($signatures.Keys | Sort-Object { $signatures[$_].Count } -Descending)) { L ('- ' + $signatures[$sig].Count + ' echec(s) avec ' + $sig + ' : ' + ((@($signatures[$sig]) | Select-Object -First 12) -join ', ')) }
    L ('- ' + $sansCause.Count + ' echec(s) SANS cause statique (utiliser -ExecuterEchecs) : ' + ((@($sansCause) | Select-Object -First 40) -join ', '))
    L ''
}
$rapport = $sb.ToString()
[System.IO.File]::WriteAllText((Join-Path $Sortie 'RAPPORT.md'), $rapport, $utf8)
$envoi = $rapport
$maxCar = 380000
if ($envoi.Length -gt $maxCar) { $envoi = $envoi.Substring(0, $maxCar) + "`n[... tronque a " + $maxCar + ' caracteres ; voir findings.csv pour le detail]' }
[System.IO.File]::WriteAllText((Join-Path $Sortie 'DIAGNOSTIC_A_ENVOYER.txt'), $envoi, $utf8)
Write-Host ''
Write-Host ('constats : ' + $script:findings.Count)
foreach ($g in ($script:findings | Group-Object gravite | Sort-Object Count -Descending)) { Write-Host ('  ' + $g.Name + ' : ' + $g.Count) }
foreach ($s in $statuts) { if ($s.etat -ne 'ok') { Write-Host ('section ' + $s.section + ' : ' + $s.etat + ' - ' + $s.detail) -ForegroundColor Yellow } }
Write-Host ('a me transmettre : ' + (Join-Path $Sortie 'DIAGNOSTIC_A_ENVOYER.txt'))
