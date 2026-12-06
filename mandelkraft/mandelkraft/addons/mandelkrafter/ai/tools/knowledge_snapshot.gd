# addons/mandelkrafter/ai/tools/knowledge_snapshot.gd - classe KnowledgeSnapshot - Kit 499 knowledgesnapshotkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# instantanes : savoirs + empreinte, comparaison (ajouts, retraits), plafonds.
class_name KnowledgeSnapshot
extends RefCounted

const MARQUEUR: String = "knowledgesnapshotkit-v1-2"

const PLAFOND_INSTANTANES: int = 32
const PLAFOND_SAVOIRS: int = 256

var chemin_fichier: String = "user://ia/knowledgesnapshotkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var instantanes: Dictionary = {}

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_knowledgesnapshot_make(args: Dictionary) -> Dictionary:
	## fige un instantane : nom, savoirs (liste de chaines) ; empreinte du contenu.
	var nom: String = str(args.get("nom", ""))
	var savoirs: Array = args.get("savoirs", [])
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom manquant"}
	if savoirs.size() > PLAFOND_SAVOIRS:
		return {"ok": false, "resultat": "", "error": "plafond de savoirs atteint"}
	if instantanes.size() >= PLAFOND_INSTANTANES and not instantanes.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond d instantanes atteint"}
	var copie: Array = []
	for s: String in savoirs:
		copie.append(str(s))
	var empreinte: String = str(copie).md5_text().substr(0, 8)
	instantanes[nom] = {"savoirs": copie, "empreinte": empreinte, "date": _horodatage()}
	_sauver()
	return {"ok": true, "resultat": "instantane " + nom + " : " + str(copie.size()) + " savoirs, empreinte " + empreinte, "error": "", "empreinte": empreinte}

func _t_knowledgesnapshot_diff(args: Dictionary) -> Dictionary:
	## compare deux instantanes : ajouts et retraits.
	var a: String = str(args.get("avant", ""))
	var b: String = str(args.get("apres", ""))
	if not instantanes.has(a) or not instantanes.has(b):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane inconnu"}
	var sav_a: Array = instantanes[a]["savoirs"]
	var sav_b: Array = instantanes[b]["savoirs"]
	var ajouts: Array = []
	var retraits: Array = []
	for s: String in sav_b:
		if not sav_a.has(s):
			ajouts.append(s)
	for s: String in sav_a:
		if not sav_b.has(s):
			retraits.append(s)
	var lignes: Array = []
	lignes.append("avant : " + a + " (" + str(sav_a.size()) + "), apres : " + b + " (" + str(sav_b.size()) + ")")
	lignes.append("ajouts : " + (", ".join(ajouts) if ajouts.size() > 0 else "aucun"))
	lignes.append("retraits : " + (", ".join(retraits) if retraits.size() > 0 else "aucun"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "ajouts": ajouts, "retraits": retraits}

const ACTIONS: Array = ["knowledgesnapshot_make", "knowledgesnapshot_diff", "knowledgesnapshot_export", "knowledgesnapshot_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"knowledgesnapshot_make": "_t_knowledgesnapshot_make", "knowledgesnapshot_diff": "_t_knowledgesnapshot_diff", "knowledgesnapshot_export": "_t_knowledgesnapshot_export", "knowledgesnapshot_import": "_t_knowledgesnapshot_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "knowledgesnapshotkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	instantanes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("KnowledgeSnapshot v1-2")
	lignes.append("instantanes : " + str(instantanes.size()) + "/" + str(PLAFOND_INSTANTANES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
	return r

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a", "b"]})
	if not bool(r1.get("ok", false)) or str(r1.get("empreinte", "")) == "":
		echecs += 1
		notes.append("instantane attendu")
	var r2: Dictionary = run({"action": "knowledgesnapshot_make", "nom": "", "savoirs": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("nom vide accepte")
	var r3: Dictionary = run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "zz"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("instantane inconnu accepte")
	var rex: Dictionary = run({"action": "knowledgesnapshot_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: KnowledgeSnapshot = KnowledgeSnapshot.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "instantanes": instantanes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("instantanes") and typeof(d["instantanes"]) == TYPE_DICTIONARY:
		instantanes = d["instantanes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_knowledgesnapshot_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_knowledgesnapshot_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
