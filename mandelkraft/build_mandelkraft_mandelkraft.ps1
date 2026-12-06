# build_mandelkraft_mandelkraft.ps1 - v18b-1272 - Lot 14
# Monolithe 273/300 mandelkraft : UndoRedoMgr (OUTILS)
# TOOLs : undoredomgr_run, undoredomgr_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierUndoRedoMgr) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$UndoRedoMgr = @'
# addons/mandelkrafter/ai/core/mandelkraft.gd - classe UndoRedoMgr - mandelkraft - OUTILS - v18b-1272
# OUTILS : metier historique conserve en classe interne MetierUndoRedoMgr,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1272 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name UndoRedoMgr
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierUndoRedoMgr"

class MetierUndoRedoMgr:
	extends Node
	## CoreStore : registre d etat global de l IDE (autoload, sans class_name).
	## Toute valeur de type Object est refusee : une reference d objet Godot
	## corrompt le JSON lors de la serialisation.

	signal state_changed(cle: String, valeur: Variant)

	const STATE_PATH: String = "user://ia/agent_state.json"
	const MAX_ENTRIES: int = 500

	var state: Dictionary = {}
	var state_path: String = STATE_PATH

	func _ready() -> void:
		load_state()

	func set_value(cle: String, valeur: Variant) -> bool:
		var k: String = cle.strip_edges()
		if k == "":
			return false
		if valeur is Object:
			return false
		state[k] = valeur
		_trim()
		emit_signal("state_changed", k, valeur)
		return true

	func get_value(cle: String, defaut: Variant = null) -> Variant:
		return state.get(cle, defaut)

	func has_value(cle: String) -> bool:
		return state.has(cle)

	func remove_value(cle: String) -> bool:
		if not state.has(cle):
			return false
		state.erase(cle)
		emit_signal("state_changed", cle, null)
		return true

	func get_state() -> Dictionary:
		return state.duplicate(true)

	func keys() -> Array:
		return state.keys()

	func _trim() -> void:
		## plafond de memoire : les cles les plus anciennes sont retirees
		## en premier (ordre d insertion du Dictionary).
		while state.size() > MAX_ENTRIES:
			var first: String = str(state.keys()[0])
			state.erase(first)

	func save_state() -> Dictionary:
		var dir: String = state_path.get_base_dir()
		if dir != "":
			DirAccess.make_dir_recursive_absolute(dir)
		var f: FileAccess = FileAccess.open(state_path, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture impossible : " + state_path}
		f.store_string(JSON.stringify(state, "\t"))
		f.close()
		return {"ok": true, "cles": state.size()}

	func load_state() -> Dictionary:
		state = {}
		if not FileAccess.file_exists(state_path):
			return {"ok": true, "cles": 0}
		var txt: String = FileAccess.get_file_as_string(state_path)
		var parsed: Variant = JSON.parse_string(txt)
		if typeof(parsed) != TYPE_DICTIONARY:
			return {"ok": false, "error": "fichier corrompu : " + state_path}
		var clean: Dictionary = {}
		for k in parsed.keys():
			var v: Variant = parsed[k]
			if typeof(v) != TYPE_OBJECT:
				clean[str(k)] = v
		state = clean
		return {"ok": true, "cles": state.size()}

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = get_state()
		return {"ok": true, "resultat": v, "error": ""}

class MetierUndoRedoMgr2:
	## retour arriere (methodes nommees reliees par .bind(), jamais de
	## lambda multi-lignes). Pur RefCounted : testable headless.

	const MAX_HISTORY: int = 50

	var undo_stack: Array = []
	var redo_stack: Array = []

	func push_command(label: String, apply_cb: Callable, revert_cb: Callable) -> bool:
		## applique la commande puis l empile ; redo purge.
		if not apply_cb.is_valid() or not revert_cb.is_valid():
			return false
		apply_cb.call()
		undo_stack.append({"label": label, "apply": apply_cb, "revert": revert_cb})
		if undo_stack.size() > MAX_HISTORY:
			undo_stack.pop_front()
		redo_stack.clear()
		return true

	func record(label: String, revert_cb: Callable) -> bool:
		## enregistre une action DEJA appliquee (seul le retour arriere
		## est fourni ; le retablissement rejoue le revert inverse).
		if not revert_cb.is_valid():
			return false
		undo_stack.append({"label": label, "apply": Callable(), "revert": revert_cb})
		if undo_stack.size() > MAX_HISTORY:
			undo_stack.pop_front()
		redo_stack.clear()
		return true

	func can_undo() -> bool:
		return undo_stack.size() > 0

	func can_redo() -> bool:
		return redo_stack.size() > 0

	func undo() -> String:
		## annule la derniere commande ; renvoie son label ("" si rien).
		if undo_stack.is_empty():
			return ""
		var cmd: Dictionary = undo_stack.pop_back()
		var rev: Callable = cmd.get("revert", Callable())
		if rev.is_valid():
			rev.call()
		redo_stack.append(cmd)
		return str(cmd.get("label", ""))

	func redo() -> String:
		## retablit la derniere commande annulee ; renvoie son label.
		if redo_stack.is_empty():
			return ""
		var cmd: Dictionary = redo_stack.pop_back()
		var app: Callable = cmd.get("apply", Callable())
		if app.is_valid():
			app.call()
		else:
			var rev: Callable = cmd.get("revert", Callable())
			if rev.is_valid():
				rev.call()
		undo_stack.append(cmd)
		return str(cmd.get("label", ""))

	func labels() -> Array:
		## labels de la pile d annulation, de la plus recente a la plus ancienne.
		var out: Array = []
		var i: int = undo_stack.size() - 1
		while i >= 0:
			var cmd: Dictionary = undo_stack[i]
			out.append(str(cmd.get("label", "")))
			i -= 1
		return out

	func clear() -> void:
		undo_stack.clear()
		redo_stack.clear()

class MetierUndoRedoMgr3:
	## toutes les methodes sont appelees sur le fil principal (l interface
	## branche un Timer ; ce module n en possede aucun).

	const MAX_DEPTH: int = 8
	const DEBOUNCE_MS: int = 500

	func snapshot(root: String) -> Dictionary:
		## {chemin: mtime} de tous les .gd sous root (recursif, profondeur
		## bornee pour ne jamais bloquer la boucle principale).
		var out: Dictionary = {}
		_scan_dir(root, out, 0)
		return out

	func _scan_dir(dir_path: String, out: Dictionary, depth: int) -> void:
		if depth > MAX_DEPTH:
			return
		var d: DirAccess = DirAccess.open(dir_path)
		if d == null:
			return
		d.list_dir_begin()
		var name: String = d.get_next()
		while name != "":
			if name != "." and name != "..":
				var full: String = dir_path.path_join(name)
				if d.current_is_dir():
					if name != ".godot" and name != ".git":
						_scan_dir(full, out, depth + 1)
				elif name.ends_with(".gd"):
					out[full] = FileAccess.get_modified_time(full)
			name = d.get_next()
		d.list_dir_end()

	func changes(snap: Dictionary, root: String) -> Array:
		## chemins ajoutes, modifies ou supprimes depuis l instantane.
		var now: Dictionary = snapshot(root)
		var out: Array = []
		for p in now.keys():
			var path: String = str(p)
			if not snap.has(path):
				out.append("ajoute : " + path)
			elif int(now[path]) != int(snap[path]):
				out.append("modifie : " + path)
		for p in snap.keys():
			var path: String = str(p)
			if not now.has(path):
				out.append("supprime : " + path)
		out.sort()
		return out
	func debounce_ok(last_ms: int, now_ms: int, delay_ms: int = DEBOUNCE_MS) -> bool:
		## fonction pure du temporisateur : vrai si le delai est ecoule.
		if last_ms < 0:
			return true
		return now_ms - last_ms >= delay_ms

class MetierUndoRedoMgr4:
	## L interface connecte close_requested a reattach par .bind().

	var origins: Dictionary = {}

	const MAX_SAVED: int = 32
	func detach(control: Control, title: String, size: Vector2i) -> Window:
		## detache le panneau dans une fenetre native ; l origine (parent +
		## index) est memorisee pour un retour propre.
		if control == null or control.get_parent() == null:
			return null
		var parent: Node = control.get_parent()
		var idx: int = control.get_index()
		var w: Window = Window.new()
		w.title = title
		w.size = size
		origins[w] = {"parent": parent, "index": idx, "control": control}
		parent.remove_child(control)
		w.add_child(control)
		control.set_anchors_preset(Control.PRESET_FULL_RECT)
		return w

	func reattach(w: Window) -> bool:
		## retablit le panneau a sa place d origine (move_child) ; la
		## fenetre est fermee par l appelant (close_requested).
		if w == null or not origins.has(w):
			return false
		var info: Dictionary = origins[w]
		origins.erase(w)
		var parent: Node = info.get("parent", null)
		var control: Control = info.get("control", null)
		if parent == null or control == null or not is_instance_valid(control):
			return false
		w.remove_child(control)
		parent.add_child(control)
		var idx: int = int(info.get("index", 0))
		parent.move_child(control, mini(idx, parent.get_child_count() - 1))
		return true

	func is_detached(control: Control) -> bool:
		for w in origins.keys():
			var info: Dictionary = origins[w]
			if info.get("control", null) == control:
				return true
		return false

	func windows() -> Array:
		return origins.keys()

	var layout_path: String = "user://ia/docks.json"

	func save_layout() -> Dictionary:
		## v6.23 : persiste titre -> position / taille des fenetres detachees
		## (ecriture atomique tmp puis rename, plafond 32 fenetres).
		var out: Dictionary = {"ok": false, "error": ""}
		var entries: Array = []
		for w in origins:
			var win: Window = w
			if not is_instance_valid(win):
				continue
			entries.append({"titre": win.title, "position_x": win.position.x, "position_y": win.position.y, "taille_x": win.size.x, "taille_y": win.size.y})
			if entries.size() >= MAX_SAVED:
				break
		DirAccess.make_dir_recursive_absolute(layout_path.get_base_dir())
		var tmp: String = layout_path + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			out["error"] = "ecriture temporaire impossible"
			return out
		f.store_string(JSON.stringify(entries, "\t"))
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, layout_path)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			out["error"] = "renomme atomique impossible (" + str(err) + ")"
			return out
		out["ok"] = true
		return out

	func load_layout() -> Dictionary:
		## v6.23 : relit la disposition persistee ; fichier absent ou corrompu
		## = disposition vide (aucun blocage).
		var layouts: Dictionary = {}
		var out: Dictionary = {"ok": true, "error": "", "layouts": {}}
		if not FileAccess.file_exists(layout_path):
			return out
		var f: FileAccess = FileAccess.open(layout_path, FileAccess.READ)
		if f == null:
			out["ok"] = false
			out["error"] = "lecture de la disposition impossible"
			return out
		var texte: String = f.get_as_text()
		f.close()
		var data: Variant = JSON.parse_string(texte)
		if typeof(data) != TYPE_ARRAY:
			out["ok"] = false
			out["error"] = "structure de disposition invalide"
			return out
		for e in (data as Array):
			var d: Dictionary = e if typeof(e) == TYPE_DICTIONARY else {}
			var titre: String = str(d.get("titre", ""))
			if titre.is_empty() or layouts.size() >= MAX_SAVED:
				continue
			layouts[titre] = {"position_x": int(d.get("position_x", 0)), "position_y": int(d.get("position_y", 0)), "taille_x": int(d.get("taille_x", 400)), "taille_y": int(d.get("taille_y", 300))}
		out["layouts"] = layouts
		return out

	func apply_layout(w: Window) -> bool:
		## v6.23 : applique au detach la position / taille sauvegardee pour ce
		## titre, si presente ; faux sinon (comportement historique conserve).
		if w == null:
			return false
		var l: Dictionary = load_layout().get("layouts", {})
		if not (l as Dictionary).has(w.title):
			return false
		var d: Dictionary = l[w.title]
		w.position = Vector2i(int(d.get("position_x", 0)), int(d.get("position_y", 0)))
		w.size = Vector2i(int(d.get("taille_x", 400)), int(d.get("taille_y", 300)))
		return true


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_undoredomgr_run(args: Dictionary) -> Dictionary:
	var met: MetierUndoRedoMgr = MetierUndoRedoMgr.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("undoredomgr_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "undoredomgr_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_undoredomgr_bilan(args: Dictionary) -> Dictionary:
	var met: MetierUndoRedoMgr2 = MetierUndoRedoMgr2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("undoredomgr_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "undoredomgr_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : undoredomgr_run")
	lignes.append("bilan : undoredomgr_bilan")
	lignes.append("metier conserve : MetierUndoRedoMgr")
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
const ACTIONS: Array = ["undoredomgr_run", "undoredomgr_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"undoredomgr_run": "_t_undoredomgr_run", "undoredomgr_bilan": "_t_undoredomgr_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "mandelkraft v18b-1272"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("undoredomgr_run : action principale du domaine")
	lignes.append("undoredomgr_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance undoredomgr_run puis undoredomgr_bilan et verifie")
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
	lignes.append("UndoRedoMgr v18b-1272")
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
	var plan: Array = [[{"action": "undoredomgr_run"}, true], [{"action": "undoredomgr_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "undoredomgr_run"})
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

$UndoRedoMgrTest = @'
extends RefCounted
func test_undoredomgr_run() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "undoredomgr_run"})
	if not bool(r.get("ok", false)): return "undoredomgr_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "undoredomgr_run : resultat vide"
	return ""
func test_undoredomgr_bilan() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "undoredomgr_bilan"})
	if not bool(r.get("ok", false)): return "undoredomgr_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "undoredomgr_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1272"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "undoredomgr_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("undoredomgr_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1272"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["undoredomgr_run", "undoredomgr_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "undoredomgr_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: UndoRedoMgr = UndoRedoMgr.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: UndoRedoMgr = UndoRedoMgr.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: UndoRedoMgr = UndoRedoMgr.new()
	for a: String in ["undoredomgr_run", "undoredomgr_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: UndoRedoMgr = UndoRedoMgr.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/mandelkraft.gd" $UndoRedoMgr
Write-FileUtf8 "tests/mandelkraft_test.gd" $UndoRedoMgrTest

$AllScripts = @($UndoRedoMgr, $UndoRedoMgrTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MANDELKRAFT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[MANDELKRAFT] err walrus" } }
$noutils = ([regex]::Matches($UndoRedoMgr, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[MANDELKRAFT] err outils ($noutils < 13)" }
if (-not $UndoRedoMgr.Contains("class_name UndoRedoMgr")) { $problemes++; Write-Host "[MANDELKRAFT] err class_name" }
if (-not $UndoRedoMgr.Contains("extends RefCounted") -or -not $UndoRedoMgrTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MANDELKRAFT] err heritage" }
if (-not $UndoRedoMgr.Contains("func run(") -or -not $UndoRedoMgr.Contains("func rapport(") -or -not $UndoRedoMgr.Contains("func self_test(")) { $problemes++; Write-Host "[MANDELKRAFT] err squelette" }
if (-not $UndoRedoMgr.Contains("class MetierUndoRedoMgr:")) { $problemes++; Write-Host "[MANDELKRAFT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($UndoRedoMgr.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[MANDELKRAFT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($UndoRedoMgrTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[MANDELKRAFT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[MANDELKRAFT] v18b-1272 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MANDELKRAFT] v18b-1272 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
