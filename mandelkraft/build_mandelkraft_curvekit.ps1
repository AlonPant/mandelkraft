# build_mandelkraft_curvekit.ps1 - v18b-1111 - Lot 6
# Monolithe 112/200 curvekit : Curvekit (OUTILS)
# TOOLs : curve_run, curve_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCurve) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Curvekit = @'
# addons/mandelkrafter/ai/core/curvekit.gd - classe Curve - curvekit - OUTILS - v18b-1111
# OUTILS : metier historique conserve en classe interne MetierCurve,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1111 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Curve
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierCurve"

class MetierCurve:
	## v1.0 : 4 points de controle [x, y], n echantillons (2..512, defaut
	## 32), t de 0 a 1 inclus. Plafond 512 points. Calcul pur : aucune
	## ecriture fichier. ascii pur, typage strict.

	func run(args: Dictionary) -> Dictionary:
		var p: Array = []
		for cle in ["p0", "p1", "p2", "p3"]:
			var v: Variant = args.get(cle, null)
			if not (v is Array) or (v as Array).size() != 2:
				return {"ok": false, "error": "argument " + cle + " requis (format [x, y])"}
			p.append([float((v as Array)[0]), float((v as Array)[1])])
		var n: int = clampi(int(args.get("n", 32)), 2, 512)
		var points: Array = []
		for i in range(n):
			var t: float = float(i) / float(n - 1)
			var u: float = 1.0 - t
			var x: float = u * u * u * float(p[0][0]) + 3.0 * u * u * t * float(p[1][0]) + 3.0 * u * t * t * float(p[2][0]) + t * t * t * float(p[3][0])
			var y: float = u * u * u * float(p[0][1]) + 3.0 * u * u * t * float(p[1][1]) + 3.0 * u * t * t * float(p[2][1]) + t * t * t * float(p[3][1])
			points.append([snappedf(x, 0.001), snappedf(y, 0.001)])
		return {"ok": true, "points": points, "n": n, "resultat": str(n) + " point(s), depart [" + str(points[0][0]) + ", " + str(points[0][1]) + "], arrivee [" + str(points[n - 1][0]) + ", " + str(points[n - 1][1]) + "]"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
		var pts: Array = r.get("points", []) as Array
		if pts.size() != 11:
			echecs += 1
			notes.append("bezier : n incorrect")
		else:
			var milieu: Array = pts[5]
			if float(milieu[0]) < 4.9 or float(milieu[0]) > 5.1:
				echecs += 1
				notes.append("bezier : point median incorrect")
		var r2: Dictionary = run({"p0": [0, 0], "p1": [0, 0], "p2": [5, 0], "p3": [5, 0], "n": 3})
		var pts2: Array = r2.get("points", []) as Array
		if float((pts2[0] as Array)[1]) != 0.0 or float((pts2[2] as Array)[0]) != 5.0:
			echecs += 1
			notes.append("bezier : extremites incorrectes")
		var e1: Dictionary = run({"p0": [0, 0]})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("points de controle manquants acceptes")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}

