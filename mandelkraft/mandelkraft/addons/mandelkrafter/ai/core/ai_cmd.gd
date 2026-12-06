class_name AICmd
extends RefCounted
## Couche d outils de l agent : lecture, ecriture, patchs chirurgicaux,
## arborescence, verification headless, extraction des appels d outils,
## renommage global de symboles, banc de tests, symboles et dependances,
## workspaces isoles. typage strict, ascii sans accents.

const MAX_DEPTH: int = 10

static var active_workspace: String = ""

# --- workspaces isoles ------------------------------------------------------
# quand un workspace est actif, tous les chemins res:// de l agent sont
# reroutes vers res://workspace/subproject_lab/<nom>/ : l agent travaille
# dans un bac a sable sans jamais toucher le projet mandelkraft lui-meme.
# les chemins res://workspace/... et user://... ne sont jamais reroutes.

static func resolve_path(path: String) -> String:
	if active_workspace == "":
		return path
	if not path.begins_with("res://"):
		return path
	if path.begins_with("res://workspace/"):
		return path
	return "res://workspace/subproject_lab/" + active_workspace + "/" + path.substr(6)

static func set_workspace(name: String) -> String:
	if name == "":
		active_workspace = ""
		return "OK: workspace desactive, chemins res:// normaux."
	if not _is_ws_name(name):
		return "ERROR: nom de workspace invalide (lettres, chiffres, _ et - uniquement)."
	active_workspace = name
	var box: String = "res://workspace/subproject_lab/" + name
	if not DirAccess.dir_exists_absolute(box):
		var mk: int = DirAccess.make_dir_recursive_absolute(box)
		if mk != OK:
			active_workspace = ""
			return "ERROR: creation du workspace impossible (" + str(mk) + ")."
	return "OK: workspace actif : " + name + " (chemins res:// reroutes vers " + box + "/)."

static func list_workspaces() -> String:
	var box_root: String = "res://workspace/subproject_lab"
	var out: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(box_root)
	if dir != null:
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if dir.current_is_dir() and not entry.begins_with("."):
				out.append(entry)
			entry = dir.get_next()
		dir.list_dir_end()
	out.sort()
	var active_mark: String = active_workspace
	var text: String = "workspaces dans " + box_root + " :"
	if active_mark != "":
		text += " (actif : " + active_mark + ")"
	if out.is_empty():
		text += "\n(aucun)"
		return text
	for w in out:
		text += "\n- " + str(w)
	return text

static func _is_ws_name(name: String) -> bool:
	if name == "":
		return false
	for c in name:
		if not ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-".contains(c)):
			return false
	return true

static func _is_identifier(name: String) -> bool:
	if name == "":
		return false
	if name.substr(0, 1).is_valid_int():
		return false
	for c in name:
		if not ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(c)):
			return false
	return true

# --- operations fichiers (respects du workspace actif) ----------------------

static func read_file(path: String) -> String:
	path = resolve_path(path)
	if not FileAccess.file_exists(path):
		return "ERROR: introuvable : " + path
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "ERROR: lecture impossible : " + path
	var content: String = f.get_as_text()
	f.close()
	return content

static func write_file(path: String, content: String) -> String:
	path = resolve_path(path)
	# v6.10 : validation de parse AVANT ecriture (module parseguard ; sans
	# lui, comportement historique conserve). toute ecriture .gd / .json /
	# .tscn invalide est refusee sans toucher au disque.
	var pg_path: String = "res://addons/mandelkrafter/ai/tools/parse_guard.gd"
	if ResourceLoader.exists(pg_path):
		var pg: RefCounted = load(pg_path).new()
		var pg_res: Dictionary = pg.call("precheck_file", path, content)
		if not bool(pg_res.get("ok", false)):
			var issues_txt: String = ", ".join(pg_res.get("issues", PackedStringArray()) as PackedStringArray)
			return "ERROR: ecriture refusee, validation de parse en echec : " + issues_txt.substr(0, 300)
	var dir: String = path.get_base_dir()
	if dir != "" and not DirAccess.dir_exists_absolute(dir):
		var mk: int = DirAccess.make_dir_recursive_absolute(dir)
		if mk != OK:
			return "ERROR: creation du dossier impossible (" + str(mk) + ") : " + dir
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return "ERROR: ecriture impossible : " + path
	f.store_string(content)
	f.close()
	return "OK: ecrit : " + path

static func delete_file(path: String) -> String:
	path = resolve_path(path)
	if not FileAccess.file_exists(path):
		return "ERROR: introuvable : " + path
	var dir: DirAccess = DirAccess.open(path.get_base_dir())
	if dir == null:
		return "ERROR: dossier inaccessible : " + path.get_base_dir()
	var err: int = dir.remove(path.get_file())
	if err != OK:
		return "ERROR: suppression impossible (" + str(err) + ") : " + path
	return "OK: supprime : " + path

