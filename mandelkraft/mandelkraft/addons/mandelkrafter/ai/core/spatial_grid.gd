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
	if str(d.get("marqueur", "")) != "v6-50":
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