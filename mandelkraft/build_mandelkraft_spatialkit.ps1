# ============================================================================
#  build_mandelkraft_spatialkit-v6-50.ps1 - MONOLITHE SPATIALKIT v6.50
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu (couche moteurs sans allocation, lot 2) :
#   - addons/mandelkrafter/ai/core/spatial_grid.gd : SpatialGrid (class_name,
#     RefCounted) : grille de hachage spatiale sans allocation : entites
#     stockees dans des tableaux compacts pre-alloues (positions, cellule,
#     vivant), cellules fixes de taille reglable sur une grille bornee,
#     requetes de proximite par balayage des cellules voisines du rayon ;
#   - tests/spatial_grid_test.gd : 9 tests headless.
#   - branchements : TOOL spatial_query (agentcorekit), commande /spatial
#     (ui), menu 125.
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
$SpatialGrid = @'
class_name SpatialGrid
extends RefCounted

## Grille de hachage spatiale sans allocation : les entites vivent dans des
## tableaux compacts pre-alloues une seule fois, la cellule d une entite est
## recalculee a chaque deplacement, les requetes de proximite balayent
## uniquement les cellules couvertes par le rayon. Deterministe, aucun thread.

const CAPACITE: int = 4096
const CELLULES_PAR_AXE: int = 32

var taille_cellule: float = 64.0
var px: PackedFloat32Array = PackedFloat32Array()
var py: PackedFloat32Array = PackedFloat32Array()
var cellule: PackedInt64Array = PackedInt64Array()
var vivant: PackedInt64Array = PackedInt64Array()
var compte: int = 0

func _init(taille: float = 64.0, capacite: int = CAPACITE) -> void:
	taille_cellule = clampf(taille, 1.0, 4096.0)
	var nc: int = clampi(capacite, 4, 65536)
	px.resize(nc)
	py.resize(nc)
	cellule.resize(nc)
	vivant.resize(nc)

func _index_cellule(x: float, y: float) -> int:
	## index de cellule dans la grille bornee, hors bornes = -1.
	var cx: int = int(floor(x / taille_cellule))
	var cy: int = int(floor(y / taille_cellule))
	if cx < 0 or cy < 0 or cx >= CELLULES_PAR_AXE or cy >= CELLULES_PAR_AXE:
		return -1
	return cy * CELLULES_PAR_AXE + cx

func ajouter(x: float, y: float) -> Dictionary:
	## inscrit une entite. hors grille = refus explicite.
	if _index_cellule(x, y) < 0:
		return {"ok": false, "erreur": "position hors grille"}
	if compte >= vivant.size():
		return {"ok": false, "erreur": "capacite saturee"}
	var slot: int = -1
	for i: int in range(vivant.size()):
		if vivant[i] == 0:
			slot = i
			break
	px[slot] = x
	py[slot] = y
	cellule[slot] = _index_cellule(x, y)
	vivant[slot] = 1
	compte += 1
	return {"ok": true, "erreur": "", "id": slot}

func deplacer(id: int, x: float, y: float) -> bool:
	## deplace une entite et recalcule sa cellule.
	if id < 0 or id >= vivant.size() or vivant[id] == 0:
		return false
	var c: int = _index_cellule(x, y)
	if c < 0:
		return false
	px[id] = x
	py[id] = y
	cellule[id] = c
	return true

func retirer(id: int) -> bool:
	if id < 0 or id >= vivant.size() or vivant[id] == 0:
		return false
	vivant[id] = 0
	compte -= 1
	return true

func proches(x: float, y: float, rayon: float) -> PackedInt64Array:
	## rend les identifiants des entites vivantes a distance rayon du point,
	## en balayant uniquement les cellules couvertes.
	var resultat: PackedInt64Array = PackedInt64Array()
	var r: float = clampf(rayon, 0.0, 100000.0)
	var c0x: int = int(floor((x - r) / taille_cellule))
	var c1x: int = int(floor((x + r) / taille_cellule))
	var c0y: int = int(floor((y - r) / taille_cellule))
	var c1y: int = int(floor((y + r) / taille_cellule))
	var r2: float = r * r
	for cy: int in range(c0y, c1y + 1):
		for cx: int in range(c0x, c1x + 1):
			if cx < 0 or cy < 0 or cx >= CELLULES_PAR_AXE or cy >= CELLULES_PAR_AXE:
				continue
			var c: int = cy * CELLULES_PAR_AXE + cx
			for i: int in range(vivant.size()):
				if vivant[i] == 1 and cellule[i] == c:
					var dx: float = px[i] - x
					var dy: float = py[i] - y
					if dx * dx + dy * dy <= r2:
						resultat.append(i)
	return resultat

func position_de(id: int) -> Vector2:
	if id < 0 or id >= vivant.size() or vivant[id] == 0:
		return Vector2.ZERO
	return Vector2(px[id], py[id])

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["taille_cellule"] = taille_cellule
	d["px"] = Array(px)
	d["py"] = Array(py)
	d["cellule"] = Array(cellule)
	d["vivant"] = Array(vivant)
	d["compte"] = compte
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if String(d.get("marqueur", "")) != "v6-50":
		return false
	var tc: Variant = d.get("taille_cellule", null)
	if typeof(tc) != TYPE_FLOAT and typeof(tc) != TYPE_INT:
		return false
	var floats: Array = ["px", "py"]
	for k: String in floats:
		var v: Variant = d.get(k, null)
		if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_FLOAT32_ARRAY:
			return false
	var ints: Array = ["cellule", "vivant"]
	for k2: String in ints:
		var v2: Variant = d.get(k2, null)
		if typeof(v2) != TYPE_ARRAY and typeof(v2) != TYPE_PACKED_INT64_ARRAY:
			return false
	if typeof(d.get("compte", null)) != TYPE_INT:
		return false
	taille_cellule = float(tc)
	px = _conv_f32(d.get("px"))
	py = _conv_f32(d.get("py"))
	cellule = _conv_i64(d.get("cellule"))
	vivant = _conv_i64(d.get("vivant"))
	compte = int(d.get("compte"))
	return true

