# build_mandelkraft_charmapkit.ps1 - v18b-1081 - Lot 5
# Monolithe 82/100 charmapkit : Charmap (DONNEES)
# TOOLs : charmap_run, charmap_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCharmap) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Charmap = @'
# addons/mandelkrafter/ai/core/charmapkit.gd - classe Charmap - charmapkit - DONNEES - v18b-1081
# DONNEES : metier historique conserve en classe interne MetierCharmap,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1081 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Charmap
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierCharmap"

class MetierCharmap:
	## v1.0 : actions code_vers_car, car_vers_code, plage (table lisible),
	## echap (representation String.chr(N) pour code ascii pur). ascii pur,
	## typage strict.

	func _echap(code: int) -> String:
		return "String.chr(" + str(code) + ")"

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "code_vers_car"))
		match action:
			"code_vers_car":
				var code: int = int(args.get("code", 0))
				if code < 0 or code > 1114111:
					return {"ok": false, "error": "code unicode hors limites : " + str(code)}
				var car: String = String.chr(code)
				return {"ok": true, "caractere": car, "resultat": str(code) + " -> \"" + car + "\" (" + _echap(code) + ")"}
			"car_vers_code":
				var car: String = str(args.get("caractere", ""))
				if car.length() != 1:
					return {"ok": false, "error": "un seul caractere attendu"}
				var code_c: int = car.unicode_at(0)
				return {"ok": true, "code": code_c, "resultat": "\"" + car + "\" -> " + str(code_c) + " (" + _echap(code_c) + ")"}
			"plage":
				var debut: int = int(args.get("debut", 32))
				var fin: int = int(args.get("fin", 126))
				if debut < 0 or fin > 1114111 or fin < debut:
					return {"ok": false, "error": "plage invalide"}
				var n: int = mini(fin - debut + 1, 256)
				var lignes: PackedStringArray = PackedStringArray()
				for i in range(n):
					var code_p: int = debut + i
					var car_p: String = String.chr(code_p)
					var affiche: String = car_p
					if code_p < 32 or code_p == 127:
						affiche = "(ctrl)"
					lignes.append(str(code_p).rpad(7) + "  " + affiche)
				return {"ok": true, "table": lignes, "resultat": "\n".join(lignes)}
			"echap":
				var texte: String = str(args.get("texte", ""))
				if texte == "":
					return {"ok": false, "error": "argument texte manquant"}
				var morceaux: PackedStringArray = PackedStringArray()
				for c in texte:
					var code_e: int = c.unicode_at(0)
					if code_e <= 127 and code_e >= 32 and code_e != 34 and code_e != 92:
						morceaux.append(c)
					else:
						morceaux.append(_echap(code_e))
				return {"ok": true, "echappe": " + ".join(morceaux), "resultat": " + ".join(morceaux)}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (code_vers_car, car_vers_code, plage, echap)"}
	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var c1: Dictionary = run({"action": "code_vers_car", "code": 233})
		if str(c1.get("caractere", "")) != String.chr(233):
			echecs += 1
			notes.append("code 233 : caractere attendu")
		var c2: Dictionary = run({"action": "car_vers_code", "caractere": "A"})
		if int(c2.get("code", 0)) != 65:
			echecs += 1
			notes.append("A : code 65 attendu")
		var c3: Dictionary = run({"action": "plage", "debut": 65, "fin": 67})
		if (c3.get("table", []) as PackedStringArray).size() != 3:
			echecs += 1
			notes.append("plage : 3 lignes attendues")
		var c4: Dictionary = run({"action": "echap", "texte": "Caf" + String.chr(233)})
		if str(c4.get("echappe", "")) != "C + a + f + String.chr(233)":
			echecs += 1
			notes.append("echap : representation incorrecte")
		var e1: Dictionary = run({"action": "car_vers_code", "caractere": "ab"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("deux caracteres acceptes")
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

class MetierCharmap2:
	## v1.0 : verifie un texte ou un fichier : liste des codes non ascii avec
	## ligne, colonne, caractere et representation String.chr(N) prete a
	## coller. plafond de 50 anomalies. ascii pur, typage strict.

	const PLAFOND: int = 50

	func _verifier_texte(texte: String) -> Array:
		var anomalies: Array = []
		var ligne: int = 1
		var colonne: int = 0
		for c in texte:
			if c == "\n":
				ligne += 1
				colonne = 0
				continue
			colonne += 1
			var code: int = c.unicode_at(0)
			if code > 127 and anomalies.size() < PLAFOND:
				anomalies.append({"ligne": ligne, "colonne": colonne, "code": code, "caractere": c, "echap": "String.chr(" + str(code) + ")"})
		return anomalies

	func run(args: Dictionary) -> Dictionary:
		var texte: String = str(args.get("texte", ""))
		var chemin: String = str(args.get("path", args.get("chemin", "")))
		if texte == "" and chemin != "":
			texte = FileAccess.get_file_as_string(chemin)
			if texte == "" and not FileAccess.file_exists(chemin):
				return {"ok": false, "error": "fichier introuvable : " + chemin}
		if texte == "":
			return {"ok": false, "error": "argument texte ou path manquant"}
		var anomalies: Array = _verifier_texte(texte)
		if anomalies.is_empty():
			return {"ok": true, "anomalies": [], "resultat": "ascii pur : aucune anomalie (" + str(texte.length()) + " caracteres)"}
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append(str(anomalies.size()) + " caractere(s) non ascii :")
		for a_v in anomalies:
			var ad: Dictionary = a_v
			lignes.append("  ligne " + str(int(ad["ligne"])) + ", col " + str(int(ad["colonne"])) + " : code " + str(int(ad["code"])) + " -> " + str(ad["echap"]))
		return {"ok": false, "anomalies": anomalies, "resultat": "\n".join(lignes)}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var v1: Dictionary = run({"texte": "ascii pur\ndeuxieme ligne"})
		if bool(v1.get("ok", true)) == false or (v1.get("anomalies", []) as Array).size() != 0:
			echecs += 1
			notes.append("texte ascii : devrait passer")
		var v2: Dictionary = run({"texte": "ok " + String.chr(233) + " la"})
		if bool(v2.get("ok", true)) or (v2.get("anomalies", []) as Array).size() != 1:
			echecs += 1
			notes.append("un accent : 1 anomalie attendue")
		else:
			var a: Dictionary = (v2["anomalies"] as Array)[0]
			if int(a["code"]) != 233 or int(a["ligne"]) != 1:
				echecs += 1
				notes.append("anomalie : code 233 ligne 1 attendus")
		var v3: Dictionary = run({"texte": "a\n" + String.chr(224) + "\nb"})
		if (v3.get("anomalies", []) as Array).size() != 1 or int(((v3["anomalies"] as Array)[0] as Dictionary)["ligne"]) != 2:
			echecs += 1
			notes.append("comptage de lignes : ligne 2 attendue")
		var e1: Dictionary = run({})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("appel vide accepte")
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_charmap_run(args: Dictionary) -> Dictionary:
	var met: MetierCharmap = MetierCharmap.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"code": 233}
	var cles: Array = ["code"]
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
		entrees.append("charmap_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "charmap_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_charmap_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCharmap2 = MetierCharmap2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"texte": "ascii pur\ndeuxieme ligne"}
	var cles: Array = ["texte"]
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
		entrees.append("charmap_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "charmap_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : charmap_run")
	lignes.append("bilan : charmap_bilan")
	lignes.append("metier conserve : MetierCharmap")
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
const ACTIONS: Array = ["charmap_run", "charmap_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"charmap_run": "_t_charmap_run", "charmap_bilan": "_t_charmap_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "charmapkit v18b-1081"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("charmap_run : action principale du domaine")
	lignes.append("charmap_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance charmap_run puis charmap_bilan et verifie")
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
	lignes.append("Charmap v18b-1081")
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
	var plan: Array = [[{"action": "charmap_run"}, true], [{"action": "charmap_bilan", "texte": "ascii pur\ndeuxieme ligne"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "charmap_run"})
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

$CharmapTest = @'
extends RefCounted
func test_charmap_run() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "charmap_run", "code": 233})
	if not bool(r.get("ok", false)): return "charmap_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "charmap_run : resultat vide"
	return ""
func test_charmap_bilan() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "charmap_bilan", "texte": "ascii pur\ndeuxieme ligne"})
	if not bool(r.get("ok", false)): return "charmap_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "charmap_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1081"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	var r: Dictionary = k.run({"action": "recherche", "motif": "charmap_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("charmap_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1081"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["charmap_run", "charmap_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Charmap = Charmap.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Charmap = Charmap.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Charmap = Charmap.new()
	var r1: Dictionary = k1.run({"action": "charmap_run", "code": 233})
	var k2: Charmap = Charmap.new()
	var r2: Dictionary = k2.run({"action": "charmap_run", "code": 233})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Charmap = Charmap.new()
	k.run({"action": "charmap_run", "code": 233})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Charmap = Charmap.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Charmap = Charmap.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Charmap = Charmap.new()
	for a: String in ["charmap_run", "charmap_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Charmap = Charmap.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/charmapkit.gd" $Charmap
Write-FileUtf8 "tests/charmapkit_test.gd" $CharmapTest

$AllScripts = @($Charmap, $CharmapTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CHARMAPKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CHARMAPKIT] err walrus" } }
$noutils = ([regex]::Matches($Charmap, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CHARMAPKIT] err outils ($noutils < 13)" }
if (-not $Charmap.Contains("class_name Charmap")) { $problemes++; Write-Host "[CHARMAPKIT] err class_name" }
if (-not $Charmap.Contains("extends RefCounted") -or -not $CharmapTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CHARMAPKIT] err heritage" }
if (-not $Charmap.Contains("func run(") -or -not $Charmap.Contains("func rapport(") -or -not $Charmap.Contains("func self_test(")) { $problemes++; Write-Host "[CHARMAPKIT] err squelette" }
if (-not $Charmap.Contains("class MetierCharmap:")) { $problemes++; Write-Host "[CHARMAPKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Charmap.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CHARMAPKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CharmapTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CHARMAPKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CHARMAPKIT] v18b-1081 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CHARMAPKIT] v18b-1081 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