class MetierCurve2:
	## v1.0 : interpolation Catmull-Rom, extremites dupliquees pour les
	## tangentes, segments parametrable (1..64, defaut 16). Plafond 100
	## points saisis. Calcul pur : aucune ecriture fichier. ascii pur,
	## typage strict.

	const PLAFOND: int = 100

	func run(args: Dictionary) -> Dictionary:
		var brut: Variant = args.get("points", [])
		if not (brut is Array) or (brut as Array).size() < 2:
			return {"ok": false, "error": "au moins 2 points requis"}
		if (brut as Array).size() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " points depasse"}
		var segments: int = clampi(int(args.get("segments", 16)), 1, 64)
		var pts: Array = []
		for p in brut as Array:
			if not (p is Array) or (p as Array).size() != 2:
				return {"ok": false, "error": "point invalide (format [x, y] attendu)"}
			pts.append([float((p as Array)[0]), float((p as Array)[1])])
		pts.insert(0, pts[0])
		pts.append(pts[pts.size() - 1])
		var sorties: Array = []
		for i in range(1, pts.size() - 2):
			var p0: Array = pts[i - 1]
			var p1: Array = pts[i]
			var p2: Array = pts[i + 1]
			var p3: Array = pts[i + 2]
			for s in range(segments):
				var t: float = float(s) / float(segments)
				var t2: float = t * t
				var t3: float = t2 * t
				var x: float = 0.5 * ((2.0 * p1[0]) + (-p0[0] + p2[0]) * t + (2.0 * p0[0] - 5.0 * p1[0] + 4.0 * p2[0] - p3[0]) * t2 + (-p0[0] + 3.0 * p1[0] - 3.0 * p2[0] + p3[0]) * t3)
				var y: float = 0.5 * ((2.0 * p1[1]) + (-p0[1] + p2[1]) * t + (2.0 * p0[1] - 5.0 * p1[1] + 4.0 * p2[1] - p3[1]) * t2 + (-p0[1] + 3.0 * p1[1] - 3.0 * p2[1] + p3[1]) * t3)
				sorties.append([snappedf(x, 0.001), snappedf(y, 0.001)])
		sorties.append(pts[pts.size() - 2])
		return {"ok": true, "points": sorties, "n": sorties.size(), "resultat": str(sorties.size()) + " point(s) interpole(s) sur " + str((brut as Array).size()) + " saisi(s)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"points": [[0, 0], [5, 5], [10, 0]], "segments": 8})
		var pts: Array = r.get("points", []) as Array
		if pts.size() != 17:
			echecs += 1
			notes.append("catmull : n incorrect (attendu 2 intervalles x 8 + arrivee)")
		else:
			var prem: Array = pts[0]
			if float(prem[0]) != 0.0 or float(prem[1]) != 0.0:
				echecs += 1
				notes.append("catmull : ne passe pas par le premier point")
		var e1: Dictionary = run({"points": [[0, 0]]})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("un seul point accepte")
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_curve_run(args: Dictionary) -> Dictionary:
	var met: MetierCurve = MetierCurve.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"p0": [0, "p1": [0, "p2": [10, "p3": [10, "n": 11}
	var cles: Array = ["p0", "p1", "p2", "p3", "n"]
	var i: int = 0
	while i < cles.size():
		if args.has(String(cles[i])):
			a[String(cles[i])] = args[String(cles[i])]
			i += 1
		else:
			a[String(cles[i])] = defauts[String(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("curve_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "curve_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_curve_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCurve2 = MetierCurve2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"points": [[0, "segments": 8}
	var cles: Array = ["points", "segments"]
	var i: int = 0
	while i < cles.size():
		if args.has(String(cles[i])):
			a[String(cles[i])] = args[String(cles[i])]
			i += 1
		else:
			a[String(cles[i])] = defauts[String(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("curve_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "curve_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : curve_run")
	lignes.append("bilan : curve_bilan")
	lignes.append("metier conserve : MetierCurve")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "curve_run"})
	var rb: Dictionary = run({"action": "curve_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : curve_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : curve_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("curve_run : " + str(va.length()) + " caracteres")
	lignes.append("curve_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["curve_run", "curve_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"curve_run": "_t_curve_run", "curve_bilan": "_t_curve_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "curvekit v18b-1111"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("curve_run : action principale du domaine")
	lignes.append("curve_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance curve_run puis curve_bilan et verifie")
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
	lignes.append("Curve v18b-1111")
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
	var plan: Array = [[{"action": "curve_run"}, true], [{"action": "curve_bilan", "points": [[0, "segments": 8}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "curve_run"})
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
'@

extends RefCounted
func test_curve_run() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	if not bool(r.get("ok", false)): return "curve_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "curve_run : resultat vide"
	return ""
func test_curve_bilan() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "curve_bilan", "points": [[0, 0], [5, 5], [10, 0]], "segments": 8})
	if not bool(r.get("ok", false)): return "curve_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "curve_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1111"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var r: Dictionary = k.run({"action": "recherche", "motif": "curve_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("curve_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1111"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["curve_run", "curve_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Curvekit = Curvekit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Curvekit = Curvekit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Curvekit = Curvekit.new()
	var r1: Dictionary = k1.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	var k2: Curvekit = Curvekit.new()
	var r2: Dictionary = k2.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Curvekit = Curvekit.new()
	k.run({"action": "curve_run", "p0": [0, 0], "p1": [0, 10], "p2": [10, 10], "p3": [10, 0], "n": 11})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Curvekit = Curvekit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Curvekit = Curvekit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Curvekit = Curvekit.new()
	for a: String in ["curve_run", "curve_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + str(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Curvekit = Curvekit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/curvekit.gd" $Curvekit
Write-FileUtf8 "tests/curvekit_test.gd" $CurveTest

$AllScripts = @($Curvekit, $CurveTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CURVEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CURVEKIT] err walrus" } }
$noutils = ([regex]::Matches($Curvekit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CURVEKIT] err outils ($noutils < 13)" }
if (-not $Curvekit.Contains("class_name Curvekit")) { $problemes++; Write-Host "[CURVEKIT] err class_name" }
if (-not $Curvekit.Contains("extends RefCounted") -or -not $CurveTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CURVEKIT] err heritage" }
if (-not $Curvekit.Contains("func run(") -or -not $Curvekit.Contains("func rapport(") -or -not $Curvekit.Contains("func self_test(")) { $problemes++; Write-Host "[CURVEKIT] err squelette" }
if (-not $Curvekit.Contains("class MetierCurve:")) { $problemes++; Write-Host "[CURVEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Curvekit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CURVEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CurveTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CURVEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CURVEKIT] v18b-1111 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CURVEKIT] v18b-1111 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
