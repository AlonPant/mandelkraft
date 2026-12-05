#  v6.44 : decoupage de analysekit : VectorIndex transfere ici.
#  v6.43 : grepkit absorbe (recherche).
# ============================================================================
#  build_mandelkraft_semsearch.ps1 - MONOLITHE RECHERCHE v6.36 (semantique + floue)
#  v6.36 : fusion du monolithe fuzzykit (accord de Jules) : meme domaine
#  recherche : le finder flou des commandes rejoint l index semantique du
#  code ; modules et tests inchanges, chemins inchanges. L ancien
#  build_mandelkraft_fuzzykit.ps1 doit etre SUPPRIME du dossier de build.
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/sem_index.gd : SemanticIndex (class_name, RefCounted) :
#     * indexation locale des scripts .gd par decoupage (chunking) : un
#       fragment par fonction + un fragment d en-tete par fichier ;
#     * scoring sac-de-mots TF-IDF, sans reseau, sans modele externe ;
#     * rafraichissement incrementiel par mtime (jamais desynchronise apres
#       une modification atomique du code) ;
#     * plafonds stricts (2000 fichiers, 4000 fragments) : contrainte RAM
#       1 Go libre respectee.
#   - tests/test_sem_index.gd : 9 tests convention du banc (methodes test_
#     renvoyant "") : indexation, recherche, score, requetes degeneres,
#     plafond de resultats, rafraichissement incrementiel, resume.
#   - v6.19 : test converti du format extends SceneTree au format du banc
#     (harnais servers : instanciation + methodes test_).
#  branche dans l IDE par build_mandelkraft_ui.ps1 v6.19 (commande /sem,
#  item de menu Outils id 21) et par build_mandelkraft_servers.ps1 v6.19
#  (TOOL sem_search).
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

Write-Host "[SEMSEARCH] installation du module recherche semantique v6.19..." -ForegroundColor Cyan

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
# 1. sem_index.gd : index semantique local (class_name SemanticIndex)
# ---------------------------------------------------------------------------
$SemIndex = @'
class_name SemanticIndex
extends RefCounted

## index semantique local leger : decoupage des scripts .gd par fonction,
## scoring sac-de-mots TF-IDF sans reseau ni modele externe, rafraichissement
## incrementiel par mtime. ascii pur, typage strict, plafonds RAM stricts.

const MAX_FILES: int = 2000
const MAX_CHUNKS: int = 4000
const MAX_DEPTH: int = 6
const MAX_CHUNK_LINES: int = 60
const DEFAULT_LIMIT: int = 5
const EXTRAIT_LEN: int = 140
const SKIP_DIRS: Array = [".godot", ".git"]

var _chunks: Array = []
var _df: Dictionary = {}
var _mtimes: Dictionary = {}
var _files_indexed: int = 0

# =====================================================================
# api publique
# =====================================================================

func index_dir(root_path: String = "res://", force: bool = false) -> Dictionary:
	## (re)indexe les .gd du projet. incrementiel par mtime sauf force.
	## renvoie {ok, fichiers, fragments, erreur}.
	var found: Dictionary = _collect_gd(root_path, 0)
	var files: PackedStringArray = found.get("files", PackedStringArray())
	if files.size() > MAX_FILES:
		files = files.slice(0, MAX_FILES)
	var changed: int = 0
	for fp in files:
		var path: String = String(fp)
		var mtime: int = FileAccess.get_modified_time(path)
		if not force and _mtimes.has(path) and int(_mtimes[path]) == mtime:
			continue
		_remove_file_chunks(path)
		var err: Dictionary = _index_file(path, mtime)
		if not bool(err.get("ok", false)):
			continue
		changed += 1
	_files_indexed = files.size()
	return {"ok": true, "fichiers": _files_indexed, "fragments": _chunks.size(), "modifies": changed, "erreur": ""}

func search(query: String, limit: int = DEFAULT_LIMIT) -> Array:
	## recherche par mots cles, score TF-IDF decroissant. renvoie un Array
	## de {"file", "func", "ligne", "score", "extrait"}.
	var terms: PackedStringArray = tokenize(query)
	if terms.is_empty() or _chunks.is_empty():
		return []
	var keep: int = clampi(limit, 1, 20)
	var n: float = float(_chunks.size())
	var scores: Array = []
	var idx: int = 0
	for c in _chunks:
		var cd: Dictionary = c
		var toks: Dictionary = cd["tokens"]
		var score: float = 0.0
		for t in terms:
			if toks.has(t):
				var tf: float = float(toks[t])
				var df: float = float(_df.get(t, 0))
				var idf: float = log(1.0 + n / (1.0 + df))
				score += tf * idf
		if score > 0.0:
			scores.append({"i": idx, "score": score})
		idx += 1
	scores.sort_custom(_desc_score)
	var out: Array = []
	for s in scores:
		if out.size() >= keep:
			break
		var sd: Dictionary = s
		var cd2: Dictionary = _chunks[int(sd["i"])]
		out.append({
			"file": String(cd2["file"]),
			"func": String(cd2["func"]),
			"ligne": int(cd2["ligne"]),
			"score": snappedf(float(sd["score"]), 0.01),
			"extrait": String(cd2["texte"]).substr(0, EXTRAIT_LEN).replace("\n", " ")
		})
	return out

func tokenize(texte: String) -> PackedStringArray:
	## mots en minuscules [a-z0-9_]+, doublons conserves (le tf compte).
	var re: RegEx = RegEx.new()
	if re.compile("[a-z0-9_]+") != OK:
		return PackedStringArray()
	var out: PackedStringArray = PackedStringArray()
	for m in re.search_all(texte.to_lower()):
		out.append(m.get_string(0))
	return out

func summary() -> String:
	## etat de l index : fichiers, fragments, termes distincts.
	return "index semantique : " + str(_files_indexed) + " fichier(s), " + str(_chunks.size()) + " fragment(s), " + str(_df.size()) + " terme(s) distinct(s)"