# --- operations de lot v6.8.1 (handlers du TOOL batch_execute) ---------------
# exec applique une operation {outil, args} ; snapshot rend le contenu du
# fichier cible (null si absent) ; restore remet l instantane ou supprime.
# confinement identique a apply_patch (module liveops, garde si present).

static func batch_exec_op(op: Dictionary) -> Dictionary:
	var outil: String = str(op.get("outil", ""))
	var args_v: Variant = op.get("args", {})
	var args_o: Dictionary = {}
	if args_v is Dictionary:
		args_o = args_v
	var target: String = resolve_path(str(args_o.get("path", "")))
	var guard_path: String = "res://addons/mandelkrafter/ai/tools/path_guard.gd"
	if ResourceLoader.exists(guard_path):
		var guard: RefCounted = load(guard_path).new()
		var g_res: Dictionary = guard.call("check_write", target, PackedStringArray(["res://", "user://ia/"]))
		if not bool(g_res.get("ok", false)):
			return {"ok": false, "error": str(g_res.get("error", ""))}
	if outil == "write_file":
		var txt: String = str(args_o.get("texte", ""))
		if txt == "":
			return {"ok": false, "error": "argument texte manquant"}
		var w: String = write_file(target, txt)
		if w.begins_with("ERROR"):
			return {"ok": false, "error": w}
		return {"ok": true, "error": ""}
	if outil == "apply_patch":
		var ptxt: String = str(args_o.get("patch", ""))
		if ptxt == "":
			return {"ok": false, "error": "argument patch manquant"}
		var p: String = apply_patch(target, ptxt)
		if p.begins_with("ERROR"):
			return {"ok": false, "error": p}
		return {"ok": true, "error": ""}
	if outil == "delete_file":
		var d: String = delete_file(target)
		if d.begins_with("ERROR"):
			return {"ok": false, "error": d}
		return {"ok": true, "error": ""}
	return {"ok": false, "error": "outil de lot inconnu : " + outil + " (write_file, apply_patch, delete_file)"}

static func batch_snapshot(target: String) -> Variant:
	if not FileAccess.file_exists(target):
		return null
	var f: FileAccess = FileAccess.open(target, FileAccess.READ)
	if f == null:
		return null
	var c: String = f.get_as_text()
	f.close()
	return c

static func batch_restore(target: String, snap: Variant) -> Dictionary:
	if snap == null:
		if FileAccess.file_exists(target):
			var err: int = DirAccess.remove_absolute(target)
			if err != OK:
				return {"ok": false, "error": "suppression du fichier cree impossible : " + target}
		return {"ok": true, "error": ""}
	if not (snap is String):
		return {"ok": false, "error": "instantane invalide"}
	var parent: String = target.get_base_dir()
	if parent != "" and not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f2: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if f2 == null:
		return {"ok": false, "error": "restauration impossible : " + target}
	f2.store_string(str(snap))
	f2.close()
	return {"ok": true, "error": ""}

static func list_files(dir_path: String) -> String:
	dir_path = resolve_path(dir_path)
	var files: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return "ERROR: dossier introuvable : " + dir_path
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		if not dir.current_is_dir():
			files.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	files.sort()
	var text: String = "fichiers dans " + dir_path + " :"
	if files.is_empty():
		text += "\n(aucun)"
		return text
	for f in files:
		text += "\n" + str(f)
	return text

static func list_tree(dir_path: String, prefix: String = "", depth: int = 0) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if depth > MAX_DEPTH:
		return out
	dir_path = resolve_path(dir_path)
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return out
	dir.list_dir_begin()
	var entries: Array = []
	var file_name: String = dir.get_next()
	while file_name != "":
		if not file_name.begins_with("."):
			if dir.current_is_dir():
				entries.append({"n": file_name, "d": true})
			else:
				entries.append({"n": file_name, "d": false})
		file_name = dir.get_next()
	dir.list_dir_end()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["n"]) < str(b["n"]))
	for e in entries:
		var ed: Dictionary = e
		var name: String = str(ed["n"])
		var full: String = dir_path.path_join(name)
		if bool(ed["d"]):
			out.append(prefix + name + "/")
			out.append_array(list_tree(full, prefix + "  ", depth + 1))
		else:
			out.append(prefix + name)
	return out

