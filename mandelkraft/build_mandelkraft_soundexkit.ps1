# ============================================================================
#  build_mandelkraft_soundexkit.ps1 - MONOLITHE PHONETIQUE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL soundex : code phonetique americain standard (4 car).
#  TOOL compagnon name_dedupe : regroupe une liste de noms par code
#  soundex identique (doublons phonetiques de noms, complement de
#  dup_scan qui lui compare les contenus de fichiers, et de levkit
#  qui mesure la distance d edition). Plafond 500 noms. Calcul pur :
#  aucune ecriture fichier. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "soundex":
#        var sx_path: String = "res://addons/mandelkrafter/ai/tools/soundex.gd"
#        if not ResourceLoader.exists(sx_path):
#            return "ERROR: module soundexkit absent (executez build_mandelkraft_soundexkit.ps1)."
#        var sx: RefCounted = load(sx_path).new()
#        var sx_res: Dictionary = sx.call("run", args)
#        if not bool(sx_res.get("ok", false)):
#            return "ERROR: " + String(sx_res.get("error", ""))
#        return "OK: " + String(sx_res.get("resultat", ""))
#    "name_dedupe": (meme pattern avec addons/mandelkrafter/ai/tools/name_dedupe.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_soundexkit-v1-0"
# title: "build_mandelkraft_soundexkit.ps1 (v1.0)"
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

Write-Host "[SOUNDEXKIT] installation du module phonetique v1.0..." -ForegroundColor Cyan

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

# 1. soundex.gd : TOOL soundex
# ---------------------------------------------------------------------------
$Soundex = @'
extends RefCounted
## soundex : code phonetique americain, variante standard (module soundexkit).
## v1.0 : premiere lettre conservee, consonnes codees 1-6, doublons
## adjacents collapses, voyelles A E I O U Y coupent (H et W non),
## remplissage a 4 caracteres. Lettres non ascii ignorees. ascii pur,
## typage strict.

func _code_lettre(c: String) -> String:
	if ["B", "F", "P", "V"].has(c):
		return "1"
	if ["C", "G", "J", "K", "Q", "S", "X", "Z"].has(c):
		return "2"
	if ["D", "T"].has(c):
		return "3"
	if c == "L":
		return "4"
	if ["M", "N"].has(c):
		return "5"
	if c == "R":
		return "6"
	return ""

func run(args: Dictionary) -> Dictionary:
	var nom: String = String(args.get("nom", "")).to_upper().strip_edges()
	if nom == "":
		return {"ok": false, "error": "argument nom requis"}
	var premier: String = ""
	var codes: PackedStringArray = PackedStringArray()
	for c in nom:
		var cl: String = String(c)
		if cl < "A" or cl > "Z":
			continue
		if premier == "":
			premier = cl
			continue
		var code: String = _code_lettre(cl)
		if code == "":
			continue
		if codes.is_empty() or String(codes[codes.size() - 1]) != code:
			codes.append(code)
	var s: String = premier
	for code in codes:
		if s.length() >= 4:
			break
		s += String(code)
	while s.length() < 4:
		s += "0"
	return {"ok": true, "code": s, "resultat": nom + " -> " + s}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"nom": "Robert"})
	if String(r.get("code", "")) != "R163":
		echecs += 1
		notes.append("Robert : attendu R163, obtenu " + String(r.get("code", "")))
	var r2: Dictionary = run({"nom": "Rupert"})
	if String(r2.get("code", "")) != "R163":
		echecs += 1
		notes.append("Rupert : attendu R163 (homophone de Robert)")
	var r3: Dictionary = run({"nom": "Ashcraft"})
	if String(r3.get("code", "")) != "A261":
		echecs += 1
		notes.append("Ashcraft : attendu A261, obtenu " + String(r3.get("code", "")))
	var e1: Dictionary = run({"nom": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("nom vide accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/soundex.gd" $Soundex

# 2. name_dedupe.gd : TOOL name_dedupe (compagnon)
# ---------------------------------------------------------------------------
$NameDedupe = @'
extends RefCounted
## name_dedupe : doublons phonetiques de noms (module soundexkit).
## v1.0 : regroupe une liste de noms par code soundex identique et
## retourne les groupes de taille >= 2. Complement de dup_scan
## (contenus de fichiers) et de levkit (distance d edition).
## Plafond 500 noms. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict. Comparateur nomme (pas de lambda).

const PLAFOND: int = 500

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("noms", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument noms requis"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " noms depasse"}
	var sx: RefCounted = load("res://addons/mandelkrafter/ai/tools/soundex.gd").new()
	var groupes: Dictionary = {}
	for n in brut as Array:
		var nom: String = String(n).strip_edges()
		if nom == "":
			continue
		var r: Dictionary = sx.call("run", {"nom": nom})
		if not bool(r.get("ok", false)):
			continue
		var code: String = String(r.get("code", ""))
		if not groupes.has(code):
			groupes[code] = []
		(groupes[code] as Array).append(nom)
	var doublons: Array = []
	for code in groupes:
		var g: Array = groupes[code]
		if (g as Array).size() >= 2:
			doublons.append({"code": String(code), "noms": g})
	doublons.sort_custom(_compare_groupes)
	return {"ok": true, "groupes": doublons, "n_groupes": doublons.size(), "resultat": str(doublons.size()) + " groupe(s) de doublons phonetiques"}

## comparateur nomme (convention : pas de lambda) : groupe le plus peuple d abord.
func _compare_groupes(a: Dictionary, b: Dictionary) -> bool:
	return (a.get("noms", []) as Array).size() > (b.get("noms", []) as Array).size()

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"noms": ["Robert", "Rupert", "Margaret", "Marguerite", "Pierre"]})
	if int(r.get("n_groupes", -1)) != 2:
		echecs += 1
		notes.append("attendu 2 groupes, obtenu " + str(r.get("n_groupes", -1)))
	var r2: Dictionary = run({"noms": ["Alpha", "Beta", "Gamma"]})
	if int(r2.get("n_groupes", -1)) != 0:
		echecs += 1
		notes.append("noms distincts : groupes inattendus")
	var e1: Dictionary = run({"noms": []})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("liste vide acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/name_dedupe.gd" $NameDedupe

Write-Host "[SOUNDEXKIT] termine." -ForegroundColor Cyan
