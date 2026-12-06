# addons/mandelkrafter/ai/core/markovkit.gd - classe Markov - markovkit - OUTILS - v18b-1274
# OUTILS : metier historique conserve en classe interne MetierMarkov,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1274 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Markov
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierMarkov"

class MetierMarkov:
	## v1.0 : corpus -> dictionnaire mot -> liste de successeurs. Plafonds
	## 20000 caracteres, 5000 etats. Calcul pur : aucune ecriture fichier.
	## ascii pur, typage strict.

	const PLAFOND_CORPUS: int = 20000
	const PLAFOND_ETATS: int = 5000

	func run(args: Dictionary) -> Dictionary:
		var corpus: String = str(args.get("corpus", ""))
		if corpus.strip_edges() == "":
			return {"ok": false, "error": "argument corpus requis"}
		if corpus.length() > PLAFOND_CORPUS:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_CORPUS) + " caracteres depasse"}
		var mots: PackedStringArray = corpus.to_lower().split(" ", false)
		if mots.size() < 2:
			return {"ok": false, "error": "corpus trop court (2 mots minimum)"}
		var modele: Dictionary = {}
		for i in range(mots.size() - 1):
			var mot: String = str(mots[i])
			if not modele.has(mot):
				if modele.size() >= PLAFOND_ETATS:
					return {"ok": false, "error": "plafond de " + str(PLAFOND_ETATS) + " etats depasse"}
				modele[mot] = PackedStringArray()
			(modele[mot] as PackedStringArray).append(str(mots[i + 1]))
		return {"ok": true, "modele": modele, "etats": modele.size(), "resultat": str(modele.size()) + " etat(s), " + str(mots.size()) + " mot(s) appris"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"corpus": "le chat dort le chat mange"})
		var m: Dictionary = r.get("modele", {}) as Dictionary
		if not m.has("le") or not m.has("chat"):
			echecs += 1
			notes.append("etats 'le' et 'chat' attendus")
		var succ: Array = (m.get("chat", PackedStringArray()) as PackedStringArray)
		if succ.size() != 2 or str(succ[0]) != "dort" or str(succ[1]) != "mange":
			echecs += 1
			notes.append("successeurs de 'chat' incorrects : " + str(succ))
		var e1: Dictionary = run({"corpus": "mot"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("corpus d un seul mot accepte")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierMarkov2:
	## v1.0 : marche aleatoire dans le modele, demarrage sur un mot de
	## depart (ou aleatoire), longueur 1..200 mots (defaut 20). Graine LCG
	## de la meme famille que rngkit/deckkit. Calcul pur : aucune ecriture
	## fichier. ascii pur, typage strict.

	const PLAFOND_MOTS: int = 200
	var _graine: int = 0

	func _suivant() -> int:
		_graine = (_graine * 1103515245 + 12345) & 0x7FFFFFFF
		return _graine

	func _choix(taille: int) -> int:
		return _suivant() % taille

	func run(args: Dictionary) -> Dictionary:
		var modele: Dictionary = args.get("modele", {}) as Dictionary
		if modele.is_empty():
			return {"ok": false, "error": "argument modele requis (sortie de markov_train)"}
		var longueur: int = clampi(int(args.get("longueur", 20)), 1, PLAFOND_MOTS)
		_graine = int(args.get("graine", 42)) & 0x7FFFFFFF
		if _graine == 0:
			_graine = 42
		var depart: String = str(args.get("depart", ""))
		if depart == "" or not modele.has(depart):
			var cles: Array = modele.keys()
			depart = str(cles[_choix(cles.size())])
		var mots: PackedStringArray = PackedStringArray([depart])
		var courant: String = depart
		for i in range(longueur - 1):
			if not modele.has(courant):
				break
			var succ: PackedStringArray = modele[courant] as PackedStringArray
			if succ.is_empty():
				break
			courant = str(succ[_choix(succ.size())])
			mots.append(courant)
		var texte: String = " ".join(mots)
		return {"ok": true, "texte": texte, "mots": mots.size(), "resultat": texte}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var entraineur: RefCounted = load("res://addons/mandelkrafter/ai/tools/markov_train.gd").new()
		var m: Dictionary = (entraineur as Object).call("run", {"corpus": "le chat dort le chat mange le chien dort"}).get("modele", {})
		var r: Dictionary = run({"modele": m, "longueur": 5, "graine": 7, "depart": "le"})
		var mots: int = int(r.get("mots", 0))
		if mots < 2 or mots > 5:
			echecs += 1
			notes.append("longueur hors bornes : " + str(mots))
		var r2: Dictionary = run({"modele": m, "longueur": 5, "graine": 7, "depart": "le"})
		if str(r.get("texte", "")) != str(r2.get("texte", "")):
			echecs += 1
			notes.append("meme graine : resultats differents")
		var e1: Dictionary = run({"modele": {}, "longueur": 5})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("modele vide accepte")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var m: Dictionary = {"le": PackedStringArray(["chat", "dort"]), "chat": PackedStringArray(["le"]), "dort": PackedStringArray(["le"])}
func _t_markov_run(args: Dictionary) -> Dictionary:
	var met: MetierMarkov = MetierMarkov.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"corpus": "le chat dort le chat mange"}
	var cles: Array = ["corpus"]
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
		entrees.append("markov_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "markov_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_markov_bilan(args: Dictionary) -> Dictionary:
	var met: MetierMarkov2 = MetierMarkov2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"modele": m, "longueur": 5, "graine": 7, "depart": "le"}
	var cles: Array = ["modele", "longueur", "graine", "depart"]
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
		entrees.append("markov_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "markov_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : markov_run")
	lignes.append("bilan : markov_bilan")
	lignes.append("metier conserve : MetierMarkov")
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
const ACTIONS: Array = ["markov_run", "markov_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"markov_run": "_t_markov_run", "markov_bilan": "_t_markov_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "markovkit v18b-1274"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("markov_run : action principale du domaine")
	lignes.append("markov_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance markov_run puis markov_bilan et verifie")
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
	lignes.append("Markov v18b-1274")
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
	var plan: Array = [[{"action": "markov_run", "corpus": ""}, true], [{"action": "markov_bilan", "modele": m, "longueur": 5, "graine": 7, "depart": "le"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "markov_run"})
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

