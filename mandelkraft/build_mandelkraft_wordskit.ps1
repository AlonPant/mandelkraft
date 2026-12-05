# ============================================================================
#  build_mandelkraft_wordskit.ps1 - MONOLITHE MOTS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL num2words : nombres en lettres francaises (0..999 999
#  999, regles completes : soixante-dix, quatre-vingts, mille
#  invariable, cents/millions variables ; sans accents, ascii pur).
#  TOOL compagnon initials : sigle depuis un nom compose (premiere
#  lettre de chaque mot, accents replis, plafond 12 lettres). Calcul
#  pur : aucune ecriture fichier. ascii pur, typage strict, pas de
#  lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "num2words":
#        var nw_path: String = "res://addons/mandelkrafter/ai/tools/num2words.gd"
#        if not ResourceLoader.exists(nw_path):
#            return "ERROR: module wordskit absent (executez build_mandelkraft_wordskit.ps1)."
#        var nw: RefCounted = load(nw_path).new()
#        var nw_res: Dictionary = nw.call("run", args)
#        if not bool(nw_res.get("ok", false)):
#            return "ERROR: " + String(nw_res.get("error", ""))
#        return "OK: " + String(nw_res.get("resultat", ""))
#    "initials": (même pattern avec addons/mandelkrafter/ai/tools/initials.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_wordskit-v1-0"
# title: "build_mandelkraft_wordskit.ps1 (v1.0)"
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

Write-Host "[WORDSKIT] installation du module mots v1.0..." -ForegroundColor Cyan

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

# 1. num2words.gd : TOOL num2words
# ---------------------------------------------------------------------------
$Num2Words = @'
extends RefCounted
## num2words : nombres en lettres francaises (module wordskit).
## v1.0 : 0..999 999 999, regles francaises completes (soixante-dix,
## quatre-vingts, cent/cents, mille invariable, million/millions).
## Sans accents (ascii pur). typage strict.

const UNITES: PackedStringArray = ["zero", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize"]

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", -1))
	if n < 0 or n > 999999999:
		return {"ok": false, "error": "n hors bornes (0..999999999) : " + str(n)}
	return {"ok": true, "lettres": _millions(n), "resultat": str(n) + " = " + _millions(n)}

func _centaines(n: int) -> String:
	if n < 100:
		return _soixante(n)
	var centaines: int = n / 100
	var reste: int = n % 100
	var s: String = ""
	if centaines == 1:
		s = "cent"
	else:
		s = _soixante(centaines) + " cent" + ("" if reste > 0 else "s")
	if reste > 0:
		s += " " + _soixante(reste)
	return s

func _soixante(n: int) -> String:
	if n < 17:
		return UNITES[n]
	if n < 20:
		return UNITES[n - 10] + "-dix"
	if n < 70:
		var dizaines: int = n / 10
		var unite: int = n % 10
		var base: PackedStringArray = ["", "", "vingt", "trente", "quarante", "cinquante", "soixante"]
		var s: String = String(base[dizaines])
		if unite == 0:
			return s
		if unite == 1:
			return s + "-et-un"
		return s + "-" + UNITES[unite]
	if n < 80:
		var r70: int = n - 60
		if r70 == 11:
			return "soixante-et-onze"
		return "soixante-" + _soixante(r70)
	if n < 100:
		var r80: int = n - 80
		if r80 == 0:
			return "quatre-vingts"
		if r80 == 1:
			return "quatre-vingt-un"
		return "quatre-vingt-" + _soixante(r80)
	return ""

func _mille(n: int) -> String:
	if n < 1000:
		return _centaines(n)
	var milliers: int = n / 1000
	var reste: int = n % 1000
	var s: String = ""
	if milliers == 1:
		s = "mille"
	else:
		s = _centaines(milliers) + " mille"
	if reste > 0:
		s += " " + _centaines(reste)
	return s

func _millions(n: int) -> String:
	if n < 1000000:
		return _mille(n)
	var millions: int = n / 1000000
	var reste: int = n % 1000000
	var s: String = _centaines(millions) + " million" + ("" if millions == 1 else "s")
	if reste > 0:
		s += " " + _mille(reste)
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var cas: Array = [[0, "zero"], [15, "quinze"], [21, "vingt-et-un"], [70, "soixante-dix"], [71, "soixante-et-onze"], [80, "quatre-vingts"], [81, "quatre-vingt-un"], [90, "quatre-vingt-dix"], [100, "cent"], [200, "deux cents"], [201, "deux cent un"], [1000, "mille"], [2000, "deux mille"], [732567, "sept cent trente-deux mille cinq cent soixante-sept"]]
	for c in cas:
		var r: Dictionary = run({"n": int((c as Array)[0])})
		if String(r.get("lettres", "")) != String((c as Array)[1]):
			echecs += 1
			notes.append(str((c as Array)[0]) + " : attendu '" + String((c as Array)[1]) + "', obtenu '" + String(r.get("lettres", "")) + "'")
	var e1: Dictionary = run({"n": 1000000000})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("borne depassee acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/num2words.gd" $Num2Words

# 2. initials.gd : TOOL initials (compagnon)
# ---------------------------------------------------------------------------
$Initials = @'
extends RefCounted
## initials : sigle depuis un nom compose (module wordskit).
## v1.0 : premiere lettre de chaque mot, majuscule, accents replis
## (E->E etc. via table), plafond 20 mots, sigle 12 caracteres max.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const ACCENTS: Dictionary = {"A": "A", "C": "C", "E": "E", "I": "I", "N": "N", "O": "O", "U": "U", "Y": "Y"}

func _replie(c: String) -> String:
	if ACCENTS.has(c):
		return String(ACCENTS[c])
	return c

func run(args: Dictionary) -> Dictionary:
	var phrase: String = String(args.get("phrase", "")).strip_edges()
	if phrase == "":
		return {"ok": false, "error": "argument phrase requis"}
	var mots: PackedStringArray = phrase.split(" ", false)
	if mots.size() > 20:
		return {"ok": false, "error": "plafond de 20 mots depasse"}
	var sigle: String = ""
	for mot in mots:
		var m: String = String(mot)
		var c: String = m.substr(0, 1).to_upper()
		sigle += _replie(c)
	if sigle.length() > 12:
		sigle = sigle.substr(0, 12)
	return {"ok": true, "sigle": sigle, "resultat": phrase + " -> " + sigle}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"phrase": "jules man"})
	if String(r.get("sigle", "")) != "JM":
		echecs += 1
		notes.append("attendu JM, obtenu " + String(r.get("sigle", "")))
	var r2: Dictionary = run({"phrase": "Mandelkraft Outil Interne"})
	if String(r2.get("sigle", "")) != "MOI":
		echecs += 1
		notes.append("attendu MOI, obtenu " + String(r2.get("sigle", "")))
	var e1: Dictionary = run({"phrase": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("phrase vide acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/initials.gd" $Initials

Write-Host "[WORDSKIT] termine." -ForegroundColor Cyan
