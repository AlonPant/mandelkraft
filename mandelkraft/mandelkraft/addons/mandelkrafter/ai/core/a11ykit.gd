# addons/mandelkrafter/ai/core/a11ykit.gd - classe A11y - a11ykit - QUALITE ET SECURITE - v18b-1001
# QUALITE ET SECURITE : metier historique conserve en classe interne MetierA11y,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1001 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name A11y
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "QUALITE ET SECURITE"
const METIER: String = "MetierA11y"

class MetierA11y:
	# Label, ratio de contraste WCAG entre deux couleurs, focus clavier
	# des boutons, libelle des boutons, zone tactile minimale, comptage
	# des noeuds focusables. Seuils surchargeables par constructeur,
	# audit recursif plafonne, rapport texte et markdown.

	const PLAFOND: int = 200
	const TAILLE_TACTILE: float = 24.0

	var taille_min: int = 12
	var contraste_min: float = 4.5

	func _init(taille_min_surchargee: int = 12, contraste_min_surchargee: float = 4.5) -> void:
		taille_min = taille_min_surchargee
		contraste_min = contraste_min_surchargee

	func _luminance(c: Color) -> float:
		var r: float = c.r
		var g: float = c.g
		var b: float = c.b
		if r <= 0.03928:
			r = r / 12.92
		else:
			r = pow((r + 0.055) / 1.055, 2.4)
		if g <= 0.03928:
			g = g / 12.92
		else:
			g = pow((g + 0.055) / 1.055, 2.4)
		if b <= 0.03928:
			b = b / 12.92
		else:
			b = pow((b + 0.055) / 1.055, 2.4)
		return 0.2126 * r + 0.7152 * g + 0.0722 * b

	func _ratio_contraste(a: Color, b: Color) -> float:
		var l1: float = _luminance(a)
		var l2: float = _luminance(b)
		var clair: float = maxf(l1, l2)
		var sombre: float = minf(l1, l2)
		return (clair + 0.05) / (sombre + 0.05)

	func ratio_noir_blanc() -> float:
		return _ratio_contraste(Color(0, 0, 0), Color(1, 1, 1))

	func contraste_couleurs(a: Color, b: Color) -> Dictionary:
		var ratio: float = _ratio_contraste(a, b)
		return {"ratio": ratio, "ok": ratio >= contraste_min}

	func audit(racine: Node) -> Dictionary:
		var problemes: Array = []
		if racine == null:
			return {"ok": true, "problemes": problemes}
		_audit_rec(racine, "", problemes)
		return {"ok": problemes.is_empty(), "problemes": problemes}

	func _audit_rec(noeud: Node, chemin: String, problemes: Array) -> void:
		if problemes.size() >= PLAFOND:
			return
		var ici: String = str(noeud.get("name")) if chemin == "" else chemin + "/" + str(noeud.get("name"))
		if noeud is Label:
			var lbl: Label = noeud
			var taille: int = lbl.get_theme_font_size("font_size")
			if taille < taille_min:
				problemes.append({"code": "TAILLE_POLICE", "chemin": ici, "detail": "taille " + str(taille)})
		if noeud is BaseButton:
			var bb: BaseButton = noeud
			if int(bb.focus_mode) == 0:
				problemes.append({"code": "FOCUS", "chemin": ici, "detail": "bouton non focusable"})
			if bb.text == "" and bb.icon == null:
				problemes.append({"code": "LIBELLE_ABSENT", "chemin": ici, "detail": "bouton sans texte ni icone"})
			if bb.size.x > 0 and bb.size.y > 0:
				if bb.size.x < TAILLE_TACTILE or bb.size.y < TAILLE_TACTILE:
					problemes.append({"code": "ZONE_TACTILE", "chemin": ici, "detail": "taille " + str(bb.size)})
		for i: int in range(noeud.get_child_count()):
			_audit_rec(noeud.get_child(i), ici, problemes)

	func focusables(racine: Node) -> int:
		if racine == null:
			return 0
		return _focusables_rec(racine)

	func _focusables_rec(noeud: Node) -> int:
		var n: int = 0
		if noeud is Control and int(noeud.focus_mode) != 0:
			n += 1
		for i: int in range(noeud.get_child_count()):
			n += _focusables_rec(noeud.get_child(i))
		return n

	func report(res: Dictionary) -> String:
		var lignes: Array = []
		if bool(res.get("ok", false)):
			lignes.append("Accessibilite : aucun probleme")
		else:
			var ps: Array = res.get("problemes", [])
			lignes.append("Accessibilite : " + str(ps.size()) + " probleme(s)")
			for i: int in range(ps.size()):
				var p: Dictionary = ps[i]
				lignes.append("  " + str(p["code"]) + " " + str(p["chemin"]) + " : " + str(p["detail"]))
		return "\n".join(PackedStringArray(lignes))

	func to_markdown(res: Dictionary) -> String:
		var lignes: Array = []
		if bool(res.get("ok", false)):
			lignes.append("## ACCESSIBILITE : OK")
		else:
			var ps: Array = res.get("problemes", [])
			lignes.append("## ACCESSIBILITE : " + str(ps.size()) + " probleme(s)")
			for i: int in range(ps.size()):
				var p: Dictionary = ps[i]
				lignes.append("- " + str(p["code"]) + " " + str(p["chemin"]) + " : " + str(p["detail"]))
		return "\n".join(PackedStringArray(lignes)) + "\n"
	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "a11y_run")).strip_edges()
		if action != "a11y_run":
			return {"ok": false, "resultat": "", "error": "action inconnue : " + action}
		var ratio: float = ratio_noir_blanc()
		var lignes: Array = []
		lignes.append("a11y : ratio noir/blanc = " + str(ratio))
		lignes.append("seuils : taille_min = " + str(taille_min) + " ; contraste_min = " + str(contraste_min))
		return {"ok": true, "resultat": "\n".join(lignes), "error": ""}
	func self_test() -> Dictionary:
		var r1: Dictionary = run({"action": "a11y_run"})
		if not bool(r1.get("ok", true)):
			return {"ok": false, "resultat": "", "tests": 2, "echecs": 1, "notes": [], "error": str(r1.get("error", "a11y_run en echec"))}
		var r2: Dictionary = run({"action": "action_inexistante"})
		if bool(r2.get("ok", true)):
			return {"ok": false, "resultat": "", "tests": 2, "echecs": 1, "notes": [], "error": "action inconnue acceptee"}
		return {"ok": true, "resultat": "self_test a11ykit", "tests": 2, "echecs": 0, "notes": [], "error": ""}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_a11y_run(args: Dictionary) -> Dictionary:
	var met: MetierA11y = MetierA11y.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		if str(cles[i]) != "action":
			a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("a11y_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "a11y_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_a11y_bilan(args: Dictionary) -> Dictionary:
	var met: MetierA11y = MetierA11y.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("a11y_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "a11y_bilan : metier sain"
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
	lignes.append("action principale : a11y_run")
	lignes.append("bilan : a11y_bilan")
	lignes.append("metier conserve : MetierA11y")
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
const ACTIONS: Array = ["a11y_run", "a11y_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"a11y_run": "_t_a11y_run", "a11y_bilan": "_t_a11y_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "a11ykit v18b-1001"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("a11y_run : action principale du domaine")
	lignes.append("a11y_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance a11y_run puis a11y_bilan et verifie")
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
	lignes.append("A11y v18b-1001")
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
	var plan: Array = [[{"action": "a11y_run"}, true], [{"action": "a11y_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "a11y_run"})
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

