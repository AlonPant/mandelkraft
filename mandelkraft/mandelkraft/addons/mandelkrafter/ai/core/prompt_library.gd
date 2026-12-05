class_name PromptLibrary
extends RefCounted

## bibliotheque de prompts versionnes par role : centralisation et
## versionnage des consignes systeme des agents (architecte, codeur, qa)
## au lieu de prompts codes en dur. persistance atomique, fichier absent
## ou corrompu = bibliotheque vide. instance partagee static shared().
## aucun reseau, aucun arbre de scene. typage strict, ascii pur.

const MAX_PROMPTS: int = 64
const MAX_CONTENT: int = 8000
const MAX_ROLE_LEN: int = 32

static var _shared_inst: PromptLibrary = null

static func shared() -> PromptLibrary:
	## instance unique partagee (motif telemetry) : l interface, les TOOLs
	## prompt_get / prompt_list et les agents voient la MEME bibliotheque.
	if _shared_inst == null:
		_shared_inst = PromptLibrary.new()
	return _shared_inst

var prompts_path: String = "user://ia/prompts.json"
var _prompts: Dictionary = {}

func _valid_role(role: String) -> bool:
	if role.is_empty() or role.length() > MAX_ROLE_LEN:
		return false
	var codes: Array = role.to_ascii_buffer()
	for c in codes:
		var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
		if not ok:
			return false
	return true

func register(role: String, contenu: String) -> Dictionary:
	## enregistre ou met a jour un prompt de role (version incrementee).
	var version: int = 1
	var out: Dictionary = {"ok": false, "error": "", "version": 0, "maj": false}
	var r: String = role.strip_edges().to_lower()
	if not _valid_role(r):
		out["error"] = "role invalide (lettres minuscules, chiffres, underscore, " + str(MAX_ROLE_LEN) + " car max) : " + role
		return out
	var texte: String = contenu.strip_edges()
	if texte.is_empty():
		out["error"] = "contenu vide refuse"
		return out
	if texte.length() > MAX_CONTENT:
		out["error"] = "contenu trop long : " + str(texte.length()) + " caracteres (plafond " + str(MAX_CONTENT) + ")"
		return out
	var maj: bool = _prompts.has(r)
	if not maj and _prompts.size() >= MAX_PROMPTS:
		out["error"] = "plafond de " + str(MAX_PROMPTS) + " prompts atteint"
		return out
	if maj:
		version = int((_prompts[r] as Dictionary).get("version", 1)) + 1
	var date: String = Time.get_datetime_string_from_system(false, true)
	_prompts[r] = {"contenu": texte, "version": version, "date": date}
	var err: String = _save()
	if err != "":
		out["error"] = err
		return out
	out["ok"] = true
	out["version"] = version
	out["maj"] = maj
	return out

func get_prompt(role: String) -> Dictionary:
	## lecture d un prompt : {ok, error, role, contenu, version, date}.
	var out: Dictionary = {"ok": false, "error": "", "role": "", "contenu": "", "version": 0, "date": ""}
	var r: String = role.strip_edges().to_lower()
	if not _prompts.has(r):
		out["error"] = "role inconnu : " + r
		return out
	var e: Dictionary = _prompts[r]
	out["ok"] = true
	out["role"] = r
	out["contenu"] = str(e.get("contenu", ""))
	out["version"] = int(e.get("version", 0))
	out["date"] = str(e.get("date", ""))
	return out

func format_for_agent(role: String) -> String:
	## format pret a injecter dans le prompt d un agent, chaine vide si absent.
	var g: Dictionary = get_prompt(role)
	if not bool(g.get("ok", false)):
		return ""
	return "[" + str(g.get("role", "")) + " v" + str(int(g.get("version", 0))) + ", " + str(g.get("date", "")) + "]\n" + str(g.get("contenu", ""))

func list_roles() -> Array:
	## liste triee des roles : {role, version, taille, date}.
	var out: Array = []
	for r in _prompts.keys():
		var e: Dictionary = _prompts[r]
		out.append({"role": str(r), "version": int(e.get("version", 0)), "taille": str(e.get("contenu", "")).length(), "date": str(e.get("date", ""))})
	out.sort_custom(Callable(self, "_par_role"))
	return out

func _par_role(a: Dictionary, b: Dictionary) -> bool:
	return str(a.get("role", "")) < str(b.get("role", ""))

func list_role_names() -> Array:
	## noms de roles tries, pour les messages d erreur et les listes rapides.
	var out: Array = []
	for r in _prompts.keys():
		out.append(str(r))
	out.sort()
	return out

func search(mot: String) -> Array:
	## roles dont le contenu contient le mot (insensible a la casse).
	var m: String = mot.strip_edges().to_lower()
	var out: Array = []
	if m.is_empty():
		return out
	for r in _prompts.keys():
		var e: Dictionary = _prompts[r]
		if str(e.get("contenu", "")).to_lower().contains(m):
			out.append(str(r))
	out.sort()
	return out

func remove(role: String) -> bool:
	var r: String = role.strip_edges().to_lower()
	if not _prompts.has(r):
		return false
	_prompts.erase(r)
	return _save() == ""

func count() -> int:
	return _prompts.size()

func clear() -> void:
	_prompts = {}
	_save()

func _save() -> String:
	## ecriture atomique tmp puis rename, chaine vide = succes.
	var dir: String = prompts_path.get_base_dir()
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return "dossier inaccessible : " + dir
	var tmp_path: String = prompts_path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return "ecriture temporaire impossible : " + tmp_path
	f.store_string(JSON.stringify({"prompts": _prompts}))
	f.close()
	if d.file_exists(prompts_path):
		d.remove(prompts_path)
	var err: Error = d.rename(tmp_path.get_file(), prompts_path.get_file())
	if err != OK:
		return "rename impossible : " + prompts_path
	return ""

func _load() -> void:
	_prompts = {}
	if not FileAccess.file_exists(prompts_path):
		return
	var f: FileAccess = FileAccess.open(prompts_path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return
	var p: Variant = data.get("prompts", null)
	if typeof(p) != TYPE_DICTIONARY:
		return
	for r in (p as Dictionary).keys():
		var e: Variant = (p as Dictionary)[r]
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e
		if typeof(ed.get("contenu", null)) != TYPE_STRING:
			continue
		_prompts[str(r)] = {"contenu": str(ed.get("contenu", "")), "version": int(ed.get("version", 1)), "date": str(ed.get("date", ""))}

func reload() -> void:
	## recharge la bibliotheque depuis prompts_path (apres surcharge du
	## chemin par les tests, ou pour relire le fichier a chaud).
	_load()

func _init() -> void:
	_load()
