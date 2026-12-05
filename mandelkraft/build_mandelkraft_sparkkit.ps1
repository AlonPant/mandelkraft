# ============================================================================
#  build_mandelkraft_sparkkit.ps1 - MONOLITHE MINI-GRAPHIQUES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL sparkline : mini-graphique sur une ligne (8 niveaux
#  ascii), plafond 512 valeurs (aligne sur les series de stat_report).
#  TOOL compagnon progress_bar : barre ascii [####----] avec
#  pourcentage, largeur 10..80. Complements de stat_report (chiffres)
#  et de stats_buckets (histogramme vertical) : rendus horizontaux
#  compacts. Calcul pur : aucune ecriture fichier. ascii pur, typage
#  strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "sparkline":
#        var sp_path: String = "res://addons/mandelkrafter/ai/tools/sparkline.gd"
#        if not ResourceLoader.exists(sp_path):
#            return "ERROR: module sparkkit absent (executez build_mandelkraft_sparkkit.ps1)."
#        var sp: RefCounted = load(sp_path).new()
#        var sp_res: Dictionary = sp.call("run", args)
#        if not bool(sp_res.get("ok", false)):
#            return "ERROR: " + String(sp_res.get("error", ""))
#        return "OK: " + String(sp_res.get("resultat", ""))
#    "progress_bar": (même pattern avec addons/mandelkrafter/ai/tools/progress_bar.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_sparkkit-v1-0"
# title: "build_mandelkraft_sparkkit.ps1 (v1.0)"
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

Write-Host "[SPARKKIT] installation du module mini-graphiques v1.0..." -ForegroundColor Cyan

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

# 1. sparkline.gd : TOOL sparkline
# ---------------------------------------------------------------------------
$Sparkline = @'
extends RefCounted
## sparkline : mini-graphique sur une ligne (module sparkkit).
## v1.0 : 8 niveaux ascii (" .:-=+*#@"), echelle min..max, plafond
## 512 valeurs (aligne sur les series de stat_report). Calcul pur :
## aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 512
const NIVEAUX: String = " .:-=+*@"

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	var valeurs: PackedFloat64Array = PackedFloat64Array()
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var mini: float = valeurs.min()
	var maxi: float = valeurs.max()
	var etendue: float = maxi - mini
	var ligne: String = ""
	for v in valeurs:
		var niveau: int = 0
		if etendue > 0.0:
			niveau = int(round((v - mini) / etendue * 7.0))
		ligne += NIVEAUX[niveau]
	return {"ok": true, "ligne": ligne, "min": mini, "max": maxi, "resultat": ligne}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeurs": [0, 1, 2, 3, 4, 5, 6, 7]})
	if String(r.get("ligne", "")) != " .:-=+*@":
		echecs += 1
		notes.append("echelle complete : attendu ' .:-=+*@', obtenu '" + String(r.get("ligne", "")) + "'")
	var r2: Dictionary = run({"valeurs": [5, 5, 5]})
	if String(r2.get("ligne", "")) != "   ":
		echecs += 1
		notes.append("valeurs constantes : attendu espaces")
	var e1: Dictionary = run({"valeurs": ["x"]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeur non numerique acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sparkline.gd" $Sparkline

# 2. progress_bar.gd : TOOL progress_bar (compagnon)
# ---------------------------------------------------------------------------
$ProgressBar = @'
extends RefCounted
## progress_bar : barre de progression ascii (module sparkkit).
## v1.0 : "[#####-----] 42%" avec largeur interieure 10..80 (defaut
## 40), caracteres pleins/vides parametrables. Calcul pur : aucune
## ecriture fichier. ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var valeur: float = float(args.get("valeur", 0.0))
	var maximum: float = float(args.get("max", 100.0))
	var largeur: int = clampi(int(args.get("largeur", 40)), 10, 80)
	var plein: String = String(args.get("plein", "#"))
	var vide: String = String(args.get("vide", "-"))
	if maximum <= 0.0:
		return {"ok": false, "error": "max doit etre strictement positif"}
	if plein.length() != 1 or vide.length() != 1:
		return {"ok": false, "error": "plein et vide doivent etre des caracteres uniques"}
	var ratio: float = clampf(valeur / maximum, 0.0, 1.0)
	var pleins: int = int(round(ratio * float(largeur)))
	var barre: String = plein.repeat(pleins) + vide.repeat(largeur - pleins)
	var pct: int = int(round(ratio * 100.0))
	var rendu: String = "[" + barre + "] " + str(pct) + "%"
	return {"ok": true, "barre": rendu, "pct": pct, "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeur": 42, "max": 100, "largeur": 10})
	var b: String = String(r.get("barre", ""))
	if not b.begins_with("[####------]") or not b.ends_with("42%"):
		echecs += 1
		notes.append("42% : barre incorrecte : " + b)
	var r2: Dictionary = run({"valeur": 150, "max": 100, "largeur": 10})
	if not String(r2.get("barre", "")).contains("[##########]"):
		echecs += 1
		notes.append("ratio sature : doit etre borne a 100%")
	var r3: Dictionary = run({"valeur": -5, "max": 100, "largeur": 10})
	if not String(r3.get("barre", "")).contains("[----------]"):
		echecs += 1
		notes.append("ratio negatif : doit etre borne a 0%")
	var e1: Dictionary = run({"valeur": 1, "max": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("max nul accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/progress_bar.gd" $ProgressBar

Write-Host "[SPARKKIT] termine." -ForegroundColor Cyan
