#  v6.43 : pathkit absorbe (chemins et navigation).

# ============================================================================
#  v6.41 : FUSION de build_mandelkraft_quickopenkit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_navkit.ps1 - MONOLITHE NAVIGATION A ETOILE v6.19
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/path_finder.gd : PathFinder (class_name, RefCounted) :
#     * recherche de chemin A etoile sur une grille de couts (outils pour
#       les projets de jeu generes par l IDE) : grille = PackedInt32Array
#       largeur*hauteur, -1 = mur, 1 = libre, > 1 = cout d entree ;
#     * tas binaire pur (priorites + indices), heuristique manhattan
#       (4 directions) ou octile (8 directions), deterministe (departage
#       par ordre d insertion) ;
#     * parse_grid : dessin ascii -> grille ('.' ou ' ' = libre,
#       '#' = mur, chiffre = cout d entree), largeur constante exigee ;
#     * aucun reseau, aucun arbre de scene, utilisable depuis un thread
#       du pool (donnees pures uniquement).
#   - tests/path_finder_test.gd : 8 tests headless (ligne droite,
#     contournement d un mur, grille inaccessible, diagonale plus courte,
#     contournement par cout minimal, parse_grid, depart = arrivee,
#     grilles invalides).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.19 (TOOL
#  path_find : grille ascii en bloc, depart / arrivee x,y).
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[NAVKIT] installation du module navigation A etoile v6.19..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# 1. path_finder.gd : A etoile sur grille de couts (class_name PathFinder)
# ---------------------------------------------------------------------------
$PathFinder = @'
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
	var explores: int = 0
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
	var chemin: Array = []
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
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/path_finder.gd" $PathFinder

# ---------------------------------------------------------------------------
# 2. tests/path_finder_test.gd : 8 tests headless (aucun reseau).
# ---------------------------------------------------------------------------
$PathFinderTest = @'
extends RefCounted
## tests du PathFinder : lignes droites, murs, inaccessible, diagonale,
## couts, parse_grid, depart = arrivee, grilles invalides.

func _pf() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_finder.gd").new()

