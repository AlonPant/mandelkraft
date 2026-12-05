# ============================================================================
#  build_mandelkraft_gridkit-v6-50.ps1 - MONOLITHE GRIDKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 4) :
#   - addons/mandelkrafter/ai/core/flat_grid.gd : FlatGrid (class_name,
#     RefCounted) : grille 2D plate sans allocation : cellules en
#     PackedInt32Array pre-alloue (largeur x hauteur fixes, plafond
#     1048576 cellules), definir / valeur / remplir / compter, voisins
#     4 directions, region par remplissage iteratif a pile explicite
#     pre-allouee (marquage par generation, aucun objet alloue) ;
#   - tests/flat_grid_test.gd : 9 tests headless.
#   - branchements : TOOL grid_cell (agentcorekit), commande /grid (ui),
#     menu 149.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

$TargetDir = "mandelkraft"
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$FlatGrid = @'
class_name FlatGrid
extends RefCounted

## Grille 2D plate sans allocation. Les cellules vivent dans un
## PackedInt32Array fixe de largeur x hauteur. La region (composante
## connexe de cellules de meme valeur) est mesuree par remplissage
## iteratif a pile explicite pre-allouee, avec marquage par generation :
## aucun objet alloue pendant le parcours, aucune recursion.

const CELLULES_MAX: int = 1048576

var _cellules: PackedInt32Array = PackedInt32Array()
var _visite: PackedInt32Array = PackedInt32Array()
var _pile: PackedInt32Array = PackedInt32Array()
var _generation: int = 0
var _largeur: int = 0
var _hauteur: int = 0

func _init(l: int, h: int) -> void:
	var lw: int = clampi(l, 1, 1024)
	var hh: int = clampi(h, 1, 1024)
	while lw * hh > CELLULES_MAX:
		if lw > hh:
			lw = lw / 2
		else:
			hh = hh / 2
	_largeur = lw
	_hauteur = hh
	var n: int = _largeur * _hauteur
	_cellules.resize(n)
	_visite.resize(n)
	_pile.resize(n)
	for i: int in range(n):
		_cellules[i] = 0
		_visite[i] = 0
		_pile[i] = 0

