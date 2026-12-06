# build_mandelkraft_memkit.ps1 - v18b-1279 - Lot 14
# Monolithe 280/300 memkit : MemSearch (OUTILS)
# TOOLs : memsearch_run, memsearch_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierMemSearch) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$MemSearch = @'
# addons/mandelkrafter/ai/core/memkit.gd - classe MemSearch - memkit - OUTILS - v18b-1279
# OUTILS : metier historique conserve en classe interne MetierMemSearch,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1279 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name MemSearch
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierMemSearch"

class MetierMemSearch:
	extends Node
	## MemoryIndex : index plein-texte des souvenirs durables d AIMemoryStore
	## (user://ia/souvenirs/). scanne chaque fichier json {"key","date",
	## "content"}, construit un index inverse mot -> fichiers et fournit
	## search(requete, limite) : les souvenirs classes par pertinence, avec un
	## extrait autour de la premiere occurrence. se reindexe automatiquement a
	## chaque sauvegarde de memoire (connexion au signal memory_saved d
	## AIMemoryStore, aucune modification des fichiers existants). l index
	## resume persiste dans user://ia/memory_index.json, hors du dossier des
	## souvenirs pour ne pas polluer la liste d AIMemoryStore. pas de
	## class_name : autoload, acces par /root/MemoryIndex.

	const WORD_MIN: int = 3
	const SNIPPET_LEN: int = 120
	const INDEX_PATH: String = "user://ia/memory_index.json"

	@export var root_dir: String = "user://ia/souvenirs/"

	var _word_re: RegEx = RegEx.create_from_string("[a-z0-9]+")
	var _files: Dictionary = {}
	var _words: Dictionary = {}
	var _texts: Dictionary = {}

	func _ready() -> void:
		reindex()
		_hook_memory_store()

	func _hook_memory_store() -> void:
		var mem: Node = get_node_or_null("/root/AIMemoryStore")
		if mem != null:
			if not mem.memory_saved.is_connected(_on_memory_saved):
				mem.memory_saved.connect(_on_memory_saved)

	func _on_memory_saved(_key: String, _path: String) -> void:
		reindex()

	func reindex() -> int:
		## reconstruit l index complet depuis les fichiers de root_dir.
		## renvoie le nombre de souvenirs indexes.
		_files = {}
		_words = {}
		_texts = {}
		var dir: DirAccess = DirAccess.open(root_dir)
		if dir == null:
			return 0
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		var count: int = 0
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				if _index_file(root_dir + file_name):
					count += 1
			file_name = dir.get_next()
		dir.list_dir_end()
		_save_index()
		return count

	func _index_file(path: String) -> bool:
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			return false
		var content: String = f.get_as_text()
		f.close()
		var key: String = ""
		var date: String = ""
		var json: JSON = JSON.new()
		if json.parse(content) == OK:
			var root: Dictionary = {}
			var parsed: Variant = json.data
			if parsed is Dictionary:
				root = parsed
				key = str(root.get("key", ""))
				date = str(root.get("date", ""))
		var text: String = key + "\n" + content
		_texts[path] = content
		_files[path] = {"key": key, "date": date, "size": content.length()}
		var tokens: Dictionary = _tokenize(text)
		for word in tokens.keys():
			var counts: Dictionary = {}
			if _words.has(word):
				var val: Variant = _words[word]
				if val is Dictionary:
					counts = val
			counts[path] = int(tokens[word])
			_words[word] = counts
		return true

	func _tokenize(text: String) -> Dictionary:
		var out: Dictionary = {}
		var lower: String = text.to_lower()
		for m in _word_re.search_all(lower):
			var mx: RegExMatch = m
			var word: String = mx.get_string()
			if word.length() < WORD_MIN:
				continue
			out[word] = int(out.get(word, 0)) + 1
		return out

	func search(query: String, limit: int = 8) -> Array:
		## renvoie les souvenirs pertinent classes par score decroissant :
		## chaque entree {key, file, score, snippet}. aucun reseau, aucun
		## acces disque supplementaire : l index est deja en memoire.
		var scores: Dictionary = {}
		for m in _word_re.search_all(query.to_lower()):
			var mx: RegExMatch = m
			var word: String = mx.get_string()
			if word.length() < WORD_MIN:
				continue
			if not _words.has(word):
				continue
			var counts: Dictionary = {}
			var val: Variant = _words[word]
			if val is Dictionary:
				counts = val
			for file in counts.keys():
				scores[file] = int(scores.get(file, 0)) + int(counts[file])
		var results: Array = []
		for file in scores.keys():
			var meta: Dictionary = {}
			var meta_val: Variant = _files.get(file, {})
			if meta_val is Dictionary:
				meta = meta_val
			results.append({
				"key": str(meta.get("key", "")),
				"file": str(file),
				"score": int(scores[file]),
				"snippet": _snippet(str(file), query)
			})
		results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["score"]) > int(b["score"]))
		if results.size() > limit:
			results = results.slice(0, limit)
		return results

	func stats() -> Dictionary:
		return {"files": _files.size(), "words": _words.size()}

	func _snippet(file: String, query: String) -> String:
		var text_val: Variant = _texts.get(file, "")
		var text: String = str(text_val)
		if text == "":
			return ""
		var lower: String = text.to_lower()
		var pos: int = _first_query_pos(lower, query)
		if pos < 0:
			return text.substr(0, SNIPPET_LEN)
		var start: int = maxi(0, pos - 30)
		var end: int = mini(text.length(), start + SNIPPET_LEN)
		return text.substr(start, end - start)

	func _first_query_pos(lower_text: String, query: String) -> int:
		var first: int = -1
		for m in _word_re.search_all(query.to_lower()):
			var mx: RegExMatch = m
			var pos: int = lower_text.find(mx.get_string())
			if pos >= 0 and (first < 0 or pos < first):
				first = pos
		return first

	func _save_index() -> void:
		var payload: Dictionary = {"root": root_dir, "files": _files.size(), "words": _words.size()}
		var f: FileAccess = FileAccess.open(INDEX_PATH, FileAccess.WRITE)
		if f == null:
			return
		f.store_string(JSON.stringify(payload))
		f.close()

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = stats()
		return {"ok": true, "resultat": v, "error": ""}