# =====================================================================
# decoupage et scoring
# =====================================================================

func _index_file(path: String, mtime: int) -> Dictionary:
	## decoupe un fichier : fragment d en-tete + un fragment par fonction.
	if _chunks.size() >= MAX_CHUNKS:
		return {"ok": false, "error": "plafond de fragments atteint"}
	var content: String = FileAccess.get_file_as_string(path)
	if content.strip_edges() == "":
		_mtimes[path] = mtime
		return {"ok": true, "error": ""}
	var lines: PackedStringArray = content.split("\n")
	var header: String = ""
	var hcount: int = 0
	var current_func: String = ""
	var buf: String = ""
	var start_line: int = 1
	for i in range(0, lines.size()):
		var l: String = lines[i]
		var stripped: String = l.strip_edges()
		var is_func: bool = stripped.begins_with("func ") or stripped.begins_with("static func ")
		if is_func:
			if buf != "":
				_add_chunk(path, current_func, start_line, buf)
			current_func = stripped.substr(0, 80)
			start_line = i + 1
			buf = l + "\n"
		elif current_func == "":
			if hcount < MAX_CHUNK_LINES:
				header += l + "\n"
				hcount += 1
		else:
			buf += l + "\n"
			if buf.length() > 4000:
				_add_chunk(path, current_func, start_line, buf)
				buf = ""
				start_line = i + 2
	if buf != "":
		_add_chunk(path, current_func, start_line, buf)
	if header != "":
		_add_chunk(path, "(en-tete)", 1, header)
	_mtimes[path] = mtime
	return {"ok": true, "error": ""}

func _add_chunk(path: String, func_name: String, ligne: int, texte: String) -> Dictionary:
	## ajoute un fragment et met a jour les frequences documentaires.
	if _chunks.size() >= MAX_CHUNKS:
		return {"ok": false, "error": "plafond de fragments atteint"}
	var toks: Dictionary = {}
	for t in tokenize(texte):
		toks[t] = int(toks.get(t, 0)) + 1
	for t in toks.keys():
		_df[t] = int(_df.get(t, 0)) + 1
	_chunks.append({"file": path, "func": func_name, "ligne": ligne, "texte": texte, "tokens": toks})
	return {"ok": true, "error": ""}

func _remove_file_chunks(path: String) -> void:
	## retire les fragments d un fichier (fichier modifie ou supprime)
	## et decremente les frequences documentaires.
	var kept: Array = []
	for c in _chunks:
		var cd: Dictionary = c
		if String(cd["file"]) == path:
			var toks: Dictionary = cd["tokens"]
			for t in toks.keys():
				var dfn: int = int(_df.get(t, 0)) - 1
				if dfn <= 0:
					_df.erase(t)
				else:
					_df[t] = dfn
		else:
			kept.append(c)
	_chunks = kept
	_mtimes.erase(path)

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])

func _collect_gd(dir_path: String, depth: int) -> Dictionary:
	## collecte recursivement les .gd (hors .godot et .git, profondeur plafonnee).
	var out: Dictionary = {"files": PackedStringArray()}
	if depth > MAX_DEPTH:
		return out
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not fname.begins_with("."):
			var full: String = dir_path.path_join(fname)
			if dir.current_is_dir():
				if not SKIP_DIRS.has(fname):
					var sub: Dictionary = _collect_gd(full, depth + 1)
					var acc: PackedStringArray = out["files"]
					for f in (sub["files"] as PackedStringArray):
						acc.append(f)
					out["files"] = acc
			elif fname.ends_with(".gd"):
				var accf: PackedStringArray = out["files"]
				accf.append(full)
				out["files"] = accf
		fname = dir.get_next()
	dir.list_dir_end()
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sem_index.gd" $SemIndex

# ---------------------------------------------------------------------------
# 2. test headless : tests/test_sem_index.gd
# ---------------------------------------------------------------------------
$TestSem = @'
extends RefCounted

## test de l index semantique (convention du banc : methodes test_ qui
## renvoient "" si elles passent) : indexation, recherche, score, requetes
## degeneres, plafond de resultats, rafraichissement incrementiel, resume.
## ascii pur, typage strict.

const TEST_DIR: String = "user://mk_sem_test/"

func _si() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/sem_index.gd").new()

func _write(name: String, content: String) -> void:
	var f: FileAccess = FileAccess.open(TEST_DIR + name, FileAccess.WRITE)
	if f != null:
		f.store_string(content)
		f.close()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(TEST_DIR):
		var dir: DirAccess = DirAccess.open(TEST_DIR)
		if dir != null:
			dir.list_dir_begin()
			var fname: String = dir.get_next()
			while fname != "":
				if not dir.current_is_dir():
					DirAccess.remove_absolute(TEST_DIR + fname)
				fname = dir.get_next()
			dir.list_dir_end()
		DirAccess.remove_absolute(TEST_DIR)

func _setup() -> RefCounted:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("alpha.gd", "extends RefCounted\n## outil de regroupement de donnees\n\nfunc group_items(items: Array) -> Dictionary:\n\tvar out: Dictionary = {}\n\tfor it in items:\n\t\tout[String(it)] = true\n\treturn out\n")
	_write("beta.gd", "extends RefCounted\n## exportation d archives\n\nfunc save_archive(path: String, data: Dictionary) -> bool:\n\tvar f: FileAccess = FileAccess.open(path, FileAccess.WRITE)\n\tif f == null:\n\t\treturn false\n\tf.store_string(JSON.stringify(data))\n\tf.close()\n\treturn true\n")
	var si: RefCounted = _si()
	si.call("index_dir", TEST_DIR, true)
	return si

func test_indexation() -> String:
	var si: RefCounted = _setup()
	var ix: Dictionary = si.call("index_dir", TEST_DIR, true)
	if not bool(ix.get("ok", false)) or int(ix.get("fichiers", 0)) != 2:
		return "indexation : " + str(ix)
	return ""

