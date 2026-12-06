# addons/mandelkrafter/ai/net/download_guard.gd - classe DownloadGuard - Kit 448 downloadguardkit - lot 45 - RESEAU LOCAL V3 - v1-2
# garde : hotes en liste blanche, taille max par URL, journal des decisions.
class_name DownloadGuard
extends RefCounted

const MARQUEUR: String = "downloadguardkit-v1-2"

const PLAFOND_JOURNAL: int = 128
const TAILLE_DEFAUT_MO: int = 2048

var chemin_fichier: String = "user://ia/downloadguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var hotes: Dictionary = {}
var journal: Array = []
var taille_max_mo: int = TAILLE_DEFAUT_MO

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

func _t_downloadguard_check(args: Dictionary) -> Dictionary:
	## valide une URL avant telechargement : hote en liste blanche + taille declaree <= plafond.
	var url: String = str(args.get("url", "")).strip_edges()
	var taille_mo: int = int(args.get("taille_mo", 0))
	if url == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "url manquante"}
	var hote: String = _hote_de(url)
	var ok_hote: bool = hotes.has(hote) and bool(hotes[hote])
	var ok_taille: bool = taille_mo <= taille_max_mo
	var decision: String = "autorise" if (ok_hote and ok_taille) else "refuse"
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"url": url, "decision": decision, "horodatage": _horodatage()})
	_sauver()
	if not ok_hote:
		return {"ok": true, "resultat": "refuse : hote non liste : " + hote, "error": "", "decision": "refuse"}
	if not ok_taille:
		return {"ok": true, "resultat": "refuse : taille " + str(taille_mo) + " Mo > " + str(taille_max_mo) + " Mo", "error": "", "decision": "refuse"}
	return {"ok": true, "resultat": "autorise : " + url, "error": "", "decision": "autorise"}

func _hote_de(url: String) -> String:
	var reste: String = url
	for prefixe: String in ["https://", "http://"]:
		if reste.begins_with(prefixe):
			reste = reste.substr(prefixe.length())
			break
	var slash: int = reste.find("/")
	return reste.substr(0, slash) if slash >= 0 else reste

const ACTIONS: Array = ["downloadguard_check", "downloadguard_export", "downloadguard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"downloadguard_check": "_t_downloadguard_check", "downloadguard_export": "_t_downloadguard_export", "downloadguard_import": "_t_downloadguard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "downloadguardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	hotes.clear()
	journal.clear()
	taille_max_mo = TAILLE_DEFAUT_MO
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DownloadGuard v1-2")
	lignes.append("hotes listes : " + str(hotes.size()))
	lignes.append("taille max : " + str(taille_max_mo) + " Mo")
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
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
	hotes["registry.ollama.ai"] = true
	var r1: Dictionary = run({"action": "downloadguard_check", "url": "https://registry.ollama.ai/modele", "taille_mo": 500})
	if not bool(r1.get("ok", false)) or str(r1.get("decision", "")) != "autorise":
		echecs += 1
		notes.append("telechargement liste attendu autorise")
	var r2: Dictionary = run({"action": "downloadguard_check", "url": "https://inconnu.example/x", "taille_mo": 1})
	if str(r2.get("decision", "autorise")) != "refuse":
		echecs += 1
		notes.append("hote non liste accepte")
	var r3: Dictionary = run({"action": "downloadguard_check", "url": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("url vide acceptee")
	var rex: Dictionary = run({"action": "downloadguard_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DownloadGuard = DownloadGuard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "hotes": hotes, "journal": journal, "taille_max_mo": taille_max_mo, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("hotes") and typeof(d["hotes"]) == TYPE_DICTIONARY:
		hotes = d["hotes"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("taille_max_mo") and typeof(d["taille_max_mo"]) == TYPE_INT:
		taille_max_mo = int(d["taille_max_mo"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_downloadguard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_downloadguard_import(args: Dictionary) -> Dictionary:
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
