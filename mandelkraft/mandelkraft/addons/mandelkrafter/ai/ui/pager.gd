# addons/mandelkrafter/ai/ui/pager.gd - classe Pager - Kit 488 pagerkit - lot 49 - UTILITAIRES V2 - v1-2
# pager : pages de N lignes, recherche, marque-page, plafonds.
class_name Pager
extends RefCounted

const MARQUEUR: String = "pagerkit-v1-2"

const LIGNES_PAR_PAGE: int = 20
const PLAFOND_LIGNES: int = 10000

var chemin_fichier: String = "user://ia/pagerkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var texte: Array = []
var page_courante: int = 0
var journal: Array = []
var marque_page: int = 0

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _nb_pages() -> int:
	var n: int = texte.size() / LIGNES_PAR_PAGE
	if texte.size() % LIGNES_PAR_PAGE != 0:
		n += 1
	return n

func _t_pager_open(args: Dictionary) -> Dictionary:
	## ouvre un texte (liste de lignes ou texte multi-lignes) ; page demandee optionnelle.
	var contenu: String = String(args.get("texte", ""))
	if contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	texte = contenu.split("\n")
	if texte.size() > PLAFOND_LIGNES:
		texte = texte.slice(0, PLAFOND_LIGNES)
	page_courante = int(args.get("page", 0))
	if page_courante < 0 or page_courante >= _nb_pages():
		page_courante = 0
	var debut: int = page_courante * LIGNES_PAR_PAGE
	var fin: int = mini(debut + LIGNES_PAR_PAGE, texte.size())
	var affiche: Array = []
	for i: int in range(debut, fin):
		affiche.append(texte[i])
	_sauver()
	return {"ok": true, "resultat": "page " + str(page_courante + 1) + "/" + str(_nb_pages()) + "\n" + "\n".join(affiche), "error": "", "page": page_courante, "pages": _nb_pages()}

func _t_pager_search(args: Dictionary) -> Dictionary:
	## cherche une chaine dans le texte ouvert ; renvoie les numeros de lignes (plafond 20).
	var motif: String = String(args.get("motif", ""))
	if motif == "" or texte.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif manquant ou texte non ouvert"}
	var trouves: Array = []
	for i: int in range(texte.size()):
		if String(texte[i]).contains(motif):
			trouves.append(str(i + 1))
			if trouves.size() >= 20:
				break
	if trouves.is_empty():
		return {"ok": true, "resultat": "aucune occurrence", "error": "", "lignes": []}
	return {"ok": true, "resultat": "lignes : " + ", ".join(trouves), "error": "", "lignes": trouves}

const ACTIONS: Array = ["pager_open", "pager_search", "pager_export", "pager_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"pager_open": "_t_pager_open", "pager_search": "_t_pager_search", "pager_export": "_t_pager_export", "pager_import": "_t_pager_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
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

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "pagerkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	texte = []
	page_courante = 0
	marque_page = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Pager v1-2")
	lignes.append("lignes chargees : " + str(texte.size()))
	lignes.append("page : " + str(page_courante + 1) + "/" + str(_nb_pages()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r1: Dictionary = run({"action": "pager_open", "texte": "l1\nl2\nl3"})
		if not bool(r1.get("ok", false)) or not String(r1.get("resultat", "")).contains("page 1/1"):
			echecs += 1
			notes.append("page unique attendue")
		var r2: Dictionary = run({"action": "pager_search", "motif": "l2"})
		if not bool(r2.get("ok", false)) or not String(r2.get("resultat", "")).contains("lignes : 2"):
			echecs += 1
			notes.append("recherche attendue")
		var r3: Dictionary = run({"action": "pager_open", "texte": ""})
		if bool(r3.get("ok", true)):
			echecs += 1
			notes.append("texte vide accepte")
		var rex: Dictionary = run({"action": "pager_export"})
		if not bool(rex.get("ok", false)):
			echecs += 1
			notes.append("export en echec")
		var vch: Dictionary = vers_dico()
		var vc: Pager = Pager.new()
		if not vc.charger_dico(vch) or vc.vers_dico() != vch:
			echecs += 1
			notes.append("aller-retour dico en echec")
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "texte": texte, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or String(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("texte") and typeof(d["texte"]) == TYPE_ARRAY:
		texte = d["texte"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_pager_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_pager_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = String(args.get("instantane", ""))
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
