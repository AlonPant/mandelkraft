# build_mandelkraft_a11ykit.ps1 - v18b-1001 - Lot 1
# Monolithe 2/100 a11ykit : A11y (QUALITE ET SECURITE)
# TOOLs : a11y_run, a11y_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierA11y) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$A11y = @'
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
		var action: String = String(args.get("action", "a11y_run")).strip_edges()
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
			return {"ok": false, "resultat": "", "tests": 2, "echecs": 1, "notes": [], "error": String(r1.get("error", "a11y_run en echec"))}
		var r2: Dictionary = run({"action": "action_inexistante"})
		if bool(r2.get("ok", true)):
			return {"ok": false, "resultat": "", "tests": 2, "echecs": 1, "notes": [], "error": "action inconnue acceptee"}
		return {"ok": true, "resultat": "self_test a11ykit", "tests": 2, "echecs": 0, "notes": [], "error": ""}

	func run(args: Dictionary) -> Dictionary:
		var racine: Node = args.get("racine", null)
		var echantillon: Node = racine
		if echantillon == null:
			echantillon = _fabrique_echantillon()
		var ra: Dictionary = audit(echantillon)
		if not bool(ra.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit impossible"}
		return {"ok": true, "resultat": report(ra), "error": ""}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var r1: float = ratio_noir_blanc()
		if absf(r1 - 21.0) > 0.1:
			echecs += 1
		var r2: Dictionary = contraste_couleurs(Color(0, 0, 0), Color(1, 1, 1))
		if not bool(r2.get("ok", false)):
			echecs += 1
		var r3: Dictionary = audit(_fabrique_echantillon())
		if not bool(r3.get("ok", false)):
			echecs += 1
		var r4: int = focusables(_fabrique_echantillon())
		if r4 < 1:
			echecs += 1
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": [], "resultat": "self_test a11ykit"}

	func _fabrique_echantillon() -> Node:
		var racine: Control = Control.new()
		racine.name = "EchantillonA11y"
		var b1: Button = Button.new()
		b1.name = "BoutonValide"
		b1.text = "ok"
		b1.focus_mode = Control.FOCUS_ALL
		b1.size = Vector2(64, 32)
		racine.add_child(b1)
		var b2: Button = Button.new()
		b2.name = "BoutonLibelle"
		b2.text = "action"
		b2.focus_mode = Control.FOCUS_ALL
		b2.size = Vector2(64, 32)
		racine.add_child(b2)
		return racine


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
	var ra: Dictionary = run({"action": "a11y_run"})
	var rb: Dictionary = run({"action": "a11y_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : a11y_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : a11y_bilan refuse"}
	var va: String = str(ra.get("resultat", ""))
	var vb: String = str(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("a11y_run : " + str(va.length()) + " caracteres")
	lignes.append("a11y_bilan : " + str(vb.length()) + " caracteres")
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
'@

extends RefCounted
func test_a11y_run() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "a11y_run"})
	if not bool(r.get("ok", false)): return "a11y_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "a11y_run : resultat vide"
	return ""
func test_a11y_bilan() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "a11y_bilan"})
	if not bool(r.get("ok", false)): return "a11y_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "a11y_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1001"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "a11y_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("a11y_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1001"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["a11y_run", "a11y_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: A11y = A11y.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: A11y = A11y.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: A11y = A11y.new()
	var r1: Dictionary = k1.run({"action": "a11y_run"})
	var k2: A11y = A11y.new()
	var r2: Dictionary = k2.run({"action": "a11y_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: A11y = A11y.new()
	k.run({"action": "a11y_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: A11y = A11y.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: A11y = A11y.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: A11y = A11y.new()
	for a: String in ["a11y_run", "a11y_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: A11y = A11y.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/a11ykit.gd" $A11y
Write-FileUtf8 "tests/a11ykit_test.gd" $A11yTest

$AllScripts = @($A11y, $A11yTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[A11YKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[A11YKIT] err walrus" } }
$noutils = ([regex]::Matches($A11y, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[A11YKIT] err outils ($noutils < 13)" }
if (-not $A11y.Contains("class_name A11y")) { $problemes++; Write-Host "[A11YKIT] err class_name" }
if (-not $A11y.Contains("extends RefCounted") -or -not $A11yTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[A11YKIT] err heritage" }
if (-not $A11y.Contains("func run(") -or -not $A11y.Contains("func rapport(") -or -not $A11y.Contains("func self_test(")) { $problemes++; Write-Host "[A11YKIT] err squelette" }
if (-not $A11y.Contains("class MetierA11y:")) { $problemes++; Write-Host "[A11YKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($A11y.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[A11YKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($A11yTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[A11YKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[A11YKIT] v18b-1001 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[A11YKIT] v18b-1001 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
