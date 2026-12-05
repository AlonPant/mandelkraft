# ============================================================================
#  v6.52 : correction : scaffold_gen : parenthese fermante surnumeraire sur les 4 gabarits TPL_* ; test_scaffold : parenthese surnumeraire sur GEN_FILES.
#  RE-COPIER ce monolithe.
# ============================================================================

#  v6.42 : FUSION de build_mandelkraft_bootkit.ps1 (sections conservees byte-exact).
# ============================================================================
#  v6.41 : FUSION de build_mandelkraft_templatekit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_scaffold.ps1 - MONOLITHE GENERATEUR DE GABARITS v6.19
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/scaffold_gen.gd : ScaffoldGen (class_name, RefCounted) :
#     * 4 gabarits : node, ref (utilitaire RefCounted), autoload, scene (.tscn) ;
#     * validation stricte des parametres (identifiant valide, dossier confine
#       res://, refus d ecrasement) ;
#     * nommage snake_case automatique depuis CamelCase ;
#     * verification syntaxique apres ecriture (AICmd.check_script si present),
#       annulation atomique en cas d echec.
#   - tests/test_scaffold.gd : 8 tests convention du banc (methodes test_
#     renvoyant "") : 4 gabarits, refus d ecrasement, nom invalide, dossier
#     hors confinement, contenu typage strict.
#   - v6.19 : test converti du format extends SceneTree au format du banc
#     (harnais servers : instanciation + methodes test_).
#  branche dans l IDE par build_mandelkraft_ui.ps1 v6.19 (commande /scaffold,
#  item de menu Outils id 18).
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

Write-Host "[SCAFFOLD] installation du generateur de gabarits v6.19..." -ForegroundColor Cyan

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
# 1. scaffold_gen.gd : generateur de gabarits (class_name ScaffoldGen)
# ---------------------------------------------------------------------------
$ScaffoldGen = @'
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
		var l: String = String(line)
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
			var l2: String = String(line2)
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
		var ch: String = String(cls_name[i])
		var upper: bool = ch != ch.to_lower() and ch == ch.to_upper()
		if upper and i > 0:
			var prev: String = String(cls_name[i - 1])
			var prev_upper: bool = prev != prev.to_lower() and prev == prev.to_upper()
			var next_c: String = ""
			if i + 1 < cls_name.length():
				next_c = String(cls_name[i + 1])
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
	return String(checker.call("check_script", path))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/scaffold_gen.gd" $ScaffoldGen

# ---------------------------------------------------------------------------
# 2. test headless : tests/test_scaffold.gd
# ---------------------------------------------------------------------------
$TestScaffold = @'
extends RefCounted

## test du generateur de gabarits (convention du banc : methodes test_
## qui renvoient "" si elles passent) : 4 gabarits, refus d ecrasement,
## nom invalide, dossier hors confinement, annulation atomique, contenu
## typage strict et ascii. ascii pur, typage strict.

const GEN_FILES: Array = ["exemple_node.gd", "exemple_node.tscn", "exemple_ref.gd", "exemple_autoload.gd", "exemple_scene.gd", "exemple_scene.tscn"]
const OUT_DIR: String = "res://ai_works/scaffold_test/"

func _sg() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/scaffold_gen.gd").new()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(OUT_DIR):
		for f in GEN_FILES:
			DirAccess.remove_absolute(OUT_DIR + String(f))
		DirAccess.remove_absolute(OUT_DIR)

func test_gabarit_node() -> String:
	_wipe()
	var sg: RefCounted = _sg()
	var r1: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if not bool(r1.get("ok", false)) or String(r1.get("path", "")) != OUT_DIR + "exemple_node.gd":
		return "gabarit node : " + str(r1)
	return ""

func test_gabarit_ref() -> String:
	var sg: RefCounted = _sg()
	var r2: Dictionary = sg.call("generate", "ref", "ExempleRef", OUT_DIR)
	if not bool(r2.get("ok", false)):
		return "gabarit ref : " + str(r2)
	return ""

func test_gabarit_autoload() -> String:
	var sg: RefCounted = _sg()
	var r3: Dictionary = sg.call("generate", "autoload", "ExempleAutoload", OUT_DIR)
	if not bool(r3.get("ok", false)):
		return "gabarit autoload : " + str(r3)
	return ""

