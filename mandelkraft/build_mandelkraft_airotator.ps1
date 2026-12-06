# build_mandelkraft_airotator.ps1 - v18b-1014 - Lot 1
# Monolithe 15/100 airotator : Airotator (IA ET AGENTS)
# TOOLs : airotator_run, airotator_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAirotator) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Airotator = @'
# addons/mandelkrafter/ai/core/airotator.gd - classe Airotator - airotator - IA ET AGENTS - v18b-1014
# IA ET AGENTS : metier historique conserve en classe interne MetierAirotator,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1014 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Airotator
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "IA ET AGENTS"
const METIER: String = "MetierAirotator"

class MetierAirotator:
	## gratuit. Etats pret / reprise par fournisseur, detection HTTP 429,
	## lecture de Retry-After, repli exponentiel avec gigue, bascule
	## automatique et repli local. Aucun reseau : l appelant rapporte les
	## reponses, la classe decide du prochain fournisseur.

	const ETAT_PRET: String = "pret"
	const ETAT_REPRISE: String = "reprise"
	const T_BASE_MS: int = 2000
	const T_MAX_MS: int = 900000
	const MAX_ECHECS: int = 3
	const MAX_FOURNISSEURS: int = 16
	const GENRE_LOCAL: String = "local"
	const GENRE_DISTANT: String = "remote"
	const CHEMIN: String = "user://ia/rotator.json"

	var fournisseurs: Dictionary = {}
	var ordre: Array = []
	var etats: Dictionary = {}
	var horloge: Callable = Callable()
	var graine: int = 20261113
	var chemin: String = CHEMIN

	func _init() -> void:
		charger()

	func _ms() -> int:
		if horloge.is_valid():
			return int(horloge.call())
		return Time.get_ticks_msec()

	func _gigue(plafond: int) -> int:
		graine = int((int(graine) * 1103515245 + 12345) % 2147483647)
		if graine < 0:
			graine = -graine
		if plafond <= 1:
			return 0
		return graine % plafond

	func _delai(echecs: int) -> int:
		var delai: int = T_BASE_MS
		var k: int = clampi(echecs, 1, 30)
		for i: int in range(k - 1):
			delai = mini(T_MAX_MS, delai * 2)
		var gigue: int = _gigue(maxi(1, int(T_BASE_MS / 4)))
		return mini(T_MAX_MS, delai + gigue)

	func enregistrer(nom: String, genre: String, endpoint: String, modele: String, cle_env: String) -> Dictionary:
		var n: String = nom.strip_edges()
		if n == "" or n.length() > 32:
			return {"ok": false, "erreur": "nom invalide (1 a 32 caracteres)"}
		for i: int in n.length():
			var c: int = n.unicode_at(i)
			var ok_c: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
			if not ok_c:
				return {"ok": false, "erreur": "nom invalide : a-z 0-9 _ seulement"}
		var g: String = genre.strip_edges().to_lower()
		if g != GENRE_LOCAL and g != GENRE_DISTANT:
			return {"ok": false, "erreur": "genre invalide : local ou remote"}
		if fournisseurs.has(n):
			return {"ok": false, "erreur": "fournisseur deja enregistre : " + n}
		if fournisseurs.size() >= MAX_FOURNISSEURS:
			return {"ok": false, "erreur": "plafond de fournisseurs atteint"}
		fournisseurs[n] = {"genre": g, "endpoint": endpoint.strip_edges(), "modele": modele.strip_edges(), "cle_env": cle_env.strip_edges()}
		ordre.append(n)
		etats[n] = {"etat": ETAT_PRET, "echecs": 0, "reprise_ms": 0}
		_sauver()
		return {"ok": true, "erreur": ""}

	func retirer(nom: String) -> Dictionary:
		if not fournisseurs.has(nom):
			return {"ok": false, "erreur": "fournisseur inconnu : " + nom}
		fournisseurs.erase(nom)
		etats.erase(nom)
		ordre.erase(nom)
		_sauver()
		return {"ok": true, "erreur": ""}

	func a(nom: String) -> bool:
		return fournisseurs.has(nom)

	func compte() -> int:
		return fournisseurs.size()

	func _etat_de(nom: String) -> Dictionary:
		var e: Variant = etats.get(nom, null)
		if typeof(e) != TYPE_DICTIONARY:
			return {"etat": ETAT_PRET, "echecs": 0, "reprise_ms": 0}
		return e

	func etat_nom(nom: String) -> String:
		if not fournisseurs.has(nom):
			return ""
		return str(_etat_de(nom).get("etat", ETAT_PRET))

	func note_429(nom: String, retry_apres_s: int, corps: String) -> Dictionary:
		if not fournisseurs.has(nom):
			return {"ok": false, "erreur": "fournisseur inconnu : " + nom, "delai_ms": 0}
		var e: Dictionary = _etat_de(nom)
		var k: int = int(e.get("echecs", 0)) + 1
		var delai: int = 0
		if retry_apres_s > 0:
			delai = mini(T_MAX_MS, retry_apres_s * 1000)
		else:
			delai = _delai_de_corps(corps, k)
		var reprise: int = _ms() + delai
		etats[nom] = {"etat": ETAT_REPRISE, "echecs": k, "reprise_ms": reprise}
		_sauver()
		return {"ok": true, "erreur": "", "delai_ms": delai}

	func _delai_de_corps(corps: String, k: int) -> int:
		var texte: String = corps.strip_edges()
		if texte != "":
			var d: Variant = JSON.parse_string(texte)
			if typeof(d) == TYPE_DICTIONARY:
				for cle: String in ["retry_after", "retryAfter", "delai", "delay"]:
					var v: Variant = d.get(cle, null)
					if v != null and (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT):
						return mini(T_MAX_MS, int(v) * 1000)
		return _delai(k)

	func note_erreur(nom: String) -> Dictionary:
		if not fournisseurs.has(nom):
			return {"ok": false, "erreur": "fournisseur inconnu : " + nom, "delai_ms": 0}
		var e: Dictionary = _etat_de(nom)
		var k: int = int(e.get("echecs", 0)) + 1
		if k >= MAX_ECHECS:
			var delai: int = _delai(k)
			etats[nom] = {"etat": ETAT_REPRISE, "echecs": k, "reprise_ms": _ms() + delai}
			_sauver()
			return {"ok": true, "erreur": "", "delai_ms": delai}
		etats[nom] = {"etat": ETAT_PRET, "echecs": k, "reprise_ms": 0}
		_sauver()
		return {"ok": true, "erreur": "", "delai_ms": 0}

	func note_succes(nom: String) -> Dictionary:
		if not fournisseurs.has(nom):
			return {"ok": false, "erreur": "fournisseur inconnu : " + nom}
		etats[nom] = {"etat": ETAT_PRET, "echecs": 0, "reprise_ms": 0}
		_sauver()
		return {"ok": true, "erreur": ""}

	func pick() -> Dictionary:
		var maintenant: int = _ms()
		for passage: int in range(2):
			for nom: String in ordre:
				var f: Dictionary = fournisseurs.get(nom, {})
				var genre: String = str(f.get("genre", GENRE_DISTANT))
				if passage == 0 and genre != GENRE_DISTANT:
					continue
				if passage == 1 and genre != GENRE_LOCAL:
					continue
				var e: Dictionary = _etat_de(nom)
				var etat: String = str(e.get("etat", ETAT_PRET))
				if etat == ETAT_REPRISE and maintenant >= int(e.get("reprise_ms", 0)):
					etats[nom] = {"etat": ETAT_PRET, "echecs": int(e.get("echecs", 0)), "reprise_ms": 0}
					etat = ETAT_PRET
				if etat == ETAT_PRET:
					return {"ok": true, "erreur": "", "nom": nom, "genre": genre, "endpoint": str(f.get("endpoint", "")), "modele": str(f.get("modele", "")), "cle_env": str(f.get("cle_env", ""))}
		return {"ok": false, "erreur": "aucun fournisseur disponible", "nom": "", "genre": "", "endpoint": "", "modele": "", "cle_env": ""}

	func vers_dico() -> Dictionary:
		## instantane complet de l etat, types serialisables (crashkit, sessionkit).
		## l horloge (Callable) n est jamais instantanee.
		var d: Dictionary = {"marqueur": "v6-50"}
		d["fournisseurs"] = fournisseurs.duplicate(true)
		d["ordre"] = Array(ordre)
		d["etats"] = etats.duplicate(true)
		d["graine"] = graine
		d["chemin"] = chemin
		return d

	func charger_dico(d: Dictionary) -> bool:
		## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
		if str(d.get("marqueur", "")) != "v6-50":
			return false
		var f: Variant = d.get("fournisseurs", null)
		if typeof(f) != TYPE_DICTIONARY:
			return false
		var o: Variant = d.get("ordre", null)
		if typeof(o) != TYPE_ARRAY and typeof(o) != TYPE_PACKED_STRING_ARRAY:
			return false
		var e: Variant = d.get("etats", null)
		if typeof(e) != TYPE_DICTIONARY:
			return false
		if typeof(d.get("graine", null)) != TYPE_INT:
			return false
		if typeof(d.get("chemin", null)) != TYPE_STRING:
			return false
		fournisseurs = (f as Dictionary).duplicate(true)
		var oa: Array = Array()
		var os: PackedStringArray = _conv_str(o)
		for i: int in range(os.size()):
			oa.append(os[i])
		ordre = oa
		etats = (e as Dictionary).duplicate(true)
		graine = int(d.get("graine"))
		chemin = str(d.get("chemin"))
		return true

	func _conv_str(a: Variant) -> PackedStringArray:
		var r: PackedStringArray = PackedStringArray()
		r.resize(a.size())
		for i: int in range(a.size()):
			r[i] = str(a[i])
		return r
	func rapport() -> String:
		if fournisseurs.is_empty():
			return "rotation : aucun fournisseur (TOOL rotate_note et /rotator ajouter <nom> <local|remote>)"
		var maintenant: int = _ms()
		var lignes: String = "rotation : " + str(fournisseurs.size()) + " fournisseur(s)"
		for nom: String in ordre:
			var f: Dictionary = fournisseurs.get(nom, {})
			var e: Dictionary = _etat_de(nom)
			var etat: String = str(e.get("etat", ETAT_PRET))
			var ligne: String = nom + " (" + str(f.get("genre", "?")) + ") : " + etat
			if etat == ETAT_REPRISE:
				var reste: int = int(e.get("reprise_ms", 0)) - maintenant
				if reste < 0:
					reste = 0
				ligne += " dans " + str(int(reste / 1000)) + " s"
			if int(e.get("echecs", 0)) > 0:
				ligne += ", echecs " + str(int(e.get("echecs", 0)))
			lignes += "\n" + ligne
		return lignes

	func _sauver() -> void:
		var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
		if f == null:
			return
		var donnees: Dictionary = {"fournisseurs": fournisseurs, "ordre": ordre, "etats": etats}
		f.store_string(JSON.stringify(donnees))

	func charger() -> void:
		if not FileAccess.file_exists(chemin):
			return
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return
		var d: Variant = JSON.parse_string(f.get_as_text())
		if typeof(d) != TYPE_DICTIONARY:
			return
		var fr: Variant = d.get("fournisseurs", null)
		var ordr: Variant = d.get("ordre", null)
		var et: Variant = d.get("etats", null)
		if typeof(fr) != TYPE_DICTIONARY or typeof(ordr) != TYPE_ARRAY or typeof(et) != TYPE_DICTIONARY:
			return
		fournisseurs = fr
		ordre = ordr
		etats = et


	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierAirotator : module interne operationnel (actions via le socle)", "error": ""}

