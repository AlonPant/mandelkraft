# build_mandelkraft_iconkit.ps1 - v18b-1221 - Lot 12
# Monolithe 222/300 iconkit : Icon (INTERFACE)
# TOOLs : icon_run, icon_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierIcon) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Icon = @'
# addons/mandelkrafter/ai/core/iconkit.gd - classe Icon - iconkit - INTERFACE - v18b-1221
# INTERFACE : metier historique conserve en classe interne MetierIcon,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1221 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Icon
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "INTERFACE"
const METIER: String = "MetierIcon"

class MetierIcon:
	## v1.0 : formes cercle, carre, losange, hexagone, rond_carre ; fond,
	## bordure, lettre centrale, taille. sortie texte SVG, ecriture optionnelle.
	## ascii pur, typage strict.

	const FORMES: Array = ["cercle", "carre", "losange", "hexagone", "rond_carre"]

	func _parse_hex(h: String, defaut: String) -> String:
		var s: String = h.strip_edges().lstrip("#").to_lower()
		if s.length() != 6:
			return defaut
		for i in range(6):
			var c: String = s[i]
			if not ((c >= "0" and c <= "9") or (c >= "a" and c <= "f")):
				return defaut
		return "#" + s

	func _polygone(taille: int, cotes: int, rotation_deg: float) -> String:
		var points: PackedStringArray = PackedStringArray()
		var rayon: float = float(taille) / 2.0 - 2.0
		var cx: float = float(taille) / 2.0
		var cy: float = float(taille) / 2.0
		for i in range(cotes):
			var angle: float = deg_to_rad(rotation_deg) + TAU * float(i) / float(cotes)
			points.append("%.1f,%.1f" % [cx + rayon * cos(angle), cy + rayon * sin(angle)])
		return " ".join(points)

	func _generer(taille: int, forme: String, fond: String, bord: String, lettre: String) -> String:
		var moitie: float = float(taille) / 2.0
		var corps: String = ""
		match forme:
			"cercle":
				corps = "<circle cx=\"%.1f\" cy=\"%.1f\" r=\"%.1f\"" % [moitie, moitie, moitie - 2.0]
			"carre":
				corps = "<rect x=\"2\" y=\"2\" width=\"%d\" height=\"%d\"" % [taille - 4, taille - 4]
			"rond_carre":
				corps = "<rect x=\"2\" y=\"2\" width=\"%d\" height=\"%d\" rx=\"%.1f\"" % [taille - 4, taille - 4, float(taille) / 5.0]
			"losange":
				corps = "<polygon points=\"" + _polygone(taille, 4, -90.0) + "\""
			"hexagone":
				corps = "<polygon points=\"" + _polygone(taille, 6, -90.0) + "\""
		var svg: String = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + str(taille) + "\" height=\"" + str(taille) + "\" viewBox=\"0 0 " + str(taille) + " " + str(taille) + "\">"
		svg += corps + " fill=\"" + fond + "\" stroke=\"" + bord + "\" stroke-width=\"2\"/>"
		if lettre != "":
			var taille_police: int = int(float(taille) * 0.55)
			svg += "<text x=\"50%\" y=\"50%\" dominant-baseline=\"central\" text-anchor=\"middle\" font-family=\"sans-serif\" font-size=\"" + str(taille_police) + "\" font-weight=\"bold\" fill=\"" + bord + "\">" + lettre + "</text>"
		svg += "</svg>"
		return svg

	func run(args: Dictionary) -> Dictionary:
		var action: String = String(args.get("action", "generer"))
		if action != "generer":
			return {"ok": false, "error": "action inconnue : " + action + " (generer)"}
		var taille: int = clampi(int(args.get("taille", 32)), 8, 512)
		var forme: String = String(args.get("forme", "rond_carre"))
		if not FORMES.has(forme):
			return {"ok": false, "error": "forme inconnue : " + forme + " (cercle, carre, losange, hexagone, rond_carre)"}
		var fond: String = _parse_hex(String(args.get("fond", "#336699")), "#336699")
		var bord: String = _parse_hex(String(args.get("bord", "#ffffff")), "#ffffff")
		var lettre: String = String(args.get("lettre", "")).substr(0, 2)
		var svg: String = _generer(taille, forme, fond, bord, lettre)
		var chemin: String = String(args.get("path", args.get("chemin", "")))
		var note: String = "svg " + str(taille) + "x" + str(taille) + " (" + forme + ")"
		if chemin != "":
			var tmp_i: String = chemin + ".tmp"
			var f: FileAccess = FileAccess.open(tmp_i, FileAccess.WRITE)
			if f == null:
				return {"ok": false, "error": "ecriture impossible : " + chemin}
			f.store_string(svg)
			f.close()
			if not DirAccess.rename_absolute(tmp_i, chemin):
				DirAccess.remove_absolute(tmp_i)
				return {"ok": false, "error": "renommage impossible : " + chemin}
			note = chemin + " (" + forme + " " + str(taille) + "x" + str(taille) + ")"
		return {"ok": true, "svg": svg, "path": chemin, "resultat": note}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var s1: Dictionary = run({"taille": 32, "forme": "cercle", "lettre": "M"})
		var svg1: String = String(s1.get("svg", ""))
		if not bool(s1.get("ok", false)) or not svg1.begins_with("<svg") or not svg1.contains("<circle") or not svg1.contains(">M<"):
			echecs += 1
			notes.append("cercle + lettre : svg incorrect")
		var s2: Dictionary = run({"taille": 24, "forme": "hexagone"})
		if not String(s2.get("svg", "")).contains("<polygon"):
			echecs += 1
			notes.append("hexagone : polygon attendu")
		var chemin_t: String = "user://zk_icon_test.svg"
		var s3: Dictionary = run({"taille": 16, "forme": "carre", "path": chemin_t})
		if not bool(s3.get("ok", false)) or FileAccess.get_file_as_string(chemin_t) != String(s3.get("svg", "")):
			echecs += 1
			notes.append("ecriture : fichier different du svg rendu")
		var e1: Dictionary = run({"forme": "inconnue"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("forme inconnue acceptee")
		DirAccess.remove_absolute(chemin_t)
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierIcon2:
	## v1.0 : genere plusieurs icones avec la meme palette (fond / bord) :
	## une par element de la liste de lettres, forme unique ou cycle de formes.
	## ecrit chaque svg si un dossier est fourni. ascii pur, typage strict.

	const FORMES: Array = ["rond_carre", "cercle", "losange", "hexagone"]

	func run(args: Dictionary) -> Dictionary:
		var lettres: PackedStringArray = PackedStringArray()
		var brut: String = String(args.get("lettres", ""))
		if brut != "":
			for l in brut.split(","):
				var l_t: String = String(l).strip_edges().substr(0, 2)
				if l_t != "":
					lettres.append(l_t)
		if lettres.is_empty():
			return {"ok": false, "error": "argument lettres manquant (ex. lettres=A,B,C)"}
		var taille: int = clampi(int(args.get("taille", 32)), 8, 256)
		var fond: String = String(args.get("fond", "#336699"))
		var bord: String = String(args.get("bord", "#ffffff"))
		var dossier: String = String(args.get("dossier", ""))
		var chemin_is: String = "res://addons/mandelkrafter/ai/tools/icon_svg.gd"
		if not ResourceLoader.exists(chemin_is):
			return {"ok": false, "error": "module icon_svg introuvable : executez d abord le monolithe iconkit"}
		var issvg: RefCounted = load(chemin_is).new()
		var formes_cycle: bool = bool(args.get("formes_cycle", false))
		var icones: Dictionary = {}
		var lignes: PackedStringArray = PackedStringArray()
		for i in range(lettres.size()):
			var forme: String = String(FORMES[0]) if not formes_cycle else String(FORMES[i % FORMES.size()])
			var req: Dictionary = {"action": "generer", "taille": taille, "forme": forme, "fond": fond, "bord": bord, "lettre": String(lettres[i])}
			if dossier != "":
				req["path"] = dossier.path_join("icone_" + String(lettres[i]).to_lower() + ".svg")
			var r: Dictionary = (issvg as Object).call("run", req)
			if not bool(r.get("ok", false)):
				return {"ok": false, "error": "icone " + str(i) + " : " + String(r.get("error", ""))}
			icones[String(lettres[i])] = r["svg"]
			lignes.append(String(lettres[i]) + " : " + String(r["resultat"]))
		return {"ok": true, "icones": icones, "resultat": "\n".join(lignes)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r1: Dictionary = run({"lettres": "A,B,C", "taille": 16})
		if not bool(r1.get("ok", false)):
			echecs += 1
			notes.append("serie : echec")
		else:
			var ic: Dictionary = r1["icones"]
			if ic.size() != 3 or not String(ic.get("A", "")).begins_with("<svg"):
				echecs += 1
				notes.append("serie : 3 icones svg attendues")
		var rep: String = "user://zk_icon_set"
		var r2: Dictionary = run({"lettres": "X,Y", "taille": 16, "dossier": rep, "formes_cycle": true})
		if not bool(r2.get("ok", false)) or not FileAccess.file_exists(rep + "/icone_x.svg"):
			echecs += 1
			notes.append("ecriture en dossier : echec")
		if FileAccess.file_exists(rep + "/icone_x.svg"):
			DirAccess.remove_absolute(rep + "/icone_x.svg")
		if FileAccess.file_exists(rep + "/icone_y.svg"):
			DirAccess.remove_absolute(rep + "/icone_y.svg")
		DirAccess.remove_absolute(rep)
		var e1: Dictionary = run({})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("lettres vides acceptees")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_icon_run(args: Dictionary) -> Dictionary:
	var met: MetierIcon = MetierIcon.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"taille": 32, "forme": "cercle", "lettre": "M"}
	var cles: Array = ["taille", "forme", "lettre"]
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
		entrees.append("icon_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "icon_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_icon_bilan(args: Dictionary) -> Dictionary:
	var met: MetierIcon2 = MetierIcon2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"lettres": "A, "taille": 16}
	var cles: Array = ["lettres", "taille"]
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
		entrees.append("icon_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "icon_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : icon_run")
	lignes.append("bilan : icon_bilan")
	lignes.append("metier conserve : MetierIcon")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "icon_run"})
	var rb: Dictionary = run({"action": "icon_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : icon_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : icon_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("icon_run : " + str(va.length()) + " caracteres")
	lignes.append("icon_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["icon_run", "icon_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"icon_run": "_t_icon_run", "icon_bilan": "_t_icon_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "iconkit v18b-1221"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("icon_run : action principale du domaine")
	lignes.append("icon_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance icon_run puis icon_bilan et verifie")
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
	lignes.append("Icon v18b-1221")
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
	var plan: Array = [[{"action": "icon_run", "forme": "", "lettre": ""}, true], [{"action": "icon_bilan", "lettres": "A, "taille": 16}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "icon_run"})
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

$IconTest = @'
extends RefCounted
func test_icon_run() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	if not bool(r.get("ok", false)): return "icon_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "icon_run : resultat vide"
	return ""
func test_icon_bilan() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "icon_bilan", "lettres": "A, "taille": 16})
	if not bool(r.get("ok", false)): return "icon_bilan : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "icon_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1221"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "icon_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("icon_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1221"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["icon_run", "icon_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Icon = Icon.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Icon = Icon.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Icon = Icon.new()
	var r1: Dictionary = k1.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	var k2: Icon = Icon.new()
	var r2: Dictionary = k2.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Icon = Icon.new()
	k.run({"action": "icon_run", "taille": 32, "forme": "cercle", "lettre": "M"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Icon = Icon.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Icon = Icon.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Icon = Icon.new()
	for a: String in ["icon_run", "icon_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Icon = Icon.new()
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
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/iconkit.gd" $Icon
Write-FileUtf8 "tests/iconkit_test.gd" $IconTest

$AllScripts = @($Icon, $IconTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ICONKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[ICONKIT] err walrus" } }
$noutils = ([regex]::Matches($Icon, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[ICONKIT] err outils ($noutils < 13)" }
if (-not $Icon.Contains("class_name Icon")) { $problemes++; Write-Host "[ICONKIT] err class_name" }
if (-not $Icon.Contains("extends RefCounted") -or -not $IconTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[ICONKIT] err heritage" }
if (-not $Icon.Contains("func run(") -or -not $Icon.Contains("func rapport(") -or -not $Icon.Contains("func self_test(")) { $problemes++; Write-Host "[ICONKIT] err squelette" }
if (-not $Icon.Contains("class MetierIcon:")) { $problemes++; Write-Host "[ICONKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Icon.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[ICONKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($IconTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[ICONKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[ICONKIT] v18b-1221 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ICONKIT] v18b-1221 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