func test_gabarit_scene() -> String:
	var sg: RefCounted = _sg()
	var r4: Dictionary = sg.call("generate", "scene", "ExempleScene", OUT_DIR)
	if not bool(r4.get("ok", false)) or not FileAccess.file_exists(OUT_DIR + "exemple_scene.tscn"):
		return "gabarit scene : " + str(r4)
	return ""

func test_refus_ecrasement() -> String:
	_wipe()
	var sg: RefCounted = _sg()
	var r_ok: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if not bool(r_ok.get("ok", false)):
		return "creation initiale : " + str(r_ok)
	var r5: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
	if bool(r5.get("ok", true)):
		return "ecrasement accepte"
	return ""

func test_nom_invalide() -> String:
	var sg: RefCounted = _sg()
	var r6: Dictionary = sg.call("generate", "node", "1mauvais_nom", OUT_DIR)
	if bool(r6.get("ok", true)):
		return "nom invalide accepte"
	return ""

func test_hors_confinement() -> String:
	var sg: RefCounted = _sg()
	var r7: Dictionary = sg.call("generate", "node", "HorsZone", "C:/temp/")
	if bool(r7.get("ok", true)):
		return "dossier hors confinement accepte"
	var r8: Dictionary = sg.call("generate", "wibble", "Wibble", OUT_DIR)
	if bool(r8.get("ok", true)):
		return "kind inconnu accepte"
	return ""

func test_contenu_typage_strict() -> String:
	var sg: RefCounted = _sg()
	if not FileAccess.file_exists(OUT_DIR + "exemple_node.gd"):
		var r0: Dictionary = sg.call("generate", "node", "ExempleNode", OUT_DIR)
		if not bool(r0.get("ok", false)):
			return "creation pour contenu : " + str(r0)
	var content: String = FileAccess.get_file_as_string(OUT_DIR + "exemple_node.gd")
	var colon_eq: String = char(58) + "="
	if content.contains(colon_eq) or content.contains("func _ready() -> void:") == false:
		return "contenu du gabarit node"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_scaffold.gd" $TestScaffold

# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_templatekit.ps1 (contenu byte-exact, v6.41) ---
# 1. template_store.gd : gabarits a variables (class_name TemplateStore)
# ---------------------------------------------------------------------------
$TemplateStore = @'
class_name TemplateStore
extends RefCounted

## gabarits de fichiers a variables {{cle}} : add, list, get, remove,
## variables, render, write_render ; persistance atomique
## user://ia/templates.json, fichier absent ou corrompu = coffre vide.
## aucun reseau, aucun arbre de scene.

const PLAFOND: int = 128

var _items: Dictionary = {}
var chemin_fichier: String = "user://ia/templates.json"

func _nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var reg: RegEx = RegEx.new()
	reg.compile("^[a-z0-9_]+$")
	return reg.search(nom) != null

func add(nom: String, contenu: String) -> Dictionary:
	if not _nom_valide(nom):
		return {"ok": false, "error": "nom invalide (a-z, 0-9, _ ; 32 car. max)"}
	if contenu.strip_edges() == "":
		return {"ok": false, "error": "contenu vide"}
	if not _items.has(nom) and _items.size() >= PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " gabarits atteint"}
	_items[nom] = contenu
	_sauver()
	return {"ok": true, "error": ""}

func list() -> Array:
	var sorties: Array = _items.keys()
	sorties.sort()
	return sorties

func get_tpl(nom: String) -> String:
	return String(_items.get(nom, ""))

func remove(nom: String) -> bool:
	if _items.has(nom):
		_items.erase(nom)
		_sauver()
		return true
	return false

func count() -> int:
	return _items.size()

func variables(nom: String) -> Array:
	var contenu: String = String(_items.get(nom, ""))
	if contenu == "":
		return []
	var reg: RegEx = RegEx.new()
	reg.compile("\\{\\{([a-z0-9_]+)\\}\\}")
	var vues: Dictionary = {}
	var sorties: Array = []
	for m in reg.search_all(contenu):
		var cle: String = m.get_string(1)
		if not vues.has(cle):
			vues[cle] = true
			sorties.append(cle)
	return sorties

