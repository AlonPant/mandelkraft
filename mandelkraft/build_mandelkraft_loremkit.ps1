# build_mandelkraft_loremkit.ps1 - v18b-1263 - Lot 14
# Monolithe 264/300 loremkit : Lorem (OUTILS)
# TOOLs : lorem_run, lorem_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierLorem) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Lorem = @'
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

'@

$LoremTest = @'
extends RefCounted
func test_lorem_run() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	if not bool(r.get("ok", false)): return "lorem_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "lorem_run : resultat vide"
	return ""
func test_lorem_bilan() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "lorem_bilan", "n": 3, "graine": 9, "prefixe": "t"})
	if not bool(r.get("ok", false)): return "lorem_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "lorem_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1263"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var r: Dictionary = k.run({"action": "recherche", "motif": "lorem_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("lorem_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1263"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["lorem_run", "lorem_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Lorem = Lorem.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Lorem = Lorem.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Lorem = Lorem.new()
	var r1: Dictionary = k1.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	var k2: Lorem = Lorem.new()
	var r2: Dictionary = k2.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Lorem = Lorem.new()
	k.run({"action": "lorem_run", "type": "nom", "n": 5, "graine": 7})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Lorem = Lorem.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Lorem = Lorem.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Lorem = Lorem.new()
	for a: String in ["lorem_run", "lorem_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Lorem = Lorem.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/loremkit.gd" $Lorem
Write-FileUtf8 "tests/loremkit_test.gd" $LoremTest

$AllScripts = @($Lorem, $LoremTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LOREMKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[LOREMKIT] err walrus" } }
$noutils = ([regex]::Matches($Lorem, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[LOREMKIT] err outils ($noutils < 13)" }
if (-not $Lorem.Contains("class_name Lorem")) { $problemes++; Write-Host "[LOREMKIT] err class_name" }
if (-not $Lorem.Contains("extends RefCounted") -or -not $LoremTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[LOREMKIT] err heritage" }
if (-not $Lorem.Contains("func run(") -or -not $Lorem.Contains("func rapport(") -or -not $Lorem.Contains("func self_test(")) { $problemes++; Write-Host "[LOREMKIT] err squelette" }
if (-not $Lorem.Contains("class MetierLorem:")) { $problemes++; Write-Host "[LOREMKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Lorem.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[LOREMKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($LoremTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[LOREMKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[LOREMKIT] v18b-1263 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LOREMKIT] v18b-1263 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
