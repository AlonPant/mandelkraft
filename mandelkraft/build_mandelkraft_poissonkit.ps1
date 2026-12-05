# ============================================================================
#  build_mandelkraft_poissonkit.ps1 - MONOLITHE DISTRIBUTIONS DE POISSON v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL poisson_disk : echantillonnage de disque de poisson
#  (blue noise, Mitchell s best-candidate simplifie) dans un rectangle
#  : points regulierement espaces, ideal pour placer arbres, ennemis,
#  etoiles. Complement de SpatialGrid (spatialkit, requetes
#  spatiales) : ici on CREE les positions, la grille les INTERROGE.
#  TOOL compagnon poisson_rand : tirages selon une loi de poisson
#  (lambda, graine LCG famille rngkit). Plafonds : 2000 points, 20000
#  essais. Calcul pur : aucune ecriture fichier. ascii pur, typage
#  strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "poisson_disk":
#        var pd_path: String = "res://addons/mandelkrafter/ai/tools/poisson_disk.gd"
#        if not ResourceLoader.exists(pd_path):
#            return "ERROR: module poissonkit absent (executez build_mandelkraft_poissonkit.ps1)."
#        var pd: RefCounted = load(pd_path).new()
#        var pd_res: Dictionary = pd.call("run", args)
#        if not bool(pd_res.get("ok", false)):
#            return "ERROR: " + String(pd_res.get("error", ""))
#        return "OK: " + String(pd_res.get("resultat", ""))
#    "poisson_rand": (meme pattern avec addons/mandelkrafter/ai/tools/poisson_rand.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_poissonkit-v1-0"
# title: "build_mandelkraft_poissonkit.ps1 (v1.0)"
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

Write-Host "[POISSONKIT] installation du module distributions de poisson v1.0..." -ForegroundColor Cyan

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

# 1. poisson_disk.gd : TOOL poisson_disk
# ---------------------------------------------------------------------------
$PoissonDisk = @'
extends RefCounted
## poisson_disk : echantillonnage de disque de poisson (module poissonkit).
## v1.0 : N points dans un rectangle [0,largeur] x [0,hauteur] avec
## distance minimale r. Methode candidats multiples : pour chaque
## point, on garde le candidat le plus eloigne des points deja places
## (approximation de blue noise). Plafonds 2000 points, 20000 essais.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_POINTS: int = 2000
const PLAFOND_ESSAIS: int = 20000
const CANDIDATS: int = 10
var _graine: int = 0

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) & 0x7FFFFFFF
	return _graine

func _alea() -> float:
	return float(_suivant() & 0xFFFF) / 65536.0

## distance minimale du candidat aux points deja places.
func _distance_min(px: float, py: float, points: Array) -> float:
	var dmin: float = INF
	for p in points:
		var dx: float = px - float((p as Array)[0])
		var dy: float = py - float((p as Array)[1])
		var d: float = sqrt(dx * dx + dy * dy)
		if d < dmin:
			dmin = d
	return dmin