static func check_script(path: String) -> String:
	path = resolve_path(path)
	var exec: String = OS.get_executable_path()
	var proj_dir: String = ProjectSettings.globalize_path("res://")
	var script_path: String = ProjectSettings.globalize_path(path)
	var args: PackedStringArray = PackedStringArray(["--headless", "--path", proj_dir, "--check-only", "--script", script_path])
	var output: Array = []
	var code: int = OS.execute(exec, args, output, true)
	var text: String = ""
	for l in output:
		text += str(l) + "\n"
	if code == 0:
		return "OK: script valide : " + path + "\n" + text
	return "ERROR: script invalide (" + str(code) + ") : " + path + "\n" + text

# --- patchs chirurgicaux ----------------------------------------------------
# format du bloc (entre ==DEBUT== et ==FIN==, plusieurs segments possibles) :
# --ANCIEN--
# bloc exact a remplacer, retours a la ligne compris
# --NOUVEAU--
# bloc de remplacement
# --FINPATCH--
# le premier segment introuvable arrete le patch avec une erreur explicite ;
# aucune ecriture n a lieu tant que tous les segments ne sont pas valides.

static func apply_patch(path: String, patch_text: String) -> String:
	path = resolve_path(path)
	# confinement v6.8.1 : toute ecriture hors racines autorisees ou sur un
	# chemin protege (.godot/, project.godot) est refusee AVANT lecture
	# (module liveops ; sans lui, comportement historique conserve).
	var guard_path: String = "res://addons/mandelkrafter/ai/tools/path_guard.gd"
	if ResourceLoader.exists(guard_path):
		var guard: RefCounted = load(guard_path).new()
		var g_res: Dictionary = guard.call("check_write", path, PackedStringArray(["res://", "user://ia/"]))
		if not bool(g_res.get("ok", false)):
			return "ERROR: " + str(g_res.get("error", ""))
	if not FileAccess.file_exists(path):
		return "ERROR: introuvable : " + path
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "ERROR: lecture impossible : " + path
	var content: String = f.get_as_text()
	f.close()
	var segments: Array = []
	var mode: String = "none"
	var old_buf: String = ""
	var new_buf: String = ""
	var lines: PackedStringArray = patch_text.split("\n")
	for line in lines:
		var trimmed: String = line.strip_edges()
		if trimmed == "--ANCIEN--":
			if mode != "none":
				return "ERROR: format de patch invalide (--ANCIEN-- inattendu)."
			mode = "old"
			old_buf = ""
		elif trimmed == "--NOUVEAU--":
			if mode != "old":
				return "ERROR: format de patch invalide (--NOUVEAU-- sans --ANCIEN--)."
			mode = "new"
			new_buf = ""
		elif trimmed == "--FINPATCH--":
			if mode != "new":
				return "ERROR: format de patch invalide (--FINPATCH-- sans --NOUVEAU--)."
			segments.append({"old": old_buf, "new": new_buf})
			mode = "none"
		else:
			if mode == "old":
				old_buf += line + "\n"
			elif mode == "new":
				new_buf += line + "\n"
	if mode != "none":
		return "ERROR: format de patch invalide (segment non termine par --FINPATCH--)."
	if segments.is_empty():
		return "ERROR: aucun segment --ANCIEN-- / --NOUVEAU-- / --FINPATCH-- dans le bloc."
	var applied: int = 0
	for s in segments:
		var sd: Dictionary = s
		var old_s: String = str(sd["old"])
		var new_s: String = str(sd["new"])
		var pos: int = content.find(old_s)
		if pos < 0:
			return "ERROR: bloc introuvable (patch " + str(applied + 1) + "/" + str(segments.size()) + ") : \"" + old_s.substr(0, 80) + "\""
		content = content.substr(0, pos) + new_s + content.substr(pos + old_s.length())
		applied += 1
	var wres: String = write_file(path, content)
	if wres.begins_with("ERROR"):
		return wres
	return "OK: patch applique (" + str(applied) + " segment(s)) : " + path

# --- renommage global de symbole ---------------------------------------------
# scanne tous les fichiers .gd du projet reel (hors dossiers caches, hors
# workspace actif) et remplace les occurrences limitees par des frontieres de
# mot. lecture/ecriture brutes : le renommage ne doit jamais etre confine au
# workspace ni passer par resolve_path.