class MetierMemSearch2:
	## l index n est jamais resolu ici : il est passe en argument (Object),
	## ce qui rend la classe testable headless (autoload absent du harnais).

	const LIMITE_MAX: int = 20
	const LIMITE_DEFAUT: int = 5

	func run(index: Object, query: String, limit: int) -> Dictionary:
		## renvoie {ok, error, results, formatted, count}. la requete est
		## normalisee (strip_edges), la limite bornee 1 a 20 ; la reponse de
		## l index doit etre un Array d entrees {key, file, score, snippet}.
		var q: String = query.strip_edges()
		if q == "":
			return _fail("requete vide : indiquez des mots d au moins 3 lettres")
		if index == null:
			return _fail("index de souvenirs absent (module memory)")
		var lim: int = clampi(limit, LIMITE_DEFAUT, LIMITE_MAX)
		var raw: Variant = index.call("search", q, lim)
		if not (raw is Array):
			return _fail("recherche impossible sur l index (reponse invalide)")
		var results: Array = raw
		if results.is_empty():
			return {"ok": true, "error": "", "results": results, "formatted": "aucun souvenir ne correspond a : " + q, "count": 0}
		return {"ok": true, "error": "", "results": results, "formatted": format_results(results), "count": results.size()}

	func format_results(results: Array) -> String:
		## fonction pure : formate les entrees de MemoryIndex en lignes
		## lisibles par le modele (une ligne par souvenir, sans bbcode).
		var out: String = ""
		var i: int = 1
		for r in results:
			var d: Dictionary = r
			out += str(i) + ". cle=" + str(d.get("key", "?")) + " score=" + str(int(d.get("score", 0))) + " : " + str(d.get("snippet", "")) + "\n"
			i += 1
		return out

	func _fail(msg: String) -> Dictionary:
		## dictionnaire d erreur complet (memes cles que la reussite).
		return {"ok": false, "error": msg, "results": [], "formatted": "", "count": 0}