func test_ligne_droite() -> String:
	var pf: RefCounted = _pf()
	var g: PackedInt32Array = PackedInt32Array()
	g.resize(5)
	var i: int = 0
	while i < 5:
		g[i] = 1
		i += 1
	var r: Dictionary = pf.call("find_path", g, 5, 1, Vector2i(0, 0), Vector2i(4, 0))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + String(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 5:
		return "5 cases attendues, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) != 4.0:
		return "cout attendu 4.0"
	return ""

func test_contournement() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray(["...", ".#.", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	if not bool(pg.get("ok", false)):
		return "parse attendu ok : " + String(pg.get("error", ""))
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + String(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 5:
		return "contournement attendu en 5 cases, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) != 4.0:
		return "cout attendu 4.0"
	return ""

func test_inaccessible() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray([".#.", ".#.", ".#."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if bool(r.get("ok", true)):
		return "aucun chemin ne devrait exister"
	if String(r.get("error", "")) != "aucun chemin":
		return "erreur attendue : aucun chemin"
	return ""

func test_diagonale() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray(["...", ".#.", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1), true)
	if not bool(r.get("ok", false)):
		return "chemin diagonal attendu ok : " + String(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 3:
		return "chemin diagonal attendu en 3 cases, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) >= 3.0:
		return "cout diagonal attendu sous 3.0"
	return ""

func test_couts() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray([".9.", "...", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + String(r.get("error", ""))
	if float(r.get("cout", 0.0)) != 4.0:
		return "le detour par la ligne 0 (cout 4) devrait gagner contre la case a 9"
	var chemin: Array = r.get("chemin", [])
	for c in chemin:
		var v: Vector2i = c
		if v == Vector2i(1, 1):
			return "la case couteuse (1,1) ne devrait pas etre sur le chemin"
	return ""

func test_parse_grid() -> String:
	var pf: RefCounted = _pf()
	var pg: Dictionary = pf.call("parse_grid", PackedStringArray([".9.", ".#."]))
	if not bool(pg.get("ok", false)):
		return "parse attendu ok : " + String(pg.get("error", ""))
	if int(pg.get("largeur", 0)) != 3 or int(pg.get("hauteur", 0)) != 2:
		return "dimensions attendues 3x2"
	var g: PackedInt32Array = pg.get("grille", PackedInt32Array())
	if int(g[1]) != 9:
		return "cout 9 attendu a l index 1"
	if int(g[4]) != -1:
		return "mur attendu a l index 4"
	if int(g[0]) != 1:
		return "case libre attendue a l index 0"
	return ""

func test_depart_egale_arrivee() -> String:
	var pf: RefCounted = _pf()
	var g: PackedInt32Array = PackedInt32Array([1, 1, 1, 1])
	var r: Dictionary = pf.call("find_path", g, 2, 2, Vector2i(1, 1), Vector2i(1, 1))
	if not bool(r.get("ok", false)):
		return "chemin trivial attendu ok"
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 1:
		return "une seule case attendue"
	if float(r.get("cout", -1.0)) != 0.0:
		return "cout nul attendu"
	return ""

func test_grilles_invalides() -> String:
	var pf: RefCounted = _pf()
	var r1: Dictionary = pf.call("find_path", PackedInt32Array([1, 1, 1]), 2, 2, Vector2i(0, 0), Vector2i(1, 1))
	if bool(r1.get("ok", true)):
		return "des dimensions incoherentes devraient etre refusees"
	var r2: Dictionary = pf.call("find_path", PackedInt32Array([1, 1, 1, 1]), 2, 2, Vector2i(0, 0), Vector2i(5, 5))
	if bool(r2.get("ok", true)):
		return "une arrivee hors grille devrait etre refusee"
	var r3: Dictionary = pf.call("parse_grid", PackedStringArray(["..", ".x"]))
	if bool(r3.get("ok", true)):
		return "un caractere inconnu devrait etre refuse"
	var r4: Dictionary = pf.call("parse_grid", PackedStringArray(["..", "."]))
	if bool(r4.get("ok", true)):
		return "une largeur inconstante devrait etre refusee"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/path_finder_test.gd" $PathFinderTest

# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_quickopenkit.ps1 (contenu byte-exact, v6.41) ---
# 1. quick_open.gd : index des chemins + recherche par fragment (class_name QuickOpen)
# ---------------------------------------------------------------------------
$QuickOpen = @'
class_name QuickOpen
extends RefCounted

## Index des chemins du projet pour ouverture rapide par fragment de nom.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const PLAFOND_CHEMINS: int = 4000
const PROFONDEUR_MAX: int = 8
const TOP: int = 20

var _index: Array = []

func _sous_sequence(aiguille: String, botte: String) -> bool:
	var pos: int = 0
	if aiguille == "":
		return false
	for c in botte:
		if pos < aiguille.length() and String(c) == String(aiguille[pos]):
			pos += 1
	return pos == aiguille.length()

func _score(fragment: String, chemin: String) -> int:
	var f: String = fragment.to_lower()
	var c: String = chemin.to_lower()
	var nom: String = c.get_file()
	var score: int = 0
	if nom.begins_with(f):
		score += 50
	if nom.contains(f):
		score += 25
	if c.contains(f):
		score += 10
	if _sous_sequence(f, nom):
		score += 5
	score -= c.length() / 10
	if score <= 0:
		return 0
	return score

func index_fichiers(chemins: Array) -> int:
	_index = []
	for c in chemins:
		if _index.size() >= PLAFOND_CHEMINS:
			break
		var chemin: String = String(c)
		if chemin != "":
			_index.append(chemin)
	return _index.size()

func index(dossier: String) -> Dictionary:
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "taille": 0}
	var chemins: Array = []
	_scan(dossier, chemins, 0)
	index_fichiers(chemins)
	return {"ok": true, "error": "", "taille": _index.size()}

func _scan(dossier: String, chemins: Array, profondeur: int) -> void:
	if chemins.size() >= PLAFOND_CHEMINS or profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if entree != ".godot" and entree != ".git" and not entree.begins_with("."):
				_scan(chemin, chemins, profondeur + 1)
		else:
			chemins.append(chemin)
		entree = d.get_next()
	d.list_dir_end()

func find(fragment: String) -> Dictionary:
	var f: String = fragment.strip_edges()
	if f == "":
		return {"ok": false, "error": "fragment vide", "resultats": [], "taille": _index.size()}
	var resultats: Array = []
	for chemin in _index:
		var s: int = _score(f, String(chemin))
		if s > 0:
			resultats.append({"chemin": String(chemin), "score": s})
	resultats.sort_custom(Callable(self, "_tri_score"))
	if resultats.size() > TOP:
		resultats = resultats.slice(0, TOP)
	return {"ok": true, "error": "", "resultats": resultats, "taille": _index.size()}

func _tri_score(a: Dictionary, b: Dictionary) -> bool:
	var sa: int = int(a.get("score", 0))
	var sb: int = int(b.get("score", 0))
	if sa == sb:
		return String(a.get("chemin", "")) < String(b.get("chemin", ""))
	return sa > sb

func taille_index() -> int:
	return _index.size()

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		return "erreur : " + String(res.get("error", ""))
	var lignes: Array = []
	lignes.append("index : " + str(int(res.get("taille", 0))) + " chemin(s)")
	for r in res.get("resultats", []):
		var rd: Dictionary = r
		lignes.append(String(rd.get("chemin", "?")) + " (score " + str(int(rd.get("score", 0))) + ")")
	return "\n".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/quick_open.gd" $QuickOpen

# ---------------------------------------------------------------------------
# 2. tests/quick_open_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$QuickOpenTest = @'
extends RefCounted

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/quick_open.gd").new()

func test_fragment_vide() -> String:
	var q: RefCounted = _mod()
	var r: Dictionary = q.call("find", "  ")
	if bool(r.get("ok", true)):
		return "le fragment vide devrait etre refuse"
	return ""

func test_index_fourni() -> String:
	var q: RefCounted = _mod()
	var n: int = int(q.call("index_fichiers", ["res://a.gd", "res://b/c.gd", ""]))
	if n != 2:
		return "deux chemins attendus (chaine vide ignoree)"
	return ""

func test_correspondance_exacte_nom() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/joueur.gd", "res://docs/notes.md"])
	var r: Dictionary = q.call("find", "joueur.gd")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "le chemin devrait etre trouve"
	var rd: Dictionary = res[0]
	if String(rd.get("chemin", "")) != "res://scripts/joueur.gd":
		return "le mauvais chemin est renvoye en premier"
	return ""

func test_sous_sequence() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/joueur.gd"])
	var r: Dictionary = q.call("find", "jr")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "la sous-sequence jr devrait trouver joueur.gd"
	return ""

func test_insensible_casse() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/Joueur.gd"])
	var r: Dictionary = q.call("find", "JOUEUR")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "la recherche devrait etre insensible a la casse"
	return ""

func test_aucun_resultat() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://a.gd"])
	var r: Dictionary = q.call("find", "zzzzz")
	var res: Array = r.get("resultats", [])
	if not res.is_empty():
		return "aucun resultat attendu pour un fragment sans rapport"
	return ""

func test_top_trie() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://zz_aaa.gd", "res://aaa.gd", "res://long/chemin/aaa.gd"])
	var r: Dictionary = q.call("find", "aaa")
	var res: Array = r.get("resultats", [])
	if res.size() < 2:
		return "au moins deux resultats attendus"
	var premier: Dictionary = res[0]
	if String(premier.get("chemin", "")) != "res://aaa.gd":
		return "le nom exact court devrait etre premier (meilleur score)"
	return ""

func test_rapport() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://a.gd"])
	var r: Dictionary = q.call("find", "a.gd")
	var rep: String = String(q.call("report", r))
	if not rep.contains("res://a.gd"):
		return "le rapport devrait citer le chemin"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [
		"test_fragment_vide", "test_index_fourni", "test_correspondance_exacte_nom",
		"test_sous_sequence", "test_insensible_casse", "test_aucun_resultat",
		"test_top_trie", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	if echecs.is_empty():
		print("QUICKOPENKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
'@
Write-FileUtf8 "$TargetDir/tests/quick_open_test.gd" $QuickOpenTest

# ---------------------------------------------------------------------------

# ============================================================================
#  build_mandelkraft_pathkit.ps1 - MONOLITHE CHEMINS v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/path_tool.gd : PathTool (class_name,
#     RefCounted) : normalisation de chemins (jointure base + chemin,
#     separateurs unifies, reduction des // et ./, resolution simple des ..,
#     extension, nom sans extension, chemin relatif), pur calcul, aucun
#     fichier, aucun reseau ;
#   - tests/path_tool_test.gd : 8 tests headless.
#   - branchements : TOOL path_norm (agentcorekit), commande /path (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[PATHKIT] installation du module chemins v6.40..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

$PathTool = @'
class_name PathTool
extends RefCounted

## normalisation de chemins pour l agent mandelkraft.
## jointure base + chemin si relatif, separateurs "/" unifies, reduction des
## "//" et des segments ".", resolution simple des ".." (sans toucher au disque).
## pur calcul, aucun fichier, aucun reseau. typage strict, ascii sans accents.

const PLAFOND: int = 4096

func norm(chemin: String, base: String) -> Dictionary:
	if chemin == "":
		return {"ok": false, "error": "chemin vide refuse", "chemin": ""}
	if chemin.length() > PLAFOND or base.length() > PLAFOND:
		return {"ok": false, "error": "chemin trop long (plafond 4096)", "chemin": ""}
	var p: String = chemin.replace("\\", "/")
	var b: String = base.replace("\\", "/")
	var absolu: bool = p.begins_with("res://") or p.begins_with("user://") or p.begins_with("/")
	if not absolu:
		if b == "":
			b = "res://"
		p = b + ("" if b.ends_with("/") else "/") + p
	var scheme: String = ""
	var reste: String = p
	if p.begins_with("res://"):
		scheme = "res://"
		reste = p.substr(6)
	elif p.begins_with("user://"):
		scheme = "user://"
		reste = p.substr(8)
	elif p.begins_with("/"):
		scheme = "/"
		reste = p.substr(1)
	var morceaux: PackedStringArray = reste.split("/", false)
	var pile: Array = []
	for m: String in morceaux:
		if m == ".":
			continue
		if m == "..":
			if pile.size() > 0 and String(pile[pile.size() - 1]) != "..":
				pile.pop_back()
			continue
		pile.append(m)
	var out: String = scheme + "/".join(pile)
	return {"ok": true, "error": "", "chemin": out}

func extension(p: String) -> String:
	var nom: String = p.replace("\\", "/").get_file()
	var pos: int = nom.rfind(".")
	if pos <= 0:
		return ""
	return nom.substr(pos + 1).to_lower()

func nom_sans_ext(p: String) -> String:
	var nom: String = p.replace("\\", "/").get_file()
	var pos: int = nom.rfind(".")
	if pos <= 0:
		return nom
	return nom.substr(0, pos)

func relatif(p: String, base: String) -> Dictionary:
	var r: Dictionary = norm(p, "")
	if not bool(r.get("ok", false)):
		return r
	var rb: Dictionary = norm(base, "")
	if not bool(rb.get("ok", false)):
		return rb
	var chemin: String = String(r.get("chemin", ""))
	var racine: String = String(rb.get("chemin", ""))
	if racine == "" or not chemin.begins_with(racine):
		return {"ok": false, "error": "hors de la base", "chemin": chemin}
	var reste2: String = chemin.substr(racine.length())
	if reste2.begins_with("/"):
		reste2 = reste2.substr(1)
	return {"ok": true, "error": "", "chemin": reste2}

func report(r: Dictionary) -> String:
	return "chemin : " + String(r.get("chemin", ""))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/path_tool.gd" $PathTool

$PathToolTest = @'
extends RefCounted

## tests headless du module pathkit (PathTool).
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_tool.gd").new()

func test_jointure_relative() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "scripts/main.gd", "res://projet")
	if String(r.get("chemin", "")) != "res://projet/scripts/main.gd":
		return "jointure : inattendu " + String(r.get("chemin", ""))
	return ""

func test_absolu_inchange() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a/b.gd", "res://x")
	if String(r.get("chemin", "")) != "res://a/b.gd":
		return "absolu : inattendu " + String(r.get("chemin", ""))
	return ""

func test_double_slash() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a//b/./c.gd", "")
	if String(r.get("chemin", "")) != "res://a/b/c.gd":
		return "slash : inattendu " + String(r.get("chemin", ""))
	return ""

func test_parent() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a/b/../c.gd", "")
	if String(r.get("chemin", "")) != "res://a/c.gd":
		return "parent : inattendu " + String(r.get("chemin", ""))
	return ""

func test_vide_refuse() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "", "res://")
	if bool(r.get("ok", true)):
		return "vide : aurait du etre refuse"
	return ""

func test_extension() -> String:
	var t: RefCounted = _tool()
	if String(t.call("extension", "res://a/B.GD")) != "gd":
		return "extension : attendu gd"
	if String(t.call("extension", "res://a/sans")) != "":
		return "extension : attendu vide"
	return ""

func test_relatif() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("relatif", "res://projet/scripts/x.gd", "res://projet")
	if String(r.get("chemin", "")) != "scripts/x.gd":
		return "relatif : inattendu " + String(r.get("chemin", ""))
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a.gd", "")
	var rep: String = String(t.call("report", r))
	if rep != "chemin : res://a.gd":
		return "report : inattendu " + rep
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/path_tool_test.gd" $PathToolTest

# ---------------------------------------------------------------------------
# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($PathFinder, $PathFinderTest, $QuickOpen,$QuickOpenTest, $PathTool, $PathToolTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus := detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[NAVKIT] module navigation A etoile v6.19 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[NAVKIT] branchement : TOOL path_find (servers v6.19, grille ascii en bloc)." -ForegroundColor Green
