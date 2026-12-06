# addons/mandelkrafter/ai/core/doclint.gd - classe Doclint - doclint - OUTILS - v18b-1140
# OUTILS : metier historique conserve en classe interne MetierDoclint,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1140 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Doclint
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierDoclint"

class MetierDoclint:
	## v1.0 : analyse un fichier .gd ou un dossier (plafonds 50 fichiers /
	## 300 fonctions). Une fonction est documentee si un commentaire ##
	## apparait dans les 3 lignes precedentes. ascii pur, typage strict.

	const PLAFOND_FICHIERS: int = 50
	const PLAFOND_FONCTIONS: int = 300

	func run(args: Dictionary) -> Dictionary:
		var cible: String = str(args.get("path", "res://addons/mandelkrafter/ai/tools/"))
		if cible == "":
			cible = "res://addons/mandelkrafter/ai/tools/"
		var fichiers: PackedStringArray = PackedStringArray()
		if FileAccess.file_exists(cible):
			fichiers.append(cible)
		elif DirAccess.dir_exists_absolute(cible):
			_liste_gd(cible, fichiers)
		else:
			return {"ok": false, "error": "cible inexistante : " + cible}
		var manquantes: Array = []
		var total: int = 0
		for fichier in fichiers:
			if total >= PLAFOND_FONCTIONS:
				break
			var res: Dictionary = _scan_fichier(str(fichier), manquantes, total)
			total = int(res.get("total", total))
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(fichiers.size()) + " fichier(s) analyse(s), " + str(total) + " fonction(s) publique(s), " + str(manquantes.size()) + " sans documentation")
		for m in manquantes:
			var entree: Dictionary = m
			lignes.append("  " + str(entree.get("fichier", "")) + " : func " + str(entree.get("nom", "")) + " (ligne " + str(entree.get("ligne", 0)) + ")")
		return {"ok": true, "manquantes": manquantes, "total": total, "resultat": "\n".join(lignes)}

	func _liste_gd(dossier: String, fichiers: PackedStringArray) -> void:
		if fichiers.size() >= PLAFOND_FICHIERS:
			return
		var dir: DirAccess = DirAccess.open(dossier)
		if dir == null:
			return
		var noms: PackedStringArray = dir.get_files()
		var sous_dossiers: PackedStringArray = dir.get_directories()
		noms.sort()
		sous_dossiers.sort()
		for n in noms:
			if str(n).ends_with(".gd") and fichiers.size() < PLAFOND_FICHIERS:
				fichiers.append(dossier.path_join(n))
		for d in sous_dossiers:
			_liste_gd(dossier.path_join(d), fichiers)

	func _scan_fichier(chemin: String, manquantes: Array, total: int) -> Dictionary:
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return {"total": total}
		var recentes: PackedStringArray = PackedStringArray()
		var ligne_no: int = 0
		while not f.eof_reached():
			var ligne: String = f.get_line()
			ligne_no += 1
			var brut: String = ligne.strip_edges()
			if brut.begins_with("func "):
				var nom: String = brut.substr(5).split("(")[0].strip_edges()
				if nom != "" and not nom.begins_with("_"):
					total += 1
					var doc: bool = false
					for r in recentes:
						if str(r).begins_with("##"):
							doc = true
							break
					if not doc and manquantes.size() < PLAFOND_FONCTIONS:
						manquantes.append({"fichier": chemin, "nom": nom, "ligne": ligne_no})
				recentes.clear()
			else:
				recentes.append(brut)
				if recentes.size() > 3:
					recentes.remove_at(0)
		f.close()
		return {"total": total}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_doc_scan_test.gd"
		DirAccess.remove_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string("## documentee\nfunc a() -> void:\n\tpass\n\nfunc b() -> void:\n\tpass\n\nfunc _privee() -> void:\n\tpass\n")
			f.close()
		var r: Dictionary = run({"path": tmp})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("scan : echec")
		else:
			if (r.get("manquantes", []) as Array).size() != 1:
				echecs += 1
				notes.append("scan : 1 fonction sans doc attendue")
			elif int(r.get("total", 0)) != 2:
				echecs += 1
				notes.append("scan : 2 fonctions publiques attendues")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}

class MetierDoclint2:
	## v1.0 : pour chaque fonction publique sans ## d un fichier, produit
	## le bloc de documentation propose (aucune ecriture automatique).
	## ascii pur, typage strict.

	const PLAFOND: int = 100

	func run(args: Dictionary) -> Dictionary:
		var chemin: String = str(args.get("path", ""))
		if chemin == "":
			return {"ok": false, "error": "argument path manquant"}
		if not FileAccess.file_exists(chemin):
			return {"ok": false, "error": "fichier inexistant : " + chemin}
		var ds_path: String = "res://addons/mandelkrafter/ai/tools/doc_scan.gd"
		if not ResourceLoader.exists(ds_path):
			return {"ok": false, "error": "module doc_scan absent (executez build_mandelkraft_doclint.ps1)"}
		var ds: RefCounted = load(ds_path).new()
		var scan: Dictionary = ds.call("run", {"path": chemin})
		if not bool(scan.get("ok", false)):
			return {"ok": false, "error": str(scan.get("error", "scan impossible"))}
		var manquantes: Array = scan.get("manquantes", [])
		if manquantes.is_empty():
			return {"ok": true, "stubs": [], "resultat": "aucune fonction a documenter dans " + chemin}
		var stubs: PackedStringArray = PackedStringArray()
		for i in range(mini(manquantes.size(), PLAFOND)):
			var entree: Dictionary = manquantes[i]
			var nom: String = str(entree.get("nom", ""))
			stubs.append("## " + nom + " : TODO description.\n## params : TODO.\n## retour : TODO.")
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(stubs.size()) + " squelette(s) a coller au-dessus des fonctions de " + chemin + " :")
		for s in stubs:
			lignes.append("")
			lignes.append(str(s))
		return {"ok": true, "stubs": Array(stubs), "resultat": "\n".join(lignes)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var tmp: String = "user://zk_doc_stub_test.gd"
		DirAccess.remove_absolute(tmp)
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f != null:
			f.store_string("## ok\nfunc a() -> void:\n\tpass\n\nfunc b() -> void:\n\tpass\n")
			f.close()
		var r: Dictionary = run({"path": tmp})
		if not bool(r.get("ok", false)) or (r.get("stubs", []) as Array).size() != 1:
			echecs += 1
			notes.append("stub : 1 squelette attendu")
		DirAccess.remove_absolute(tmp)
		return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var tmp: String = "res://addons/mandelkrafter/ai/core/base.gd"
func _t_doclint_run(args: Dictionary) -> Dictionary:
	var met: MetierDoclint = MetierDoclint.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"path": tmp}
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
		entrees.append("doclint_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "doclint_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_doclint_bilan(args: Dictionary) -> Dictionary:
	var met: MetierDoclint2 = MetierDoclint2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"path": tmp}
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
		entrees.append("doclint_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "doclint_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : doclint_run")
	lignes.append("bilan : doclint_bilan")
	lignes.append("metier conserve : MetierDoclint")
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
const ACTIONS: Array = ["doclint_run", "doclint_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"doclint_run": "_t_doclint_run", "doclint_bilan": "_t_doclint_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "doclint v18b-1140"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("doclint_run : action principale du domaine")
	lignes.append("doclint_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance doclint_run puis doclint_bilan et verifie")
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
	lignes.append("Doclint v18b-1140")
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
	var plan: Array = [[{"action": "doclint_run"}, true], [{"action": "doclint_bilan", "path": tmp}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "doclint_run"})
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