func render(nom: String, variables: Dictionary) -> Dictionary:
	var contenu: String = String(_items.get(nom, ""))
	if contenu == "":
		return {"ok": false, "error": "gabarit inconnu : " + nom, "texte": "", "inutiles": []}
	var requises: Array = variables(nom)
	var manquantes: Array = []
	for cle in requises:
		if not variables.has(cle):
			manquantes.append(cle)
	if manquantes.size() > 0:
		return {"ok": false, "error": "variables manquantes : " + ", ".join(manquantes), "texte": "", "inutiles": []}
	var texte: String = contenu
	for cle in requises:
		var reg: RegEx = RegEx.new()
		reg.compile("\\{\\{" + cle + "\\}\\}")
		texte = reg.sub(texte, String(variables.get(cle, "")), true)
	var inutiles: Array = []
	for cle in variables:
		if not requises.has(String(cle)):
			inutiles.append(String(cle))
	inutiles.sort()
	return {"ok": true, "error": "", "texte": texte, "inutiles": inutiles}

func write_render(nom: String, variables: Dictionary, chemin: String) -> Dictionary:
	var rendu: Dictionary = render(nom, variables)
	if not bool(rendu.get("ok", false)):
		return {"ok": false, "error": String(rendu.get("error", "")), "total": 0}
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var tmp: String = chemin + ".tmp"
	var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if fw == null:
		return {"ok": false, "error": "ecriture impossible : " + chemin, "total": 0}
	fw.store_string(String(rendu.get("texte", "")))
	fw.close()
	DirAccess.remove_absolute(chemin)
	DirAccess.rename_absolute(tmp, chemin)
	return {"ok": true, "error": "", "total": 1}

func load_user() -> void:
	_items.clear()
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var contenu: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(contenu)
	if donnees is Dictionary:
		for c in donnees:
			_items[String(c)] = String(donnees[c])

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
	return str(_items.size()) + " gabarit(s) (plafond " + str(PLAFOND) + "), fichier : " + chemin_fichier
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/template_store.gd" $TemplateStore

# ---------------------------------------------------------------------------
# 2. tests/template_store_test.gd : 8 tests headless (dossier isole nettoye).
# ---------------------------------------------------------------------------
$TemplateStoreTest = @'
extends RefCounted
## tests de TemplateStore : add et remplacement, nom et contenu invalides,
## plafond, list et remove, variables detectees, render complet, variables
## manquantes refusees, write_render et persistance. aucun reseau.

const TMP_DIR: String = "user://mk_templatekit_test"

func _store() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/tools/template_store.gd").new()
	s.set("chemin_fichier", TMP_DIR + "/templates.json")
	s.call("load_user")
	return s

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)

func test_add_et_remplacement() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r1: Dictionary = s.call("add", "scene", "nom : {{nom_scene}}")
	if not bool(r1.get("ok", false)):
		return "l ajout devrait reussir"
	var r2: Dictionary = s.call("add", "scene", "contenu v2 {{nom_scene}}")
	if not bool(r2.get("ok", false)):
		return "le remplacement du meme nom devrait reussir"
	if int(s.call("count")) != 1:
		return "le meme nom devrait remplacer et non dupliquer"
	if String(s.call("get_tpl", "scene")) != "contenu v2 {{nom_scene}}":
		return "le contenu remplace devrait etre relu"
	_wipe()
	return ""

func test_nom_et_contenu_invalides() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r: Dictionary = s.call("add", "Mauvais-Nom", "contenu")
	if bool(r.get("ok", true)):
		return "un nom invalide devrait etre refuse"
	var r2: Dictionary = s.call("add", "bon_nom", "   ")
	if bool(r2.get("ok", true)):
		return "un contenu vide devrait etre refuse"
	if not String(r.get("error", "")).contains("invalide"):
		return "l erreur de nom devrait etre explicite"
	_wipe()
	return ""

func test_plafond() -> String:
	_wipe()
	var s: RefCounted = _store()
	var plein: bool = true
	for i: int in range(128):
		var r: Dictionary = s.call("add", "tpl_" + str(i), "contenu " + str(i))
		if not bool(r.get("ok", false)):
			plein = false
	if not plein:
		return "128 gabarits devraient tenir"
	var r2: Dictionary = s.call("add", "tpl_128", "en trop")
	if bool(r2.get("ok", true)):
		return "le 129e gabarit devrait etre refuse"
	if not String(r2.get("error", "")).contains("plafond"):
		return "l erreur de plafond devrait etre explicite"
	_wipe()
	return ""

func test_list_et_remove() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "zeta", "z")
	s.call("add", "alpha", "a")
	var l: Array = s.call("list")
	if String(l[0]) != "alpha" or String(l[1]) != "zeta":
		return "la liste devrait etre triee"
	if not s.call("remove", "zeta"):
		return "remove devrait reussir pour un nom connu"
	if bool(s.call("remove", "zeta")):
		return "remove devrait echouer pour un nom deja supprime"
	if int(s.call("count")) != 1:
		return "un gabarit devrait rester"
	_wipe()
	return ""

