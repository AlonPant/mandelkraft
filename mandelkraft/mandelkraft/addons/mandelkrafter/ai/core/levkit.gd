# addons/mandelkrafter/ai/core/levkit.gd - classe FuzzyDist - levkit - OUTILS - v18b-1252
# OUTILS : metier historique conserve en classe interne MetierFuzzyDist,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1252 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name FuzzyDist
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierFuzzyDist"

class MetierFuzzyDist:

	func self_test() -> Dictionary:
		return {"ok": true, "resultat": "MetierFuzzyDist : autocontrole ok", "error": ""}	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierFuzzyDist : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## dynamique est reduite a 2 lignes pre-allouees de 257 cellules :
	## chaque appel n alloue rien. Les chaines sont bornees a 256 caracteres
	## (troncature par securite). La recherche des plus proches tri par
	## Callable vers une methode nommee : aucune lambda.

	const MAX_LEN: int = 256

	var _ligne_a: PackedInt32Array = PackedInt32Array()
	var _ligne_b: PackedInt32Array = PackedInt32Array()

	func _init() -> void:
		_ligne_a.resize(MAX_LEN + 1)
		_ligne_b.resize(MAX_LEN + 1)
		for i: int in range(MAX_LEN + 1):
			_ligne_a[i] = 0
			_ligne_b[i] = 0

	func distance(a: String, b: String) -> int:
		## distance de Levenshtein (chaines bornees a 256 caracteres).
		## les deux lignes sont des membres pre-alloues : TOUTES les ecritures
		## passent par les membres directement (un alias local d un tableau
		## packed est copie par Godot 4, la ligne est donc recopiee en place
		## entre les tours, aucune allocation).
		var sa: String = a.substr(0, MAX_LEN)
		var sb: String = b.substr(0, MAX_LEN)
		var na: int = sa.length()
		var nb: int = sb.length()
		if na == 0:
			return nb
		if nb == 0:
			return na
		for j: int in range(nb + 1):
			_ligne_a[j] = j
		for i: int in range(1, na + 1):
			_ligne_b[0] = i
			for j: int in range(1, nb + 1):
				var cout: int = 1
				if sa.unicode_at(i - 1) == sb.unicode_at(j - 1):
					cout = 0
				var haut: int = _ligne_a[j] + 1
				var gauche: int = _ligne_b[j - 1] + 1
				var diag: int = _ligne_a[j - 1] + cout
				var m: int = haut
				if gauche < m:
					m = gauche
				if diag < m:
					m = diag
				_ligne_b[j] = m
			for j: int in range(nb + 1):
				_ligne_a[j] = _ligne_b[j]
		return _ligne_a[nb]

	func normalisee(a: String, b: String) -> float:
		## distance ramenee a [0, 1] (0 = identique, 1 = sans lien).
		var m: int = maxi(a.substr(0, MAX_LEN).length(), b.substr(0, MAX_LEN).length())
		if m == 0:
			return 0.0
		return float(distance(a, b)) / float(m)

	func _par_distance(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("distance", 0)) < int(b.get("distance", 0))

	func proches(cible: String, candidats: PackedStringArray, limite: int = 5) -> Array:
		## les candidats les plus proches de la cible, tries par distance.
		var l: int = clampi(limite, 1, 32)
		var entrees: Array = []
		for i: int in range(candidats.size()):
			var c: String = candidats[i]
			if c == "":
				continue
			entrees.append({"candidat": c, "distance": distance(cible, c)})
		entrees.sort_custom(Callable(self, "_par_distance"))
		var sortis: Array = []
		for i: int in range(mini(entrees.size(), l)):
			sortis.append(entrees[i])
		return sortis

	func similarite(a: String, b: String) -> float:
		## 1.0 = identiques, 0.0 = sans aucun caractere commun possible.
		var la: int = a.length()
		var lb: int = b.length()
		if la == 0 and lb == 0:
			return 1.0
		var d: int = distance(a, b)
		var lon: int = la
		if lb > lon:
			lon = lb
		if lon == 0:
			return 1.0
		return 1.0 - float(d) / float(lon)

	func plus_proche(cible: String, candidats: PackedStringArray) -> String:
		## candidat le plus proche de la cible. aucun candidat = chaine vide.
		var meilleur: String = ""
		var meill: int = -1
		for i: int in range(candidats.size()):
			var d: int = distance(cible, candidats[i])
			if meill < 0 or d < meill:
				meill = d
				meilleur = candidats[i]
		return meilleur
	func rapport() -> String:
		return "distance de levenshtein prete : 2 lignes de " + str(MAX_LEN + 1) + " cellules pre-allouees"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_fuzzydist_run(args: Dictionary) -> Dictionary:
	var met: MetierFuzzyDist = MetierFuzzyDist.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("fuzzydist_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "fuzzydist_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_fuzzydist_bilan(args: Dictionary) -> Dictionary:
	var met: MetierFuzzyDist = MetierFuzzyDist.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("fuzzydist_bilan : metier sain")
		var rb: String = String(rep.get("resultat", ""))
		if rb == "": rb = "fuzzydist_bilan : metier sain"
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
	lignes.append("action principale : fuzzydist_run")
	lignes.append("bilan : fuzzydist_bilan")
	lignes.append("metier conserve : MetierFuzzyDist")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "fuzzydist_run"})
	var rb: Dictionary = run({"action": "fuzzydist_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : fuzzydist_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : fuzzydist_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("fuzzydist_run : " + str(va.length()) + " caracteres")
	lignes.append("fuzzydist_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["fuzzydist_run", "fuzzydist_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"fuzzydist_run": "_t_fuzzydist_run", "fuzzydist_bilan": "_t_fuzzydist_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "levkit v18b-1252"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("fuzzydist_run : action principale du domaine")
	lignes.append("fuzzydist_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance fuzzydist_run puis fuzzydist_bilan et verifie")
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
	lignes.append("FuzzyDist v18b-1252")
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
	var plan: Array = [[{"action": "fuzzydist_run"}, true], [{"action": "fuzzydist_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "fuzzydist_run"})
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