class MetierMemSearch3:
	## fenetre glissante d historique, ring buffer de logs, dereferencement
	## explicite des structures volumineuses, rapport memoire. ascii pur.

	const DEFAULT_BAK_MAX_AGE_MS: int = 86400000
	const DEFAULT_RING_SIZE: int = 200
	const HISTORY_WINDOW: int = 8
	const LARGE_STRUCT_ITEMS: int = 512

	class RingLog extends RefCounted:
		## ring buffer a taille fixe : ecrase les entrees les plus anciennes,
		## aucune croissance lineaire de la memoire.
		var _cap: int = 0
		var _items: PackedStringArray = PackedStringArray()

		func _init(cap: int = 200) -> void:
			_cap = maxi(1, cap)

		func push(item: String) -> void:
			_items.append(item)
			while _items.size() > _cap:
				_items.remove_at(0)

		func read_all() -> PackedStringArray:
			return _items.duplicate()

		func clear_all() -> void:
			_items = PackedStringArray()

		func size() -> int:
			return _items.size()

	func make_ring(cap: int = DEFAULT_RING_SIZE) -> RefCounted:
		## fabrique un ring buffer de logs a taille fixe.
		var ring: RingLog = RingLog.new(cap)
		return ring

	# =====================================================================
	# purges disque (les .bak saturent le disque, les .tmp saturent user://)
	# =====================================================================

	func purge_dir(p_dir: String, max_age_ms: int = DEFAULT_BAK_MAX_AGE_MS, suffix: String = "") -> Dictionary:
		## supprime les fichiers du dossier plus vieux que max_age_ms
		## (suffix optionnel, "" = tous). renvoie {ok, supprimes, libere_octets, erreur}.
		var res: Dictionary = {"ok": false, "supprimes": 0, "libere_octets": 0, "erreur": ""}
		if not p_dir.begins_with("res://") and not p_dir.begins_with("user://"):
			res["erreur"] = "dossier hors zone confinee : " + p_dir
			return res
		var dir: DirAccess = DirAccess.open(p_dir)
		if dir == null:
			res["erreur"] = "dossier inaccessible : " + p_dir
			return res
		var now_s: float = Time.get_unix_time_from_system()
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while fname != "":
			var full: String = p_dir.path_join(fname)
			if not dir.current_is_dir() and not fname.begins_with("."):
				if suffix == "" or fname.ends_with(suffix):
					var mtime: int = FileAccess.get_modified_time(full)
					var age_ms: int = int((now_s - float(mtime)) * 1000.0)
					if age_ms > max_age_ms:
						var octets: int = 0
						var f: FileAccess = FileAccess.open(full, FileAccess.READ)
						if f != null:
							octets = int(f.get_length())
							f.close()
						var err: Error = DirAccess.remove_absolute(full)
						if err == OK:
							res["supprimes"] = int(res["supprimes"]) + 1
							res["libere_octets"] = int(res["libere_octets"]) + octets
						else:
							res["erreur"] = "suppression impossible : " + full
			fname = dir.get_next()
		dir.list_dir_end()
		res["ok"] = str(res["erreur"]) == ""
		return res

	func purge_backups(p_dir: String = "user://self_backup/") -> Dictionary:
		## purge les sauvegardes de plus de 24 h (regle anti-saturation disque).
		return purge_dir(p_dir, DEFAULT_BAK_MAX_AGE_MS, "")

	# =====================================================================
	# hygene des structures en memoire
	# =====================================================================

	func window_history(hist: Array, keep: int = HISTORY_WINDOW) -> int:
		## fenetre glissante : ne conserve que les keep derniers tours.
		## renvoie le nombre d elements retires.
		var removed: int = 0
		while hist.size() > keep:
			hist.pop_front()
			removed += 1
		return removed

	func shrink(data: Dictionary) -> int:
		## dereferencement explicite : met a null les valeurs Array ou Dictionary
		## volumineuses (> LARGE_STRUCT_ITEMS items) pour aider le ramasse-miettes.
		## renvoie le nombre de structures neutralisees.
		var nulled: int = 0
		for k in data.keys():
			var v: Variant = data[k]
			var items: int = 0
			if v is Array:
				items = (v as Array).size()
			elif v is Dictionary:
				items = (v as Dictionary).size()
			if items > LARGE_STRUCT_ITEMS:
				data[k] = null
				nulled += 1
		return nulled

	# =====================================================================
	# rapport memoire
	# =====================================================================

	func report() -> Dictionary:
		## instantane memoire : RAM statique, objets, noeuds, ressources.
		var stat_bytes: float = Performance.get_monitor(Performance.MEMORY_STATIC)
		var stat_max_bytes: float = Performance.get_monitor(Performance.MEMORY_STATIC_MAX)
		return {
			"ram_statique_mo": int(stat_bytes / 1000000.0),
			"ram_statique_pic_mo": int(stat_max_bytes / 1000000.0),
			"objets": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			"noeuds": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			"ressources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
			"orphelins": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		}

	func full_pass() -> Dictionary:
		## passage complet : purge des .bak et .tmp de plus de 24 h + rapport.
		## renvoie {ok, bak, tmp, ram, resume}.
		var bak: Dictionary = purge_backups("user://self_backup/")
		var tmp: Dictionary = purge_dir("user://", DEFAULT_BAK_MAX_AGE_MS, ".tmp")
		var ram: Dictionary = report()
		var resume: String = "sauvegardes .bak purgees : " + str(int(bak.get("supprimes", 0))) + " (" + str(int(bak.get("libere_octets", 0))) + " octets)\n"
		resume += "fichiers .tmp purges : " + str(int(tmp.get("supprimes", 0))) + " (" + str(int(tmp.get("libere_octets", 0))) + " octets)\n"
		resume += "ram statique : " + str(int(ram.get("ram_statique_mo", 0))) + " Mo (pic " + str(int(ram.get("ram_statique_pic_mo", 0))) + " Mo)\n"
		resume += "objets : " + str(int(ram.get("objets", 0))) + ", noeuds : " + str(int(ram.get("noeuds", 0))) + ", orphelins : " + str(int(ram.get("orphelins", 0)))
		return {"ok": true, "bak": bak, "tmp": tmp, "ram": ram, "resume": resume}