func run(args: Dictionary) -> Dictionary:
	var n: int = clampi(int(args.get("n", 20)), 1, PLAFOND_POINTS)
	var largeur: float = float(args.get("largeur", 100.0))
	var hauteur: float = float(args.get("hauteur", 100.0))
	var r: float = float(args.get("r_min", 0.0))
	if largeur <= 0.0 or hauteur <= 0.0:
		return {"ok": false, "error": "largeur et hauteur doivent etre positives"}
	if r < 0.0:
		return {"ok": false, "error": "r_min doit etre positif ou nul"}
	_graine = int(args.get("graine", 42)) & 0x7FFFFFFF
	if _graine == 0:
		_graine = 42
	var points: Array = []
	var essais: int = 0
	while points.size() < n and essais < PLAFOND_ESSAIS:
		essais += 1
		var meilleur: Array = []
		var dmeilleur: float = -1.0
		for c in range(CANDIDATS):
			if essais >= PLAFOND_ESSAIS:
				break
			essais += 1
			var cx: float = _alea() * largeur
			var cy: float = _alea() * hauteur
			var d: float = _distance_min(cx, cy, points)
			if d > dmeilleur:
				dmeilleur = d
				meilleur = [snappedf(cx, 0.001), snappedf(cy, 0.001)]
		if r > 0.0 and dmeilleur < r:
			continue
		points.append(meilleur)
	return {"ok": true, "points": points, "essais": essais, "resultat": str(points.size()) + " point(s) places en " + str(essais) + " essai(s)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"n": 10, "largeur": 100.0, "hauteur": 100.0, "graine": 3})
	var pts: Array = r.get("points", []) as Array
	if pts.size() != 10:
		echecs += 1
		notes.append("10 points attendus, obtenu " + str(pts.size()))
	var r2: Dictionary = run({"n": 10, "largeur": 100.0, "hauteur": 100.0, "graine": 3})
	if str(r.get("points")) != str(r2.get("points")):
		echecs += 1
		notes.append("meme graine : points differents")
	var r3: Dictionary = run({"n": 5, "largeur": 100.0, "hauteur": 100.0, "r_min": 30.0, "graine": 3})
	var ok_dist: bool = true
	var p3: Array = r3.get("points", []) as Array
	for i in range(p3.size()):
		for j in range(i + 1, p3.size()):
			var dx: float = float((p3[i] as Array)[0]) - float((p3[j] as Array)[0])
			var dy: float = float((p3[i] as Array)[1]) - float((p3[j] as Array)[1])
			if sqrt(dx * dx + dy * dy) < 30.0:
				ok_dist = false
	if not ok_dist:
		echecs += 1
		notes.append("distance minimale r_min=30 non respectee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/poisson_disk.gd" $PoissonDisk

# 2. poisson_rand.gd : TOOL poisson_rand (compagnon)
# ---------------------------------------------------------------------------
$PoissonRand = @'
extends RefCounted
## poisson_rand : tirages selon une loi de poisson (module poissonkit).
## v1.0 : algorithme de Knuth : produit U tant que L > exp(-lambda).
## lambda 0.0..100.0, nb tirages 1..1000, graine LCG famille rngkit.
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_TIRAGES: int = 1000
var _graine: int = 0

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) & 0x7FFFFFFF
	return _graine

func _alea() -> float:
	return float(_suivant() & 0xFFFF) / 65536.0

## un tirage de poisson par la methode de Knuth.
func _tirage(lambda: float) -> int:
	var l: float = exp(-lambda)
	var k: int = 0
	var p: float = 1.0
	while p > l:
		k += 1
		p *= _alea()
	return k - 1

func run(args: Dictionary) -> Dictionary:
	var lambda: float = float(args.get("lambda", 3.0))
	var nb: int = clampi(int(args.get("nb", 10)), 1, PLAFOND_TIRAGES)
	if lambda < 0.0 or lambda > 100.0:
		return {"ok": false, "error": "lambda doit etre compris entre 0 et 100"}
	_graine = int(args.get("graine", 42)) & 0x7FFFFFFF
	if _graine == 0:
		_graine = 42
	var tirages: PackedInt32Array = PackedInt32Array()
	var somme: int = 0
	for i in range(nb):
		var v: int = _tirage(lambda)
		tirages.append(v)
		somme += v
	var moyenne: float = float(somme) / float(nb)
	return {"ok": true, "tirages": Array(tirages), "moyenne": snappedf(moyenne, 0.001), "resultat": str(nb) + " tirage(s), moyenne " + str(snappedf(moyenne, 0.001)) + " (lambda=" + str(lambda) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"lambda": 3.0, "nb": 200, "graine": 5})
	var t: Array = r.get("tirages", []) as Array
	if t.size() != 200:
		echecs += 1
		notes.append("200 tirages attendus")
	var moy: float = float(r.get("moyenne", -1.0))
	if moy < 1.5 or moy > 4.5:
		echecs += 1
		notes.append("moyenne loin de lambda=3 : " + str(moy))
	var r2: Dictionary = run({"lambda": 3.0, "nb": 200, "graine": 5})
	if str(r.get("tirages")) != str(r2.get("tirages")):
		echecs += 1
		notes.append("meme graine : tirages differents")
	var e1: Dictionary = run({"lambda": -1.0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("lambda negatif accepte")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/poisson_rand.gd" $PoissonRand

Write-Host "[POISSONKIT] termine." -ForegroundColor Cyan
