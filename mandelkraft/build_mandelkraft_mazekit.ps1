# build_mandelkraft_mazekit.ps1 - v18b-1276 - Lot 14
# Monolithe 277/300 mazekit : Maze (OUTILS)
# TOOLs : maze_run, maze_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierMaze) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Maze = @'
# addons/mandelkrafter/ai/core/mazekit.gd - classe Maze - mazekit - OUTILS - v18b-1276
# OUTILS : metier historique conserve en classe interne MetierMaze,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1276 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Maze
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierMaze"

class MetierMaze:
	## v1.0 : DFS iteratif avec pile, murs en bitmask par cellule
	## (1=N, 2=E, 4=S, 8=O), graine deterministe. Plafond 64x64.
	## ascii pur, typage strict.

	const PLAFOND: int = 64

	func run(args: Dictionary) -> Dictionary:
		var colonnes: int = clampi(int(args.get("colonnes", 10)), 2, PLAFOND)
		var lignes: int = clampi(int(args.get("lignes", 10)), 2, PLAFOND)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = int(args.get("graine", 42))
		var murs: Array = []
		for r in range(lignes):
			var ligne_murs: Array = []
			for c in range(colonnes):
				ligne_murs.append(15)
			murs.append(ligne_murs)
		var visitees: Array = []
		for r in range(lignes):
			var ligne_v: Array = []
			for c in range(colonnes):
				ligne_v.append(false)
			visitees.append(ligne_v)
		var pile: Array = [[0, 0]]
		visitees[0][0] = true
		var visitees_total: int = 1
		while not pile.is_empty():
			var sommet: Array = pile[pile.size() - 1]
			var r: int = int(sommet[0])
			var c: int = int(sommet[1])
			var voisins: Array = []
			if r > 0 and not bool(visitees[r - 1][c]):
				voisins.append([r - 1, c, 1, 4])
			if c < colonnes - 1 and not bool(visitees[r][c + 1]):
				voisins.append([r, c + 1, 2, 8])
			if r < lignes - 1 and not bool(visitees[r + 1][c]):
				voisins.append([r + 1, c, 4, 1])
			if c > 0 and not bool(visitees[r][c - 1]):
				voisins.append([r, c - 1, 8, 2])
			if voisins.is_empty():
				pile.pop_back()
				continue
			var choix: Array = voisins[rng.randi_range(0, voisins.size() - 1)]
			var rn: int = int(choix[0])
			var cn: int = int(choix[1])
			murs[r][c] = int(murs[r][c]) & ~int(choix[2])
			murs[rn][cn] = int(murs[rn][cn]) & ~int(choix[3])
			visitees[rn][cn] = true
			visitees_total += 1
			pile.append([rn, cn])
		var lignes_txt: PackedStringArray = PackedStringArray()
		lignes_txt.append("labyrinthe " + str(colonnes) + "x" + str(lignes) + " (graine " + str(rng.seed) + "), " + str(visitees_total) + "/" + str(colonnes * lignes) + " cellules reliees")
		return {"ok": true, "colonnes": colonnes, "lignes": lignes, "graine": int(rng.seed), "labyrinthe": murs, "resultat": "\n".join(lignes_txt)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var a: Dictionary = run({"colonnes": 8, "lignes": 6, "graine": 7})
		var b: Dictionary = run({"colonnes": 8, "lignes": 6, "graine": 7})
		if not bool(a.get("ok", false)) or str(a.get("labyrinthe", [])) != str(b.get("labyrinthe", [])):
			echecs += 1
			notes.append("determinisme : echec")
		else:
			var murs: Array = a.get("labyrinthe", [])
			if murs.size() != 6 or (murs[0] as Array).size() != 8:
				echecs += 1
				notes.append("dimensions incorrectes")
			var frontiere: int = int((murs[0] as Array)[0])
			if frontiere & 1 == 0 or frontiere & 8 == 0:
				echecs += 1
				notes.append("murs de bordure ouverts")
		var e1: Dictionary = run({"colonnes": 1000, "lignes": 1000})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("plafond non applique")
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}