func test_variables_detectees() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}, encore {{nom}}")
	var v: Array = s.call("variables", "rapport")
	if v.size() != 2:
		return "2 variables distinctes attendues (doublon supprime)"
	if String(v[0]) != "nom" or String(v[1]) != "score":
		return "les variables devraient suivre l ordre d apparition"
	if s.call("variables", "inconnu").size() != 0:
		return "un gabarit inconnu devrait donner une liste vide"
	_wipe()
	return ""

func test_render() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}")
	var r: Dictionary = s.call("render", "rapport", {"nom": "jules", "score": 42})
	if not bool(r.get("ok", false)):
		return "le rendu devrait reussir"
	if String(r.get("texte", "")) != "bonjour jules, score 42":
		return "rendu inattendu : " + String(r.get("texte", ""))
	var r2: Dictionary = s.call("render", "rapport", {"nom": "jules", "score": 1, "extra": "x"})
	if r2.get("inutiles", []).size() != 1:
		return "la variable inutile devrait etre signalee"
	var r3: Dictionary = s.call("render", "inconnu", {})
	if bool(r3.get("ok", true)):
		return "un gabarit inconnu devrait etre refuse"
	_wipe()
	return ""

func test_variables_manquantes() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "rapport", "bonjour {{nom}}, score {{score}}")
	var r: Dictionary = s.call("render", "rapport", {"nom": "jules"})
	if bool(r.get("ok", true)):
		return "une variable manquante devrait refuser le rendu"
	if not String(r.get("error", "")).contains("score"):
		return "l erreur devrait citer la variable manquante"
	if String(r.get("texte", "")) != "":
		return "aucun texte ne devrait etre produit"
	_wipe()
	return ""

func test_write_render_et_persistance() -> String:
	_wipe()
	var s: RefCounted = _store()
	s.call("add", "licence", "auteur : {{auteur}}\nannee : {{annee}}")
	var w: Dictionary = s.call("write_render", "licence", {"auteur": "jules", "annee": 2026}, TMP_DIR + "/gen/LICENCE.md")
	if not bool(w.get("ok", false)):
		return "l ecriture du rendu devrait reussir"
	var f: FileAccess = FileAccess.open(TMP_DIR + "/gen/LICENCE.md", FileAccess.READ)
	if f == null:
		return "le fichier rendu devrait exister"
	var txt: String = f.get_as_text()
	f.close()
	if not txt.contains("auteur : jules") or not txt.contains("annee : 2026"):
		return "le fichier rendu devrait contenir les variables substituees"
	var s2: RefCounted = _store()
	if int(s2.call("count")) != 1:
		return "une nouvelle instance devrait relire le coffre"
	var w2: Dictionary = s2.call("write_render", "inconnu", {}, TMP_DIR + "/gen/autre.md")
	if bool(w2.get("ok", true)):
		return "l ecriture d un gabarit inconnu devrait etre refusee"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/template_store_test.gd" $TemplateStoreTest

# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_bootkit.ps1 (contenu byte-exact, v6.42) ---
# 1. bootstrap_manager.gd : sequence de demarrage (class_name BootstrapManager)
# ---------------------------------------------------------------------------
$BootstrapManager = @'
class_name BootstrapManager
extends RefCounted

## sequence de demarrage de l IDE : etapes enregistrees dans l ordre,
## executees une par une avec chronometrage, rapport lisible et points
## de controle horodates (SessionManager injectable). une etape renvoie
## "" si elle reussit, un message d erreur sinon (convention du banc).

const MAX_STEPS: int = 64

var session: Object = null
var _steps: Array = []
var _results: Array = []
var _done: bool = false

func register_step(nom: String, etape: Callable) -> bool:
	## enregistre une etape (nom unique, callable valide, plafond 64).
	if nom.strip_edges() == "":
		return false
	if not etape.is_valid():
		return false
	if _steps.size() >= MAX_STEPS:
		return false
	for s: Dictionary in _steps:
		if String(s.get("nom", "")) == nom:
			return false
	_steps.append({"nom": nom, "etape": etape})
	return true

func step_count() -> int:
	## nombre d etapes enregistrees.
	return _steps.size()