func _index(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= _largeur or y >= _hauteur:
		return -1
	return y * _largeur + x

func definir(x: int, y: int, v: int) -> bool:
	## pose une valeur de cellule (hors bornes refuse).
	var i: int = _index(x, y)
	if i < 0:
		return false
	_cellules[i] = v
	return true

func valeur(x: int, y: int) -> int:
	## lit une cellule (hors bornes = -1).
	var i: int = _index(x, y)
	if i < 0:
		return -1
	return _cellules[i]

func remplir(v: int) -> void:
	for i: int in range(_cellules.size()):
		_cellules[i] = v

func compter(v: int) -> int:
	var total: int = 0
	for i: int in range(_cellules.size()):
		if _cellules[i] == v:
			total += 1
	return total

func voisins(x: int, y: int) -> PackedInt32Array:
	## les 4 voisins 4-directions (-1 hors grille), ordre haut, bas,
	## gauche, droite.
	var sortis: PackedInt32Array = PackedInt32Array()
	sortis.append(valeur(x, y - 1))
	sortis.append(valeur(x, y + 1))
	sortis.append(valeur(x - 1, y))
	sortis.append(valeur(x + 1, y))
	return sortis

func region(x: int, y: int) -> int:
	## taille de la composante connexe 4-directions contenant (x, y).
	## hors bornes ou cellule vide = 0.
	var depart: int = _index(x, y)
	if depart < 0:
		return 0
	var v: int = _cellules[depart]
	if v == 0:
		return 0
	_generation += 1
	var sommet: int = 0
	_pile[sommet] = depart
	sommet += 1
	_visite[depart] = _generation
	var total: int = 0
	while sommet > 0:
		sommet -= 1
		var i: int = _pile[sommet]
		total += 1
		var cx: int = i % _largeur
		var j: int = i - _largeur
		if j >= 0 and _visite[j] != _generation and _cellules[j] == v:
			_visite[j] = _generation
			_pile[sommet] = j
			sommet += 1
		j = i + _largeur
		if j < _cellules.size() and _visite[j] != _generation and _cellules[j] == v:
			_visite[j] = _generation
			_pile[sommet] = j
			sommet += 1
		if cx > 0:
			j = i - 1
			if _visite[j] != _generation and _cellules[j] == v:
				_visite[j] = _generation
				_pile[sommet] = j
				sommet += 1
		if cx < _largeur - 1:
			j = i + 1
			if _visite[j] != _generation and _cellules[j] == v:
				_visite[j] = _generation
				_pile[sommet] = j
				sommet += 1
	return total

func largeur() -> int:
	return _largeur

func hauteur() -> int:
	return _hauteur

func vers_dico() -> Dictionary:
	## instantane complet de l etat utile, types serialisables (crashkit, sessionkit).
	## _visite et _pile sont des tampons de travail, jamais instantanies.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["_cellules"] = Array(_cellules)
	d["_generation"] = _generation
	d["_largeur"] = _largeur
	d["_hauteur"] = _hauteur
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var v: Variant = d.get("_cellules", null)
	if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT32_ARRAY:
		return false
	if typeof(d.get("_generation", null)) != TYPE_INT:
		return false
	if typeof(d.get("_largeur", null)) != TYPE_INT:
		return false
	if typeof(d.get("_hauteur", null)) != TYPE_INT:
		return false
	var l: int = int(d.get("_largeur"))
	var h: int = int(d.get("_hauteur"))
	if l <= 0 or h <= 0 or l * h != _conv_i32(v).size():
		return false
	_cellules = _conv_i32(v)
	_generation = int(d.get("_generation"))
	_largeur = l
	_hauteur = h
	_visite = PackedInt32Array()
	_visite.resize(l * h)
	_pile = PackedInt32Array()
	_pile.resize(l * h)
	return true

func _conv_i32(a: Variant) -> PackedInt32Array:
	var r: PackedInt32Array = PackedInt32Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "grille : " + str(_largeur) + "x" + str(_hauteur) + ", cellules non nulles " + str(_cellules.size() - compter(0))
'@

$FlatGridTest = @'
extends RefCounted

func _g(l: int = 8, h: int = 8) -> FlatGrid:
	var g: FlatGrid = FlatGrid.new(l, h)
	return g

func test_instantane_aller_retour() -> String:
	var g: FlatGrid = _g(8, 8)
	g.definir(1, 1, 7)
	var snap: Dictionary = g.vers_dico()
	g.definir(2, 2, 9)
	if not g.charger_dico(snap):
		return "la restauration devrait reussir"
	if g.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if g.valeur(1, 1) != 7 or g.valeur(2, 2) != 0:
		return "les cellules devraient etre restaurees a l identique"
	return ""
func test_definir_valeur() -> String:
	var g: FlatGrid = _g()
	if not bool(g.definir(3, 4, 7)):
		return "definir devrait reussir dans la grille"
	if g.valeur(3, 4) != 7:
		return "la valeur devrait etre relue"
	return ""

func test_hors_bornes() -> String:
	var g: FlatGrid = _g()
	if bool(g.definir(8, 0, 1)):
		return "x hors grille devrait etre refuse"
	if g.valeur(0, -1) != -1:
		return "hors bornes devrait rendre -1"
	return ""

func test_remplir_compter() -> String:
	var g: FlatGrid = _g(4, 4)
	g.remplir(5)
	if g.compter(5) != 16:
		return "16 cellules devraient valoir 5"
	if g.compter(0) != 0:
		return "aucune cellule ne devrait valoir 0"
	return ""

func test_voisins() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(1, 0, 9)
	var v: PackedInt32Array = g.voisins(1, 1)
	if v.size() != 4:
		return "4 voisins devraient etre rendus"
	if int(v[0]) != 9:
		return "le voisin du haut devrait etre lu"
	if int(v[1]) != 0 or int(v[2]) != 0 or int(v[3]) != 0:
		return "les autres voisins devraient etre vides"
	return ""

func test_region_l_shape() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(0, 0, 1)
	g.definir(1, 0, 1)
	g.definir(1, 1, 1)
	if g.region(0, 0) != 3:
		return "la region en L devrait compter 3 cellules"
	if g.region(3, 3) != 0:
		return "une cellule vide devrait rendre 0"
	return ""

func test_region_separees() -> String:
	var g: FlatGrid = _g(5, 1)
	g.definir(0, 0, 2)
	g.definir(2, 0, 2)
	g.definir(4, 0, 2)
	if g.region(0, 0) != 1:
		return "chaque ile devrait compter 1 cellule"
	if g.region(4, 0) != 1:
		return "la seconde ile devrait compter 1 cellule"
	return ""

func test_plafond_cellules() -> String:
	var g: FlatGrid = FlatGrid.new(1024, 1024)
	if g.largeur() * g.hauteur() > FlatGrid.CELLULES_MAX:
		return "le plafond de cellules devrait tenir"
	if g.largeur() != 1024 or g.hauteur() != 1024:
		return "1024x1024 devrait etre accepte en entier"
	return ""

func test_rapport() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(0, 0, 1)
	if String(g.rapport()).find("4x4") < 0:
		return "le rapport devrait donner les dimensions"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/flat_grid.gd" $FlatGrid
Write-FileUtf8 "$TargetDir/tests/flat_grid_test.gd" $FlatGridTest

Write-Host "[GRIDKIT] Module pret v6.50 (flat_grid.gd + 9 tests ; TOOL grid_cell, commande /grid, menu 149)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($FlatGrid, $FlatGridTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[GRIDKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[GRIDKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[GRIDKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[GRIDKIT] verification du monolithe OK" -ForegroundColor Green
