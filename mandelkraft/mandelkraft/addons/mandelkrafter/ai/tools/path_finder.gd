class_name PathFinder
extends RefCounted

## recherche de chemin A etoile sur une grille de couts (outils pour les
## projets de jeu generes) : grille = PackedInt32Array largeur*hauteur,
## -1 = mur, 1 = libre, > 1 = cout d entree. tas binaire pur, heuristique
## manhattan (4 directions) ou octile (8 directions), deterministe
## (departage par ordre d insertion du tas). aucun reseau, aucun arbre
## de scene : utilisable depuis un thread du pool (donnees pures).
## typage strict, ascii.

const MUR: int = -1
const DIAG: float = 1.41421356
const INF: float = 1.0e18
const DIRS_4: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const DIRS_8: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

func parse_grid(lignes: PackedStringArray) -> Dictionary:
	## convertit un dessin ascii en grille : '.' ou ' ' = libre,
	## '#' = mur, chiffre = cout d entree. rend {ok, grille, largeur,
	## hauteur} ou {ok: false, error}.
	var out: Dictionary = {"ok": false, "error": "", "grille": PackedInt32Array(), "largeur": 0, "hauteur": 0}
	var h: int = lignes.size()
	if h == 0:
		out["error"] = "grille vide"
		return out
	var w: int = lignes[0].length()
	if w == 0:
		out["error"] = "premiere ligne vide"
		return out
	var g: PackedInt32Array = PackedInt32Array()
	g.resize(w * h)
	var y: int = 0
	while y < h:
		var ligne: String = lignes[y]
		if ligne.length() != w:
			out["error"] = "largeur inconstante a la ligne " + str(y)
			return out
		var x: int = 0
		while x < w:
			var u: int = ligne.unicode_at(x)
			var idx: int = y * w + x
			if u == 35:
				g[idx] = MUR
			elif u == 46 or u == 32:
				g[idx] = 1
			elif u >= 48 and u <= 57:
				g[idx] = maxi(1, u - 48)
			else:
				out["error"] = "caractere inconnu a la ligne " + str(y) + ", colonne " + str(x)
				return out
			x += 1
		y += 1
	out["ok"] = true
	out["grille"] = g
	out["largeur"] = w
	out["hauteur"] = h
	return out

func find_path(grille: PackedInt32Array, largeur: int, hauteur: int, depart: Vector2i, arrivee: Vector2i, diagonal: bool = false) -> Dictionary:
	## rend {ok, chemin, cout, explores} ou {ok: false, error}. chemin =
	## Array de Vector2i (depart et arrivee inclus), cout = somme des
	## couts de deplacement, explores = nombre de cases developpees.
	var explores: int = 0
	var chemin: Array = []
	var out: Dictionary = {"ok": false, "error": "", "chemin": [], "cout": 0.0, "explores": 0}
	if largeur <= 0 or hauteur <= 0 or grille.size() != largeur * hauteur:
		out["error"] = "dimensions incoherentes"
		return out
	if not _dans_grille(depart, largeur, hauteur) or not _dans_grille(arrivee, largeur, hauteur):
		out["error"] = "depart ou arrivee hors grille"
		return out
	var d_idx: int = depart.y * largeur + depart.x
	var a_idx: int = arrivee.y * largeur + arrivee.x
	if int(grille[d_idx]) == MUR or int(grille[a_idx]) == MUR:
		out["error"] = "depart ou arrivee sur un mur"
		return out
	var total: int = largeur * hauteur
	var g_score: PackedFloat64Array = PackedFloat64Array()
	g_score.resize(total)
	var came: PackedInt32Array = PackedInt32Array()
	came.resize(total)
	var vu: PackedByteArray = PackedByteArray()
	vu.resize(total)
	var i0: int = 0
	while i0 < total:
		g_score[i0] = INF
		came[i0] = -1
		i0 += 1
	var heap: Array = []
	g_score[d_idx] = 0.0
	_heap_push(heap, _heuri(depart, arrivee, diagonal), d_idx)
	var dirs: Array = DIRS_4
	if diagonal:
		dirs = DIRS_8
	var trouve: bool = false
	while heap.size() > 0:
		var cur: int = _heap_pop(heap)
		if bool(vu[cur]):
			continue
		vu[cur] = 1
		explores += 1
		if cur == a_idx:
			trouve = true
			break
		var cx: int = cur % largeur
		var cy: int = int(float(cur) / float(largeur))
		for d in dirs:
			var v: Vector2i = d
			var nx: int = cx + v.x
			var ny: int = cy + v.y
			if nx < 0 or ny < 0 or nx >= largeur or ny >= hauteur:
				continue
			var n_idx: int = ny * largeur + nx
			if bool(vu[n_idx]):
				continue
			var cout_case: int = int(grille[n_idx])
			if cout_case == MUR:
				continue
			var pas: float = 1.0
			if v.x != 0 and v.y != 0:
				pas = DIAG
			var ng: float = g_score[cur] + pas * float(maxi(1, cout_case))
			if ng < g_score[n_idx] - 0.000001:
				g_score[n_idx] = ng
				came[n_idx] = cur
				_heap_push(heap, ng + _heuri(Vector2i(nx, ny), arrivee, diagonal), n_idx)
	if not trouve:
		out["error"] = "aucun chemin"
		return out
	var cur2: int = a_idx
	while cur2 != -1:
		chemin.append(Vector2i(cur2 % largeur, int(float(cur2) / float(largeur))))
		cur2 = int(came[cur2])
	chemin.reverse()
	out["ok"] = true
	out["chemin"] = chemin
	out["cout"] = g_score[a_idx]
	out["explores"] = explores
	return out

func _dans_grille(p: Vector2i, largeur: int, hauteur: int) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < largeur and p.y < hauteur

func _heuri(a: Vector2i, b: Vector2i, diagonal: bool) -> float:
	var dx: int = absi(a.x - b.x)
	var dy: int = absi(a.y - b.y)
	if not diagonal:
		return float(dx + dy)
	var mn: int = mini(dx, dy)
	var mx: int = maxi(dx, dy)
	return float(mx) + (DIAG - 1.0) * float(mn)

func _heap_push(heap: Array, prio: float, idx: int) -> void:
	## tas binaire min (tableau de paires [priorite, indice]).
	heap.append([prio, idx])
	var c: int = heap.size() - 1
	while c > 0:
		var p: int = (c - 1) >> 1
		if float((heap[p] as Array)[0]) <= float((heap[c] as Array)[0]):
			break
		var tmp: Array = heap[p]
		heap[p] = heap[c]
		heap[c] = tmp
		c = p

func _heap_pop(heap: Array) -> int:
	## retire la racine (priorite minimale) et la rend.
	var top: Array = heap[0]
	var dernier: Array = heap[heap.size() - 1]
	heap[0] = dernier
	heap.remove_at(heap.size() - 1)
	var n: int = heap.size()
	var p: int = 0
	while true:
		var l: int = 2 * p + 1
		var r: int = l + 1
		var m: int = p
		if l < n and float((heap[l] as Array)[0]) < float((heap[m] as Array)[0]):
			m = l
		if r < n and float((heap[r] as Array)[0]) < float((heap[m] as Array)[0]):
			m = r
		if m == p:
			break
		var tmp: Array = heap[p]
		heap[p] = heap[m]
		heap[m] = tmp
		p = m
	return int(top[1])