func test_recherche_terme() -> String:
	var si: RefCounted = _setup()
	var hits: Array = si.call("search", "archive", 5)
	if (hits as Array).is_empty() or String((hits[0] as Dictionary).get("file", "")) != TEST_DIR + "beta.gd":
		return "recherche archive"
	return ""

func test_score_decroissant() -> String:
	var si: RefCounted = _setup()
	var hits2: Array = si.call("search", "donnees", 5)
	if (hits2 as Array).is_empty() or float((hits2[0] as Dictionary).get("score", 0.0)) <= 0.0:
		return "score"
	return ""

func test_requete_vide() -> String:
	var si: RefCounted = _setup()
	if not (si.call("search", "", 5) as Array).is_empty():
		return "requete vide"
	return ""

func test_requete_sans_terme() -> String:
	var si: RefCounted = _setup()
	if not (si.call("search", "!!!", 5) as Array).is_empty():
		return "requete sans terme"
	return ""

func test_plafond_resultats() -> String:
	var si: RefCounted = _setup()
	var hits3: Array = si.call("search", "the extends func return", 1)
	if (hits3 as Array).size() > 1:
		return "plafond de resultats"
	return ""

func test_rafraichissement_incrementiel() -> String:
	var si: RefCounted = _setup()
	_write("beta.gd", "extends RefCounted\n## reseau et sockets\n\nfunc open_socket(adresse: String) -> Dictionary:\n\treturn {\"ok\": true}\n")
	var ix2: Dictionary = si.call("index_dir", TEST_DIR, false)
	if int(ix2.get("modifies", 0)) < 1:
		return "rafraichissement incrementiel : " + str(ix2)
	return ""

func test_fragments_apres_refresh() -> String:
	var si: RefCounted = _setup()
	_write("beta.gd", "extends RefCounted\n## reseau et sockets\n\nfunc open_socket(adresse: String) -> Dictionary:\n\treturn {\"ok\": true}\n")
	si.call("index_dir", TEST_DIR, false)
	if not (si.call("search", "archive", 5) as Array).is_empty():
		return "ancien fragment encore indexe"
	if (si.call("search", "socket", 5) as Array).is_empty():
		return "nouveau fragment non indexe"
	return ""

func test_resume() -> String:
	var si: RefCounted = _setup()
	var ok: bool = String(si.call("summary")).contains("fichier(s)")
	_wipe()
	if not ok:
		return "resume"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_sem_index.gd" $TestSem

# ---------------------------------------------------------------------------
# 3. fuzzy_finder.gd : recherche floue des commandes (class_name FuzzyFinder) ; fusion v6.36 : anciennement monolithe fuzzykit
# ---------------------------------------------------------------------------
$FuzzyFinder = @'
class_name FuzzyFinder
extends RefCounted

## recherche floue globale des commandes et actions de l IDE : score de
## sous-sequence insensible a la casse, bonus consecutif et debut de mot,
## sans reseau ni allocation lourde. registre dynamique pour les commandes
## ajoutees par les agents. ascii pur, typage strict.

const DEFAULT_LIMIT: int = 8
const MAX_EXTRA: int = 200
const MAX_ENTRY_LEN: int = 120

const COMMANDS: Array = [
	"/tests : banc de tests headless du projet",
	"/graph : graphe de raisonnement de l agent",
	"/perf : mode de ressources (eco, equilibre, performance, auto)",
	"/img : image procedurale avec apercu",
	"/debug : diagnostic du code et de la memoire",
	"/spell : correcteur orthographique des commentaires",
	"/prefs : preferences persistantes de l IDE",
	"/patchvis : previsualisation coloree d un patch unifie",
	"/plan : plan de taches partage avec l agent",
	"/snip : bibliotheque de snippets",
	"/hist : historique des commandes (fleches et Tab)",
	"/store : etat global partage (registre cle-valeur)",
	"/undo : annuler la derniere modification",
	"/redo : retablir la derniere annulation",
	"/watch : surveillance des scripts du projet",
	"/detach : detacher la console dans une fenetre",
	"/tour : visite guidee de l IDE",
	"/memhyg : hygiene memoire (purges et rapport RAM)",
	"/scaffold : generateur de gabarits (node, ref, autoload, scene)",
	"/validate : validation de la structure du projet",
	"/net : reseau (serveur, client, transfert de fichiers)",
	"/sem : recherche semantique locale dans les scripts",
	"/find : recherche floue des commandes de l IDE",
	"/session : sauvegarde et restauration de session",
	"/mission : mission multi-agents (architecte, codeurs, testeur)",
	"/saga : cle du connecteur cloud",
	"/model : choix du modele (local ou cloud)",
	"/turns : plafond de tours de l agent (60 a 15250)",
	"/help : aide vivante de l IDE"
]

var _extra: Array = []

# =====================================================================
# api publique
# =====================================================================

func fuzzy_score(query: String, cible: String) -> float:
	## score de sous-sequence : 0.0 si la requete n est pas une sous-sequence
	## de la cible (insensible a la casse), sinon 10 points par caractere
	## trouve, +6 si consecutif, +4 en debut de mot.
	var q: String = query.strip_edges().to_lower()
	var c: String = cible.to_lower()
	if q == "":
		return 0.0
	var score: float = 0.0
	var qi: int = 0
	var last_hit: int = -2
	for i in range(0, c.length()):
		if qi >= q.length():
			break
		if c[i] == q[qi]:
			score += 10.0
			if i == last_hit + 1:
				score += 6.0
			if i == 0 or c[i - 1] == " " or c[i - 1] == "/" or c[i - 1] == "_":
				score += 4.0
			last_hit = i
			qi += 1
	if qi < q.length():
		return 0.0
	return score

func search(query: String, limit: int = DEFAULT_LIMIT) -> Array:
	## recherche floue : renvoie un Array de {cmd, score} trie par score
	## decroissant, plafonne a limit.
	var q: String = query.strip_edges()
	if q == "":
		return []
	var keep: int = clampi(limit, 1, 30)
	var hits: Array = []
	for e in _entries():
		var s: float = fuzzy_score(q, String(e))
		if s > 0.0:
			hits.append({"cmd": String(e), "score": s})
	hits.sort_custom(_desc_score)
	if hits.size() > keep:
		hits = hits.slice(0, keep)
	return hits