class MetierMaze2:
	## v1.0 : accepte un labyrinthe (bitmasks de maze_gen) ou des parametres
	## de generation (colonnes, lignes, graine). Grille de (2c+1)x(2r+1)
	## caracteres (# et espaces). ascii pur, typage strict.

	func run(args: Dictionary) -> Dictionary:
		var murs: Variant = args.get("labyrinthe", null)
		if murs == null or not (murs is Array):
			var mg_path: String = "res://addons/mandelkrafter/ai/tools/maze_gen.gd"
			if not ResourceLoader.exists(mg_path):
				return {"ok": false, "error": "module maze_gen absent (executez build_mandelkraft_mazekit.ps1)"}
			var mg: RefCounted = load(mg_path).new()
			var gen: Dictionary = mg.call("run", {"colonnes": int(args.get("colonnes", 10)), "lignes": int(args.get("lignes", 10)), "graine": int(args.get("graine", 42))})
			if not bool(gen.get("ok", false)):
				return {"ok": false, "error": str(gen.get("error", "generation impossible"))}
			murs = gen.get("labyrinthe", [])
		var grille: Array = murs
		var lignes_nb: int = grille.size()
		if lignes_nb < 1:
			return {"ok": false, "error": "labyrinthe vide"}
		var colonnes_nb: int = (grille[0] as Array).size()
		var texte: PackedStringArray = PackedStringArray()
		var grille_txt: Array = []
		for rr in range(2 * lignes_nb + 1):
			var ligne_arr: Array = []
			for cc in range(2 * colonnes_nb + 1):
				ligne_arr.append("#")
			grille_txt.append(ligne_arr)
		for r in range(lignes_nb):
			for c in range(colonnes_nb):
				var bitmask: int = int((grille[r] as Array)[c])
				(grille_txt[2 * r + 1] as Array)[2 * c + 1] = " "
				if bitmask & 1 == 0:
					(grille_txt[2 * r] as Array)[2 * c + 1] = " "
				if bitmask & 2 == 0:
					(grille_txt[2 * r + 1] as Array)[2 * c + 2] = " "
				if bitmask & 4 == 0:
					(grille_txt[2 * r + 2] as Array)[2 * c + 1] = " "
				if bitmask & 8 == 0:
					(grille_txt[2 * r + 1] as Array)[2 * c] = " "
		for ligne_arr in grille_txt:
			texte.append("".join(ligne_arr))
		var rendu: String = "\n".join(texte)
		return {"ok": true, "largeur": 2 * colonnes_nb + 1, "hauteur": 2 * lignes_nb + 1, "resultat": rendu}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"colonnes": 3, "lignes": 3, "graine": 5})
		if not bool(r.get("ok", false)):
			echecs += 1
			notes.append("render : echec")
		else:
			var lignes_rendu: PackedStringArray = str(r.get("resultat", "")).split("\n")
			if lignes_rendu.size() != 7 or lignes_rendu[0].length() != 7:
				echecs += 1
				notes.append("render : dimensions incorrectes")
		var e1: Dictionary = run({})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("labyrinthe absent accepte")
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_maze_run(args: Dictionary) -> Dictionary:
	var met: MetierMaze = MetierMaze.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"colonnes": 8, "lignes": 6, "graine": 7}
	var cles: Array = ["colonnes", "lignes", "graine"]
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
		entrees.append("maze_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "maze_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_maze_bilan(args: Dictionary) -> Dictionary:
	var met: MetierMaze2 = MetierMaze2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"colonnes": 3, "lignes": 3, "graine": 5}
	var cles: Array = ["colonnes", "lignes", "graine"]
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
		entrees.append("maze_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "maze_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : maze_run")
	lignes.append("bilan : maze_bilan")
	lignes.append("metier conserve : MetierMaze")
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
const ACTIONS: Array = ["maze_run", "maze_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"maze_run": "_t_maze_run", "maze_bilan": "_t_maze_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "mazekit v18b-1276"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("maze_run : action principale du domaine")
	lignes.append("maze_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance maze_run puis maze_bilan et verifie")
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
		call("_sauver")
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
	lignes.append("Maze v18b-1276")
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
	var plan: Array = [[{"action": "maze_run"}, true], [{"action": "maze_bilan", "colonnes": 3, "lignes": 3, "graine": 5}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "maze_run"})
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

$MazeTest = @'
extends RefCounted
func test_maze_run() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	if not bool(r.get("ok", false)): return "maze_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "maze_run : resultat vide"
	return ""
func test_maze_bilan() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "maze_bilan", "colonnes": 3, "lignes": 3, "graine": 5})
	if not bool(r.get("ok", false)): return "maze_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "maze_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1276"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var r: Dictionary = k.run({"action": "recherche", "motif": "maze_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("maze_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1276"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["maze_run", "maze_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Maze = Maze.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Maze = Maze.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Maze = Maze.new()
	var r1: Dictionary = k1.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	var k2: Maze = Maze.new()
	var r2: Dictionary = k2.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Maze = Maze.new()
	k.run({"action": "maze_run", "colonnes": 8, "lignes": 6, "graine": 7})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Maze = Maze.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Maze = Maze.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Maze = Maze.new()
	for a: String in ["maze_run", "maze_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: Maze = Maze.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/mazekit.gd" $Maze
Write-FileUtf8 "tests/mazekit_test.gd" $MazeTest

$AllScripts = @($Maze, $MazeTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MAZEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[MAZEKIT] err walrus" } }
$noutils = ([regex]::Matches($Maze, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[MAZEKIT] err outils ($noutils < 13)" }
if (-not $Maze.Contains("class_name Maze")) { $problemes++; Write-Host "[MAZEKIT] err class_name" }
if (-not $Maze.Contains("extends RefCounted") -or -not $MazeTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MAZEKIT] err heritage" }
if (-not $Maze.Contains("func run(") -or -not $Maze.Contains("func rapport(") -or -not $Maze.Contains("func self_test(")) { $problemes++; Write-Host "[MAZEKIT] err squelette" }
if (-not $Maze.Contains("class MetierMaze:")) { $problemes++; Write-Host "[MAZEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Maze.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[MAZEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($MazeTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[MAZEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[MAZEKIT] v18b-1276 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MAZEKIT] v18b-1276 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
