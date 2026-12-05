extends Node

## HelpDoc : aide vivante centralisee pour mandelkraft.
## base integree + enrichissement par les agents (action=add),
## persistance user://ia/helpdoc.json, recherche par mot-cle.
## typage strict, ascii sans accents. chemin surchargeable pour les tests.

var help_path: String = "user://ia/helpdoc.json"
var entrees: Dictionary = {}

const BASE_INTEGREE: Dictionary = {
	"tests": "banc headless : godot --headless -s res://servers/testing/test_harness.gd ; TOOL run_tests ou /tests.",
	"patch": "patchs unifies ==DEBUT== ... ==FIN==, segments --ANCIEN-- / --NOUVEAU-- / --FINPATCH--, refus integral si le contexte ne correspond pas.",
	"turns": "plafond de tours de l agent : /turns n (10 a 15250). a l arret : etat sauvegarde et rapport de cloture.",
	"saga": "client cloud Saga : /saga cle, /model gemini-2.0-flash ; streaming SSE.",
	"ollama": "serveur local : /ollama lance ou stop ; processus possede, pas d orphelins."
}

func _ready() -> void:
	charger()

func charger() -> bool:
	entrees = BASE_INTEGREE.duplicate()
	if FileAccess.file_exists(help_path):
		var f: FileAccess = FileAccess.open(help_path, FileAccess.READ)
		if f != null:
			var donnees: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if donnees is Dictionary:
				for k in (donnees as Dictionary).keys():
					var v: Variant = (donnees as Dictionary)[k]
					if v is String:
						entrees[str(k)] = str(v)
					elif v is Dictionary:
						var d: Dictionary = v
						entrees[str(k)] = str(d.get("texte", ""))
			return true
	return false

func sauver() -> bool:
	var parent: String = help_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(help_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(entrees, "\t"))
	f.close()
	return true

func ajouter(cle: String, texte: String) -> String:
	if cle.is_empty() or texte.is_empty():
		return "cle ou texte vide"
	if cle.length() > 64 or texte.length() > 4000:
		return "cle ou texte trop long"
	entrees[cle.to_lower()] = texte
	return "ajoute : " + cle.to_lower() if sauver() else "ajoute en memoire (sauvegarde impossible)"

func retirer(cle: String) -> String:
	var k: String = cle.to_lower()
	if not entrees.has(k):
		return "cle inconnue : " + k
	if BASE_INTEGREE.has(k):
		return "cle integree, non supprimable"
	entrees.erase(k)
	sauver()
	return "retire : " + k

func voir(cle: String) -> String:
	return str(entrees.get(cle.to_lower(), "cle inconnue : " + cle))

func chercher(requete: String, limite: int = 5) -> Array:
	if requete.is_empty():
		return []
	var mots: PackedStringArray = requete.to_lower().to_lower().split(" ", false)
	var scores: Dictionary = {}
	for k in entrees.keys():
		var texte: String = (str(k) + " " + str(entrees[k])).to_lower()
		var score: int = 0
		for m in mots:
			if texte.contains(m):
				score += 1
		if score > 0:
			scores[k] = score
	var cles: Array = scores.keys()
	cles.sort_custom(func(a, b): return int(scores[a]) > int(scores[b]))
	if limite < 1:
		limite = 1
	if cles.size() > limite:
		cles = cles.slice(0, limite)
	return cles

func summary() -> String:
	return "aide : " + str(entrees.size()) + " entree(s) (" + str(BASE_INTEGREE.size()) + " integrees)"