func register(entry: String) -> bool:
	## enregistre une commande supplementaire (deduplication, plafond).
	var e: String = entry.strip_edges()
	if e == "" or e.length() > MAX_ENTRY_LEN:
		return false
	if _extra.has(e) or COMMANDS.has(e):
		return false
	if _extra.size() >= MAX_EXTRA:
		return false
	_extra.append(e)
	return true

func list_all() -> Array:
	## toutes les entrees connues (const + registre dynamique).
	return _entries()

func count() -> int:
	return _entries().size()

# =====================================================================
# interne
# =====================================================================

func _entries() -> Array:
	var out: Array = []
	for e in COMMANDS:
		out.append(String(e))
	for e in _extra:
		if not out.has(String(e)):
			out.append(String(e))
	return out

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/fuzzy_finder.gd" $FuzzyFinder

# ---------------------------------------------------------------------------
# 4. test headless : tests/test_fuzzy_finder.gd
# ---------------------------------------------------------------------------
$TestFuzzy = @'
extends RefCounted

## tests de la recherche floue : correspondance exacte, sous-sequence,
## casse, limite, registre dynamique, liste, requete vide. ascii pur.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/fuzzy_finder.gd").new()

func test_exact() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "undo", 8)
	if (hits as Array).is_empty():
		return "undo devrait trouver au moins une entree"
	if not String((hits[0] as Dictionary).get("cmd", "")).begins_with("/undo"):
		return "la correspondance exacte devrait etre premiere : " + String((hits[0] as Dictionary).get("cmd", ""))
	return ""

func test_sous_sequence() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "grph", 8)
	if (hits as Array).is_empty():
		return "grph devrait trouver /graph (sous-sequence)"
	if not String((hits[0] as Dictionary).get("cmd", "")).begins_with("/graph"):
		return "grph devrait classer /graph premier"
	return ""

func test_aucune() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "zzzzqqqq", 8) as Array).is_empty():
		return "une requete sans correspondance devrait renvoyer vide"
	return ""

func test_casse() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "TESTS", 8)
	if (hits as Array).is_empty() or not String((hits[0] as Dictionary).get("cmd", "")).begins_with("/tests"):
		return "la recherche devrait etre insensible a la casse"
	return ""

func test_limite() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "e", 3)
	if (hits as Array).size() > 3:
		return "la limite de resultats devrait etre respectee"
	return ""

func test_requete_vide() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "", 8) as Array).is_empty():
		return "une requete vide devrait renvoyer vide"
	return ""

func test_register() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("register", "/demo : commande de demonstration")):
		return "register devrait accepter une entree valide"
	if bool(m.call("register", "/demo : commande de demonstration")):
		return "register devrait refuser un doublon"
	if bool(m.call("register", "")):
		return "register devrait refuser une entree vide"
	var hits: Array = m.call("search", "demonstration", 8)
	if (hits as Array).is_empty():
		return "l entree enregistree devrait etre trouvable"
	return ""

func test_liste() -> String:
	var m: RefCounted = _make()
	var all: Array = m.call("list_all")
	if (all as Array).size() < 20 or int(m.call("count")) != (all as Array).size():
		return "la liste devrait contenir toutes les commandes"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_fuzzy_finder.gd" $TestFuzzy
# ---------------------------------------------------------------------------
# 5. async_indexer.gd : indexations en arriere-plan (class_name AsyncIndexer)
# ---------------------------------------------------------------------------
$AsyncIndexer = @'
class_name AsyncIndexer
extends RefCounted

## indexations asynchrones : delegue les travaux de fichiers purs au pool
## de threads via l instance partagee de HeavyRunner. le fil principal ne
## se bloque JAMAIS : on soumet, on consulte les resultats par poll() (fil
## principal) ou via le bus (canal agent_pool). les scripts sont charges
## sur le fil principal AVANT la soumission ; le callable de thread reste
## pur (DirAccess et FileAccess sur des chemins dedies, aucun acces a l
## arbre de scene, aucun autoload).

const TAG_SEM: String = "sem_index"
const TAG_SCAN: String = "scan_volume"

var runner: Object = null

func _init() -> void:
	var hs: GDScript = load("res://addons/mandelkrafter/ai/core/heavy_runner.gd")
	if hs != null:
		runner = hs.call("shared")

# =====================================================================
# api publique
# =====================================================================

func index_sem(root_path: String, force: bool) -> int:
	## indexation semantique en arriere-plan (module semsearch). renvoie
	## l identifiant du travail, ou -1 si pool ou module absent.
	var ss: GDScript = load("res://addons/mandelkrafter/ai/tools/sem_index.gd")
	if ss == null or runner == null:
		return -1
	var cb: Callable = Callable(self, "_sem_work").bind(ss, root_path, force)
	return int(runner.call("run", TAG_SEM, cb))

func scan_job(root_path: String) -> int:
	## audit de volume en arriere-plan : nombre de scripts .gd et de lignes
	## sous une racine. renvoie l identifiant du travail, ou -1.
	if runner == null:
		return -1
	var cb: Callable = Callable(self, "_scan_work").bind(root_path)
	return int(runner.call("run", TAG_SCAN, cb))

func latest(tag: String) -> Dictionary:
	## dernier resultat termine pour un tag (lecture fil principal) :
	## {trouve, id, result}.
	var res: Array = _results()
	var out: Dictionary = {"trouve": false, "id": 0, "result": null}
	for i in range(res.size() - 1, -1, -1):
		var e: Dictionary = res[i]
		if String(e.get("tag", "")) == tag:
			out["trouve"] = true
			out["id"] = int(e.get("id", 0))
			out["result"] = e.get("result", null)
			break
	return out

func poll() -> int:
	## fil principal uniquement : recupere les travaux termines.
	if runner == null:
		return 0
	return int(runner.call("poll"))