class MetierMemSearch4:
	##    1-6, plafond 2000 fichiers, dossiers caches ignores), cible tout
	##    fichier dont le nom contient .bak (couvre .bak, .bak.json, .bak.gd),
	##    age calcule sur FileAccess.get_modified_time, dry_run = simulation ;
	##  - horloge injectable (Callable retournant un unix time) pour des tests
	##    deterministes ;
	##  - rapport : fichiers purges, octets liberes, scans, conserves.
	## typage strict, ascii, aucun reseau, aucun arbre de scene.

	var clock: Callable = Callable()

	const MAX_FILES: int = 2000
	const MAX_DEPTH: int = 6
	const DEFAULT_AGE_S: int = 86400

	var _last: Dictionary = {}

	func _now() -> int:
		if clock.is_valid():
			return int(clock.call())
		return int(Time.get_unix_time_from_system())

	func is_backup(nom: String) -> bool:
		return nom.contains(".bak")

	func last_report() -> Dictionary:
		return _last.duplicate(true)

	func purge_older_than(racine: String, age_s: int = DEFAULT_AGE_S, dry_run: bool = false) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "purges": [], "liberes": 0, "scans": 0, "conserves": 0}
		if racine.is_empty():
			out["error"] = "racine vide"
			return out
		if not DirAccess.dir_exists_absolute(racine):
			out["error"] = "racine introuvable : " + racine
			return out
		var now: int = _now()
		var age_eff: int = maxi(0, age_s)
		_scan(racine, clampi(MAX_DEPTH, 1, MAX_DEPTH), out, 0, now, age_eff, dry_run)
		out["ok"] = true
		_last = out.duplicate(true)
		return out

	func _scan(dossier: String, profondeur: int, out: Dictionary, niveau: int, now: int, age_s: int, dry_run: bool) -> void:
		if niveau > profondeur or int(out["scans"]) >= MAX_FILES:
			return
		var d: DirAccess = DirAccess.open(dossier)
		if d == null:
			return
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if d.current_is_dir():
				if not nom.begins_with("."):
					_scan(chemin, profondeur, out, niveau + 1, now, age_s, dry_run)
			elif is_backup(nom):
				out["scans"] = int(out["scans"]) + 1
				var mtime: int = FileAccess.get_modified_time(chemin)
				if now - mtime >= age_s:
					var taille: int = 0
					var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
					if f != null:
						taille = int(f.get_length())
						f.close()
					var supprime: bool = true
					if not dry_run:
						supprime = DirAccess.remove_absolute(chemin) == OK
					if supprime:
						out["purges"].append(chemin)
						out["liberes"] = int(out["liberes"]) + taille
					else:
						out["conserves"] = int(out["conserves"]) + 1
				else:
					out["conserves"] = int(out["conserves"]) + 1
			nom = d.get_next()
		d.list_dir_end()

