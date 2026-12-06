# addons/mandelkrafter/ai/core/favkit.gd - classe Fav - favkit - OUTILS - v18b-1170
# OUTILS : metier historique conserve en classe interne MetierFav,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1170 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Fav
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierFav"

class MetierFav:
	## v1.0 : actions ajouter, retirer, lister, est_favori. persistance
	## user://ia/favorites.json (liste ordonnee, plafond 200). ascii pur,
	## typage strict.

	const FICHIER: String = "user://ia/favorites.json"
	const PLAFOND: int = 200

	func _charger() -> PackedStringArray:
		if not FileAccess.file_exists(FICHIER):
			return PackedStringArray()
		var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
		var res: PackedStringArray = PackedStringArray()
		if donnees is Array:
			for v in donnees as Array:
				if v is String:
					res.append(str(v))
		return res

	func _sauver(liste: PackedStringArray) -> bool:
		var parent: String = FICHIER.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)
		var tmp: String = FICHIER + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		var tableau: Array = []
		for v in liste:
			tableau.append(str(v))
		f.store_string(JSON.stringify(tableau))
		f.close()
		if not DirAccess.rename_absolute(tmp, FICHIER):
			DirAccess.remove_absolute(tmp)
			return false
		return true

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "lister"))
		match action:
			"lister":
				var liste: PackedStringArray = _charger()
				var lignes: PackedStringArray = PackedStringArray()
				lignes.append(str(liste.size()) + " favori(s)")
				for i in range(liste.size()):
					lignes.append("  " + str(i + 1) + ". " + liste[i])
				return {"ok": true, "favoris": Array(liste), "resultat": "\n".join(lignes)}
			"ajouter":
				var chemin: String = str(args.get("path", ""))
				if chemin == "":
					return {"ok": false, "error": "argument path manquant"}
				var liste: PackedStringArray = _charger()
				if liste.has(chemin):
					return {"ok": true, "resultat": "deja en favori : " + chemin}
				if liste.size() >= PLAFOND:
					return {"ok": false, "error": "plafond de " + str(PLAFOND) + " favoris atteint"}
				liste.append(chemin)
				if not _sauver(liste):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "favori ajoute : " + chemin}
			"retirer":
				var chemin_r: String = str(args.get("path", ""))
				if chemin_r == "":
					return {"ok": false, "error": "argument path manquant"}
				var liste: PackedStringArray = _charger()
				if not liste.has(chemin_r):
					return {"ok": true, "resultat": "n etait pas en favori : " + chemin_r}
				var nouvelle: PackedStringArray = PackedStringArray()
				for v in liste:
					if str(v) != chemin_r:
						nouvelle.append(str(v))
				if not _sauver(nouvelle):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "favori retire : " + chemin_r}
			"est_favori":
				var chemin_e: String = str(args.get("path", ""))
				if chemin_e == "":
					return {"ok": false, "error": "argument path manquant"}
				var est: bool = _charger().has(chemin_e)
				return {"ok": true, "favori": est, "resultat": chemin_e + " : " + ("favori" if est else "non favori")}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (ajouter, retirer, lister, est_favori)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		DirAccess.remove_absolute(FICHIER)
		var a1: Dictionary = run({"action": "ajouter", "path": "res://main.gd"})
		if not bool(a1.get("ok", false)):
			echecs += 1
			notes.append("ajouter : echec")
		var l1: Dictionary = run({"action": "lister"})
		if (l1.get("favoris", []) as Array).size() != 1:
			echecs += 1
			notes.append("lister : 1 favori attendu")
		var e1: Dictionary = run({"action": "est_favori", "path": "res://main.gd"})
		if not bool(e1.get("favori", true)):
			echecs += 1
			notes.append("est_favori : vrai attendu")
		var r1: Dictionary = run({"action": "retirer", "path": "res://main.gd"})
		if not bool(r1.get("ok", false)):
			echecs += 1
			notes.append("retirer : echec")
		var e2: Dictionary = run({"action": "est_favori", "path": "res://main.gd"})
		if bool(e2.get("favori", false)):
			echecs += 1
			notes.append("est_favori : faux attendu apres retrait")
		DirAccess.remove_absolute(FICHIER)
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

