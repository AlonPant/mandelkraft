class_name UpdateChecker
extends RefCounted

## Detection d obsolescence : chaque fichier cle du projet porte un marqueur
## de version ; son absence signale un fichier genere par une ancienne
## livraison. Aucune ecriture : lecture et rapport seulement.

const ATTENDUS: Dictionary = {
	"res://main.gd": "/pointer",
	"res://servers/llm/ollama_client.gd": "deja lance par le projet",
	"res://addons/ai/tools/image_gen.gd": "hex_encode",
	"res://servers/agent/tool_protocol.gd": "ToolProtocol"
}

var racine: String = "res://"

func _lire(chemin: String) -> String:
	if not FileAccess.file_exists(chemin):
		return ""
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()

func etat_fichier(chemin: String, marqueur: String) -> Dictionary:
	var contenu: String = _lire(chemin)
	if contenu == "":
		return {"fichier": chemin, "etat": "absent", "marqueur": marqueur}
	if contenu.find(marqueur) >= 0:
		return {"fichier": chemin, "etat": "a_jour", "marqueur": marqueur}
	return {"fichier": chemin, "etat": "obsolete", "marqueur": marqueur}

func scanner() -> Array:
	var resultats: Array = []
	for chemin: String in ATTENDUS.keys():
		resultats.append(etat_fichier(chemin, str(ATTENDUS[chemin])))
	return resultats

func obsoletes() -> PackedStringArray:
	var noms: PackedStringArray = []
	for r: Dictionary in scanner():
		if str(r.get("etat", "")) == "obsolete":
			noms.append(str(r.get("fichier", "")))
	return noms

func rapport() -> String:
	var lignes: PackedStringArray = []
	for r: Dictionary in scanner():
		lignes.append(str(r.get("fichier", "")) + " : " + str(r.get("etat", "")))
	var obs: PackedStringArray = obsoletes()
	if obs.is_empty():
		lignes.append("aucune mise a jour requise")
	else:
		lignes.append(str(obs.size()) + " fichier(s) obsolete(s) : relancer le monolithe correspondant")
	return "\n".join(lignes)
