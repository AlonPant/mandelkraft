class_name PluginLoader
extends RefCounted

## Inventaire et activation des plugins de res://plugins/. Un plugin est un
## fichier .gd ; l activation est persistee dans user://ia/plugins.json.

const DOSSIER: String = "res://plugins"

var actifs: Dictionary = {}
var chemin: String = "user://ia/plugins.json"

func _init() -> void:
	charger()

func charger() -> void:
	actifs = {}
	if not FileAccess.file_exists(chemin):
		return
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	for cle: String in donnees.keys():
		if typeof(donnees[cle]) == TYPE_BOOL:
			actifs[cle] = donnees[cle]

func _sauver() -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(actifs))

func chemin_sure(nom: String) -> String:
	if nom == "" or nom.find("..") >= 0 or nom.begins_with("/") or nom.begins_with("\\"):
		return ""
	if nom.find("/") >= 0 or nom.find("\\") >= 0:
		return ""
	if not nom.ends_with(".gd"):
		return ""
	return DOSSIER + "/" + nom

func lister() -> PackedStringArray:
	var noms: PackedStringArray = []
	var d: DirAccess = DirAccess.open(DOSSIER)
	if d == null:
		return noms
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not d.current_is_dir() and nom.ends_with(".gd"):
			noms.append(nom)
		nom = d.get_next()
	d.list_dir_end()
	noms.sort()
	return noms

func activer(nom: String, etat: bool) -> Dictionary:
	var p: String = chemin_sure(nom)
	if p == "":
		return {"ok": false, "erreur": "nom de plugin refuse"}
	if not FileAccess.file_exists(p):
		return {"ok": false, "erreur": "plugin absent : " + nom}
	actifs[nom] = etat
	_sauver()
	return {"ok": true, "erreur": ""}

func est_actif(nom: String) -> bool:
	return bool(actifs.get(nom, false))

func rapport() -> String:
	var noms: PackedStringArray = lister()
	if noms.is_empty():
		return "plugins : aucun"
	var lignes: PackedStringArray = []
	for nom: String in noms:
		var etat: String = "inactif"
		if est_actif(nom):
			etat = "ACTIF"
		lignes.append(nom + " : " + etat)
	return "\n".join(lignes)