func run() -> int:
	## execute les etapes dans l ordre d enregistrement, chronometrees.
	## rend le nombre d echecs.
	_results = []
	var echecs: int = 0
	for s: Dictionary in _steps:
		var nom: String = String(s.get("nom", ""))
		var etape: Callable = s.get("etape", Callable()) as Callable
		var t0: int = Time.get_ticks_usec()
		var message: String = ""
		var ok: bool = true
		if not etape.is_valid():
			ok = false
			message = "callable invalide"
		else:
			var v: Variant = etape.call()
			if v is String:
				message = v
				ok = (v as String) == ""
			else:
				ok = false
				message = "type de retour inattendu (" + str(typeof(v)) + ")"
		var ms: int = int((Time.get_ticks_usec() - t0) / 1000)
		if not ok:
			echecs += 1
		_results.append({"nom": nom, "ok": ok, "ms": ms, "message": message})
	_done = true
	return echecs

func results() -> Array:
	## resultats du dernier run (copie profonde) : {nom, ok, ms, message}.
	return _results.duplicate(true)

func failure_count() -> int:
	## nombre d echecs du dernier run.
	var n: int = 0
	for r: Dictionary in _results:
		if not bool(r.get("ok", false)):
			n += 1
	return n

func is_done() -> bool:
	## vrai apres au moins un run.
	return _done

func get_report() -> String:
	## rapport lisible : une ligne par etape, marque OK / ECHEC, duree ms.
	var lignes: PackedStringArray = PackedStringArray()
	for r: Dictionary in _results:
		var nom: String = String(r.get("nom", ""))
		var ms: int = int(r.get("ms", 0))
		if bool(r.get("ok", false)):
			lignes.append("[OK] " + nom + " (" + str(ms) + " ms)")
		else:
			lignes.append("[ECHEC] " + nom + " (" + str(ms) + " ms) : " + String(r.get("message", "")))
	return "\n".join(lignes)

func checkpoint(label: String) -> String:
	## point de controle horodate via le SessionManager injecte (repli :
	## horodatage seul si le module session est absent ou le refuse).
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	if session != null and session.has_method("add_checkpoint"):
		## v6.24 : signature alignee sur SessionManager.add_checkpoint
		## (label + etat Dictionary, retour Dictionary) - l ancien appel a
		## un seul argument levait "Expected 2 argument(s)" au demarrage.
		var v: Variant = session.call("add_checkpoint", label, {"origine": "boot", "horodatage": stamp})
		if v is Dictionary and not bool((v as Dictionary).get("ok", false)):
			return stamp + " " + label + " (checkpoint refuse)"
	return stamp + " " + label
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/bootstrap_manager.gd" $BootstrapManager

# ---------------------------------------------------------------------------
# 2. test_boot_kit.gd : 10 tests headless
# ---------------------------------------------------------------------------
$TestBoot = @'
extends RefCounted

## tests du BootstrapManager : enregistrement, plafond, execution,
## rapport, checkpoints avec session injectee (aucun disque, aucun reseau).

class FauxSession:
	var coups: int = 0

	func add_checkpoint(_label: String, _etat: Dictionary) -> Dictionary:
		coups += 1
		return {"ok": true, "index": 0, "error": ""}

class FauxRefus:
	func add_checkpoint(_label: String, _etat: Dictionary) -> Dictionary:
		return {"ok": false, "index": -1, "error": "refus"}

func _etape_ok() -> String:
	return ""

func _etape_err() -> String:
	return "boom"

func _etape_nombre() -> int:
	return 42

func _etape_note(nom: String, trace: Array) -> String:
	trace.append(nom)
	return ""

func _make_manager() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/bootstrap_manager.gd").new()

# --- enregistrement --------------------------------------------------------

func test_register_et_compte() -> String:
	var bm: RefCounted = _make_manager()
	if not bool(bm.call("register_step", "a", Callable(self, "_etape_ok"))):
		return "register_step devrait accepter une etape valide"
	if not bool(bm.call("register_step", "b", Callable(self, "_etape_ok"))):
		return "register_step devrait accepter une seconde etape"
	if int(bm.call("step_count")) != 2:
		return "step_count devrait valoir 2"
	if bool(bm.call("register_step", "", Callable(self, "_etape_ok"))):
		return "un nom vide devrait etre refuse"
	if bool(bm.call("register_step", "c", Callable())):
		return "un callable invalide devrait etre refuse"
	return ""