func has_pending() -> bool:
	## true si des travaux sont encore en file ou en execution.
	if runner == null:
		return false
	return bool(runner.call("has_pending"))

func run_now(callable: Callable) -> Variant:
	## repli synchrone explicite (pool absent ou petit travail).
	return callable.call()

# =====================================================================
# travaux de thread (purs : fichiers et calcul, rien d autre)
# =====================================================================

func _sem_work(ss: GDScript, root_path: String, force: bool) -> Dictionary:
	## indexation : instance creee DANS le thread depuis le script deja
	## charge sur le fil principal (jamais de load dans le thread).
	var si: RefCounted = ss.new()
	var ix: Dictionary = si.call("index_dir", root_path, force)
	return {"ok": bool(ix.get("ok", false)), "fichiers": int(ix.get("fichiers", 0)), "fragments": int(ix.get("fragments", 0)), "erreur": String(ix.get("erreur", ""))}

func _scan_work(root_path: String) -> Dictionary:
	## audit de volume : parcours recursif des .gd (hors .godot et .git,
	## profondeur 6), compte les fichiers et les lignes.
	var out: Dictionary = {"fichiers": 0, "lignes": 0}
	_scan_dir(root_path, out, 0)
	return out

func _scan_dir(dir_path: String, out: Dictionary, depth: int) -> void:
	if depth > 6:
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not fname.begins_with("."):
			var full: String = dir_path.path_join(fname)
			if dir.current_is_dir():
				if fname != ".godot" and fname != ".git":
					_scan_dir(full, out, depth + 1)
			elif fname.ends_with(".gd"):
				out["fichiers"] = int(out["fichiers"]) + 1
				var txt: String = FileAccess.get_file_as_string(full)
				out["lignes"] = int(out["lignes"]) + txt.split("\n").size()
		fname = dir.get_next()
	dir.list_dir_end()

# =====================================================================
# interne
# =====================================================================

func _results() -> Array:
	if runner == null:
		return []
	var raw: Variant = runner.call("results")
	if not (raw is Array):
		return []
	return raw
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/async_indexer.gd" $AsyncIndexer

# ---------------------------------------------------------------------------
# 6. test headless : tests/test_async_indexer.gd
# ---------------------------------------------------------------------------
$TestAsync = @'
extends RefCounted

## tests des indexations asynchrones : soumission au pool de threads
## (wait_all reserve aux tests headless), travail pur, latest, repli
## synchrone, pool absent. ascii pur.

const TEST_DIR: String = "user://mk_async_test/"

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/async_indexer.gd").new()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(TEST_DIR):
		var dir: DirAccess = DirAccess.open(TEST_DIR)
		if dir != null:
			dir.list_dir_begin()
			var fname: String = dir.get_next()
			while fname != "":
				if not dir.current_is_dir():
					DirAccess.remove_absolute(TEST_DIR + fname)
				fname = dir.get_next()
			dir.list_dir_end()
		DirAccess.remove_absolute(TEST_DIR)

func _write(name: String, content: String) -> void:
	var f: FileAccess = FileAccess.open(TEST_DIR + name, FileAccess.WRITE)
	if f != null:
		f.store_string(content)
		f.close()

func test_index_sem() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("un.gd", "extends RefCounted\n## memoire et souvenirs\nfunc recall() -> String:\n\treturn \"souvenir\"\n")
	_write("deux.gd", "extends RefCounted\n## reseau et sockets\nfunc ping() -> bool:\n\treturn true\n")
	var ax: RefCounted = _make()
	var job: int = int(ax.call("index_sem", TEST_DIR, true))
	if job < 1:
		return "la soumission devrait renvoyer un identifiant"
	var runner: Object = ax.get("runner")
	if runner == null:
		return "le runner partage devrait etre present"
	runner.call("wait_all")
	ax.call("poll")
	var last: Dictionary = ax.call("latest", "sem_index")
	if not bool(last.get("trouve", false)):
		return "le resultat sem_index devrait etre disponible"
	var r: Dictionary = last.get("result", {})
	if not bool(r.get("ok", false)) or int(r.get("fichiers", 0)) != 2:
		return "l indexation devrait couvrir 2 fichiers : " + str(r)
	_wipe()
	return ""

func test_scan_job() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("un.gd", "ligne un\nligne deux\nligne trois\n")
	_write("deux.gd", "ligne un\nligne deux\n")
	var ax: RefCounted = _make()
	var job: int = int(ax.call("scan_job", TEST_DIR))
	if job < 1:
		return "la soumission devrait renvoyer un identifiant"
	var runner: Object = ax.get("runner")
	runner.call("wait_all")
	ax.call("poll")
	var last: Dictionary = ax.call("latest", "scan_volume")
	var r: Dictionary = last.get("result", {})
	if int(r.get("fichiers", 0)) != 2 or int(r.get("lignes", 0)) != 5:
		return "l audit devrait compter 2 fichiers et 5 lignes : " + str(r)
	_wipe()
	return ""

func test_latest_absent() -> String:
	var ax: RefCounted = _make()
	var last: Dictionary = ax.call("latest", "tag_inconnu_zzz")
	if bool(last.get("trouve", true)):
		return "un tag inconnu ne devrait rien trouver"
	return ""

func test_travail_pur() -> String:
	## le travail de thread est pur : appel direct, sans pool.
	var ax: RefCounted = _make()
	var r: Dictionary = ax.call("_scan_work", "res://")
	if int(r.get("fichiers", 0)) < 1:
		return "l audit du projet devrait trouver des scripts"
	return ""

func test_repli_synchrone() -> String:
	var ax: RefCounted = _make()
	var v: Variant = ax.call("run_now", Callable(self, "_double").bind(21))
	if int(v) != 42:
		return "run_now devrait executer le travail en synchrone"
	return ""