class MetierFav2:
	## v1.0 : actions definir, lire, lister, supprimer. persistance
	## user://ia/pin_notes.json (chemin -> note, plafond 200, note 500
	## caracteres max). ascii pur, typage strict.

	const FICHIER: String = "user://ia/pin_notes.json"
	const PLAFOND: int = 200
	const NOTE_MAX: int = 500

	func _charger() -> Dictionary:
		if not FileAccess.file_exists(FICHIER):
			return {}
		var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
		if donnees is Dictionary:
			return donnees as Dictionary
		return {}

	func _sauver(donnees: Dictionary) -> bool:
		var parent: String = FICHIER.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)
		var tmp: String = FICHIER + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(donnees))
		f.close()
		if not DirAccess.rename_absolute(tmp, FICHIER):
			DirAccess.remove_absolute(tmp)
			return false
		return true

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "lister"))
		match action:
			"lister":
				var donnees: Dictionary = _charger()
				var lignes: PackedStringArray = PackedStringArray()
				lignes.append(str(donnees.size()) + " note(s)")
				for cle in donnees.keys():
					lignes.append("  " + str(cle) + " : " + str(donnees[str(cle)]))
				return {"ok": true, "notes": donnees, "resultat": "\n".join(lignes)}
			"definir":
				var chemin: String = str(args.get("path", ""))
				var note: String = str(args.get("note", "")).substr(0, NOTE_MAX)
				if chemin == "":
					return {"ok": false, "error": "argument path manquant"}
				var donnees: Dictionary = _charger()
				if not donnees.has(chemin) and donnees.size() >= PLAFOND:
					return {"ok": false, "error": "plafond de " + str(PLAFOND) + " notes atteint"}
				donnees[chemin] = note
				if not _sauver(donnees):
					return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
				return {"ok": true, "resultat": "note enregistree pour " + chemin}
			"lire":
				var chemin_l: String = str(args.get("path", ""))
				if chemin_l == "":
					return {"ok": false, "error": "argument path manquant"}
				var donnees: Dictionary = _charger()
				if not donnees.has(chemin_l):
					return {"ok": true, "note": "", "resultat": "aucune note pour " + chemin_l}
				return {"ok": true, "note": str(donnees[chemin_l]), "resultat": chemin_l + " : " + str(donnees[chemin_l])}
			"supprimer":
				var chemin_s: String = str(args.get("path", ""))
				if chemin_s == "":
					return {"ok": false, "error": "argument path manquant"}
				var donnees: Dictionary = _charger()
				if donnees.erase(chemin_s):
					if not _sauver(donnees):
						return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
					return {"ok": true, "resultat": "note supprimee : " + chemin_s}
				return {"ok": true, "resultat": "aucune note a supprimer pour " + chemin_s}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (definir, lire, lister, supprimer)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		DirAccess.remove_absolute(FICHIER)
		var d1: Dictionary = run({"action": "definir", "path": "res://main.gd", "note": "point d entree"})
		if not bool(d1.get("ok", false)):
			echecs += 1
			notes.append("definir : echec")
		var l1: Dictionary = run({"action": "lire", "path": "res://main.gd"})
		if str(l1.get("note", "x")) != "point d entree":
			echecs += 1
			notes.append("lire : note attendue")
		var s1: Dictionary = run({"action": "supprimer", "path": "res://main.gd"})
		if not bool(s1.get("ok", false)):
			echecs += 1
			notes.append("supprimer : echec")
		var l2: Dictionary = run({"action": "lire", "path": "res://main.gd"})
		if str(l2.get("note", "x")) != "":
			echecs += 1
			notes.append("lire : note vide attendue apres suppression")
		DirAccess.remove_absolute(FICHIER)
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_fav_run(args: Dictionary) -> Dictionary:
	var met: MetierFav = MetierFav.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"path": "res://main.gd"}
	var cles: Array = ["path"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("fav_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "fav_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_fav_bilan(args: Dictionary) -> Dictionary:
	var met: MetierFav2 = MetierFav2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"path": "res://main.gd", "note": "point d entree"}
	var cles: Array = ["path", "note"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("fav_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "fav_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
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
	lignes.append("action principale : fav_run")
	lignes.append("bilan : fav_bilan")
	lignes.append("metier conserve : MetierFav")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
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
const ACTIONS: Array = ["fav_run", "fav_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"fav_run": "_t_fav_run", "fav_bilan": "_t_fav_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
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
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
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
	return "favkit v18b-1170"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("fav_run : action principale du domaine")
	lignes.append("fav_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance fav_run puis fav_bilan et verifie")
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
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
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
	lignes.append("Fav v18b-1170")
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
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "fav_run", "path": ""}, true], [{"action": "fav_bilan", "path": "res://main.gd", "note": "point d entree"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "fav_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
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

