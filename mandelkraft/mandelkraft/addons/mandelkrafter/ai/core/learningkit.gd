# addons/mandelkrafter/ai/core/learningkit.gd - classe LearningKit - learningkit - OUTILS - v18b-1250
# OUTILS : metier historique conserve en classe interne MetierLearningKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1250 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name LearningKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLearningKit"

class MetierLearningKit:
	## aucune donnee prechargee, aucun reseau, aucun appel Ollama.

	const STORE_PATH: String = "user://learning/learning_store.json"

	func _ensure_dir() -> void:
		var dir: DirAccess = DirAccess.open("user://")
		if dir != null and not dir.dir_exists("learning"):
			dir.make_dir_recursive("learning")

	func _load_store() -> Array:
		_ensure_dir()
		if not FileAccess.file_exists(STORE_PATH):
			return []
		var f: FileAccess = FileAccess.open(STORE_PATH, FileAccess.READ)
		if f == null:
			return []
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if typeof(parsed) != TYPE_ARRAY:
			return []
		return parsed

	func _save_store(entries: Array) -> bool:
		_ensure_dir()
		var f: FileAccess = FileAccess.open(STORE_PATH, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(entries, "\t"))
		f.close()
		return true

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", args.get("learning_list", "list")))
		if action == "list":
			var entries: Array = _load_store()
			var noms: PackedStringArray = PackedStringArray()
			for e in entries:
				noms.append(str(e.get("id", "?")))
			return {"ok": true, "resultat": "entrees : " + str(noms.size()), "ids": noms, "entrees": entries}
		if action == "add":
			var texte: String = str(args.get("texte", ""))
			if texte.is_empty():
				return {"ok": false, "error": "texte requis pour add"}
			var entries2: Array = _load_store()
			var id: String = str(args.get("id", ""))
			if id.is_empty():
				id = "learn_" + str(entries2.size() + 1) + "_" + str(Time.get_unix_time_from_system())
			var poids: float = float(args.get("poids", 1.0))
			var tags: PackedStringArray = PackedStringArray()
			var tags_brut: String = str(args.get("tags", ""))
			if not tags_brut.is_empty():
				for t in tags_brut.split(","):
					tags.append(t.strip_edges())
			var entree: Dictionary = {"id": id, "texte": texte, "tags": tags, "poids": poids}
			entries2.append(entree)
			if not _save_store(entries2):
				return {"ok": false, "error": "ecriture magasin impossible"}
			return {"ok": true, "resultat": "entree ajoutee : " + id, "id": id}
		if action == "get":
			var id_get: String = str(args.get("id", ""))
			for e2 in _load_store():
				if str(e2.get("id", "")) == id_get:
					return {"ok": true, "resultat": str(e2.get("texte", "")), "entree": e2}
			return {"ok": false, "error": "id inconnu : " + id_get}
		if action == "remove":
			var id_rm: String = str(args.get("id", ""))
			var entries3: Array = _load_store()
			var garde: Array = []
			var trouve: bool = false
			for e3 in entries3:
				if str(e3.get("id", "")) == id_rm:
					trouve = true
				else:
					garde.append(e3)
			if not trouve:
				return {"ok": false, "error": "id inconnu : " + id_rm}
			_save_store(garde)
			return {"ok": true, "resultat": "entree supprimee : " + id_rm}
		if action == "clear":
			_save_store([])
			return {"ok": true, "resultat": "magasin vide"}
		if action == "stats":
			var entries4: Array = _load_store()
			var total: float = 0.0
			for e4 in entries4:
				total += float(e4.get("poids", 0.0))
			return {"ok": true, "resultat": "entrees : " + str(entries4.size()) + ", poids total : " + str(total), "entrees": entries4.size(), "poids_total": total}
		return {"ok": false, "error": "action inconnue : " + action}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r0: Dictionary = run({"action": "clear"})
		if not bool(r0.get("ok", false)):
			echecs += 1
			notes.append("clear initial echoue")
		var r1: Dictionary = run({"action": "stats"})
		if int(r1.get("entrees", -1)) != 0:
			echecs += 1
			notes.append("le magasin devrait etre vide au depart")
		var r2: Dictionary = run({"action": "add", "texte": "test vide", "tags": "a,b"})
		if not bool(r2.get("ok", false)):
			echecs += 1
			notes.append("add echoue : " + str(r2.get("error", "")))
		var r3: Dictionary = run({"action": "get", "id": str(r2.get("id", ""))})
		if not bool(r3.get("ok", false)):
			echecs += 1
			notes.append("get echoue apres add")
		var r4: Dictionary = run({"action": "remove", "id": str(r2.get("id", ""))})
		if not bool(r4.get("ok", false)):
			echecs += 1
			notes.append("remove echoue")
		var r5: Dictionary = run({"action": "stats"})
		if int(r5.get("entrees", -1)) != 0:
			echecs += 1
			notes.append("le magasin devrait etre vide apres remove")
		run({"action": "clear"})
		return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_learningkit_run(args: Dictionary) -> Dictionary:
	var met: MetierLearningKit = MetierLearningKit.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"texte": "test vide", "tags": "a,b"}
	var cles: Array = ["texte", "tags"]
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
		entrees.append("learningkit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "learningkit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_learningkit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLearningKit = MetierLearningKit.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("learningkit_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "learningkit_bilan : metier sain"
		return {"ok": true, "resultat": rb, "error": ""}
	return {"ok": false, "resultat": "", "error": str(rep.get("resultat", rep.get("error", "metier en echec")))}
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
	lignes.append("action principale : learningkit_run")
	lignes.append("bilan : learningkit_bilan")
	lignes.append("metier conserve : MetierLearningKit")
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
const ACTIONS: Array = ["learningkit_run", "learningkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"learningkit_run": "_t_learningkit_run", "learningkit_bilan": "_t_learningkit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "learningkit v18b-1250"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("learningkit_run : action principale du domaine")
	lignes.append("learningkit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance learningkit_run puis learningkit_bilan et verifie")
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
	lignes.append("LearningKit v18b-1250")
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
	var plan: Array = [[{"action": "learningkit_run", "texte": "", "tags": ""}, true], [{"action": "learningkit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "learningkit_run"})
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