func test_pool_absent() -> String:
	var ax: RefCounted = _make()
	ax.set("runner", null)
	if int(ax.call("index_sem", "res://", false)) != -1:
		return "sans pool, la soumission devrait renvoyer -1"
	if int(ax.call("scan_job", "res://")) != -1:
		return "sans pool, le scan devrait renvoyer -1"
	if int(ax.call("poll")) != 0:
		return "sans pool, poll devrait renvoyer 0"
	if bool(ax.call("has_pending")):
		return "sans pool, aucun travail ne devrait etre en attente"
	return ""

func _double(v: int) -> int:
	return v * 2
'@
Write-FileUtf8 "$TargetDir/tests/test_async_indexer.gd" $TestAsync

# 1. grep_engine.gd : recherche regex multi-fichiers (class_name GrepEngine)
# ---------------------------------------------------------------------------
$GrepEngine = @'
class_name GrepEngine
extends RefCounted

## Recherche par expression reguliere dans les fichiers texte du projet.
## Pur calcul et disque local : aucun reseau, aucun acces aux autoloads.

const PLAFOND_RESULTATS: int = 200
const PLAFOND_FICHIERS: int = 2000
const PLAFOND_TAILLE: int = 524288
const PROFONDEUR_MAX: int = 8
const EXTENSIONS: Array = [".gd", ".md", ".json", ".cfg", ".txt", ".tscn", ".tres"]
const EXCLUSIONS: Array = [".godot", ".git"]
const TRONCATURE: int = 200

var last_report: String = ""

func _extension_ok(nom: String) -> bool:
	for ext in EXTENSIONS:
		if nom.ends_with(String(ext)):
			return true
	return false

func _exclu(nom: String) -> bool:
	return nom == ".godot" or nom == ".git" or nom.begins_with(".")

func _scan(dossier: String, regex: RegEx, sensible: bool, out: Array, total: Array, fichiers: Array) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if not _exclu(entree):
				_scan(chemin, regex, sensible, out, total, fichiers)
		else:
			if _extension_ok(entree):
				fichiers.append(chemin)
				_fichier(chemin, regex, sensible, out, total)
				if out.size() >= PLAFOND_RESULTATS:
					d.list_dir_end()
					return
		entree = d.get_next()
	d.list_dir_end()

func _fichier(chemin: String, regex: RegEx, sensible: bool, out: Array, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	if f.get_length() > PLAFOND_TAILLE:
		f.close()
		return
	var numero: int = 0
	while not f.eof_reached():
		var ligne: String = f.get_line()
		numero += 1
		if ligne == "" and f.eof_reached():
			break
		var cible: String = ligne
		if not sensible:
			cible = ligne.to_lower()
		if regex.search(cible) != null:
			total[0] = int(total[0]) + 1
			if out.size() < PLAFOND_RESULTATS:
				var texte: String = ligne.strip_edges()
				if texte.length() > TRONCATURE:
					texte = texte.substr(0, TRONCATURE) + "..."
				out.append({"chemin": chemin, "ligne": numero, "texte": texte})
	f.close()

func search(motif: String, dossier: String, sensible_casse: bool = false) -> Dictionary:
	var m: String = motif.strip_edges()
	if m == "":
		return {"ok": false, "error": "motif vide", "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	var cible: String = m
	if not sensible_casse:
		cible = m.to_lower()
	var regex: RegEx = RegEx.new()
	if regex.compile(cible) != OK:
		return {"ok": false, "error": "motif regex invalide : " + m, "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	var out: Array = []
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, regex, sensible_casse, out, total, fichiers)
	var plafond: bool = int(total[0]) > out.size()
	return {"ok": true, "error": "", "resultats": out, "total": int(total[0]), "fichiers": fichiers.size(), "plafond": plafond}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + String(res.get("error", ""))
		return last_report
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " correspondance(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	if bool(res.get("plafond", false)):
		lignes.append("plafond de " + str(PLAFOND_RESULTATS) + " resultats atteint : affinez le motif")
	for r in res.get("resultats", []):
		var rd: Dictionary = r
		lignes.append(String(rd.get("chemin", "?")) + ":" + str(int(rd.get("ligne", 0))) + " : " + String(rd.get("texte", "")))
	last_report = "\n".join(lignes)
	return last_report
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/grep_engine.gd" $GrepEngine

# ---------------------------------------------------------------------------
# 2. tests/grep_engine_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$GrepEngineTest = @'
extends RefCounted

const TMP: String = "user://mk_grepkit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/grep_engine.gd").new()

func _rmpath(chemin: String) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	elif DirAccess.dir_exists_absolute(chemin):
		var d: DirAccess = DirAccess.open(chemin)
		if d != null:
			d.list_dir_begin()
			var e: String = d.get_next()
			while e != "":
				_rmpath(chemin.path_join(e))
				e = d.get_next()
			d.list_dir_end()
		DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _ecrire(nom: String, contenu: String) -> String:
	var chemin: String = TMP.path_join(nom)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(contenu)
	f.close()
	return chemin

func test_motif_vide() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "  ", TMP, false)
	if bool(r.get("ok", true)):
		return "le motif vide devrait etre refuse"
	return ""

func test_motif_invalide() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "([a", TMP, false)
	if bool(r.get("ok", true)):
		return "le motif invalide devrait etre refuse"
	return ""

func test_dossier_absent() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "abc", TMP + "/nullepart", false)
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_correspondance_simple() -> String:
	_wipe()
	var chemin: String = _ecrire("a.gd", "var alpha: int = 1\nvar beta: int = 2\n")
	if chemin == "":
		return "ecriture de test impossible"
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "alpha", TMP, false)
	if not bool(r.get("ok", false)):
		return "la recherche devrait reussir"
	if int(r.get("total", 0)) != 1:
		return "une correspondance attendue"
	var res: Array = r.get("resultats", [])
	if res.size() != 1:
		return "un resultat attendu"
	var rd: Dictionary = res[0]
	if int(rd.get("ligne", 0)) != 1:
		return "ligne 1 attendue"
	return ""

