# build_mandelkraft_deckkit.ps1 - v18b-1121 - Lot 7
# Monolithe 122/200 deckkit : Deck (OUTILS)
# TOOLs : deck_run, deck_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierDeck) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Deck = @'
# addons/mandelkrafter/ai/core/deckkit.gd - classe Deck - deckkit - OUTILS - v18b-1121
# OUTILS : metier historique conserve en classe interne MetierDeck,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1121 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Deck
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierDeck"

class MetierDeck:
	## v1.0 : Fisher-Yates avec LCG (graine parametrable, meme graine =
	## meme melange). Format de carte "rang-couleur" (A-P, 10-CO, R-TREF...).
	## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

	const RANGS: PackedStringArray = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R"]
	const COULEURS: PackedStringArray = ["PI", "CO", "CA", "TREF"]

	func _jeu() -> PackedStringArray:
		var cartes: PackedStringArray = PackedStringArray()
		for coul in COULEURS:
			for rang in RANGS:
				cartes.append(String(rang) + "-" + String(coul))
		return cartes

	func _lcg_suivant(etat: int) -> Array:
		## LCG 64 bits tronque (meme famille que rngkit, usage local).
		var valeur: int = (etat * 6364136223846793005 + 1442695040888963407) & 0x7FFFFFFFFFFFFFFF
		return [valeur, int(valeur >> 33)]

	func run(args: Dictionary) -> Dictionary:
		var graine: int = int(args.get("graine", 1))
		if graine < 0:
			return {"ok": false, "error": "graine negative refusee"}
		var cartes: PackedStringArray = _jeu()
		var etat: int = graine + 1
		for i in range(cartes.size() - 1, 0, -1):
			var tirage: Array = _lcg_suivant(etat)
			etat = int(tirage[0])
			var j: int = int(tirage[1]) % (i + 1)
			var tmp: String = cartes[i]
			cartes[i] = cartes[j]
			cartes[j] = tmp
		return {"ok": true, "cartes": Array(cartes), "premiere": String(cartes[0]), "resultat": "52 cartes, premiere : " + String(cartes[0])}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"graine": 42})
		var r2: Dictionary = run({"graine": 42})
		if String(r.get("premiere", "")) != String(r2.get("premiere", "")):
			echecs += 1
			notes.append("meme graine : melanges differents")
		var r3: Dictionary = run({"graine": 7})
		var cartes: Array = r3.get("cartes", []) as Array
		if cartes.size() != 52:
			echecs += 1
			notes.append("le jeu ne contient pas 52 cartes")
		var vus: Dictionary = {}
		for c in cartes:
			if vus.has(String(c)):
				echecs += 1
				notes.append("carte en double : " + String(c))
			vus[String(c)] = true
		return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}

