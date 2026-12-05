# ============================================================================
#  build_mandelkraft_romankit.ps1 - MONOLITHE CHIFFRES ROMAINS v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL roman_to_int : conversion stricte (soustractions IV, IX,
#  XL, XC, CD, CM admises ; formes non canoniques refusees par
#  re-encodage de verification). TOOL compagnon int_to_roman : 1..3999.
#  Calcul pur : aucune ecriture fichier. ascii pur, typage strict,
#  pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "roman_to_int":
#        var ri_path: String = "res://addons/mandelkrafter/ai/tools/roman_to_int.gd"
#        if not ResourceLoader.exists(ri_path):
#            return "ERROR: module romankit absent (executez build_mandelkraft_romankit.ps1)."
#        var ri: RefCounted = load(ri_path).new()
#        var ri_res: Dictionary = ri.call("run", args)
#        if not bool(ri_res.get("ok", false)):
#            return "ERROR: " + String(ri_res.get("error", ""))
#        return "OK: " + String(ri_res.get("resultat", ""))
#    "int_to_roman": (même pattern avec addons/mandelkrafter/ai/tools/int_to_roman.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_romankit-v1-0"
# title: "build_mandelkraft_romankit.ps1 (v1.0)"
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

Write-Host "[ROMANKIT] installation du module chiffres romains v1.0..." -ForegroundColor Cyan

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

# 1. roman_to_int.gd : TOOL roman_to_int
# ---------------------------------------------------------------------------
$RomanToInt = @'
extends RefCounted
## roman_to_int : conversion chiffres romains -> entier (module romankit).
## v1.0 : conversion puis verification par re-encodage canonique : toute
## forme non canonique (IIII, VX, IC...) est refusee. ascii pur,
## typage strict.

const VALEURS: Dictionary = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100, "D": 500, "M": 1000}

func run(args: Dictionary) -> Dictionary:
	var s: String = String(args.get("romain", "")).to_upper().strip_edges()
	if s == "":
		return {"ok": false, "error": "argument romain requis"}
	for c in s:
		if not VALEURS.has(String(c)):
			return {"ok": false, "error": "caractere invalide : " + String(c)}
	var total: int = 0
	for i in range(s.length()):
		var v: int = int(VALEURS[String(s[i])])
		if i + 1 < s.length() and int(VALEURS[String(s[i + 1])]) > v:
			total -= v
		else:
			total += v
	if total < 1 or total > 3999:
		return {"ok": false, "error": "valeur hors bornes (1..3999) : " + str(total)}
	var canon: String = _encoder(total)
	if canon != s:
		return {"ok": false, "error": "forme non canonique : " + s + " (canonique : " + canon + ")"}
	return {"ok": true, "entier": total, "resultat": s + " = " + str(total)}

func _encoder(n: int) -> String:
	var paires: Array = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
	var s: String = ""
	var reste: int = n
	for paire in paires:
		var v: int = int(paire[0])
		while reste >= v:
			s += String(paire[1])
			reste -= v
	return s

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"romain": "MCMXCIV"})
	if int(r.get("entier", -1)) != 1994:
		echecs += 1
		notes.append("MCMXCIV : attendu 1994")
	var r2: Dictionary = run({"romain": "xiv"})
	if int(r2.get("entier", -1)) != 14:
		echecs += 1
		notes.append("xiv (minuscules) : attendu 14")
	var e1: Dictionary = run({"romain": "IIII"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("forme non canonique acceptee")
	var e2: Dictionary = run({"romain": "IC"})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("soustraction illegale acceptee")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/roman_to_int.gd" $RomanToInt

# 2. int_to_roman.gd : TOOL int_to_roman (compagnon)
# ---------------------------------------------------------------------------
$IntToRoman = @'
extends RefCounted
## int_to_roman : entier -> chiffres romains (module romankit).
## v1.0 : forme canonique, 1..3999. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 0))
	if n < 1 or n > 3999:
		return {"ok": false, "error": "n hors bornes (1..3999) : " + str(n)}
	var paires: Array = [[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"], [100, "C"], [90, "XC"], [50, "L"], [40, "XL"], [10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]]
	var s: String = ""
	var reste: int = n
	for paire in paires:
		var v: int = int(paire[0])
		while reste >= v:
			s += String(paire[1])
			reste -= v
	return {"ok": true, "romain": s, "resultat": str(n) + " = " + s}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 1994})
	if String(r.get("romain", "")) != "MCMXCIV":
		echecs += 1
		notes.append("1994 : attendu MCMXCIV")
	var r2: Dictionary = run({"n": 3999})
	if String(r2.get("romain", "")) != "MMMCMXCIX":
		echecs += 1
		notes.append("3999 : attendu MMMCMXCIX")
	var e1: Dictionary = run({"n": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("zero accepte")
	var e2: Dictionary = run({"n": 4000})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("4000 accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/int_to_roman.gd" $IntToRoman

Write-Host "[ROMANKIT] termine." -ForegroundColor Cyan