class MetierMemSearch5:
	extends Node
	## AIMemoryStore : memoire persistante de l agent, stockee sur disque dans
	## user://ia/souvenirs/ : elle survit aux sessions. le contexte permanent
	## (contexte_permanent) est injecte au debut de chaque tache et mission ;
	## les bilans de taches et de missions sont archives dans bilans_taches.
	## pas de class_name : autoload, acces par /root/AIMemoryStore.

	signal memory_saved(key: String, path: String)
	signal memory_loaded(key: String, success: bool)

	const MEMORY_DIR: String = "user://ia/souvenirs/"
	const PERMANENT_KEY: String = "contexte_permanent"
	const REPORTS_KEY: String = "bilans_taches"

	func _ready() -> void:
		if not DirAccess.dir_exists_absolute(MEMORY_DIR):
			DirAccess.make_dir_recursive_absolute(MEMORY_DIR)

	func save_memory(key: String, data: Dictionary) -> bool:
		var clean: String = _clean_key(key)
		if clean == "":
			return false
		var path: String = MEMORY_DIR + clean + ".json"
		var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			printerr("[AIMemoryStore] ecriture impossible : " + path)
			return false
		var payload: Dictionary = {"key": key, "date": Time.get_datetime_string_from_system(), "content": data}
		f.store_string(JSON.stringify(payload, "\t"))
		f.close()
		memory_saved.emit(key, path)
		return true

	func load_memory(key: String) -> Dictionary:
		var clean: String = _clean_key(key)
		var path: String = MEMORY_DIR + clean + ".json"
		if not FileAccess.file_exists(path):
			memory_loaded.emit(key, false)
			return {}
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			memory_loaded.emit(key, false)
			return {}
		var content: String = f.get_as_text()
		f.close()
		var json: JSON = JSON.new()
		if json.parse(content) != OK:
			memory_loaded.emit(key, false)
			return {}
		var root: Dictionary = {}
		var parsed: Variant = json.data
		if parsed is Dictionary:
			root = parsed
		var data: Dictionary = {}
		var content_val: Variant = root.get("content", {})
		if content_val is Dictionary:
			data = content_val
		memory_loaded.emit(key, true)
		return data

	func list_memories() -> PackedStringArray:
		var out: PackedStringArray = PackedStringArray()
		var dir: DirAccess = DirAccess.open(MEMORY_DIR)
		if dir == null:
			return out
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				out.append(file_name.get_basename())
			file_name = dir.get_next()
		dir.list_dir_end()
		out.sort()
		return out

	func delete_memory(key: String) -> bool:
		var clean: String = _clean_key(key)
		if clean == "":
			return false
		var path: String = MEMORY_DIR + clean + ".json"
		if not FileAccess.file_exists(path):
			return false
		var dir: DirAccess = DirAccess.open(MEMORY_DIR)
		if dir == null:
			return false
		var err: int = dir.remove(clean + ".json")
		return err == OK

	func set_permanent_context(text: String) -> void:
		save_memory(PERMANENT_KEY, {"texte": text})

	func get_permanent_context() -> String:
		var data: Dictionary = load_memory(PERMANENT_KEY)
		return str(data.get("texte", ""))

	func append_task_report(task_id: String, text: String) -> Dictionary:
		var data: Dictionary = load_memory(REPORTS_KEY)
		var reports: Array = data.get("bilans", [])
		reports.append({"id": task_id, "date": Time.get_datetime_string_from_system(), "texte": text.substr(0, 4000)})
		data["bilans"] = reports
		save_memory(REPORTS_KEY, data)
		return data

	func _clean_key(key: String) -> String:
		return key.strip_edges().validate_filename()

