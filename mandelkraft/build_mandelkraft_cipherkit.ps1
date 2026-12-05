# build_mandelkraft_cipherkit.ps1 - v18b-1082 - Lot 5
# Monolithe 83/100 cipherkit : Cipher (QUALITE ET SECURITE)
# TOOLs : cipher_run, cipher_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCipher) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Cipher = @'
# addons/mandelkrafter/ai/core/cipherkit.gd - classe Cipher - cipherkit - QUALITE ET SECURITE - v18b-1082
# QUALITE ET SECURITE : metier historique conserve en classe interne MetierCipher,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1082 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Cipher
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "QUALITE ET SECURITE"
const METIER: String = "MetierCipher"

class MetierCipher:
	## v1.0 : decalage -25..25 (normalise modulo 26), majuscules et
	## minuscules preservees, autres caracteres inchanges. rot13 = decalage
	## 13. Plafond 10000 caracteres. Calcul pur : aucune ecriture fichier.
	## ascii pur, typage strict.

	const PLAFOND: int = 10000

	func run(args: Dictionary) -> Dictionary:
		var texte: String = String(args.get("texte", ""))
		var decalage: int = int(args.get("decalage", 13))
		if texte == "":
			return {"ok": false, "error": "argument texte requis"}
		if texte.length() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
		var d: int = ((decalage % 26) + 26) % 26
		var sortie: String = ""
		for c in texte:
			var code: int = c.unicode_at(0)
			if code >= 65 and code <= 90:
				sortie += String.chr(65 + (code - 65 + d) % 26)
			elif code >= 97 and code <= 122:
				sortie += String.chr(97 + (code - 97 + d) % 26)
			else:
				sortie += String(c)
		return {"ok": true, "texte": sortie, "resultat": sortie}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"texte": "Hello, World!", "decalage": 3})
		if String(r.get("texte", "")) != "Khoor, Zruog!":
			echecs += 1
			notes.append("decalage 3 : attendu Khoor, Zruog!")
		var r2: Dictionary = run({"texte": "Khoor", "decalage": -3})
		if String(r2.get("texte", "")) != "Hello":
			echecs += 1
			notes.append("dechiffre : attendu Hello")
		var r3: Dictionary = run({"texte": "Nyrk", "decalage": 13})
		if String(r3.get("texte", "")) != "Alex" :
			echecs += 1
			notes.append("rot13 avec rebouclage : attendu Alex")
		var e1: Dictionary = run({"texte": "", "decalage": 1})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("texte vide accepte")
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierCipher2:
	## v1.0 : cle alphabetique (A-Z requis), les caracteres non alphabetiques
	## du texte ne consomment pas de position de cle. Plafond 10000
	## caracteres. Chiffrement classique : PAS un outil de securite.
	## Calcul pur : aucune ecriture fichier. ascii pur, typage strict.

	const PLAFOND: int = 10000

	func run(args: Dictionary) -> Dictionary:
		var texte: String = String(args.get("texte", ""))
		var cle: String = String(args.get("cle", "")).to_upper().strip_edges()
		var dechiffrer: bool = bool(args.get("dechiffrer", false))
		if texte == "":
			return {"ok": false, "error": "argument texte requis"}
		if cle == "":
			return {"ok": false, "error": "argument cle requis (lettres A-Z)"}
		if texte.length() > PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " caracteres depasse"}
		for c in cle:
			if String(c) < "A" or String(c) > "Z":
				return {"ok": false, "error": "cle invalide (lettres A-Z uniquement) : " + cle}
		var sortie: String = ""
		var k: int = 0
		for c in texte:
			var code: int = c.unicode_at(0)
			var dec: int = cle.unicode_at(k % cle.length()) - 65
			if dechiffrer:
				dec = 26 - dec
			if code >= 65 and code <= 90:
				sortie += String.chr(65 + (code - 65 + dec) % 26)
				k += 1
			elif code >= 97 and code <= 122:
				sortie += String.chr(97 + (code - 97 + dec) % 26)
				k += 1
			else:
				sortie += String(c)
		return {"ok": true, "texte": sortie, "resultat": sortie}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var r: Dictionary = run({"texte": "ATTACQUEZAUREL", "cle": "LEMON"})
		if String(r.get("texte", "")) != "LXFOPVEFRNHR":
			echecs += 1
			notes.append("exemple classique : attendu LXFOPVEFRNHR, obtenu " + String(r.get("texte", "")))
		var r2: Dictionary = run({"texte": "LXFOPVEFRNHR", "cle": "LEMON", "dechiffrer": true})
		if String(r2.get("texte", "")) != "ATTACQUEZAUREL":
			echecs += 1
			notes.append("dechiffre : attendu ATTACQUEZAUREL")
		var e1: Dictionary = run({"texte": "x", "cle": "AB1"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("cle avec chiffre acceptee")
		return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_cipher_run(args: Dictionary) -> Dictionary:
	var met: MetierCipher = MetierCipher.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"texte": "Hello, "decalage": 3}
	var cles: Array = ["texte", "decalage"]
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
		entrees.append("cipher_run : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cipher_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_cipher_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCipher2 = MetierCipher2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"texte": "ATTACQUEZAUREL", "cle": "LEMON"}
	var cles: Array = ["texte", "cle"]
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
		entrees.append("cipher_bilan : ok")
	var rep: String = String(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cipher_bilan : " + rn + " = " + String(r[rk[ri]])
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
	lignes.append("action principale : cipher_run")
	lignes.append("bilan : cipher_bilan")
	lignes.append("metier conserve : MetierCipher")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "cipher_run"})
	var rb: Dictionary = run({"action": "cipher_bilan"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : cipher_run refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : cipher_bilan refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("cipher_run : " + str(va.length()) + " caracteres")
	lignes.append("cipher_bilan : " + str(vb.length()) + " caracteres")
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
const ACTIONS: Array = ["cipher_run", "cipher_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"cipher_run": "_t_cipher_run", "cipher_bilan": "_t_cipher_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "cipherkit v18b-1082"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("cipher_run : action principale du domaine")
	lignes.append("cipher_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance cipher_run puis cipher_bilan et verifie")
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
	lignes.append("Cipher v18b-1082")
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
	var plan: Array = [[{"action": "cipher_run", "texte": ""}, true], [{"action": "cipher_bilan", "texte": "ATTACQUEZAUREL", "cle": "LEMON"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "cipher_run"})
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

$CipherTest = @'
extends RefCounted
func test_cipher_run() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	if not bool(r.get("ok", false)): return "cipher_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "cipher_run : resultat vide"
	return ""
func test_cipher_bilan() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "cipher_bilan", "texte": "ATTACQUEZAUREL", "cle": "LEMON"})
	if not bool(r.get("ok", false)): return "cipher_bilan : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "cipher_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1082"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var r: Dictionary = k.run({"action": "recherche", "motif": "cipher_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("cipher_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-1082"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["cipher_run", "cipher_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Cipher = Cipher.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Cipher = Cipher.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Cipher = Cipher.new()
	var r1: Dictionary = k1.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	var k2: Cipher = Cipher.new()
	var r2: Dictionary = k2.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Cipher = Cipher.new()
	k.run({"action": "cipher_run", "texte": "Hello, "decalage": 3})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Cipher = Cipher.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Cipher = Cipher.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Cipher = Cipher.new()
	for a: String in ["cipher_run", "cipher_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: Cipher = Cipher.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/cipherkit.gd" $Cipher
Write-FileUtf8 "tests/cipherkit_test.gd" $CipherTest

$AllScripts = @($Cipher, $CipherTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CIPHERKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CIPHERKIT] err walrus" } }
$noutils = ([regex]::Matches($Cipher, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CIPHERKIT] err outils ($noutils < 13)" }
if (-not $Cipher.Contains("class_name Cipher")) { $problemes++; Write-Host "[CIPHERKIT] err class_name" }
if (-not $Cipher.Contains("extends RefCounted") -or -not $CipherTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CIPHERKIT] err heritage" }
if (-not $Cipher.Contains("func run(") -or -not $Cipher.Contains("func rapport(") -or -not $Cipher.Contains("func self_test(")) { $problemes++; Write-Host "[CIPHERKIT] err squelette" }
if (-not $Cipher.Contains("class MetierCipher:")) { $problemes++; Write-Host "[CIPHERKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Cipher.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CIPHERKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CipherTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CIPHERKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CIPHERKIT] v18b-1082 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CIPHERKIT] v18b-1082 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
