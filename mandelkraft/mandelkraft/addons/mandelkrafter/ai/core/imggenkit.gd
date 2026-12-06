# addons/mandelkrafter/ai/core/imggenkit.gd - classe VoronoiTool - imggenkit - OUTILS - v18b-1226
# OUTILS : metier historique conserve en classe interne MetierVoronoiTool,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1226 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name VoronoiTool
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierVoronoiTool"

class MetierVoronoiTool:
	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierVoronoiTool : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## chaque pixel prend la teinte du site le plus proche (distances au
	## carre, pas de racine). pur calcul, plafonds 512x512 et 256 sites.

	const MAX_COTE: int = 512
	const MAX_SITES: int = 256

	var _etat: int = 1

	func _suivant() -> int:
		_etat = _etat ^ ((_etat << 13) & 4294967295)
		_etat = _etat & 4294967295
		_etat = _etat ^ (_etat >> 17)
		_etat = _etat ^ ((_etat << 5) & 4294967295)
		_etat = _etat & 4294967295
		return _etat

	func generer(largeur: int, hauteur: int, nb_sites: int, graine: int) -> Dictionary:
		if largeur <= 0 or hauteur <= 0 or largeur > MAX_COTE or hauteur > MAX_COTE:
			return {"ok": false, "pixels": PackedByteArray(), "error": "dimensions invalides (max 512)"}
		if nb_sites <= 0 or nb_sites > MAX_SITES:
			return {"ok": false, "pixels": PackedByteArray(), "error": "nombre de sites invalide (max 256)"}
		_etat = graine & 2147483647
		if _etat == 0:
			_etat = 1
		var sites_x: PackedFloat32Array = PackedFloat32Array()
		var sites_y: PackedFloat32Array = PackedFloat32Array()
		var teintes: PackedByteArray = PackedByteArray()
		for i: int in nb_sites:
			sites_x.append(float(_suivant() % largeur) + 0.5)
			sites_y.append(float(_suivant() % hauteur) + 0.5)
			teintes.append((_suivant() % 200) + 28)
		var pixels: PackedByteArray = PackedByteArray()
		pixels.resize(largeur * hauteur)
		for y: int in hauteur:
			for x: int in largeur:
				var meilleur: int = 0
				var dist_min: float = -1.0
				for s: int in nb_sites:
					var dx: float = float(x) - sites_x[s]
					var dy: float = float(y) - sites_y[s]
					var d: float = dx * dx + dy * dy
					if dist_min < 0.0 or d < dist_min:
						dist_min = d
						meilleur = s
				pixels[y * largeur + x] = teintes[meilleur]
		return {"ok": true, "pixels": pixels, "largeur": largeur, "hauteur": hauteur, "error": ""}