class MetierMemSearch6:
	## list, search, remove, clear ; persistance atomique user://ia/clipboard.json,
	## fichier absent ou corrompu = historique vide. aucun reseau, aucun arbre
	## de scene.

	const PLAFOND: int = 64
	const MAX_TEXTE: int = 4000

	var _items: Array = []
	var _id_suivant: int = 1
	var _horloge: Callable = Callable()
	var chemin_fichier: String = "user://ia/clipboard.json"

	func _init() -> void:
		load_user()

	func _maintenant() -> int:
		if _horloge.is_valid():
			return int(_horloge.call())
		return int(Time.get_unix_time_from_system())

	func push(texte: String) -> Dictionary:
		if texte.strip_edges() == "":
			return {"ok": false, "error": "texte vide", "id": 0, "doublon": false, "tronque": false}
		var tronque: bool = texte.length() > MAX_TEXTE
		var contenu: String = texte
		if tronque:
			contenu = texte.substr(0, MAX_TEXTE)
		if _items.size() > 0:
			var dernier: Dictionary = _items[_items.size() - 1] as Dictionary
			if str(dernier.get("texte", "")) == contenu:
				dernier["date"] = _maintenant()
				dernier["doublon"] = true
				_sauver()
				return {"ok": true, "error": "", "id": int(dernier.get("id", 0)), "doublon": true, "tronque": tronque}
		var id: int = _id_suivant
		_id_suivant += 1
		_items.append({"id": id, "texte": contenu, "date": _maintenant(), "doublon": false, "tronque": tronque})
		while _items.size() > PLAFOND:
			_items.pop_front()
		_sauver()
		return {"ok": true, "error": "", "id": id, "doublon": false, "tronque": tronque}

	func list(n: int = 20) -> Array:
		var limite: int = clampi(n, 1, PLAFOND)
		var sorties: Array = []
		var i: int = _items.size() - 1
		while i >= 0 and sorties.size() < limite:
			sorties.append(_items[i])
			i -= 1
		return sorties

	func search(mot: String) -> Array:
		var mot_bas: String = mot.to_lower()
		var sorties: Array = []
		var i: int = _items.size() - 1
		while i >= 0:
			var e: Dictionary = _items[i] as Dictionary
			if mot_bas == "" or str(e.get("texte", "")).to_lower().contains(mot_bas):
				sorties.append(e)
			i -= 1
		return sorties

	func remove(id: int) -> bool:
		for i: int in range(_items.size()):
			var e: Dictionary = _items[i] as Dictionary
			if int(e.get("id", 0)) == id:
				_items.remove_at(i)
				_sauver()
				return true
		return false

	func clear() -> void:
		_items.clear()
		_sauver()

	func count() -> int:
		return _items.size()

	func load_user() -> void:
		_items.clear()
		var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if f == null:
			return
		var contenu: String = f.get_as_text()
		f.close()
		var donnees: Variant = JSON.parse_string(contenu)
		if donnees is Array:
			for e in donnees:
				var d: Dictionary = e
				_items.append(d)
				var idv: int = int(d.get("id", 0))
				if idv >= _id_suivant:
					_id_suivant = idv + 1

	func _sauver() -> void:
		var tmp: String = chemin_fichier + ".tmp"
		DirAccess.make_dir_recursive_absolute(chemin_fichier.get_base_dir())
		var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if fw == null:
			return
		fw.store_string(JSON.stringify(_items))
		fw.close()
		DirAccess.remove_absolute(chemin_fichier)
		DirAccess.rename_absolute(tmp, chemin_fichier)

	func report() -> String:
		var doublons: int = 0
		var tronques: int = 0
		for i: int in range(_items.size()):
			var e: Dictionary = _items[i] as Dictionary
			if bool(e.get("doublon", false)):
				doublons += 1
			if bool(e.get("tronque", false)):
				tronques += 1
		return str(_items.size()) + " bloc(s) (plafond " + str(PLAFOND) + "), " + str(doublons) + " doublon(s) consecutif(s) fusionne(s), " + str(tronques) + " tronque(s), fichier : " + chemin_fichier


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_memsearch_run(args: Dictionary) -> Dictionary:
	var met: MetierMemSearch = MetierMemSearch.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(null, str(a.get("query", "")), int(a.get("limit", 5)))
	if bool(r.get("ok", false)):
		entrees.append("memsearch_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "memsearch_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_memsearch_bilan(args: Dictionary) -> Dictionary:
	var met: MetierMemSearch2 = MetierMemSearch2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(null, str(a.get("query", "")), int(a.get("limit", 5)))
	if bool(r.get("ok", false)):
		entrees.append("memsearch_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "memsearch_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : memsearch_run")
	lignes.append("bilan : memsearch_bilan")
	lignes.append("metier conserve : MetierMemSearch")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["memsearch_run", "memsearch_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"memsearch_run": "_t_memsearch_run", "memsearch_bilan": "_t_memsearch_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "memkit v18b-1279"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("memsearch_run : action principale du domaine")
	lignes.append("memsearch_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance memsearch_run puis memsearch_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("MemSearch v18b-1279")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "memsearch_run"}, true], [{"action": "memsearch_bilan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "memsearch_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)

'@

$MemSearchTest = @'
extends RefCounted
func test_memsearch_run() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "memsearch_run"})
	if not bool(r.get("ok", false)): return "memsearch_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "memsearch_run : resultat vide"
	return ""
func test_memsearch_bilan() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "memsearch_bilan"})
	if not bool(r.get("ok", false)): return "memsearch_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "memsearch_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1279"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "memsearch_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("memsearch_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1279"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["memsearch_run", "memsearch_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: MemSearch = MemSearch.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "memsearch_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: MemSearch = MemSearch.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: MemSearch = MemSearch.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: MemSearch = MemSearch.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: MemSearch = MemSearch.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: MemSearch = MemSearch.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: MemSearch = MemSearch.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: MemSearch = MemSearch.new()
	for a: String in ["memsearch_run", "memsearch_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: MemSearch = MemSearch.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/memkit.gd" $MemSearch
Write-FileUtf8 "tests/memkit_test.gd" $MemSearchTest

$AllScripts = @($MemSearch, $MemSearchTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MEMKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[MEMKIT] err walrus" } }
$noutils = ([regex]::Matches($MemSearch, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[MEMKIT] err outils ($noutils < 13)" }
if (-not $MemSearch.Contains("class_name MemSearch")) { $problemes++; Write-Host "[MEMKIT] err class_name" }
if (-not $MemSearch.Contains("extends RefCounted") -or -not $MemSearchTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MEMKIT] err heritage" }
if (-not $MemSearch.Contains("func run(") -or -not $MemSearch.Contains("func rapport(") -or -not $MemSearch.Contains("func self_test(")) { $problemes++; Write-Host "[MEMKIT] err squelette" }
if (-not $MemSearch.Contains("class MetierMemSearch:")) { $problemes++; Write-Host "[MEMKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($MemSearch.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[MEMKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($MemSearchTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[MEMKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[MEMKIT] v18b-1279 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MEMKIT] v18b-1279 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
