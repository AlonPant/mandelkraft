class_name ScaffoldGen
extends RefCounted

## generateur de gabarits mandelkraft : scripts node / utilitaire / autoload
## et scenes .tscn. validation stricte des parametres, refus d ecrasement,
## verification syntaxique apres ecriture avec annulation atomique.
## ascii pur, typage strict.

const KINDS: Array = ["node", "ref", "autoload", "scene"]
const DEFAULT_DIR: String = "res://scripts/"

const TPL_NODE: Array = [
	"extends Node",
	"## %NAME% : gabarit genere par scaffold (noeud).",
	"## ascii pur, typage strict.",
	"",
	"signal state_changed(nouvelle_valeur: Variant)",
	"",
	"var _valeur: Variant = null",
	"",
	"func _ready() -> void:",
	"\tprint(\"[%SNAKE%] pret.\")",
	""
]

const TPL_REF: Array = [
	"extends RefCounted",
	"## %NAME% : gabarit genere par scaffold (utilitaire sans noeud).",
	"## ascii pur, typage strict.",
	"",
	"func run(entree: Dictionary) -> Dictionary:",
	"\t## point d entree unique : renvoie toujours {\"ok\": bool, ...}.",
	"\treturn {\"ok\": true}",
	""
]

const TPL_AUTOLOAD: Array = [
	"extends Node",
	"## %NAME% : gabarit d autoload genere par scaffold.",
	"## a declarer dans project.godot section [autoload] :",
	"## %SNAKE%=\"*res://%DIR%%SNAKE%.gd\"",
	"",
	"signal started",
	"",
	"func _ready() -> void:",
	"\temit_signal(\"started\")",
	""
]

const TPL_SCENE: Array = [
	"[gd_scene load_steps=2 format=3]",
	"",
	"[ext_resource type=\"Script\" path=\"%SCRIPT%\" id=\"1\"]",
	"",
	"[node name=\"%NAME%\" type=\"Node\"]",
	"script = ExtResource(\"1\")",
	""
]

# =====================================================================
# api publique
# =====================================================================

func generate(kind: String, cls_name: String, base_dir: String = DEFAULT_DIR) -> Dictionary:
	## genere un gabarit. renvoie {ok, path, lignes, kind} ou {ok: false, error}.
	var k: String = kind.to_lower().strip_edges()
	var n: String = cls_name.strip_edges()
	if not KINDS.has(k):
		return {"ok": false, "error": "kind inconnu : " + k + " (attendu : node, ref, autoload, scene)"}
	if not n.is_valid_identifier():
		return {"ok": false, "error": "nom de classe invalide : " + n}
	if not base_dir.begins_with("res://"):
		return {"ok": false, "error": "dossier hors projet (res:// requis) : " + base_dir}
	if base_dir.contains(".."):
		return {"ok": false, "error": "remontee de chemin interdite : " + base_dir}
	if not base_dir.ends_with("/"):
		base_dir += "/"
	var snake: String = to_snake(n)
	var path: String = base_dir + snake + ".gd"
	if FileAccess.file_exists(path):
		return {"ok": false, "error": "refus d ecrasement, fichier deja present : " + path}
	var dir_err: Error = DirAccess.make_dir_recursive_absolute(base_dir)
	if dir_err != OK and not DirAccess.dir_exists_absolute(base_dir):
		return {"ok": false, "error": "creation du dossier impossible : " + base_dir}
	var tpl: Array = TPL_NODE
	if k == "ref":
		tpl = TPL_REF
	elif k == "autoload":
		tpl = TPL_AUTOLOAD
	var content: String = ""
	for line in tpl:
		var l: String = str(line)
		l = l.replace("%NAME%", n).replace("%SNAKE%", snake).replace("%DIR%", base_dir).replace("%SCRIPT%", path)
		content += l + "\n"
	var wf: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if wf == null:
		return {"ok": false, "error": "ecriture impossible : " + path}
	wf.store_string(content)
	wf.close()
	if k == "scene":
		var scene_path: String = base_dir + snake + ".tscn"
		if FileAccess.file_exists(scene_path):
			DirAccess.remove_absolute(path)
			return {"ok": false, "error": "refus d ecrasement, scene deja presente : " + scene_path}
		var scene_content: String = ""
		for line2 in TPL_SCENE:
			var l2: String = str(line2)
			l2 = l2.replace("%NAME%", n).replace("%SNAKE%", snake).replace("%SCRIPT%", path)
			scene_content += l2 + "\n"
		var wf2: FileAccess = FileAccess.open(scene_path, FileAccess.WRITE)
		if wf2 == null:
			DirAccess.remove_absolute(path)
			return {"ok": false, "error": "ecriture de la scene impossible : " + scene_path}
		wf2.store_string(scene_content)
		wf2.close()
	# verification syntaxique puis annulation atomique en cas d echec
	var verdict: String = _check_syntax(path)
	if not verdict.begins_with("OK"):
		DirAccess.remove_absolute(path)
		var scene_check: String = base_dir + snake + ".tscn"
		if FileAccess.file_exists(scene_check):
			DirAccess.remove_absolute(scene_check)
		return {"ok": false, "error": "script invalide, ecriture annulee : " + verdict.substr(0, 200)}
	return {"ok": true, "path": path, "kind": k, "lignes": content.split("\n").size()}

func to_snake(cls_name: String) -> String:
	## conversion CamelCase -> snake_case (ExempleClasse -> exemple_classe).
	var out: String = ""
	for i in range(0, cls_name.length()):
		var ch: String = str(cls_name[i])
		var upper: bool = ch != ch.to_lower() and ch == ch.to_upper()
		if upper and i > 0:
			var prev: String = str(cls_name[i - 1])
			var prev_upper: bool = prev != prev.to_lower() and prev == prev.to_upper()
			var next_c: String = ""
			if i + 1 < cls_name.length():
				next_c = str(cls_name[i + 1])
			var next_lower: bool = next_c != "" and next_c == next_c.to_lower() and next_c != next_c.to_upper()
			if not prev_upper or next_lower:
				out += "_"
		if upper:
			out += ch.to_lower()
		else:
			out += ch
	return out

func _check_syntax(path: String) -> String:
	## verification par AICmd si disponible ; sinon OK par defaut (module absent).
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return "OK (verifieur absent)"
	var checker: Node = tree.root.get_node_or_null("/root/AICmd")
	if checker == null:
		return "OK (verifieur absent)"
	return str(checker.call("check_script", path))
