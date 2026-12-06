# addons/mandelkrafter/ai/core/gc_pressure.gd - classe GcPressure - Kit 409 gcpressurekit - lot 41 - MEMOIRE V5 - PRESSION DE COLLECTE - v1-2
# pression de collecte : frequence et cout des collectes mesures,
# correlation avec les sites chauds (allocwatchkit), recommandations
# de reduction, rapport, plafonds.
class_name GcPressure
extends RefCounted

const MARQUEUR: String = "gcpressurekit-v1-2"

const PLAFOND_MESURES: int = 256
const PLAFOND_SITES: int = 32
const FREQUENCE_ALERTE: int = 20
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/gcpressurekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var mesures: Array = []
var sites: Dictionary = {}

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_gcpressure_record(args: Dictionary) -> Dictionary:
	var site: String = str(args.get("site", "")).strip_edges()
	var duree_ms: int = int(args.get("duree_ms", 0))
	if site == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "site manquant"}
	if duree_ms < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "duree negative refusee"}
	if mesures.size() >= PLAFOND_MESURES:
		mesures.pop_front()
	mesures.append({"site": site, "duree_ms": duree_ms, "horodatage": _horodatage()})
	sites[site] = int(sites.get(site, 0)) + 1
	if sites.size() > PLAFOND_SITES:
		var plus_ancien: String = str(sites.keys()[0])
		sites.erase(plus_ancien)
	_journaliser("record", site)
	_sauver()
	return {"ok": true, "resultat": "collecte enregistree : " + site + " - " + str(duree_ms) + " ms", "error": ""}

func _t_gcpressure_report(args: Dictionary) -> Dictionary:
	var total: int = mesures.size()
	if total == 0:
		return {"ok": true, "resultat": "aucune mesure enregistree", "error": ""}
	var somme: int = 0
	for m: Dictionary in mesures:
		somme += int(m.get("duree_ms", 0))
	var moyenne: float = float(somme) / float(total)
	var sites_tries: Array = sites.keys()
	sites_tries.sort_custom(func(a: String, b: String) -> bool: return int(sites[a]) > int(sites[b]))
	var top: Array = []
	for i: int in range(mini(3, sites_tries.size())):
		top.append(str(sites_tries[i]) + " (" + str(int(sites[sites_tries[i]])) + ")")
	var recommandations: Array = []
	if total >= int(config.get("frequence_alerte", FREQUENCE_ALERTE)):
		recommandations.append("frequence elevee : reduire les allocations dans les sites chauds")
	if moyenne > 50.0:
		recommandations.append("cout moyen eleve : fractionner les grosses structures")
	var texte: String = "collectes : " + str(total) + " - duree moyenne " + str(snappedf(moyenne, 0.1)) + " ms - top sites : " + ", ".join(top)
	if recommandations.is_empty():
		texte += " - recommandations : aucune"
	else:
		texte += " - recommandations : " + ", ".join(recommandations)
	return {"ok": true, "resultat": texte, "error": "", "total": total, "moyenne_ms": snappedf(moyenne, 0.1)}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_gcpressure_tendance(args: Dictionary) -> Dictionary:
	## compare la duree moyenne des collectes : 1ere moitie vs 2e moitie de la serie.
	if mesures.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 mesures requises (actuelles : " + str(mesures.size()) + ")"}
	var moitie: int = mesures.size() / 2
	var somme_1: int = 0
	var somme_2: int = 0
	for i: int in range(moitie):
		somme_1 += int((mesures[i] as Dictionary).get("duree_ms", 0))
		somme_2 += int((mesures[mesures.size() - 1 - i] as Dictionary).get("duree_ms", 0))
	var moyenne_1: float = float(somme_1) / float(moitie)
	var moyenne_2: float = float(somme_2) / float(moitie)
	var ecart: float = moyenne_2 - moyenne_1
	var texte: String = "tendance GC : 1ere moitie " + str(snappedf(moyenne_1, 0.1)) + " ms vs 2e moitie " + str(snappedf(moyenne_2, 0.1)) + " ms (" + ("+" if ecart >= 0.0 else "") + str(snappedf(ecart, 0.1)) + ")"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

func _t_gcpressure_set(args: Dictionary) -> Dictionary:
	## regle la frequence d alerte (nombre de collectes avant recommandation).
	var valeur: int = clampi(int(args.get("frequence_alerte", FREQUENCE_ALERTE)), 1, PLAFOND_MESURES)
	config["frequence_alerte"] = valeur
	_sauver()
	return {"ok": true, "resultat": "frequence_alerte : " + str(valeur), "error": ""}

func _t_gcpressure_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_gcpressure_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "mesures": mesures, "sites": sites, "config": config, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mesures") and typeof(d["mesures"]) == TYPE_ARRAY:
		mesures = d["mesures"]
	if d.has("sites") and typeof(d["sites"]) == TYPE_DICTIONARY:
		sites = d["sites"]
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true
const ACTIONS: Array = ["gcpressure_record", "gcpressure_report", "gcpressure_tendance", "gcpressure_set", "gcpressure_export", "gcpressure_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"gcpressure_record": "_t_gcpressure_record", "gcpressure_report": "_t_gcpressure_report", "gcpressure_tendance": "_t_gcpressure_tendance", "gcpressure_set": "_t_gcpressure_set", "gcpressure_export": "_t_gcpressure_export", "gcpressure_import": "_t_gcpressure_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "gcpressurekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	mesures.clear()
	sites.clear()
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("GcPressure v1-2")
	lignes.append("config : " + str(config))
	lignes.append("mesures : " + str(mesures.size()) + "/" + str(PLAFOND_MESURES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "gcpressure_record", "site": "s1", "duree_ms": 10})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = run({"action": "gcpressure_record", "site": "", "duree_ms": 10})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("site vide accepte")
	var rex: Dictionary = run({"action": "gcpressure_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: GcPressure = GcPressure.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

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