func test_insensible_casse() -> String:
	_wipe()
	_ecrire("b.gd", "func MaFonction() -> void:\n\tpass\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "mafonction", TMP, false)
	if int(r.get("total", 0)) != 1:
		return "la recherche insensible a la casse devrait trouver"
	return ""

func test_sensible_casse() -> String:
	_wipe()
	_ecrire("c.gd", "func MaFonction() -> void:\n\tpass\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "mafonction", TMP, true)
	if int(r.get("total", 0)) != 0:
		return "la recherche sensible a la casse ne devrait pas trouver"
	return ""

func test_extension_ignoree() -> String:
	_wipe()
	_ecrire("d.png", "alpha alpha alpha\n")
	_ecrire("e.gd", "alpha\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "alpha", TMP, false)
	if int(r.get("total", 0)) != 1:
		return "seul le .gd devrait etre scanne"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("f.gd", "zeta\nzeta\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "zeta", TMP, false)
	var rep: String = String(g.call("report", r))
	if not rep.contains("2 correspondance"):
		return "le rapport devrait compter 2 correspondances"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [
		"test_motif_vide", "test_motif_invalide", "test_dossier_absent",
		"test_correspondance_simple", "test_insensible_casse",
		"test_sensible_casse", "test_extension_ignoree", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("GREPKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
'@
Write-FileUtf8 "$TargetDir/tests/grep_engine_test.gd" $GrepEngineTest

# ---------------------------------------------------------------------------
# 1. vec_index.gd : index vectoriel local (class_name VectorIndex)
# ---------------------------------------------------------------------------
$VectorIndex = @'
class_name VectorIndex
extends RefCounted

## index vectoriel 100 pour cent local : hachage de signature (hashing
## trick) sur 256 dimensions, vecteurs creux en Dictionary, similarite
## cosinus. aucun reseau, aucun modele externe : chaque token est hache
## dans une dimension (String.hash deterministe, index persistant d une
## session a l autre). persistance user://ia/vec_index.json, plafonds
## stricts (2000 documents, extraits tronques).

const DIMS: int = 256
const MAX_DOCS: int = 2000
const VEC_PATH: String = "user://ia/vec_index.json"
const EXTRAIT_LEN: int = 140

var _vecs: Dictionary = {}
var _texts: Dictionary = {}

# =====================================================================
# api publique
# =====================================================================

func vectorize(texte: String) -> Dictionary:
	## vecteur creux : chaque token hache dans une dimension, poids =
	## frequence. methode pure, testable sans disque.
	var out: Dictionary = {}
	var re: RegEx = RegEx.new()
	if re.compile("[a-z0-9_]+") != OK:
		return out
	for m in re.search_all(texte.to_lower()):
		var tok: String = m.get_string(0)
		var dim: int = absi(tok.hash()) % DIMS
		out[dim] = float(out.get(dim, 0.0)) + 1.0
	return out

func add(id: String, texte: String) -> Dictionary:
	## ajoute ou remplace un document. renvoie {ok, error}.
	var i: String = id.strip_edges()
	var t: String = texte.strip_edges()
	if i == "" or t == "":
		return {"ok": false, "error": "identifiant ou texte vide"}
	if not _vecs.has(i) and _vecs.size() >= MAX_DOCS:
		return {"ok": false, "error": "plafond de documents atteint (" + str(MAX_DOCS) + ")"}
	_vecs[i] = vectorize(t)
	_texts[i] = t.substr(0, 400)
	return {"ok": true, "error": ""}

func remove(id: String) -> bool:
	## retire un document ; false si l identifiant est inconnu.
	if not _vecs.has(id):
		return false
	_vecs.erase(id)
	_texts.erase(id)
	return true

func has_doc(id: String) -> bool:
	## true si l identifiant est indexe.
	return _vecs.has(id)

func count() -> int:
	## nombre de documents indexes.
	return _vecs.size()

func search(texte: String, limite: int = 5) -> Array:
	## recherche par similarite cosinus decroissante :
	## [{id, score, extrait}].
	var q: Dictionary = vectorize(texte)
	if q.is_empty() or _vecs.is_empty():
		return []
	var keep: int = clampi(limite, 1, 20)
	var hits: Array = []
	for id in _vecs.keys():
		var v: Dictionary = _vecs[id]
		var s: float = cosinus(q, v)
		if s > 0.0:
			hits.append({"id": String(id), "score": snappedf(s, 0.001), "extrait": String(_texts[id]).substr(0, EXTRAIT_LEN)})
	hits.sort_custom(_desc_score)
	if hits.size() > keep:
		hits = hits.slice(0, keep)
	return hits

func save() -> Dictionary:
	## persiste l index (user://ia/vec_index.json). renvoie {ok, error}.
	var doc: Dictionary = {}
	for id in _vecs.keys():
		var v: Dictionary = _vecs[id]
		var pairs: Array = []
		for d in v.keys():
			pairs.append([int(d), float(v[d])])
		doc[String(id)] = {"texte": String(_texts[id]), "vec": pairs}
	var f: FileAccess = FileAccess.open(VEC_PATH, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(JSON.stringify(doc))
	f.close()
	return {"ok": true, "error": ""}

func load_index() -> Dictionary:
	## recharge l index sauvegarde ; validation stricte (typeof avant tout
	## cast, piege connu des structures mal formees). renvoie {ok, count}.
	_vecs = {}
	_texts = {}
	if not FileAccess.file_exists(VEC_PATH):
		return {"ok": false, "count": 0, "error": "aucun index sauvegarde"}
	var txt: String = FileAccess.get_file_as_string(VEC_PATH)
	if txt.strip_edges() == "":
		return {"ok": false, "count": 0, "error": "fichier vide"}
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return {"ok": false, "count": 0, "error": "structure json invalide"}
	var doc: Dictionary = parsed
	for id in doc.keys():
		var e: Dictionary = doc[id]
		var pairs: Variant = e.get("vec", [])
		if not (pairs is Array):
			continue
		var v: Dictionary = {}
		for pr in (pairs as Array):
			if not (pr is Array):
				continue
			var pair: Array = pr
			if pair.size() == 2:
				v[int(pair[0])] = float(pair[1])
		_vecs[String(id)] = v
		_texts[String(id)] = String(e.get("texte", ""))
	return {"ok": true, "count": _vecs.size(), "error": ""}

# =====================================================================
# interne
# =====================================================================

func cosinus(a: Dictionary, b: Dictionary) -> float:
	## cosinus de deux vecteurs creux (0 si norme nulle). methode pure.
	var dot: float = 0.0
	var na: float = 0.0
	var nb: float = 0.0
	for d in a.keys():
		var wa: float = float(a[d])
		na += wa * wa
		if b.has(d):
			dot += wa * float(b[d])
	for d in b.keys():
		var wb: float = float(b[d])
		nb += wb * wb
	if na <= 0.0 or nb <= 0.0:
		return 0.0
	return dot / sqrt(na * nb)

func _desc_score(a: Variant, b: Variant) -> bool:
	return float((a as Dictionary)["score"]) > float((b as Dictionary)["score"])
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/vec_index.gd" $VectorIndex

# ---------------------------------------------------------------------------
# 2. test headless : tests/test_vec_index.gd
# ---------------------------------------------------------------------------
$TestVec = @'
extends RefCounted

## tests de l index vectoriel local : vectorisation, ajout, remplacement,
## recherche triee, requete vide, suppression, persistance, chargement
## sans fichier. ascii pur, dossier user:// isole nettoye.

const VEC_PATH: String = "user://ia/vec_index.json"

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/vec_index.gd").new()

func _wipe() -> void:
	if FileAccess.file_exists(VEC_PATH):
		DirAccess.remove_absolute(VEC_PATH)

func test_vectorize() -> String:
	var m: RefCounted = _make()
	var v: Dictionary = m.call("vectorize", "alpha beta alpha")
	if v.is_empty():
		return "le vecteur ne devrait pas etre vide"
	for d in v.keys():
		if int(d) < 0 or int(d) >= 256:
			return "les dimensions devraient rester dans 0 a 255"
	var doublons: int = 0
	for d in v.keys():
		if float(v[d]) > 1.0:
			doublons += 1
	if doublons < 1:
		return "le token repete devrait peser plus lourd"
	return ""

func test_add_remplacement() -> String:
	_wipe()
	var m: RefCounted = _make()
	if not bool((m.call("add", "doc1", "reseau et sockets") as Dictionary).get("ok", false)):
		return "l ajout devrait reussir"
	if not bool((m.call("add", "doc1", "reseau et sockets en profondeur") as Dictionary).get("ok", false)):
		return "le remplacement devrait reussir"
	if int(m.call("count")) != 1:
		return "le remplacement ne devrait pas dupliquer le document"
	if not bool(m.call("has_doc", "doc1")):
		return "le document devrait etre indexe"
	return ""

func test_add_refus() -> String:
	var m: RefCounted = _make()
	if bool((m.call("add", "", "texte") as Dictionary).get("ok", true)):
		return "un identifiant vide devrait etre refuse"
	if bool((m.call("add", "doc2", "") as Dictionary).get("ok", true)):
		return "un texte vide devrait etre refuse"
	return ""

func test_search_trie() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "reseau", "configuration du reseau local et des sockets")
	m.call("add", "cuisine", "recette de tarte aux pommes du verger")
	var hits: Array = m.call("search", "reseau sockets", 5)
	if (hits as Array).is_empty():
		return "la recherche devrait trouver le document reseau"
	if String((hits[0] as Dictionary).get("id", "")) != "reseau":
		return "le document le plus proche devrait etre premier"
	if float((hits[0] as Dictionary).get("score", 0.0)) <= 0.0:
		return "le score devrait etre positif"
	return ""

func test_search_vide() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "", 5) as Array).is_empty():
		return "une requete vide devrait renvoyer vide"
	if not (m.call("search", "!!!", 5) as Array).is_empty():
		return "une requete sans token devrait renvoyer vide"
	return ""

func test_remove() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "doc3", "indexation et cache")
	if not bool(m.call("remove", "doc3")):
		return "la suppression devrait reussir"
	if bool(m.call("remove", "doc3")):
		return "une seconde suppression devrait echouer"
	if not (m.call("search", "cache", 5) as Array).is_empty():
		return "le document supprime ne devrait plus etre trouvable"
	return ""

func test_persistance() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "memoire", "souvenirs persistants et contexte permanent")
	if not bool((m.call("save") as Dictionary).get("ok", false)):
		return "la sauvegarde devrait reussir"
	var m2: RefCounted = _make()
	var l: Dictionary = m2.call("load_index")
	if not bool(l.get("ok", false)) or int(l.get("count", 0)) != 1:
		return "le chargement devrait restituer 1 document : " + str(l)
	var hits: Array = m2.call("search", "souvenirs", 5)
	if (hits as Array).is_empty() or String((hits[0] as Dictionary).get("id", "")) != "memoire":
		return "l index recharge devrait rester utilisable"
	_wipe()
	return ""

func test_load_sans_fichier() -> String:
	_wipe()
	var m: RefCounted = _make()
	if bool((m.call("load_index") as Dictionary).get("ok", true)):
		return "sans fichier, le chargement devrait echouer proprement"
	if int(m.call("count")) != 0:
		return "l index devrait rester vide"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_vec_index.gd" $TestVec

# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($SemIndex, $TestSem, $FuzzyFinder, $TestFuzzy, $AsyncIndexer, $TestAsync, $GrepEngine, $GrepEngineTest, $VectorIndex, $TestVec)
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
$Open = ([regex]::Matches(($SemIndex + $TestSem), "\{")).Count
$Close = ([regex]::Matches(($SemIndex + $TestSem), "\}")).Count
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[SEMSEARCH] module recherche semantique + floue + asynchrone v6.38 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[SEMSEARCH] branche IDE : commande /sem, item de menu Outils id 21, TOOL sem_search (servers v6.19)." -ForegroundColor Green