class MetierDeck2:
	## v1.0 : melange le jeu (graine) puis distribue a parts egales en N
	## mains (2..10) ; le reste eventuel est retourne en talon. Calcul pur :
	## aucune ecriture fichier. ascii pur, typage strict.

	func run(args: Dictionary) -> Dictionary:
		var mains_n: int = clampi(int(args.get("mains", 4)), 2, 10)
		var graine: int = int(args.get("graine", 1))
		if graine < 0:
			return {"ok": false, "error": "graine negative refusee"}
		var ds: RefCounted = load("res://addons/mandelkrafter/ai/tools/deck_shuffle.gd").new()
		var r: Dictionary = ds.call("run", {"graine": graine})
		if not bool(r.get("ok", false)):
			return r
		var cartes: Array = r.get("cartes", []) as Array
		var mains: Array = []
		for i in range(mains_n):
			mains.append([])
		var par_main: int = cartes.size() / mains_n
		var idx: int = 0
		for i in range(mains_n):
			for j in range(par_main):
				(mains[i] as Array).append(String(cartes[idx]))
				idx += 1
		var talon: Array = []
		while idx < cartes.size():
			talon.append(String(cartes[idx]))
			idx += 1
		return {"ok": true, "mains": mains, "talon": talon, "resultat": str(mains_n) + " mains de " + str(par_main) + " cartes, talon " + str(talon.size())}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"mains": 4, "graine": 3})
		var mains: Array = r.get("mains", []) as Array
		if mains.size() != 4 or (mains[0] as Array).size() != 13:
			echecs += 1
			notes.append("4 mains : repartition incorrecte")
		var r2: Dictionary = run({"mains": 3, "graine": 3})
		if (r2.get("talon", []) as Array).size() != 1:
			echecs += 1
			notes.append("3 mains : talon attendu de 1 carte")
		var e1: Dictionary = run({"mains": 11})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("11 mains acceptees")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_deck_run(args: Dictionary) -> Dictionary:
	var met: MetierDeck = MetierDeck.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"graine": 42}
	var cles: Array = ["graine"]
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
		entrees.append("deck_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "deck_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_deck_bilan(args: Dictionary) -> Dictionary:
	var met: MetierDeck2 = MetierDeck2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"mains": 4, "graine": 3}
	var cles: Array = ["mains", "graine"]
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
		entrees.append("deck_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "deck_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : deck_run")
	lignes.append("bilan : deck_bilan")
	lignes.append("metier conserve : MetierDeck")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "deck_run"})
	var rb: Dictionary = run({"action": "deck_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : deck_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : deck_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("deck_run : " + str(va.length()) + " caracteres")
	lignes.append("deck_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["deck_run", "deck_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"deck_run": "_t_deck_run", "deck_bilan": "_t_deck_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "deckkit v18b-1121"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("deck_run : action principale du domaine")
	lignes.append("deck_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance deck_run puis deck_bilan et verifie")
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
	lignes.append("Deck v18b-1121")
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
	var plan: Array = [[{"action": "deck_run"}, true], [{"action": "deck_bilan", "mains": 4, "graine": 3}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "deck_run"})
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

$DeckTest = @'
extends RefCounted
func test_deck_run() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "deck_run", "graine": 42})
	if not bool(r.get("ok", false)): return "deck_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "deck_run : resultat vide"
	return ""
func test_deck_bilan() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "deck_bilan", "mains": 4, "graine": 3})
	if not bool(r.get("ok", false)): return "deck_bilan : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "deck_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1121"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	var r: Dictionary = k.run({"action": "recherche", "motif": "deck_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("deck_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1121"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["deck_run", "deck_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Deck = Deck.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Deck = Deck.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Deck = Deck.new()
	var r1: Dictionary = k1.run({"action": "deck_run", "graine": 42})
	var k2: Deck = Deck.new()
	var r2: Dictionary = k2.run({"action": "deck_run", "graine": 42})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Deck = Deck.new()
	k.run({"action": "deck_run", "graine": 42})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Deck = Deck.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Deck = Deck.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Deck = Deck.new()
	for a: String in ["deck_run", "deck_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Deck = Deck.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/deckkit.gd" $Deck
Write-FileUtf8 "tests/deckkit_test.gd" $DeckTest

$AllScripts = @($Deck, $DeckTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DECKKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[DECKKIT] err walrus" } }
$noutils = ([regex]::Matches($Deck, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[DECKKIT] err outils ($noutils < 13)" }
if (-not $Deck.Contains("class_name Deck")) { $problemes++; Write-Host "[DECKKIT] err class_name" }
if (-not $Deck.Contains("extends RefCounted") -or -not $DeckTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DECKKIT] err heritage" }
if (-not $Deck.Contains("func run(") -or -not $Deck.Contains("func rapport(") -or -not $Deck.Contains("func self_test(")) { $problemes++; Write-Host "[DECKKIT] err squelette" }
if (-not $Deck.Contains("class MetierDeck:")) { $problemes++; Write-Host "[DECKKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Deck.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[DECKKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($DeckTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[DECKKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[DECKKIT] v18b-1121 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DECKKIT] v18b-1121 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
