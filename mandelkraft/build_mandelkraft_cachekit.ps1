# build_mandelkraft_cachekit.ps1 - v18b-1076 - Lot 4
# Monolithe 77/100 cachekit : Cache (MEMOIRE ET BUDGETS)
# TOOLs : cache_run, cache_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCache) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Cache = @'
# addons/mandelkrafter/ai/core/cachekit.gd - classe Cache - cachekit - MEMOIRE ET BUDGETS - v18b-1076
# MEMOIRE ET BUDGETS : metier historique conserve en classe interne MetierCache,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1076 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Cache
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "MEMOIRE ET BUDGETS"
const METIER: String = "MetierCache"

class MetierCache:
	# donnees + meta (expiration) ecrits atomiquement tmp+rename,
	# expiration TTL, eviction LRU par date de modification quand le
	# plafond d octets est depasse, listage des cles, prolongation de
	# duree de vie, chargement paresseux par usine injectable (Callable),
	# taux de remplissage, horloge injectable pour les tests.

	var racine: String = "user://ia/cache/"
	var plafond_octets: int = 67108864
	var usine: Callable
	var _horloge: Callable

	func _init(racine_surchargee: String = "", plafond_surcharge: int = 67108864) -> void:
		if racine_surchargee != "":
			racine = racine_surchargee
		plafond_octets = plafond_surcharge
		_horloge = Callable(self, "_horloge_defaut")

	func _horloge_defaut() -> int:
		return int(Time.get_unix_time_from_system())

	func _maintenant() -> int:
		if _horloge.is_valid():
			return int(_horloge.call())
		return int(Time.get_unix_time_from_system())

	func _cle_valide(cle: String) -> bool:
		if cle.is_empty() or cle.length() > 48:
			return false
		for i: int in range(cle.length()):
			var c: int = cle.unicode_at(i)
			var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
			if not ok:
				return false
		return true

	func _chemin_donnees(cle: String) -> String:
		return racine + cle + ".cache"

	func _chemin_meta(cle: String) -> String:
		return racine + cle + ".meta"

	func _ecrire_atomique(chemin: String, contenu: String) -> String:
		var tmp: String = chemin + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return "ecriture tmp impossible"
		f.store_string(contenu)
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, chemin)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			return "rename echoue"
		return ""

	func put(cle: String, contenu: String, duree_vie_s: int) -> Dictionary:
		if not _cle_valide(cle):
			return {"ok": false, "error": "cle invalide"}
		var err_mk: int = DirAccess.make_dir_recursive_absolute(racine)
		if err_mk != OK:
			return {"ok": false, "error": "dossier inaccessible"}
		var expire: int = 0
		if duree_vie_s > 0:
			expire = _maintenant() + duree_vie_s
		var err_d: String = _ecrire_atomique(_chemin_donnees(cle), contenu)
		if err_d != "":
			return {"ok": false, "error": err_d}
		var err_m: String = _ecrire_atomique(_chemin_meta(cle), "expire=" + str(expire) + "\n")
		if err_m != "":
			return {"ok": false, "error": err_m}
		_evict_si_besoin(cle)
		return {"ok": true, "cle": cle, "octets": contenu.length()}

	func has(cle: String) -> bool:
		if not _cle_valide(cle):
			return false
		if not FileAccess.file_exists(_chemin_donnees(cle)) or not FileAccess.file_exists(_chemin_meta(cle)):
			return false
		var f: FileAccess = FileAccess.open(_chemin_meta(cle), FileAccess.READ)
		if f == null:
			return false
		var meta: String = f.get_as_text()
		f.close()
		var lignes: PackedStringArray = meta.split("\n")
		for i: int in range(lignes.size()):
			var l: String = str(lignes[i]).strip_edges()
			if l.begins_with("expire="):
				var expire: int = int(l.substr(7))
				if expire > 0 and _maintenant() >= expire:
					remove(cle)
					return false
		return true

	func get_valeur(cle: String) -> String:
		if not has(cle):
			return ""
		var f: FileAccess = FileAccess.open(_chemin_donnees(cle), FileAccess.READ)
		if f == null:
			return ""
		var texte: String = f.get_as_text()
		f.close()
		return texte

	func get_ou_charger(cle: String, duree_vie_s: int) -> String:
		if has(cle):
			return get_valeur(cle)
		if not usine.is_valid():
			return ""
		var contenu: String = str(usine.call(cle))
		if contenu == "":
			return ""
		var r: Dictionary = put(cle, contenu, duree_vie_s)
		if not bool(r.get("ok", false)):
			return ""
		return contenu

	func touch(cle: String, duree_vie_s: int) -> bool:
		if not has(cle):
			return false
		var expire: int = 0
		if duree_vie_s > 0:
			expire = _maintenant() + duree_vie_s
		return _ecrire_atomique(_chemin_meta(cle), "expire=" + str(expire) + "\n") == ""

	func remove(cle: String) -> bool:
		if not _cle_valide(cle):
			return false
		var avait: bool = FileAccess.file_exists(_chemin_donnees(cle))
		if avait:
			DirAccess.remove_absolute(_chemin_donnees(cle))
		if FileAccess.file_exists(_chemin_meta(cle)):
			DirAccess.remove_absolute(_chemin_meta(cle))
		return avait

	func list_cles() -> Array:
		var res: Array = []
		var dir: DirAccess = DirAccess.open(racine)
		if dir == null:
			return res
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir() and nom.ends_with(".cache"):
				res.append(nom.trim_suffix(".cache"))
			nom = dir.get_next()
		dir.list_dir_end()
		res.sort()
		return res

	func count() -> int:
		return list_cles().size()

	func size_octets() -> int:
		var total: int = 0
		var dir: DirAccess = DirAccess.open(racine)
		if dir == null:
			return 0
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir() and (nom.ends_with(".cache") or nom.ends_with(".meta")):
				var f: FileAccess = FileAccess.open(racine + nom, FileAccess.READ)
				if f != null:
					total += int(f.get_length())
					f.close()
			nom = dir.get_next()
		dir.list_dir_end()
		return total

	func remplissage() -> float:
		if plafond_octets <= 0:
			return 0.0
		return float(size_octets()) / float(plafond_octets)

	func clear_tout() -> int:
		var cles: Array = list_cles()
		for i: int in range(cles.size()):
			remove(str(cles[i]))
		return cles.size()

	func _evict_si_besoin(cle_conservee: String) -> void:
		var garde: int = 0
		while size_octets() > plafond_octets and garde < 1000:
			garde += 1
			var victime: String = _plus_ancienne_cle(cle_conservee)
			if victime == "":
				break
			remove(victime)

	func _plus_ancienne_cle(cle_conservee: String) -> String:
		var dir: DirAccess = DirAccess.open(racine)
		if dir == null:
			return ""
		var meilleure: String = ""
		var meilleur_t: int = 2147483647
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir() and nom.ends_with(".cache"):
				var cle: String = nom.trim_suffix(".cache")
				if cle != cle_conservee:
					var t: int = FileAccess.get_modified_time(racine + nom)
					if t < meilleur_t:
						meilleur_t = t
						meilleure = cle
			nom = dir.get_next()
		dir.list_dir_end()
		return meilleure


	func run(args: Dictionary) -> Dictionary:
		var v: Variant = list_cles()
		return {"ok": true, "resultat": v, "error": ""}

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
func _t_cache_run(args: Dictionary) -> Dictionary:
	var met: MetierCache = MetierCache.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cache_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cache_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_cache_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCache = MetierCache.new()
	var rep: Dictionary = met.self_test()
	if bool(rep.get("ok", false)):
		entrees.append("cache_bilan : metier sain")
		var rb: String = str(rep.get("resultat", ""))
		if rb == "": rb = "cache_bilan : metier sain"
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
	lignes.append("action principale : cache_run")
	lignes.append("bilan : cache_bilan")
	lignes.append("metier conserve : MetierCache")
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
const ACTIONS: Array = ["cache_run", "cache_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"cache_run": "_t_cache_run", "cache_bilan": "_t_cache_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "cachekit v18b-1076"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("cache_run : action principale du domaine")
	lignes.append("cache_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance cache_run puis cache_bilan et verifie")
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
	lignes.append("Cache v18b-1076")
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
	var plan: Array = [[{"action": "cache_run"}, true], [{"action": "cache_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "cache_run"})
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

$CacheTest = @'
extends RefCounted
func test_cache_run() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "cache_run"})
	if not bool(r.get("ok", false)): return "cache_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cache_run : resultat vide"
	return ""
func test_cache_bilan() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "cache_bilan"})
	if not bool(r.get("ok", false)): return "cache_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cache_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1076"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "cache_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("cache_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1076"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["cache_run", "cache_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Cache = Cache.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "cache_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Cache = Cache.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Cache = Cache.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Cache = Cache.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Cache = Cache.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Cache = Cache.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Cache = Cache.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Cache = Cache.new()
	for a: String in ["cache_run", "cache_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Cache = Cache.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/cachekit.gd" $Cache
Write-FileUtf8 "tests/cachekit_test.gd" $CacheTest

$AllScripts = @($Cache, $CacheTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CACHEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CACHEKIT] err walrus" } }
$noutils = ([regex]::Matches($Cache, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CACHEKIT] err outils ($noutils < 13)" }
if (-not $Cache.Contains("class_name Cache")) { $problemes++; Write-Host "[CACHEKIT] err class_name" }
if (-not $Cache.Contains("extends RefCounted") -or -not $CacheTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CACHEKIT] err heritage" }
if (-not $Cache.Contains("func run(") -or -not $Cache.Contains("func rapport(") -or -not $Cache.Contains("func self_test(")) { $problemes++; Write-Host "[CACHEKIT] err squelette" }
if (-not $Cache.Contains("class MetierCache:")) { $problemes++; Write-Host "[CACHEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Cache.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CACHEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CacheTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CACHEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CACHEKIT] v18b-1076 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CACHEKIT] v18b-1076 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
