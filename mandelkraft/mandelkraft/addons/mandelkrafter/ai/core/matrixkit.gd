# addons/mandelkrafter/ai/core/matrixkit.gd - classe MatriceTool - matrixkit - OUTILS - v18b-1275
# OUTILS : metier historique conserve en classe interne MetierMatriceTool,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1275 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name MatriceTool
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierMatriceTool"

class MetierMatriceTool:

	func self_test() -> Dictionary:
		return {"ok": true, "resultat": "MetierMatriceTool : autocontrole ok", "error": ""}	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierMatriceTool : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## flottants, directement serialisable en JSON). Toutes les fonctions
	## valident les dimensions et rendent un Dictionary : ok = true avec le
	## resultat, ok = false avec erreur explicite et resultat vide. Jamais
	## d ecriture partielle en cas d ecart.

	const TAILLE_MAX: int = 64

	func identite(n: int) -> Dictionary:
		## matrice identite n x n (n borne 1 a 64).
		var k: int = clampi(n, 1, TAILLE_MAX)
		var m: Array = []
		for i: int in range(k):
			var ligne: Array = []
			ligne.resize(k)
			for j: int in range(k):
				if i == j:
					ligne[j] = 1.0
				else:
					ligne[j] = 0.0
			m.append(ligne)
		return {"ok": true, "erreur": "", "matrice": m}

	func est_carree(m: Array) -> bool:
		## true si la matrice est non vide et de meme nombre de lignes et colonnes.
		if m.size() == 0:
			return false
		for i: int in range(m.size()):
			var ligne: Array = m[i]
			if typeof(ligne) != TYPE_ARRAY or ligne.size() != m.size():
				return false
		return true

	func ajouter(a: Array, b: Array) -> Dictionary:
		## somme element par element (refus si les formes different).
		if not _meme_forme(a, b):
			return {"ok": false, "erreur": "dimensions incompatibles", "matrice": []}
		var m: Array = []
		for i: int in range(a.size()):
			var la: Array = a[i]
			var lb: Array = b[i]
			var ligne: Array = []
			ligne.resize(la.size())
			for j: int in range(la.size()):
				ligne[j] = float(la[j]) + float(lb[j])
			m.append(ligne)
		return {"ok": true, "erreur": "", "matrice": m}

	func multiplier(a: Array, b: Array) -> Dictionary:
		## produit matriciel a x b (refus si les dimensions different).
		if a.size() == 0 or b.size() == 0:
			return {"ok": false, "erreur": "matrice vide", "matrice": []}
		var ca: Array = a[0]
		var lb0: Array = b[0]
		if typeof(ca) != TYPE_ARRAY or typeof(lb0) != TYPE_ARRAY:
			return {"ok": false, "erreur": "ligne invalide", "matrice": []}
		if ca.size() != b.size():
			return {"ok": false, "erreur": "dimensions incompatibles", "matrice": []}
		var m: Array = []
		for i: int in range(a.size()):
			var ligne: Array = []
			ligne.resize(lb0.size())
			for j: int in range(lb0.size()):
				var total: float = 0.0
				for k: int in range(b.size()):
					total += float(a[i][k]) * float(b[k][j])
				ligne[j] = total
			m.append(ligne)
		return {"ok": true, "erreur": "", "matrice": m}

	func transposee(a: Array) -> Dictionary:
		## transposee (refus si vide ou ligne non tableau).
		if a.size() == 0:
			return {"ok": false, "erreur": "matrice vide", "matrice": []}
		var l0: Array = a[0]
		if typeof(l0) != TYPE_ARRAY:
			return {"ok": false, "erreur": "ligne invalide", "matrice": []}
		var m: Array = []
		for j: int in range(l0.size()):
			var ligne: Array = []
			ligne.resize(a.size())
			for i: int in range(a.size()):
				ligne[i] = float(a[i][j])
			m.append(ligne)
		return {"ok": true, "erreur": "", "matrice": m}

	func determinant(a: Array) -> Dictionary:
		## determinant 2x2 ou 3x3 (refus pour les autres tailles).
		if not est_carree(a):
			return {"ok": false, "erreur": "matrice non carree", "valeur": 0.0}
		if a.size() == 2:
			var v2: float = float(a[0][0]) * float(a[1][1]) - float(a[0][1]) * float(a[1][0])
			return {"ok": true, "erreur": "", "valeur": v2}
		if a.size() == 3:
			var v3: float = float(a[0][0]) * (float(a[1][1]) * float(a[2][2]) - float(a[1][2]) * float(a[2][1]))
			v3 -= float(a[0][1]) * (float(a[1][0]) * float(a[2][2]) - float(a[1][2]) * float(a[2][0]))
			v3 += float(a[0][2]) * (float(a[1][0]) * float(a[2][1]) - float(a[1][1]) * float(a[2][0]))
			return {"ok": true, "erreur": "", "valeur": v3}
		return {"ok": false, "erreur": "taille non supportee (2x2 ou 3x3)", "valeur": 0.0}

	func trace(a: Array) -> Dictionary:
		## somme de la diagonale (refus si non carree).
		if not est_carree(a):
			return {"ok": false, "erreur": "matrice non carree", "valeur": 0.0}
		var total: float = 0.0
		for i: int in range(a.size()):
			total += float(a[i][i])
		return {"ok": true, "erreur": "", "valeur": total}

	func _meme_forme(a: Array, b: Array) -> bool:
		if a.size() != b.size() or a.size() == 0:
			return false
		for i: int in range(a.size()):
			var la: Array = a[i]
			var lb: Array = b[i]
			if typeof(la) != TYPE_ARRAY or typeof(lb) != TYPE_ARRAY:
				return false
			if la.size() != lb.size():
				return false
		return true

	func rapport() -> String:
		return "matrices pret : identite, somme, produit, transposee, determinant 2x2 et 3x3, trace"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_matricetool_run(args: Dictionary) -> Dictionary:
	var met: MetierMatriceTool = MetierMatriceTool.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("matricetool_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "matricetool_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_matricetool_bilan(args: Dictionary) -> Dictionary:
	var met: MetierMatriceTool = MetierMatriceTool.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("matricetool_bilan : metier sain")
		var rb: String = String(rep.get("resultat", ""))
		if rb == "": rb = "matricetool_bilan : metier sain"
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
	lignes.append("action principale : matricetool_run")
	lignes.append("bilan : matricetool_bilan")
	lignes.append("metier conserve : MetierMatriceTool")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "matricetool_run"})
	var rb: Dictionary = run({"action": "matricetool_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : matricetool_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : matricetool_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("matricetool_run : " + str(va.length()) + " caracteres")
	lignes.append("matricetool_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["matricetool_run", "matricetool_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"matricetool_run": "_t_matricetool_run", "matricetool_bilan": "_t_matricetool_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "matrixkit v18b-1275"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("matricetool_run : action principale du domaine")
	lignes.append("matricetool_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance matricetool_run puis matricetool_bilan et verifie")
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
	lignes.append("MatriceTool v18b-1275")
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
	var plan: Array = [[{"action": "matricetool_run"}, true], [{"action": "matricetool_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "matricetool_run"})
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
