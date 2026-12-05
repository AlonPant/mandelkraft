# ============================================================================
#  build_mandelkraft_hullkit.ps1 - MONOLITHE ENVELOPPE CONVEXE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL hull_convexe : enveloppe convexe par chaine monotone
#  d Andrew (O(n log n)), plafond 1000 points. TOOL compagnon
#  hull_diametre : plus grande distance entre deux points de
#  l enveloppe (paire la plus eloignee). Complement de geomkit
#  (polygon_area : aire, perimetre, point dans polygone) : ici on
#  CONSTRUIT le polygone. Calcul pur : aucune ecriture fichier. ascii
#  pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "hull_convexe":
#        var hc_path: String = "res://addons/mandelkrafter/ai/tools/hull_convexe.gd"
#        if not ResourceLoader.exists(hc_path):
#            return "ERROR: module hullkit absent (executez build_mandelkraft_hullkit.ps1)."
#        var hc: RefCounted = load(hc_path).new()
#        var hc_res: Dictionary = hc.call("run", args)
#        if not bool(hc_res.get("ok", false)):
#            return "ERROR: " + String(hc_res.get("error", ""))
#        return "OK: " + String(hc_res.get("resultat", ""))
#    "hull_diametre": (meme pattern avec addons/mandelkrafter/ai/tools/hull_diametre.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_hullkit-v1-0"
# title: "build_mandelkraft_hullkit.ps1 (v1.0)"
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

Write-Host "[HULLKIT] installation du module enveloppe convexe v1.0..." -ForegroundColor Cyan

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

# 1. hull_convexe.gd : TOOL hull_convexe
# ---------------------------------------------------------------------------
$HullConvexe = @'
extends RefCounted
## hull_convexe : enveloppe convexe (module hullkit).
## v1.0 : chaine monotone d Andrew. points = [[x, y], ...], plafond
## 1000 points, coordonnees -1000000..1000000. Retourne les sommets
## de l enveloppe en sens antihoraire (doublons de surface exclus).
## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND_POINTS: int = 1000
const PLAFOND_COORD: float = 1000000.0

## produit vectoriel (b-a) x (c-a) : > 0 = tourne a gauche.
func _croise(a: Array, b: Array, c: Array) -> float:
	return (float(b[0]) - float(a[0])) * (float(c[1]) - float(a[1])) - (float(b[1]) - float(a[1])) * (float(c[0]) - float(a[0]))

## tri : x croissant, puis y croissant (comparateur nomme, pas de lambda).
func _cmp_points(p: Array, q: Array) -> bool:
	var px: float = float(p[0])
	var qx: float = float(q[0])
	if px != qx:
		return px < qx
	return float(p[1]) < float(q[1])

func _tri_points(points: Array) -> Array:
	var copies: Array = points.duplicate(true)
	var n: int = copies.size()
	for i in range(1, n):
		var cle: Array = copies[i]
		var j: int = i - 1
		while j >= 0 and _cmp_points(cle, copies[j]):
			copies[j + 1] = copies[j]
			j -= 1
		copies[j + 1] = cle
	return copies

