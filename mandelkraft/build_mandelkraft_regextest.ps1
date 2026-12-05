# ============================================================================
#  build_mandelkraft_regextest.ps1 - MONOLITHE BANC REGEX v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL regex_test : teste un motif sur un echantillon (matches,
#  groupes captures, positions). TOOL compagnon regex_split : decoupe un
#  texte selon un motif en conservant les separateurs. Plafonds partout.
#  ascii pur, typage strict, pas de lambda.
#  COMPLEMENTARITE : n'ecrase pas grep_search de grepkit (v6.36), qui
#  CHERCHE un motif dans des fichiers ; regex_test met au point et
#  verifie un motif sur un echantillon fourni (banc d'essai, groupes,
#  positions) avant de l'utiliser dans grep_search.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "regex_test":
#        var rt_path: String = "res://addons/mandelkrafter/ai/tools/regex_test.gd"
#        if not ResourceLoader.exists(rt_path):
#            return "ERROR: module regextest absent (executez build_mandelkraft_regextest.ps1)."
#        var rt: RefCounted = load(rt_path).new()
#        var rt_res: Dictionary = rt.call("run", args)
#        if not bool(rt_res.get("ok", false)):
#            return "ERROR: " + String(rt_res.get("error", ""))
#        return "OK: " + String(rt_res.get("resultat", ""))
#    "regex_split": (même pattern avec addons/mandelkrafter/ai/tools/regex_split.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_regextest-v1-0"
# title: "build_mandelkraft_regextest.ps1 (v1.0)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[REGEXTEST] installation du module banc regex v1.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. regex_test.gd : TOOL regex_test
# ---------------------------------------------------------------------------
$RegexTest = @'
extends RefCounted
## regex_test : banc d essai de motifs regex (module regextest).
## v1.0 : compile un motif, l applique a un echantillon, liste les
## matches avec groupes et positions. Plafond 200 matches.
## ascii pur, typage strict.

const PLAFOND: int = 200

func run(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", ""))
	var texte: String = String(args.get("texte", ""))
	if motif == "":
		return {"ok": false, "error": "argument motif manquant"}
	var re: RegEx = RegEx.new()
	var err: int = re.compile(motif)
	if err != OK:
		return {"ok": false, "error": "motif invalide (code " + str(err) + ") : " + motif}
	var matches: Array = []
	for m in re.search_all(texte):
		if matches.size() >= PLAFOND:
			break
		var groupes: PackedStringArray = PackedStringArray()
		for i in range(m.get_group_count()):
			groupes.append(String(m.get_string(i + 1)))
		matches.append({"texte": m.get_string(), "debut": m.get_start(), "groupes": Array(groupes)})
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(matches.size()) + " match(es) pour " + motif)
	for i in range(matches.size()):
		var match_i: Dictionary = matches[i]
		var ligne: String = "  [" + str(match_i.get("debut", 0)) + "] " + String(match_i.get("texte", ""))
		var groupes: Array = match_i.get("groupes", [])
		if not groupes.is_empty():
			ligne += "  groupes : " + ", ".join(groupes)
		lignes.append(ligne)
	return {"ok": true, "matches": matches, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"motif": "(\\w+)=(\\d+)", "texte": "a=1 b=22 c=333"})
	if not bool(r.get("ok", false)) or (r.get("matches", []) as Array).size() != 3:
		echecs += 1
		notes.append("test : 3 matches attendus")
	else:
		var premier: Dictionary = (r.get("matches", []) as Array)[0]
		if (premier.get("groupes", []) as Array).size() != 2:
			echecs += 1
			notes.append("test : 2 groupes attendus")
	var e1: Dictionary = run({"motif": "([", "texte": "x"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("motif invalide accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/regex_test.gd" $RegexTest

# 2. regex_split.gd : TOOL regex_split (compagnon)
# ---------------------------------------------------------------------------
$RegexSplit = @'
extends RefCounted
## regex_split : decoupe selon un motif (module regextest).
## v1.0 : segmente un texte aux occurrences du motif, conserve les
## separateurs trouves. Plafond 200 segments. ascii pur, typage strict.

const PLAFOND: int = 200

func run(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", ""))
	var texte: String = String(args.get("texte", ""))
	if motif == "":
		return {"ok": false, "error": "argument motif manquant"}
	var re: RegEx = RegEx.new()
	var err: int = re.compile(motif)
	if err != OK:
		return {"ok": false, "error": "motif invalide (code " + str(err) + ") : " + motif}
	var segments: PackedStringArray = PackedStringArray()
	var separateurs: PackedStringArray = PackedStringArray()
	var curseur: int = 0
	var tronque: bool = false
	for m in re.search_all(texte):
		if segments.size() >= PLAFOND:
			tronque = true
			break
		segments.append(texte.substr(curseur, m.get_start() - curseur))
		separateurs.append(m.get_string())
		curseur = m.get_end()
	if not tronque:
		segments.append(texte.substr(curseur))
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(segments.size()) + " segment(s), " + str(separateurs.size()) + " separateur(s)" + (" (plafond atteint)" if tronque else ""))
	for i in range(segments.size()):
		lignes.append("  [" + str(i) + "] " + String(segments[i]))
	return {"ok": true, "segments": Array(segments), "separateurs": Array(separateurs), "tronque": tronque, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"motif": ";", "texte": "a;b;;c"})
	if not bool(r.get("ok", false)) or (r.get("segments", []) as Array).size() != 4:
		echecs += 1
		notes.append("split : 4 segments attendus")
	elif (r.get("separateurs", []) as Array).size() != 3:
		echecs += 1
		notes.append("split : 3 separateurs attendus")
	var e1: Dictionary = run({"motif": "(", "texte": "x"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("motif invalide accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/regex_split.gd" $RegexSplit

Write-Host "[REGEXTEST] termine." -ForegroundColor Cyan
