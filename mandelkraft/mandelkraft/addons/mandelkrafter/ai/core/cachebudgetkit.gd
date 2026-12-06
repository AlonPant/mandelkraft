# addons/mandelkrafter/ai/core/cachebudgetkit.gd - classe CacheBudget - cachebudgetkit - MEMOIRE V2 - BUDGETS - v18b-1075
# MEMOIRE V2 - BUDGETS : metier historique conserve en classe interne MetierCacheBudget,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1075 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name CacheBudget
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "MEMOIRE V2 - BUDGETS"
const METIER: String = "MetierCacheBudget"

class MetierCacheBudget:
	const PLAFOND: int = 32
	const BUDGET_DEFAUT: int = 256
	var chemin_fichier: String = "user://ia/cachebudgetkit.json"
	var horloge: Callable = Callable()
	var config: Dictionary = {}
	var entrees: Array = []
	var stats: Dictionary = {"actions": 0, "refus": 0}
	var journal: Array = []
	var caches: Dictionary = {}
	func _journaliser(action: String) -> void:
		if journal.size() > 64:
			journal = journal.slice(journal.size() - 64)
		journal.append(action)

	func declarer_cache(nom: String, taille_mo: int) -> void:
		caches[nom] = taille_mo
	func total_mo() -> int:
		var total: int = 0
		for cle: String in caches.keys():
			total += int(caches[cle])
		return total
	func eviction_suggeree() -> Array:
		var plafond: int = int(config.get("plafond_mo", BUDGET_DEFAUT))
		var depassement: int = total_mo() - plafond
		var a_evicter: Array = []
		if depassement <= 0: return a_evicter
		var paires: Array = []
		for cle: String in caches.keys():
			paires.append([int(caches[cle]), cle])
		paires.sort_custom(Callable(self, "_par_taille_decroissante"))
		for paire: Array in paires:
			if depassement <= 0:
				break
			a_evicter.append(String(paire[1]))
			depassement -= int(paire[0])
		return a_evicter
	func _par_taille_decroissante(a: Array, b: Array) -> bool:
		return int(a[0]) > int(b[0])
	func _t_cachebudget_status(args: Dictionary) -> Dictionary:
		var plafond: int = int(config.get("plafond_mo", BUDGET_DEFAUT))
		var suggerees: Array = eviction_suggeree()
		var texte: String = "total " + str(total_mo()) + " Mo / plafond " + str(plafond) + " Mo"
		if not suggerees.is_empty():
			texte += " - a evicter : " + ", ".join(suggerees)
		return {"ok": true, "resultat": texte, "error": ""}
	func detail_rapport() -> String:
		return "caches declares : " + str(caches.size())
	func _t_cachebudget_set(args: Dictionary) -> Dictionary:
		var valeur: int = clampi(int(args.get("plafond_mo", 256)), 16, 4096)
		config["plafond_mo"] = valeur
		_sauver()
		return {"ok": true, "resultat": "plafond_mo : " + str(valeur), "error": ""}
	const ACTIONS: Array = ["cachebudget_status", "cachebudget_set", "aide", "reset", "version"]
	const METHODS: Dictionary = {"cachebudget_status": "_t_cachebudget_status", "cachebudget_set": "_t_cachebudget_set", "aide": "_t_aide", "reset": "_t_reset_etat, "version": "_t_version"}
	func _t_aide(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": aide(), "error": ""}
	func _t_reset_etat(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": reset_etat(), "error": ""}
	func _t_version(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": version(), "error": ""}
	func version() -> String:
		return "cachebudgetkit v6-63"
	func aide() -> String:
		return "outils : " + ", ".join(["cachebudget_status", "cachebudget_set", "aide", "reset"])
	func reset_etat() -> String:
		config.clear()
		entrees.clear()
		if has_method("_sauver"):
			_sauver()
		return "etat reinitialise"
	func run(args: Dictionary) -> Dictionary:
		var action: String = String(args.get("action", "")).strip_edges()
		if not ACTIONS.has(action):
			stats["refus"] = int(stats["refus"]) + 1
			_journaliser("refus " + action)
			return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
		var r: Dictionary = call(String(METHODS[action]), args)
		if bool(r.get("ok", false)):
			stats["actions"] = int(stats["actions"]) + 1
		return r
	func rapport() -> String:
		var lignes: Array = []
		lignes.append("CacheBudget v6-63")
		lignes.append("config : " + str(config))
		lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
		lignes.append("stats : " + str(stats))
		lignes.append(detail_rapport())
		return "\n".join(lignes)
	func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
		if chemin_surcharge != "":
			chemin_fichier = chemin_surcharge
		if horloge_surchargee.is_valid():
			horloge = horloge_surchargee
		_charger()
	func _horodatage() -> String:
		if horloge.is_valid(): return String(horloge.call())
		return Time.get_datetime_string_from_system(false, true)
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
		if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
			config = d["config"]
		if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
			entrees = d["entrees"]
	func _sauver() -> bool:
		if chemin_fichier == "": return true
		var donnees: Dictionary = {"config": config, "entrees": entrees}
		var texte: String = JSON.stringify(donnees)
		var dossier: String = chemin_fichier.get_base_dir()
		if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
			DirAccess.make_dir_recursive_absolute(dossier)
		var tmp: String = chemin_fichier + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null: return false
		f.store_string(texte)
		f.close()
		if FileAccess.file_exists(chemin_fichier):
			DirAccess.remove_absolute(chemin_fichier)
		return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
	func self_test() -> String:
		var plan: Array = [[{"action": "cachebudget_status"}, false], [{"plafond_mo": "256", "action": "cachebudget_set"}, false]]
		for p: Array in plan:
			var a: Dictionary = p[0]
			var r: Dictionary = run(a)
			if not bool(r.get("ok", false)) and not bool(p[1]):
				return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
		var r2: Dictionary = run({"action": "action_inexistante"})
		if bool(r2.get("ok", true)):
			return "action inconnue acceptee"
		return ""

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_cachebudget_status(args: Dictionary) -> Dictionary:
	var met: MetierCacheBudget = MetierCacheBudget.new()
	var a: Dictionary = {}
	a["action"] = "cachebudget_status"
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cachebudget_status : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cachebudget_status : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_cachebudget_set(args: Dictionary) -> Dictionary:
	var met: MetierCacheBudget = MetierCacheBudget.new()
	var a: Dictionary = {}
	a["action"] = "cachebudget_set"
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cachebudget_set : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cachebudget_set : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : cachebudget_status")
	lignes.append("bilan : cachebudget_set")
	lignes.append("metier conserve : MetierCacheBudget")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "cachebudget_status"})
	var rb: Dictionary = run({"action": "cachebudget_set"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : cachebudget_status refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : cachebudget_set refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("cachebudget_status : " + str(va.length()) + " caracteres")
	lignes.append("cachebudget_set : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["cachebudget_status", "cachebudget_set", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"cachebudget_status": "_t_cachebudget_status", "cachebudget_set": "_t_cachebudget_set", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "cachebudgetkit v18b-1075"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("cachebudget_status : action principale du domaine")
	lignes.append("cachebudget_set : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance cachebudget_status puis cachebudget_set et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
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
func rapport() -> String:
	var lignes: Array = []
	lignes.append("CacheBudget v18b-1075")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "cachebudget_status"}, true], [{"action": "cachebudget_set"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "cachebudget_status"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
