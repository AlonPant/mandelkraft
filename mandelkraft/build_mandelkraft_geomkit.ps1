# ============================================================================
#  build_mandelkraft_geomkit.ps1 - MONOLITHE GEOMETRIE 2D v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL bresenham : liste des points d un segment sur grille
#  d entiers (algorithme de Bresenham). TOOL compagnon polygon_area :
#  aire (formule du lacet), perimetre et test point-dans-polygone
#  (ray casting). Ne recouvre ni navkit (A* sur grille), ni framekit,
#  ni gridkit : calcul geometrique pur, aucune ecriture fichier.
#  Plafonds partout. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "bresenham":
#        var br_path: String = "res://addons/mandelkrafter/ai/tools/bresenham.gd"
#        if not ResourceLoader.exists(br_path):
#            return "ERROR: module geomkit absent (executez build_mandelkraft_geomkit.ps1)."
#        var br: RefCounted = load(br_path).new()
#        var br_res: Dictionary = br.call("run", args)
#        if not bool(br_res.get("ok", false)):
#            return "ERROR: " + String(br_res.get("error", ""))
#        return "OK: " + String(br_res.get("resultat", ""))
#    "polygon_area": (meme pattern avec addons/mandelkrafter/ai/tools/polygon_area.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_geomkit-v1-0"
# title: "build_mandelkraft_geomkit.ps1 (v1.0)"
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

Write-Host "[GEOMKIT] installation du module geometrie 2D v1.0..." -ForegroundColor Cyan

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

# 1. bresenham.gd : TOOL bresenham
# ---------------------------------------------------------------------------
$Bresenham = @'
extends RefCounted
## bresenham : points d un segment sur grille d entiers (module geomkit).
## v1.0 : algorithme de Bresenham classique, toutes directions.
## Plafond 4096 par axe, 10000 points. Calcul pur : aucune ecriture
## fichier. ascii pur, typage strict.

const PLAFOND_AXE: int = 4096
const PLAFOND_POINTS: int = 10000

func run(args: Dictionary) -> Dictionary:
	var x0: int = int(args.get("x0", 0))
	var y0: int = int(args.get("y0", 0))
	var x1: int = int(args.get("x1", 0))
	var y1: int = int(args.get("y1", 0))
	if absi(x1 - x0) > PLAFOND_AXE or absi(y1 - y0) > PLAFOND_AXE:
		return {"ok": false, "error": "plafond de " + str(PLAFOND_AXE) + " par axe depasse"}
	var points: Array = []
	var dx: int = absi(x1 - x0)
	var dy: int = -absi(y1 - y0)
	var sx: int = 1 if x0 < x1 else -1
	var sy: int = 1 if y0 < y1 else -1
	var err: int = dx + dy
	var x: int = x0
	var y: int = y0
	while true:
		if points.size() >= PLAFOND_POINTS:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_POINTS) + " points depasse"}
		points.append({"x": x, "y": y})
		if x == x1 and y == y1:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			x += sx
		if e2 <= dx:
			err += dx
			y += sy
	return {"ok": true, "points": points, "n": points.size(), "resultat": str(points.size()) + " point(s) de (" + str(x0) + "," + str(y0) + ") a (" + str(x1) + "," + str(y1) + ")"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"x0": 0, "y0": 0, "x1": 3, "y1": 3})
	var pts: Array = r.get("points", []) as Array
	if pts.size() != 4 or (pts[0] as Dictionary).get("x", -1) != 0 or (pts[3] as Dictionary).get("y", -1) != 3:
		echecs += 1
		notes.append("diagonale : points incorrects")
	var r2: Dictionary = run({"x0": 5, "y0": 2, "x1": 1, "y1": 2})
	if int(r2.get("n", 0)) != 5:
		echecs += 1
		notes.append("horizontale inverse : n incorrect")
	var e1: Dictionary = run({"x0": 0, "y0": 0, "x1": 5000, "y1": 0})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("plafond d axe non applique")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/bresenham.gd" $Bresenham

# 2. polygon_area.gd : TOOL polygon_area (compagnon)
# ---------------------------------------------------------------------------
$PolygonArea = @'
extends RefCounted
## polygon_area : aire, perimetre, point dans polygone (module geomkit).
## v1.0 : formule du lacet (aire absolue), perimetre euclidien, test
## point-dans-polygone par ray casting. Polygone simple (non croise).
## Plafond 1000 sommets. Calcul pur : aucune ecriture fichier.
## ascii pur, typage strict.

const PLAFOND: int = 1000

func run(args: Dictionary) -> Dictionary:
	var brut: Variant = args.get("points", [])
	if not (brut is Array) or (brut as Array).size() < 3:
		return {"ok": false, "error": "au moins 3 points requis"}
	if (brut as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " sommets depasse"}
	var pts: Array = []
	for p in brut as Array:
		if not (p is Array) or (p as Array).size() != 2:
			return {"ok": false, "error": "point invalide (format [x, y] attendu)"}
		pts.append([float((p as Array)[0]), float((p as Array)[1])])
	var n: int = pts.size()
	var aire2: float = 0.0
	var perimetre: float = 0.0
	for i in range(n):
		var a: Array = pts[i]
		var b: Array = pts[(i + 1) % n]
		aire2 += float(a[0]) * float(b[1]) - float(b[0]) * float(a[1])
		perimetre += sqrt(pow(float(b[0]) - float(a[0]), 2.0) + pow(float(b[1]) - float(a[1]), 2.0))
	var aire: float = absf(aire2) / 2.0
	var res: Dictionary = {"ok": true, "aire": snappedf(aire, 0.001), "perimetre": snappedf(perimetre, 0.001), "sommets": n}
	if args.has("px") and args.has("py"):
		var px: float = float(args.get("px", 0.0))
		var py: float = float(args.get("py", 0.0))
		var dedans: bool = false
		for i in range(n):
			var a: Array = pts[i]
			var b: Array = pts[(i + 1) % n]
			if (float(a[1]) > py) != (float(b[1]) > py):
				var x_inter: float = float(a[0]) + (py - float(a[1])) / (float(b[1]) - float(a[1])) * (float(b[0]) - float(a[0]))
				if px < x_inter:
					dedans = not dedans
		res["point_dedans"] = dedans
	res["resultat"] = "aire=" + str(res["aire"]) + "  perimetre=" + str(res["perimetre"]) + "  sommets=" + str(n)
	return res

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"points": [[0, 0], [4, 0], [4, 3], [0, 3]], "px": 2, "py": 1})
	if float(r.get("aire", -1.0)) != 12.0 or float(r.get("perimetre", -1.0)) != 14.0:
		echecs += 1
		notes.append("rectangle : aire/perimetre incorrects")
	if not bool(r.get("point_dedans", false)):
		echecs += 1
		notes.append("rectangle : point interieur refuse")
	var r2: Dictionary = run({"points": [[0, 0], [4, 0], [4, 3], [0, 3]], "px": 9, "py": 1})
	if bool(r2.get("point_dedans", true)):
		echecs += 1
		notes.append("rectangle : point exterieur accepte")
	var e1: Dictionary = run({"points": [[0, 0], [1, 1]]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("polygone a 2 sommets accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/polygon_area.gd" $PolygonArea

Write-Host "[GEOMKIT] termine." -ForegroundColor Cyan
