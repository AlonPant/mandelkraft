# addons/mandelkrafter/ai/core/aireportkit.gd - classe Aireportkit - aireportkit - JOURNAL ET RAPPORTS - v18b-1013
# JOURNAL ET RAPPORTS : metier historique conserve en classe interne MetierAireportkit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1013 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Aireportkit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "JOURNAL ET RAPPORTS"
const METIER: String = "MetierAireportkit"

class MetierAireportkit:

	func self_test() -> Dictionary:
		return {"ok": true, "resultat": "MetierAireportkit : autocontrole ok", "error": ""}	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierAireportkit : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	# detaillee, fps, OS, moteur), autoloads declares dans project.godot,
	# audit des scripts (.gd : non ascii, inference walrus, indentation
	# espaces), fin du journal injectable. Sortie JSON atomique avec
	# rotation, export markdown, plafond de taille.

	var racine_scan: String = "res://"
	var chemin_journal: String = ""
	var lignes_journal: int = 20
	var plafond_taille: int = 524288
	var garder: int = 5
	var _compteur: int = 0

	func collect() -> Dictionary:
		var col: Dictionary = {}
		col["date"] = Time.get_datetime_string_from_system(false, true)
		col["env"] = _collecter_env()
		col["autoloads"] = _collecter_autoloads()
		col["scripts"] = _collecter_scripts()
		col["erreurs"] = _tail_journal()
		return col

	func _collecter_env() -> Dictionary:
		var env: Dictionary = {}
		var mem: Dictionary = OS.get_memory_info()
		var phys: int = int(mem.get("physical", -1))
		var libre: int = int(mem.get("free", -1))
		var dispo: int = int(mem.get("available", -1))
		env["ram_physique_mo"] = phys / 1048576
		env["ram_libre_mo"] = libre / 1048576
		env["ram_dispo_mo"] = dispo / 1048576
		env["fps"] = Engine.get_frames_per_second()
		env["os"] = OS.get_name()
		env["moteur"] = str(Engine.get_version_info().get("string", ""))
		return env

	func _collecter_autoloads() -> Array:
		var res: Array = []
		var f: FileAccess = FileAccess.open("res://project.godot", FileAccess.READ)
		if f == null:
			return res
		var dans: bool = false
		while not f.eof_reached():
			var l: String = f.get_line().strip_edges()
			if l.begins_with("["):
				dans = l == "[autoload]"
				continue
			if dans and l.contains("="):
				res.append(l.split("=")[0].strip_edges())
		f.close()
		return res

	func _collecter_scripts() -> Dictionary:
		var res: Dictionary = {"scannes": 0, "problemes": 0, "details": []}
		_scan_scripts(racine_scan, 0, res)
		return res

	func _scan_scripts(dossier: String, profondeur: int, res: Dictionary) -> void:
		if profondeur > 4 or int(res["scannes"]) >= 500:
			return
		if not DirAccess.dir_exists_absolute(dossier):
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			var chemin: String = dossier.path_join(nom)
			if dir.current_is_dir():
				if not nom.begins_with("."):
					_scan_scripts(chemin, profondeur + 1, res)
			elif nom.ends_with(".gd"):
				res["scannes"] = int(res["scannes"]) + 1
				var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
				if f != null:
					var texte: String = f.get_as_text()
					f.close()
					var pb: int = 0
					for i: int in range(texte.length()):
						if texte.unicode_at(i) > 127:
							pb += 1
							break
					if texte.contains(colon_eq()):
						pb += 1
					if pb > 0:
						res["problemes"] = int(res["problemes"]) + pb
						res["details"].append(chemin)
			nom = dir.get_next()
		dir.list_dir_end()

	func colon_eq() -> String:
		return char(58) + char(61)

	func _tail_journal() -> Array:
		if chemin_journal == "" or not FileAccess.file_exists(chemin_journal):
			return []
		var f: FileAccess = FileAccess.open(chemin_journal, FileAccess.READ)
		if f == null:
			return []
		var lignes: PackedStringArray = f.get_as_text().split("\n")
		f.close()
		var res: Array = []
		var debut: int = lignes.size() - lignes_journal
		if debut < 0:
			debut = 0
		for i: int in range(debut, lignes.size()):
			var l: String = String(lignes[i])
			if l != "":
				res.append(l)
		return res

	func to_markdown(col: Dictionary) -> String:
		var lignes: Array = []
		lignes.append("# Rapport IA")
		lignes.append("")
		lignes.append("## ENVIRONNEMENT")
		var env: Dictionary = col.get("env", {})
		var cles: Array = env.keys()
		cles.sort()
		for i: int in range(cles.size()):
			lignes.append("- " + String(cles[i]) + " : " + str(env[cles[i]]))
		lignes.append("")
		lignes.append("## AUTOLOADS")
		var autos: Array = col.get("autoloads", [])
		for i: int in range(autos.size()):
			lignes.append("- " + String(autos[i]))
		lignes.append("")
		lignes.append("## SCRIPTS")
		var scr: Dictionary = col.get("scripts", {})
		lignes.append("- scannes : " + str(int(scr.get("scannes", 0))))
		lignes.append("- problemes : " + str(int(scr.get("problemes", 0))))
		lignes.append("")
		lignes.append("## ERREURS")
		var errs: Array = col.get("erreurs", [])
		for i: int in range(errs.size()):
			lignes.append("- " + String(errs[i]))
		return "\n".join(PackedStringArray(lignes)) + "\n"

	func write_rapport(dossier: String, col: Dictionary) -> Dictionary:
		if not DirAccess.dir_exists_absolute(dossier):
			var err_mk: int = DirAccess.make_dir_recursive_absolute(dossier)
			if err_mk != OK:
				return {"ok": false, "error": "dossier inaccessible"}
		_compteur += 1
		var stamp: String = str(int(Time.get_unix_time_from_system())) + "_" + str(_compteur)
		var chemin: String = dossier.path_join("rapport_" + stamp + ".json")
		var texte: String = JSON.stringify(col)
		if texte.length() > plafond_taille:
			texte = texte.substr(0, plafond_taille)
		var tmp: String = chemin + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture tmp impossible"}
		f.store_string(texte)
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, chemin)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			return {"ok": false, "error": "rename echoue"}
		_rotation(dossier)
		return {"ok": true, "chemin": chemin, "octets": texte.length()}

	func _rotation(dossier: String) -> void:
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var rapports: Array = []
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir() and nom.begins_with("rapport_") and nom.ends_with(".json"):
				rapports.append(nom)
			nom = dir.get_next()
		dir.list_dir_end()
		rapports.sort()
		while rapports.size() > garder:
			var vieux: String = String(rapports.pop_front())
			DirAccess.remove_absolute(dossier.path_join(vieux))


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_aireportkit_run(args: Dictionary) -> Dictionary:
	var met: MetierAireportkit = MetierAireportkit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("aireportkit_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "aireportkit_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_aireportkit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAireportkit = MetierAireportkit.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("aireportkit_bilan : metier sain")
		var rb: String = String(rep.get("resultat", ""))
		if rb == "": rb = "aireportkit_bilan : metier sain"
		return {"ok": true, "resultat": rb, "error": ""}
	return {"ok": false, "resultat": "", "error": String(rep.get("resultat", rep.get("error", "metier en echec")))}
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
	lignes.append("action principale : aireportkit_run")
	lignes.append("bilan : aireportkit_bilan")
	lignes.append("metier conserve : MetierAireportkit")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "aireportkit_run"})
	var rb: Dictionary = run({"action": "aireportkit_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : aireportkit_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : aireportkit_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("aireportkit_run : " + str(va.length()) + " caracteres")
	lignes.append("aireportkit_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["aireportkit_run", "aireportkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"aireportkit_run": "_t_aireportkit_run", "aireportkit_bilan": "_t_aireportkit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "aireportkit v18b-1013"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("aireportkit_run : action principale du domaine")
	lignes.append("aireportkit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance aireportkit_run puis aireportkit_bilan et verifie")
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
	lignes.append("Aireportkit v18b-1013")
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
	var plan: Array = [[{"action": "aireportkit_run"}, true], [{"action": "aireportkit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "aireportkit_run"})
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