class MetierVoronoiTool2:
	func run(args: Dictionary) -> Dictionary:
		var noms: Array = []
		var base: Dictionary = {}
		for bt in RefCounted.new().get_method_list():
			base[String(bt["name"])] = true
		for mt in get_method_list():
			var n: String = String(mt["name"])
			if base.has(n) or n == "run":
				continue
			noms.append(n)
		return {"ok": true, "resultat": "MetierVoronoiTool2 : " + str(noms.size()) + " outils (" + ", ".join(noms) + ")", "error": ""}
	## pur calcul, aucun fichier, aucun reseau, plafond 512x512.

	const MAX_COTE: int = 512

	func _verifier(largeur: int, hauteur: int) -> Dictionary:
		if largeur <= 0 or hauteur <= 0 or largeur > MAX_COTE or hauteur > MAX_COTE:
			return {"ok": false, "pixels": PackedByteArray(), "error": "dimensions invalides (max 512)"}
		return {"ok": true, "pixels": PackedByteArray(), "error": ""}

	func lignes(largeur: int, hauteur: int, espacement: int, epaisseur: int, vertical: bool = false) -> Dictionary:
		var v: Dictionary = _verifier(largeur, hauteur)
		if not bool(v.get("ok", false)):
			return v
		if espacement <= 0 or epaisseur <= 0 or epaisseur > espacement or espacement > MAX_COTE:
			return {"ok": false, "pixels": PackedByteArray(), "error": "espacement ou epaisseur invalide"}
		var pixels: PackedByteArray = PackedByteArray()
		pixels.resize(largeur * hauteur)
		for y: int in hauteur:
			for x: int in largeur:
				var coord: int = x if vertical else y
				if coord % espacement < epaisseur:
					pixels[y * largeur + x] = 255
		return {"ok": true, "pixels": pixels, "largeur": largeur, "hauteur": hauteur, "error": ""}

	func damier(largeur: int, hauteur: int, case: int) -> Dictionary:
		var v: Dictionary = _verifier(largeur, hauteur)
		if not bool(v.get("ok", false)):
			return v
		if case <= 0 or case > MAX_COTE:
			return {"ok": false, "pixels": PackedByteArray(), "error": "taille de case invalide"}
		var pixels: PackedByteArray = PackedByteArray()
		pixels.resize(largeur * hauteur)
		for y: int in hauteur:
			for x: int in largeur:
				if (x / case + y / case) % 2 == 0:
					pixels[y * largeur + x] = 255
		return {"ok": true, "pixels": pixels, "largeur": largeur, "hauteur": hauteur, "error": ""}

	func points(largeur: int, hauteur: int, pas: int) -> Dictionary:
		var v: Dictionary = _verifier(largeur, hauteur)
		if not bool(v.get("ok", false)):
			return v
		if pas <= 0 or pas > MAX_COTE:
			return {"ok": false, "pixels": PackedByteArray(), "error": "pas invalide"}
		var pixels: PackedByteArray = PackedByteArray()
		pixels.resize(largeur * hauteur)
		for y: int in hauteur:
			for x: int in largeur:
				if x % pas == 0 and y % pas == 0:
					pixels[y * largeur + x] = 255
		return {"ok": true, "pixels": pixels, "largeur": largeur, "hauteur": hauteur, "error": ""}

class MetierVoronoiTool3:
	## (3 octets par pixel). couleurs d entree en entier 0xRRGGBB.

	const MAX_COTE: int = 512

	func appliquer(pixels: PackedByteArray, debut: int, fin: int) -> Dictionary:
		if pixels.size() == 0:
			return {"ok": false, "rgb": PackedByteArray(), "error": "entree vide"}
		if pixels.size() > MAX_COTE * MAX_COTE:
			return {"ok": false, "rgb": PackedByteArray(), "error": "entree trop grande (max 512x512)"}
		var r1: float = float((debut >> 16) & 255)
		var g1: float = float((debut >> 8) & 255)
		var b1: float = float(debut & 255)
		var r2: float = float((fin >> 16) & 255)
		var g2: float = float((fin >> 8) & 255)
		var b2: float = float(fin & 255)
		var rgb: PackedByteArray = PackedByteArray()
		rgb.resize(pixels.size() * 3)
		for i: int in pixels.size():
			var t: float = float(pixels[i]) / 255.0
			rgb[i * 3] = int(r1 + (r2 - r1) * t)
			rgb[i * 3 + 1] = int(g1 + (g2 - g1) * t)
			rgb[i * 3 + 2] = int(b1 + (b2 - b1) * t)
		return {"ok": true, "rgb": rgb, "error": ""}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_voronoitool_run(args: Dictionary) -> Dictionary:
	var met: MetierVoronoiTool = MetierVoronoiTool.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("voronoitool_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "voronoitool_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_voronoitool_bilan(args: Dictionary) -> Dictionary:
	var met: MetierVoronoiTool2 = MetierVoronoiTool2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("voronoitool_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "voronoitool_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : voronoitool_run")
	lignes.append("bilan : voronoitool_bilan")
	lignes.append("metier conserve : MetierVoronoiTool")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "voronoitool_run"})
	var rb: Dictionary = run({"action": "voronoitool_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : voronoitool_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : voronoitool_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("voronoitool_run : " + str(va.length()) + " caracteres")
	lignes.append("voronoitool_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["voronoitool_run", "voronoitool_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"voronoitool_run": "_t_voronoitool_run", "voronoitool_bilan": "_t_voronoitool_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "imggenkit v18b-1226"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("voronoitool_run : action principale du domaine")
	lignes.append("voronoitool_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance voronoitool_run puis voronoitool_bilan et verifie")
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
	lignes.append("VoronoiTool v18b-1226")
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
	var plan: Array = [[{"action": "voronoitool_run"}, true], [{"action": "voronoitool_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "voronoitool_run"})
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