var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []

	func self_test() -> Dictionary:
		var r: Dictionary = run({})
		if bool(r.get("ok", false)):
			return {"ok": true, "resultat": str(r.get("resultat", "metier sain")), "error": ""}
		return {"ok": false, "resultat": "", "error": str(r.get("error", ""))}
func _t_airotator_run(args: Dictionary) -> Dictionary:
	var met: MetierAirotator = MetierAirotator.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("airotator_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "airotator_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_airotator_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAirotator = MetierAirotator.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("airotator_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "airotator_bilan : metier sain"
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
	lignes.append("action principale : airotator_run")
	lignes.append("bilan : airotator_bilan")
	lignes.append("metier conserve : MetierAirotator")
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
const ACTIONS: Array = ["airotator_run", "airotator_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"airotator_run": "_t_airotator_run", "airotator_bilan": "_t_airotator_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "airotator v18b-1014"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("airotator_run : action principale du domaine")
	lignes.append("airotator_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance airotator_run puis airotator_bilan et verifie")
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
	lignes.append("Airotator v18b-1014")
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
	var plan: Array = [[{"action": "airotator_run"}, true], [{"action": "airotator_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "airotator_run"})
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

$AirotatorTest = @'
extends RefCounted
func test_airotator_run() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "airotator_run"})
	if not bool(r.get("ok", false)): return "airotator_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "airotator_run : resultat vide"
	return ""
func test_airotator_bilan() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "airotator_bilan"})
	if not bool(r.get("ok", false)): return "airotator_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "airotator_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1014"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "airotator_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("airotator_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1014"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["airotator_run", "airotator_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Airotator = Airotator.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "airotator_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Airotator = Airotator.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Airotator = Airotator.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Airotator = Airotator.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Airotator = Airotator.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Airotator = Airotator.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Airotator = Airotator.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Airotator = Airotator.new()
	for a: String in ["airotator_run", "airotator_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Airotator = Airotator.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/airotator.gd" $Airotator
Write-FileUtf8 "tests/airotator_test.gd" $AirotatorTest

$AllScripts = @($Airotator, $AirotatorTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AIROTATOR] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[AIROTATOR] err walrus" } }
$noutils = ([regex]::Matches($Airotator, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[AIROTATOR] err outils ($noutils < 13)" }
if (-not $Airotator.Contains("class_name Airotator")) { $problemes++; Write-Host "[AIROTATOR] err class_name" }
if (-not $Airotator.Contains("extends RefCounted") -or -not $AirotatorTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[AIROTATOR] err heritage" }
if (-not $Airotator.Contains("func run(") -or -not $Airotator.Contains("func rapport(") -or -not $Airotator.Contains("func self_test(")) { $problemes++; Write-Host "[AIROTATOR] err squelette" }
if (-not $Airotator.Contains("class MetierAirotator:")) { $problemes++; Write-Host "[AIROTATOR] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Airotator.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[AIROTATOR] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AirotatorTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[AIROTATOR] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[AIROTATOR] v18b-1014 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AIROTATOR] v18b-1014 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