func _conv_f32(a: Variant) -> PackedFloat32Array:
	var r: PackedFloat32Array = PackedFloat32Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = float(a[i])
	return r

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "grille spatiale : " + str(compte) + " entite(s) / " + str(vivant.size()) + " capacite, cellule " + str(taille_cellule)
'@

$SpatialGridTest = @'
extends RefCounted

func _grille() -> SpatialGrid:
	var g: SpatialGrid = SpatialGrid.new(10.0, 64)
	return g

func test_instantane_aller_retour() -> String:
	var s: SpatialGrid = _grille()
	var aj: Dictionary = s.ajouter(10.0, 10.0)
	var id: int = int(aj.get("id", -1))
	var snap: Dictionary = s.vers_dico()
	s.ajouter(20.0, 20.0)
	if not s.charger_dico(snap):
		return "la restauration devrait reussir"
	if s.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if s.compte != 1 or s.position_de(id) != Vector2(10.0, 10.0):
		return "la seule entite devrait etre restoree"
	return ""
func test_ajouter_et_proches() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	g.ajouter(50.0, 50.0)
	var r: PackedInt64Array = g.proches(6.0, 6.0, 3.0)
	if r.size() != 1:
		return "un seul voisin devrait etre trouve a portee 3"
	if int(r[0]) != 0:
		return "le voisin trouve devrait etre l entite 0"
	return ""

func test_hors_grille() -> String:
	var g: SpatialGrid = _grille()
	if bool(g.ajouter(-5.0, 5.0).get("ok", true)):
		return "une position negative devrait etre refusee"
	if bool(g.ajouter(1000.0, 5.0).get("ok", true)):
		return "une position hors grille devrait etre refusee"
	return ""

func test_deplacement_changement_cellule() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(5.0, 5.0).get("id", -1))
	if not g.deplacer(id, 55.0, 55.0):
		return "le deplacement devrait reussir"
	var r: PackedInt64Array = g.proches(56.0, 56.0, 2.0)
	if r.size() != 1:
		return "l entite deplacee devrait etre trouvee dans sa nouvelle cellule"
	if not g.deplacer(id, -1.0, 0.0):
		return "un deplacement hors grille devrait etre refuse"
	return ""

func test_retrait() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(5.0, 5.0).get("id", -1))
	if not g.retirer(id):
		return "le retrait devrait reussir"
	if g.retirer(id):
		return "retirer deux fois devrait echouer"
	if g.proches(5.0, 5.0, 10.0).size() != 0:
		return "l entite retiree ne devrait plus etre trouvee"
	return ""

func test_rayon_zero() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	if g.proches(5.0, 5.0, 0.0).size() != 1:
		return "le point exact devrait etre trouve a rayon 0"
	return ""

func test_rayon_large() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	g.ajouter(15.0, 5.0)
	g.ajouter(95.0, 5.0)
	if g.proches(5.0, 5.0, 20.0).size() != 2:
		return "deux entites devraient etre trouvees a rayon 20"
	return ""

func test_position_de() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(12.0, 34.0).get("id", -1))
	var p: Vector2 = g.position_de(id)
	if absf(p.x - 12.0) > 0.001 or absf(p.y - 34.0) > 0.001:
		return "la position rendue devrait correspondre"
	if g.position_de(999) != Vector2.ZERO:
		return "un identifiant inconnu devrait rendre le vecteur nul"
	return ""

func test_saturation_et_rapport() -> String:
	var g: SpatialGrid = SpatialGrid.new(10.0, 4)
	var poses: int = 0
	for i: int in range(6):
		if bool(g.ajouter(1.0 + float(i), 1.0).get("ok", false)):
			poses += 1
	if poses != 4:
		return "la capacite 4 devrait saturer a 4 entites"
	if String(g.rapport()).find("4 entite") < 0:
		return "le rapport devrait afficher 4 entites"
	return ""
'@

function Write-FileUtf8 {
	param([string]$Path, [string]$Content)
	$FullPath = Join-Path (Get-Location).Path $Path
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path -LiteralPath $Parent)) { New-Item -ItemType Directory -Path $Parent -Force | Out-Null }
	[System.IO.File]::WriteAllText($FullPath, $Content, (New-Object System.Text.UTF8Encoding($false)))
}
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/spatial_grid.gd" $SpatialGrid
Write-FileUtf8 "$TargetDir/tests/spatial_grid_test.gd" $SpatialGridTest

Write-Host "[SPATIALKIT] Module pret v6.50 (spatial_grid.gd + 9 tests ; TOOL spatial_query, commande /spatial, menu 125)." -ForegroundColor Green

# 3. verification du monolithe
$AllScripts = @($SpatialGrid, $SpatialGridTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[SPATIALKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[SPATIALKIT] walrus := detecte : $WalrusBad"
}
$Ouvre = 0
$Ferme = 0
foreach ($s in $AllScripts) {
    $Ouvre += ([regex]::Matches($s, "\{")).Count
    $Ferme += ([regex]::Matches($s, "\}")).Count
}
if ($Ouvre -ne $Ferme) {
    throw "[SPATIALKIT] accolades desequilibrees : $Ouvre ouvrantes / $Ferme fermantes"
}
Write-Host "[SPATIALKIT] verification du monolithe OK" -ForegroundColor Green