func run(args: Dictionary) -> Dictionary:
	var points_bruts: Array = args.get("points", []) as Array
	if points_bruts.size() < 3:
		return {"ok": false, "error": "au moins 3 points requis"}
	if points_bruts.size() > PLAFOND_POINTS:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
	for p in points_bruts:
		var pt: Array = p as Array
		if pt == null or pt.size() != 2:
			return {"ok": false, "error": "chaque point doit etre [x, y]"}
		if absf(float(pt[0])) > PLAFOND_COORD or absf(float(pt[1])) > PLAFOND_COORD:
			return {"ok": false, "error": "coordonnees hors bornes (+/-" + str(PLAFOND_COORD) + ")"}
	var tries: Array = _tri_points(points_bruts)
	var inferieure: Array = []
	for p in tries:
		while inferieure.size() >= 2 and _croise(inferieure[inferieure.size() - 2], inferieure[inferieure.size() - 1], p) <= 0.0:
			inferieure.remove_at(inferieure.size() - 1)
		inferieure.append(p)
	var superieure: Array = []
	var i: int = tries.size() - 1
	while i >= 0:
		var p2: Array = tries[i]
		while superieure.size() >= 2 and _croise(superieure[superieure.size() - 2], superieure[superieure.size() - 1], p2) <= 0.0:
			superieure.remove_at(superieure.size() - 1)
		superieure.append(p2)
		i -= 1
	inferieure.remove_at(inferieure.size() - 1)
	superieure.remove_at(superieure.size() - 1)
	var enveloppe: Array = []
	for p in inferieure:
		enveloppe.append(p)
	for p in superieure:
		enveloppe.append(p)
	if enveloppe.size() < 3:
		return {"ok": true, "enveloppe": enveloppe, "resultat": "points alignes : pas d enveloppe a 2 dimensions (" + str(enveloppe.size()) + " sommet(s) extreme(s))"}
	return {"ok": true, "enveloppe": enveloppe, "sommets": enveloppe.size(), "resultat": str(enveloppe.size()) + " sommet(s) en sens antihoraire"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [4, 0], [4, 4], [0, 4], [2, 2], [1, 3]]})
	var e: Array = r.get("enveloppe", []) as Array
	if e.size() != 4:
		echecs += 1
		notes.append("carre : 4 sommets attendus, obtenu " + str(e.size()))
	var r2: Dictionary = run({"points": [[0, 0], [1, 1], [2, 2]]})
	if int(r2.get("sommets", 3)) >= 3:
		echecs += 1
		notes.append("points alignes : enveloppe 2D refusee attendue")
	var e1: Dictionary = run({"points": [[0, 0], [1, 1]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("2 points acceptes (3 requis)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/hull_convexe.gd" $HullConvexe

# 2. hull_diametre.gd : TOOL hull_diametre (compagnon)
# ---------------------------------------------------------------------------
$HullDiametre = @'
extends RefCounted
## hull_diametre : plus grande distance de l enveloppe (module hullkit).
## v1.0 : calcule l enveloppe puis la paire de sommets les plus
## eloignes (parcours force sur l enveloppe seulement, plafond 1000
## points d entree). Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND_POINTS: int = 1000

func run(args: Dictionary) -> Dictionary:
	var points_bruts: Array = args.get("points", []) as Array
	if points_bruts.size() < 2:
		return {"ok": false, "error": "au moins 2 points requis"}
	if points_bruts.size() > PLAFOND_POINTS:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
	var hull: Dictionary = {"ok": false}
	var hulleur: RefCounted = load("res://addons/mandelkrafter/ai/tools/hull_convexe.gd").new()
	if points_bruts.size() >= 3:
		hull = (hulleur as Object).call("run", {"points": points_bruts})
	var sommets: Array = []
	if bool(hull.get("ok", false)) and int(hull.get("sommets", 0)) >= 3:
		sommets = hull.get("enveloppe", []) as Array
	else:
		sommets = points_bruts
	var dmax: float = -1.0
	var ia: int = 0
	var ib: int = 0
	for i in range(sommets.size()):
		for j in range(i + 1, sommets.size()):
			var dx: float = float((sommets[i] as Array)[0]) - float((sommets[j] as Array)[0])
			var dy: float = float((sommets[i] as Array)[1]) - float((sommets[j] as Array)[1])
			var d: float = dx * dx + dy * dy
			if d > dmax:
				dmax = d
				ia = i
				ib = j
	if dmax < 0.0:
		return {"ok": false, "error": "aucune paire calculable"}
	return {"ok": true, "distance": snappedf(sqrt(dmax), 0.0001), "paire": [sommets[ia], sommets[ib]], "resultat": "diametre : " + str(snappedf(sqrt(dmax), 0.0001))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [3, 4], [1, 1], [2, 2]]})
	if absf(float(r.get("distance", 0.0)) - 5.0) > 0.001:
		echecs += 1
		notes.append("diametre attendu 5.0 (0,0)-(3,4), obtenu " + str(r.get("distance")))
	var r2: Dictionary = run({"points": [[0, 0], [10, 0]]})
	if absf(float(r2.get("distance", 0.0)) - 10.0) > 0.001:
		echecs += 1
		notes.append("2 points : diametre attendu 10.0")
	var e1: Dictionary = run({"points": [[0, 0]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("1 point accepte (2 requis)")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/hull_diametre.gd" $HullDiametre

Write-Host "[HULLKIT] termine." -ForegroundColor Cyan
