# ============================================================================
#  build_mandelkraft_statmath.ps1 - MONOLITHE DISPERSION STATISTIQUE v1.1
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.1 : REPOSITIONNEMENT apres verification anti-doublon : le TOOL
#  stat_report de numkit (ex-statkit, fusion v6.41) fournit deja min,
#  max, moyenne, p50, p90, p95 sur des series enregistrees (user://
#  ia/stats.json). statmath ne fait QUE ce que stat_report ne fait pas,
#  sur une liste fournie ad hoc (rien n'est enregistre) : variance,
#  ecart-type, coefficient de variation et histogramme. Les champs
#  min / max / moyenne / mediane ont ete retires de stats_basic.
#  TOOL stats_basic : n, somme, variance, ecart-type (population),
#  coefficient de variation. TOOL compagnon stats_buckets : histogramme
#  a N seaux a bornes egales avec barres ascii. Plafond 10000 valeurs.
#  ascii pur, typage strict, pas de lambda (tri natif).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "stats_basic":
#        var sb_path: String = "res://addons/mandelkrafter/ai/tools/stats_basic.gd"
#        if not ResourceLoader.exists(sb_path):
#            return "ERROR: module statmath absent (executez build_mandelkraft_statmath.ps1)."
#        var sb: RefCounted = load(sb_path).new()
#        var sb_res: Dictionary = sb.call("run", args)
#        if not bool(sb_res.get("ok", false)):
#            return "ERROR: " + String(sb_res.get("error", ""))
#        return "OK: " + String(sb_res.get("resultat", ""))
#    "stats_buckets": (meme pattern avec addons/mandelkrafter/ai/tools/stats_buckets.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_statmath-v1-1"
# title: "build_mandelkraft_statmath.ps1 (v1.1)"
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

Write-Host "[STATMATH] installation du module dispersion statistique v1.1..." -ForegroundColor Cyan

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

# 1. stats_basic.gd : TOOL stats_basic
# ---------------------------------------------------------------------------
$StatsBasic = @'
extends RefCounted
## stats_basic : dispersion statistique (module statmath).
## v1.1 : complete stat_report de numkit (min / max / moyenne /
## percentiles sur series enregistrees) sans le recouvrir : calcule ici
## la DISPERSION d une liste fournie ad hoc, sans rien enregistrer.
## Retour : n, somme, variance (population), ecart-type, coefficient de
## variation. Plafond 10000 valeurs, validation numerique stricte.
## ascii pur.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	var valeurs: Array = []
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var somme: float = 0.0
	for v in valeurs:
		somme += float(v)
	var moyenne: float = somme / float(valeurs.size())
	var variance: float = 0.0
	for v in valeurs:
		variance += (float(v) - moyenne) * (float(v) - moyenne)
	variance /= float(valeurs.size())
	var ecart: float = sqrt(variance)
	var cv: float = 0.0 if moyenne == 0.0 else ecart / absf(moyenne)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("n=" + str(valeurs.size()) + "  somme=" + str(snappedf(somme, 0.001)))
	lignes.append("variance=" + str(snappedf(variance, 0.001)) + "  ecart-type=" + str(snappedf(ecart, 0.001)))
	lignes.append("coef-variation=" + str(snappedf(cv, 0.001)))
	return {"ok": true, "n": valeurs.size(), "somme": somme, "variance": variance, "ecart_type": ecart, "coef_variation": cv, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"valeurs": [2, 4, 4, 4, 5, 5, 7, 9]})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("basic : echec")
	else:
		if str(snappedf(float(r.get("variance", 0.0)), 0.001)) != "4":
			echecs += 1
			notes.append("basic : variance incorrecte (attendu 4)")
		if str(snappedf(float(r.get("ecart_type", 0.0)), 0.001)) != "2":
			echecs += 1
			notes.append("basic : ecart-type incorrect (attendu 2)")
	var r2: Dictionary = run({"valeurs": [5, 5]})
	if float(r2.get("coef_variation", -1.0)) != 0.0:
		echecs += 1
		notes.append("basic : coefficient de variation incorrect")
	var e1: Dictionary = run({"valeurs": ["a"]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeur non numerique acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/stats_basic.gd" $StatsBasic

# 2. stats_buckets.gd : TOOL stats_buckets (compagnon)
# ---------------------------------------------------------------------------
$StatsBuckets = @'
extends RefCounted
## stats_buckets : histogramme a seaux (module statmath).
## v1.0 : repartit les valeurs dans N seaux a bornes egales entre min et
## max, barres ascii proportionnelles. Plafond 10000 valeurs, 2..32
## seaux. ascii pur, typage strict.

const PLAFOND: int = 10000

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("valeurs", [])
	if not (brut is Array) or (brut as Array).is_empty():
		return {"ok": false, "error": "argument valeurs manquant ou vide"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " valeurs depasse"}
	var seaux: int = clampi(int(args.get("seaux", 8)), 2, 32)
	var valeurs: PackedFloat64Array = PackedFloat64Array()
	for v in brut as Array:
		if not (v is float) and not (v is int):
			return {"ok": false, "error": "valeur non numerique : " + str(v)}
		valeurs.append(float(v))
	var mini: float = valeurs.min()
	var maxi: float = valeurs.max()
	var largeur: float = (maxi - mini) / float(seaux)
	if largeur <= 0.0:
		largeur = 1.0
	var comptes: PackedInt64Array = PackedInt64Array()
	comptes.resize(seaux)
	for v in valeurs:
		var index: int = int((v - mini) / largeur)
		if index >= seaux:
			index = seaux - 1
		comptes[index] += 1
	var maximum_compte: int = comptes.max()
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("histogramme : " + str(valeurs.size()) + " valeur(s), " + str(seaux) + " seaux, bornes [" + str(snappedf(mini, 0.001)) + " ; " + str(snappedf(maxi, 0.001)) + "]")
	for i in range(seaux):
		var borne_b: float = mini + float(i + 1) * largeur
		var barre: String = ""
		if maximum_compte > 0:
			barre = "#".repeat(int(round(float(comptes[i]) / float(maximum_compte) * 30.0)))
		lignes.append("  [" + str(snappedf(mini + float(i) * largeur, 0.001)) + " ; " + str(snappedf(borne_b, 0.001)) + ") : " + str(comptes[i]) + " " + barre)
	return {"ok": true, "comptes": Array(comptes), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var valeurs: Array = []
	for i in range(100):
		valeurs.append(i)
	var r: Dictionary = run({"valeurs": valeurs, "seaux": 4})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("buckets : echec")
	else:
		var comptes: Array = r.get("comptes", [])
		if comptes.size() != 4 or int(comptes[0]) != 25:
			echecs += 1
			notes.append("buckets : repartition incorrecte")
	var e1: Dictionary = run({"valeurs": [], "seaux": 4})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("valeurs vides acceptees")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/stats_buckets.gd" $StatsBuckets

Write-Host "[STATMATH] termine." -ForegroundColor Cyan
