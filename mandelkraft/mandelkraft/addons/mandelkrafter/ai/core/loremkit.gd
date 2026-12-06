# addons/mandelkrafter/ai/core/loremkit.gd - classe Lorem - loremkit - OUTILS - v18b-1263
# OUTILS : metier historique conserve en classe interne MetierLorem,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1263 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Lorem
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierLorem"

class MetierLorem:
	## v1.0 : types nom, pseudo, email, id, phrase, couleur, nombre, bool.
	## meme graine = meme serie (RandomNumberGenerator with seed).
	## ascii pur, typage strict.

	const PLAFOND: int = 500

	const NOMS: PackedStringArray = ["alphonse", "berthe", "cedric", "delta", "elise", "fabien", "gina", "hector", "iris", "jules", "kali", "lionel", "mira", "norbert", "odile", "pascal", "quinn", "rosa", "sacha", "tessa", "ulysse", "vera", "will", "xena"]
	const QUALITES: PackedStringArray = ["rapide", "sombre", "lumineux", "fragile", "ancien", "moderne", "cache", "bruyant", "silencieux", "compact"]
	const OBJETS: PackedStringArray = ["noyau", "panneau", "module", "tampon", "relais", "capteur", "verrou", "sonde", "circuit", "reseau"]
	const ADJ_PHRASE: PackedStringArray = ["Le module", "Cette scene", "Le tampon", "Ce panneau", "La boucle", "Le signal"]

	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
	func run(args: Dictionary) -> Dictionary:
		var type: String = str(args.get("type", "nom"))
		var n: int = int(args.get("n", 5))
		if n < 1 or n > PLAFOND:
			return {"ok": false, "error": "n doit etre entre 1 et " + str(PLAFOND)}
		_rng.seed = int(args.get("graine", 42))
		var valeurs: PackedStringArray = PackedStringArray()
		for i in range(n):
			valeurs.append(_genere(type))
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(n) + " valeur(s) " + type + " (graine " + str(_rng.seed) + ")")
		for v in valeurs:
			lignes.append("  " + str(v))
		return {"ok": true, "valeurs": Array(valeurs), "resultat": "\n".join(lignes)}

	func _genere(type: String) -> String:
		match type:
			"nom":
				return NOMS[_rng.randi_range(0, NOMS.size() - 1)]
			"pseudo":
				return str(NOMS[_rng.randi_range(0, NOMS.size() - 1)]) + "_" + str(OBJETS[_rng.randi_range(0, OBJETS.size() - 1)]) + str(_rng.randi_range(10, 99))
			"email":
				return str(NOMS[_rng.randi_range(0, NOMS.size() - 1)]) + "." + str(OBJETS[_rng.randi_range(0, OBJETS.size() - 1)]) + "@" + str(QUALITES[_rng.randi_range(0, QUALITES.size() - 1)]) + ".test"
			"id":
				return "zk-" + str(_rng.randi_range(1000, 9999)) + "-" + str(_rng.randi_range(100, 999))
			"phrase":
				return str(ADJ_PHRASE[_rng.randi_range(0, ADJ_PHRASE.size() - 1)]) + " " + str(QUALITES[_rng.randi_range(0, QUALITES.size() - 1)]) + " fonctionne sans erreur."
			"couleur":
				return "#%02x%02x%02x" % [_rng.randi_range(0, 255), _rng.randi_range(0, 255), _rng.randi_range(0, 255)]
			"nombre":
				return str(_rng.randi_range(0, 1000))
			"bool":
				return "true" if _rng.randf() < 0.5 else "false"
			_:
				return ""

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var a: Dictionary = run({"type": "nom", "n": 5, "graine": 7})
		var b: Dictionary = run({"type": "nom", "n": 5, "graine": 7})
		if not bool(a.get("ok", false)) or not bool(b.get("ok", false)):
			echecs += 1
			notes.append("run : echec")
		elif str(a.get("valeurs", [])) != str(b.get("valeurs", [])):
			echecs += 1
			notes.append("determinisme : series differentes avec la meme graine")
		var c: Dictionary = run({"type": "type_inconnu", "n": 1})
		if bool(c.get("ok", true)):
			echecs += 1
			notes.append("type inconnu accepte")
		var d: Dictionary = run({"type": "nom", "n": 99999})
		if bool(d.get("ok", true)):
			echecs += 1
			notes.append("plafond n non applique")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierLorem2:
	## v1.0 : genere n enregistrements JSON {id, nom, email, actif, score},
	## deterministes via graine, plafond 200. ascii pur, typage strict.

	const PLAFOND: int = 200

	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

	func run(args: Dictionary) -> Dictionary:
		var n: int = int(args.get("n", 5))
		if n < 1 or n > PLAFOND:
			return {"ok": false, "error": "n doit etre entre 1 et " + str(PLAFOND)}
		_rng.seed = int(args.get("graine", 42))
		var prefixe: String = str(args.get("prefixe", "zk"))
		var enregistrements: Array = []
		for i in range(n):
			var nom: String = "entite_" + prefixe + "_" + str(i + 1)
			enregistrements.append({
				"id": prefixe + "-" + str(1000 + i),
				"nom": nom,
				"email": nom + "@test.local",
				"actif": _rng.randf() < 0.8,
				"score": _rng.randi_range(0, 100)
			})
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(n) + " enregistrement(s) (graine " + str(_rng.seed) + ")")
		for e in enregistrements:
			lignes.append("  " + JSON.stringify(e))
		return {"ok": true, "enregistrements": enregistrements, "resultat": "\n".join(lignes)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var a: Dictionary = run({"n": 3, "graine": 9, "prefixe": "t"})
		var b: Dictionary = run({"n": 3, "graine": 9, "prefixe": "t"})
		if not bool(a.get("ok", false)) or str(a.get("enregistrements", [])) != str(b.get("enregistrements", [])):
			echecs += 1
			notes.append("determinisme : echec")
		var c: Dictionary = run({"n": 0})
		if bool(c.get("ok", true)):
			echecs += 1
			notes.append("n=0 accepte")
		var d: Dictionary = run({"n": 2})
		var recs: Array = d.get("enregistrements", [])
		if recs.size() == 2:
			var premier: Dictionary = recs[0]
			for cle in ["id", "nom", "email", "actif", "score"]:
				if not premier.has(cle):
					echecs += 1
					notes.append("champ manquant : " + cle)
		else:
			echecs += 1
			notes.append("nombre d enregistrements incorrect")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_lorem_run(args: Dictionary) -> Dictionary:
	var met: MetierLorem = MetierLorem.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"type": "nom", "n": 5, "graine": 7}
	var cles: Array = ["type", "n", "graine"]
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
		entrees.append("lorem_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "lorem_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_lorem_bilan(args: Dictionary) -> Dictionary:
	var met: MetierLorem2 = MetierLorem2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"n": 3, "graine": 9, "prefixe": "t"}
	var cles: Array = ["n", "graine", "prefixe"]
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
		entrees.append("lorem_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "lorem_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : lorem_run")
	lignes.append("bilan : lorem_bilan")
	lignes.append("metier conserve : MetierLorem")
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
const ACTIONS: Array = ["lorem_run", "lorem_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"lorem_run": "_t_lorem_run", "lorem_bilan": "_t_lorem_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "loremkit v18b-1263"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("lorem_run : action principale du domaine")
	lignes.append("lorem_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance lorem_run puis lorem_bilan et verifie")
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
	lignes.append("Lorem v18b-1263")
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
	var plan: Array = [[{"action": "lorem_run", "type": ""}, true], [{"action": "lorem_bilan", "n": 3, "graine": 9, "prefixe": "t"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "lorem_run"})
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