static func rename_symbol(old_name: String, new_name: String) -> String:
	if old_name == "" or new_name == "" or old_name == new_name:
		return "ERROR: ancien=<nom> et nouveau=<nom> requis (et differents)."
	if not _is_identifier(old_name) or not _is_identifier(new_name):
		return "ERROR: identifiants invalides (lettres, chiffres, _ ; pas de chiffre en tete)."
	var re: RegEx = RegEx.new()
	var cerr: int = re.compile("\\b" + old_name + "\\b")
	if cerr != OK:
		return "ERROR: motif de recherche invalide."
	var files: Array = []
	_collect_gd_files("res://", files)
	var changed: int = 0
	var report: String = ""
	for fp in files:
		var path: String = str(fp)
		var content: String = _read_raw(path)
		if content == "":
			continue
		var matches: Array = re.search_all(content)
		if matches.size() == 0:
			continue
		var replaced: String = re.sub(content, new_name)
		if not _write_raw(path, replaced):
			return "ERROR: ecriture impossible pendant le renommage : " + path
		changed += 1
		report += "- " + path + " : " + str(matches.size()) + " occurrence(s)\n"
	if changed == 0:
		return "OK: aucune occurrence de " + old_name + " dans les fichiers .gd du projet."
	return "OK: symbole " + old_name + " renomme en " + new_name + " dans " + str(changed) + " fichier(s).\n" + report

static func _collect_gd_files(dir_path: String, out: Array, depth: int = 0) -> void:
	if depth > MAX_DEPTH:
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		if not file_name.begins_with("."):
			var full: String = dir_path.path_join(file_name)
			if dir.current_is_dir():
				_collect_gd_files(full, out, depth + 1)
			elif file_name.get_extension() == "gd":
				out.append(full)
		file_name = dir.get_next()
	dir.list_dir_end()

static func _read_raw(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var c: String = f.get_as_text()
	f.close()
	return c

static func _write_raw(path: String, content: String) -> bool:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(content)
	f.close()
	return true

# --- tests, symboles et dependances -----------------------------------------

static func run_tests() -> String:
	return TestRunner.run()

static func list_symbols(path: String) -> String:
	return GDSParser.list_symbols_file(path)

static func map_deps() -> String:
	return GDSParser.project_deps()

static func map_deps_async() -> String:
	## v6.15 : carte de dependances deleguee au pool de threads (HeavyRunner
	## partage) : reponse immediate, resultat consultable par TOOL heavy_stats.
	## repli synchrone explicite si le module heavykit est absent. le script
	## GDSParser est charge sur le fil appelant AVANT la soumission (jamais
	## de load dans un thread).
	var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
	if not ResourceLoader.exists(hr_path):
		return map_deps()
	var gs: GDScript = load("res://addons/mandelkrafter/ai/core/gds_parser.gd")
	if gs == null:
		return map_deps()
	var hr_script: GDScript = load(hr_path)
	var hr: RefCounted = hr_script.call("shared")
	var job: int = int(hr.call("run", "deps", Callable(gs, "project_deps")))
	if job < 0:
		return map_deps()
	return "OK: carte de dependances soumise au pool de threads (travail #" + str(job) + ") ; resultat via TOOL heavy_stats"

static func _boot_step_modules(modules: Array) -> String:
	## v6.15 : etape de diagnostic du rapport de demarrage (convention du
	## banc : "" si les modules attendus sont tous presents).
	var manquants: PackedStringArray = PackedStringArray()
	for mp: String in modules:
		if not ResourceLoader.exists(mp):
			manquants.append(mp)
	if manquants.is_empty():
		return ""
	return "modules absents : " + ", ".join(manquants)

static func redact_text(txt: String) -> String:
	## v6.16 : masque les secrets avant tout envoi a l agent (module
	## cryptkit ; module absent = texte inchange, comportement historique).
	var rk_path: String = "res://addons/mandelkrafter/ai/tools/redact_kit.gd"
	if not ResourceLoader.exists(rk_path):
		return txt
	var rk: RefCounted = load(rk_path).new()
	return str(rk.call("redact", txt))

# --- parseur d appels d outils ------------------------------------------------

static func parse_tool_calls(content: String) -> Array:
	var calls: Array = []
	var lines: PackedStringArray = content.split("\n")
	var i: int = 0
	while i < lines.size():
		var line: String = lines[i].strip_edges()
		if line.begins_with("TOOL "):
			var call: Dictionary = {"tool": "", "args": {}, "block": ""}
			var rest: String = line.substr(5).strip_edges()
			var parts: PackedStringArray = rest.split(" ", false)
			if parts.size() > 0:
				call["tool"] = str(parts[0])
				var j: int = 1
				while j < parts.size():
					var kv: PackedStringArray = str(parts[j]).split("=", false, 1)
					if kv.size() == 2:
						call["args"][str(kv[0])] = str(kv[1])
					j += 1
			var next_line: String = ""
			if i + 1 < lines.size():
				next_line = lines[i + 1].strip_edges()
			if next_line == "==DEBUT==":
				var block: String = ""
				var k: int = i + 2
				while k < lines.size() and lines[k].strip_edges() != "==FIN==":
					block += lines[k] + "\n"
					k += 1
				call["block"] = block
				i = k
			calls.append(call)
		i += 1
	return calls