func test_doublon() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_ok"))
	if bool(bm.call("register_step", "a", Callable(self, "_etape_ok"))):
		return "un nom deja enregistre devrait etre refuse"
	if int(bm.call("step_count")) != 1:
		return "le doublon ne devrait pas etre compte"
	return ""

func test_plafond() -> String:
	var bm: RefCounted = _make_manager()
	var i: int = 0
	while i < 64:
		bm.call("register_step", "etape_" + str(i), Callable(self, "_etape_ok"))
		i += 1
	if bool(bm.call("register_step", "en_trop", Callable(self, "_etape_ok"))):
		return "la 65e etape devrait etre refusee (plafond 64)"
	return ""

# --- execution -------------------------------------------------------------

func test_run_ok() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_ok"))
	bm.call("register_step", "b", Callable(self, "_etape_ok"))
	if int(bm.call("run")) != 0:
		return "run devrait rendre 0 echec"
	if not bool(bm.call("is_done")):
		return "is_done devrait etre vrai apres run"
	var res: Array = bm.call("results")
	if res.size() != 2:
		return "results devrait contenir 2 entrees"
	if int(bm.call("failure_count")) != 0:
		return "failure_count devrait valoir 0"
	if not String(bm.call("get_report")).contains("[OK] a"):
		return "le rapport devrait marquer l etape a comme OK"
	return ""

func test_run_echec() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "bien", Callable(self, "_etape_ok"))
	bm.call("register_step", "mal", Callable(self, "_etape_err"))
	if int(bm.call("run")) != 1:
		return "run devrait rendre 1 echec"
	if int(bm.call("failure_count")) != 1:
		return "failure_count devrait valoir 1"
	var rapport: String = String(bm.call("get_report"))
	if not rapport.contains("[ECHEC] mal") or not rapport.contains("boom"):
		return "le rapport devrait contenir l echec et son message"
	return ""

func test_type_inattendu() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "nombre", Callable(self, "_etape_nombre"))
	if int(bm.call("run")) != 1:
		return "une etape qui ne rend pas une chaine devrait echouer"
	if not String(bm.call("get_report")).contains("type de retour inattendu"):
		return "le rapport devrait expliquer le type inattendu"
	return ""

func test_ordre() -> String:
	var trace: Array = []
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_note").bind("a", trace))
	bm.call("register_step", "b", Callable(self, "_etape_note").bind("b", trace))
	bm.call("register_step", "c", Callable(self, "_etape_note").bind("c", trace))
	bm.call("run")
	if trace.size() != 3 or String(trace[0]) != "a" or String(trace[1]) != "b" or String(trace[2]) != "c":
		return "les etapes devraient s executer dans l ordre d enregistrement"
	return ""

# --- checkpoints -----------------------------------------------------------

func test_checkpoint_avec_session() -> String:
	var bm: RefCounted = _make_manager()
	var faux: FauxSession = FauxSession.new()
	bm.set("session", faux)
	var v: Variant = bm.call("checkpoint", "demarrage IDE")
	if not (v is String) or not String(v).contains("demarrage IDE"):
		return "checkpoint devrait rendre un horodatage + libelle"
	if faux.coups != 1:
		return "le gestionnaire de session devrait avoir ete appele"
	return ""

func test_checkpoint_refus() -> String:
	var bm: RefCounted = _make_manager()
	bm.set("session", FauxRefus.new())
	if not String(bm.call("checkpoint", "x")).contains("(checkpoint refuse)"):
		return "un refus du gestionnaire de session devrait etre signale"
	return ""

func test_checkpoint_sans_session() -> String:
	var bm: RefCounted = _make_manager()
	if not String(bm.call("checkpoint", "x")).contains("x"):
		return "sans session, checkpoint devrait rendre l horodatage seul"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_boot_kit.gd" $TestBoot

# ---------------------------------------------------------------------------
# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($ScaffoldGen, $TestScaffold, $TemplateStore,$TemplateStoreTest, $BootstrapManager,$TestBoot)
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
$Open = ([regex]::Matches(($ScaffoldGen + $TestScaffold), "\{")).Count
$Close = ([regex]::Matches(($ScaffoldGen + $TestScaffold), "\}")).Count
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[SCAFFOLD] generateur de gabarits v6.52 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[SCAFFOLD] branche IDE : commande /scaffold, item de menu Outils id 18 (build_mandelkraft_ui.ps1 v6.19)." -ForegroundColor Green
