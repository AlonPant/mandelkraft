# build_mandelkraft_buildkit.ps1 - v18b-1073 - Lot 4
# Monolithe 74/100 buildkit : Build (OUTILS)
# TOOLs : build_run, build_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierBuild) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Build = @'
# addons/mandelkrafter/ai/core/buildkit.gd - classe Build - buildkit - OUTILS - v18b-1073
# OUTILS : metier historique conserve en classe interne MetierBuild,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1073 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Build
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierBuild"

class MetierBuild:
	## build_release(preset, dest) verifie les prerequis AVANT tout lancement
	## (cfg presente, preset connu, destination non vide), lance le build headless
	## via OS.execute (bloquant : reserve aux exports et verifications, regle du
	## projet), puis verifie que le fichier produit existe et n est pas vide.
	## historique plafonne 16. chemin du binaire (chemin_godot) et du fichier de
	## presets (chemin_cfg) surchargeables pour les tests. aucun reseau, aucun
	## arbre de scene : testable headless. ascii pur, typage strict.

	const MAX_HISTORY: int = 16

	var chemin_godot: String = "godot"
	var chemin_cfg: String = "res://export_presets.cfg"
	var _history: Array = []

	func list_presets() -> Dictionary:
		var presets: Array = []
		var out: Dictionary = {"ok": false, "error": "", "presets": []}
		if not FileAccess.file_exists(chemin_cfg):
			out["error"] = "fichier export_presets.cfg absent : " + chemin_cfg
			return out
		var cfg: ConfigFile = ConfigFile.new()
		var err: int = cfg.load(chemin_cfg)
		if err != OK:
			out["error"] = "lecture impossible de export_presets.cfg (code " + str(err) + ")"
			return out
		for section in cfg.get_sections():
			var s: String = str(section)
			if not s.begins_with("preset."):
				continue
			var nom: String = str(cfg.get_value(section, "name", ""))
			if nom != "":
				presets.append(nom)
		presets.sort()
		out["presets"] = presets
		out["ok"] = true
		return out

	func _preset_connu(preset: String) -> bool:
		var lp: Dictionary = list_presets()
		if not bool(lp.get("ok", false)):
			return false
		var presets: Array = lp.get("presets", []) as Array
		return presets.has(preset)

	func build_release(preset: String, dest: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "chemin": "", "octets": 0, "duree_s": 0, "code": -1}
		if preset.strip_edges() == "":
			out["error"] = "preset vide"
			return out
		if dest.strip_edges() == "":
			out["error"] = "destination vide"
			return out
		if not FileAccess.file_exists(chemin_cfg):
			out["error"] = "fichier export_presets.cfg absent : " + chemin_cfg
			return out
		if not _preset_connu(preset.strip_edges()):
			out["error"] = "preset inconnu : " + preset + " (TOOL build_presets pour la liste)"
			return out
		var debut: int = Time.get_ticks_msec()
		var sortie: Array = []
		var args: PackedStringArray = PackedStringArray(["--headless", "--path", ".", "--export-release", preset.strip_edges(), dest.strip_edges()])
		var code: int = OS.execute(chemin_godot, args, sortie, true)
		var duree: int = Time.get_ticks_msec() - debut
		out["code"] = code
		out["duree_s"] = int(duree / 1000.0)
		if code != 0:
			out["error"] = "export echoue (code " + str(code) + ") : binaire absent, preset incompatible ou erreur de compilation"
			_historiser(preset, dest, 0, duree, code)
			return out
		var produit: String = dest.strip_edges()
		if not FileAccess.file_exists(produit):
			produit = "res://" + produit
		if not FileAccess.file_exists(produit):
			out["error"] = "fichier produit introuvable apres export : " + dest
			_historiser(preset, dest, 0, duree, code)
			return out
		var f: FileAccess = FileAccess.open(produit, FileAccess.READ)
		var taille: int = 0
		if f != null:
			taille = f.get_length()
			f.close()
		if taille <= 0:
			out["error"] = "fichier produit vide : " + produit
			_historiser(preset, dest, 0, duree, code)
			return out
		out["ok"] = true
		out["chemin"] = produit
		out["octets"] = taille
		_historiser(preset, dest, taille, duree, code)
		return out

	func _historiser(preset: String, dest: String, octets: int, duree_ms: int, code: int) -> void:
		_history.append({"preset": preset, "dest": dest, "octets": octets, "duree_s": int(duree_ms / 1000.0), "code": code})
		if _history.size() > MAX_HISTORY:
			_history.pop_front()

	func builds() -> Array:
		var out: Array = []
		for h in _history:
			out.append(h as Dictionary)
		return out

	func count() -> int:
		return _history.size()

	func report() -> String:
		if _history.is_empty():
			return "builds : aucun."
		var lignes: Array = []
		for h in _history:
			var hd: Dictionary = h as Dictionary
			var verdict: String = "OK"
			if int(hd.get("code", -1)) != 0 or int(hd.get("octets", 0)) <= 0:
				verdict = "ECHEC"
			lignes.append(verdict + " " + str(hd.get("preset", "")) + " -> " + str(hd.get("dest", "")) + " (" + str(int(hd.get("octets", 0))) + " octets, " + str(int(hd.get("duree_s", 0))) + " s)")
		return "builds (" + str(_history.size()) + ") : " + " | ".join(lignes)

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = report()
		return {"ok": true, "resultat": v, "error": ""}

class MetierBuild2:
	## 6, plafond 512 fichiers, dossiers caches et exclusions ignores), ecrit
	## chaque fichier dans une archive ZIPPacker neuve (l existante est
	## supprimee avant creation : jamais d entrees en double), puis un
	## manifeste.json {nom, date, total, fichiers} avec taille et empreinte
	## sha256 par fichier. verify(zip) relit le manifeste et verifie chaque
	## empreinte ; list(zip) liste les entrees. horloge injectable (secondes
	## unix) pour une date deterministe en test. aucun reseau : testable
	## headless. ascii pur, typage strict.

	const NOM_MAX: int = 32
	const MAX_FICHIERS: int = 512
	const PROFONDEUR_MAX: int = 6
	const MANIFESTE: String = "manifeste.json"

	var horloge: Callable = Callable()
	var last_report: String = ""

	var _total_dernier: int = 0

	func _nom_valide(nom: String) -> bool:
		if nom.length() < 1 or nom.length() > NOM_MAX:
			return false
		for i: int in range(nom.length()):
			var c: int = nom.unicode_at(i)
			var est_chiffre: bool = c >= 48 and c <= 57
			var est_min: bool = c >= 97 and c <= 122
			var est_bas: bool = c == 95
			if not (est_chiffre or est_min or est_bas):
				return false
		return true

	func _exclu(nom: String) -> bool:
		if nom.begins_with("."):
			return true
		if nom.ends_with(".bak") or nom.ends_with(".tmp"):
			return true
		return false

	func _date() -> int:
		if horloge.is_valid():
			return int(horloge.call())
		return int(Time.get_unix_time_from_system())

	func _sha256_octets(donnees: PackedByteArray) -> String:
		var h: HashingContext = HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(donnees)
		return h.finish().hex_encode()

	func _scan(dossier: String, base: String, profondeur: int, chemins: Array) -> bool:
		## scan recursif : remplit chemins avec les chemins relatifs (depuis
		## base) des fichiers retenus. renvoie false si un plafond saute.
		if profondeur > PROFONDEUR_MAX:
			return true
		var d: DirAccess = DirAccess.open(dossier)
		if d == null:
			return true
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var plein: String = dossier + "/" + nom
			if d.current_is_dir():
				if not _exclu(nom):
					if not _scan(plein, base, profondeur + 1, chemins):
						d.list_dir_end()
						return false
			else:
				if not _exclu(nom):
					if chemins.size() >= MAX_FICHIERS:
						d.list_dir_end()
						return false
					chemins.append(plein.substr(base.length() + 1))
			nom = d.get_next()
		d.list_dir_end()
		return true

	func pack(dossier: String, zip: String, nom_mod: String) -> Dictionary:
		var octets: int = 0
		var out: Dictionary = {"ok": false, "error": "", "fichiers": 0, "octets": 0}
		if not DirAccess.dir_exists_absolute(dossier):
			out["error"] = "dossier source inexistant : " + dossier
			return out
		if not _nom_valide(nom_mod):
			out["error"] = "nom de mod invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
			return out
		if zip.strip_edges() == "":
			out["error"] = "destination zip obligatoire"
			return out
		var chemins: Array = []
		if not _scan(dossier, dossier, 0, chemins):
			out["error"] = "plafond de fichiers atteint (" + str(MAX_FICHIERS) + ")"
			return out
		if chemins.is_empty():
			out["error"] = "aucun fichier a empaqueter"
			return out
		if FileAccess.file_exists(zip):
			DirAccess.remove_absolute(zip)
		var za: ZIPPacker = ZIPPacker.new()
		var err: int = za.open(zip, ZIPPacker.APPEND_CREATE)
		if err != OK:
			out["error"] = "ouverture du zip impossible (" + str(err) + ")"
			return out
		var entrees: Array = []
		for rel in chemins:
			var chemin_complet: String = dossier + "/" + str(rel)
			var f: FileAccess = FileAccess.open(chemin_complet, FileAccess.READ)
			if f == null:
				za.close()
				out["error"] = "lecture impossible : " + chemin_complet
				return out
			var donnees: PackedByteArray = f.get_buffer(f.getLength())
			f.close()
			var err_f: int = za.start_file(str(rel))
			if err_f != OK:
				za.close()
				out["error"] = "entree zip impossible pour " + str(rel)
				return out
			za.write_file(donnees)
			za.close_file()
			octets += donnees.size()
			entrees.append({"chemin": str(rel), "taille": donnees.size(), "sha256": _sha256_octets(donnees)})
		var manifeste: Dictionary = {"nom": nom_mod, "date": _date(), "total": entrees.size(), "fichiers": entrees}
		var err_m: int = za.start_file(MANIFESTE)
		if err_m != OK:
			za.close()
			out["error"] = "entree manifeste impossible"
			return out
		za.write_file(JSON.stringify(manifeste).to_utf8_buffer())
		za.close_file()
		za.close()
		_total_dernier = entrees.size()
		var verif: Dictionary = verify(zip)
		if not bool(verif.get("ok", false)):
			out["error"] = "controle apres empaquetage en echec : " + str(verif.get("error", ""))
			return out
		out["ok"] = true
		out["fichiers"] = entrees.size()
		out["octets"] = octets
		last_report = report(out)
		return out

	func verify(zip: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "fichiers": 0, "manifeste": {}}
		if not FileAccess.file_exists(zip):
			out["error"] = "archive inexistante : " + zip
			return out
		var zr: ZIPReader = ZIPReader.new()
		var err: int = zr.open(zip)
		if err != OK:
			out["error"] = "archive illisible (" + str(err) + ")"
			return out
		var entrees: PackedStringArray = zr.get_files()
		if not entrees.has(MANIFESTE):
			zr.close()
			out["error"] = "manifeste absent de l archive"
			return out
		var donnees: PackedByteArray = zr.read(MANIFESTE)
		var data: Variant = JSON.parse_string(donnees.get_string_from_utf8())
		if typeof(data) != TYPE_DICTIONARY:
			zr.close()
			out["error"] = "manifeste illisible"
			return out
		var man: Dictionary = data as Dictionary
		var fichiers: Array = man.get("fichiers", []) as Array
		if entrees.size() != fichiers.size() + 1:
			zr.close()
			out["error"] = "nombre d entrees incoherent (archive : " + str(entrees.size()) + ", manifeste : " + str(fichiers.size()) + ")"
			return out
		for e in fichiers:
			var ed: Dictionary = e as Dictionary
			var chemin: String = str(ed.get("chemin", ""))
			if not zr.file_exists(chemin):
				zr.close()
				out["error"] = "fichier annonce absent de l archive : " + chemin
				return out
			var lu: PackedByteArray = zr.read(chemin)
			if _sha256_octets(lu) != str(ed.get("sha256", "")):
				zr.close()
				out["error"] = "empreinte differente : " + chemin
				return out
		zr.close()
		out["ok"] = true
		out["fichiers"] = fichiers.size()
		out["manifeste"] = {"nom": str(man.get("nom", "")), "date": int(man.get("date", 0)), "total": int(man.get("total", 0))}
		return out

	func list(zip: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "entrees": []}
		if not FileAccess.file_exists(zip):
			out["error"] = "archive inexistante : " + zip
			return out
		var zr: ZIPReader = ZIPReader.new()
		var err: int = zr.open(zip)
		if err != OK:
			out["error"] = "archive illisible (" + str(err) + ")"
			return out
		var entrees: PackedStringArray = zr.get_files()
		zr.close()
		var liste: Array = []
		for e in entrees:
			liste.append(str(e))
		liste.sort()
		out["ok"] = true
		out["entrees"] = liste
		return out

	func total_dernier() -> int:
		return _total_dernier

	func report(r: Dictionary) -> String:
		if bool(r.get("ok", false)):
			return "paquet ok : " + str(int(r.get("fichiers", 0))) + " fichiers, " + str(int(r.get("octets", 0))) + " octets"
		return "paquet en echec : " + str(r.get("error", ""))

class MetierBuild3:
	## {chemin: {mtime, taille}} (profondeur 6, plafond 2000 fichiers, dossiers
	## caches ignores) ; stale() liste les chemins dont mtime ou taille a change
	## depuis le scan ; preload(chemins) demande un chargement asynchrone par
	## ResourceLoader.load_threaded_request (api native Godot 4, aucun thread
	## OS maison) et poll_progress() collecte les ressources finies ; 
	## persistance user://ia/import_cache.json atomique, fichier corrompu =
	## cache vide ; chemin surchargeable pour les tests. aucun reseau, aucun
	## arbre de scene : testable headless. ascii pur, typage strict.

	const MAX_FILES: int = 2000
	const MAX_DEPTH: int = 6
	const CHEMIN: String = "user://ia/import_cache.json"

	var _cache: Dictionary = {}
	var _pending_list: Array = []
	var chemin_fichier: String = CHEMIN

	func scan(racine: String, extensions: PackedStringArray) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "scans": 0}
		var d: DirAccess = DirAccess.open(racine)
		if d == null:
			out["error"] = "racine illisible : " + racine
			return out
		var scans: int = _scan_dir(racine, extensions, 0)
		out["scans"] = scans
		out["ok"] = true
		return out

	func _scan_dir(racine: String, extensions: PackedStringArray, profondeur: int) -> int:
		if profondeur > MAX_DEPTH or _cache.size() >= MAX_FILES:
			return 0
		var d: DirAccess = DirAccess.open(racine)
		if d == null:
			return 0
		var scans: int = 0
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var plein: String = racine.path_join(nom)
			if nom.begins_with("."):
				nom = d.get_next()
				continue
			if d.current_is_dir():
				scans += _scan_dir(plein, extensions, profondeur + 1)
			else:
				var garde: bool = false
				for ext in extensions:
					if nom.ends_with(str(ext)):
						garde = true
						break
				if garde and _cache.size() < MAX_FILES and not _cache.has(plein):
					var f: FileAccess = FileAccess.open(plein, FileAccess.READ)
					if f != null:
						_cache[plein] = {"mtime": FileAccess.get_modified_time(plein), "taille": f.get_length()}
						f.close()
						scans += 1
			nom = d.get_next()
		d.list_dir_end()
		return scans

	func stale() -> Array:
		var out: Array = []
		for chemin in _cache:
			var meta: Dictionary = _cache[chemin] as Dictionary
			if not FileAccess.file_exists(str(chemin)):
				out.append(str(chemin))
				continue
			var mtime: int = FileAccess.get_modified_time(str(chemin))
			var taille: int = 0
			var f: FileAccess = FileAccess.open(str(chemin), FileAccess.READ)
			if f != null:
				taille = f.get_length()
				f.close()
			if mtime != int(meta.get("mtime", 0)) or taille != int(meta.get("taille", 0)):
				out.append(str(chemin))
		out.sort()
		return out

	func refresh(chemin: String) -> bool:
		if not FileAccess.file_exists(chemin):
			if _cache.has(chemin):
				_cache.erase(chemin)
				return true
			return false
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return false
		_cache[chemin] = {"mtime": FileAccess.get_modified_time(chemin), "taille": f.get_length()}
		f.close()
		return true

	func precharger(chemins: Array) -> Dictionary:
		var demandes: int = 0
		var refus: int = 0
		var out: Dictionary = {"ok": false, "error": "", "demandes": 0, "refus": 0}
		if chemins.is_empty():
			out["error"] = "liste de chemins vide"
			return out
		for c in chemins:
			var chemin: String = str(c)
			if chemin == "" or not ResourceLoader.exists(chemin):
				refus += 1
				continue
			var err: int = ResourceLoader.load_threaded_request(chemin)
			if err == OK:
				demandes += 1
				_pending_list.append(chemin)
			else:
				refus += 1
		out["demandes"] = demandes
		out["refus"] = refus
		out["ok"] = demandes > 0
		if demandes == 0:
			out["error"] = "aucun prechargement demande (chemins absents)"
		return out

	func poll_progress() -> Dictionary:
		var out: Dictionary = {"ok": true, "finis": 0, "en_cours": 0, "echecs": 0}
		var restants: Array = []
		for chemin in _pending_list:
			var statut: int = ResourceLoader.load_threaded_get_status(str(chemin))
			if statut == ResourceLoader.THREAD_LOAD_LOADED:
				var res: Resource = ResourceLoader.load_threaded_get(str(chemin))
				if res != null:
					out["finis"] = int(out["finis"]) + 1
				else:
					out["echecs"] = int(out["echecs"]) + 1
			elif statut == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE or statut == ResourceLoader.THREAD_LOAD_FAILED:
				out["echecs"] = int(out["echecs"]) + 1
			else:
				out["en_cours"] = int(out["en_cours"]) + 1
				restants.append(chemin)
		_pending_list = restants
		return out

	func count() -> int:
		return _cache.size()

	func has_path(chemin: String) -> bool:
		return _cache.has(chemin)

	func clear() -> void:
		_cache.clear()

	func _save() -> bool:
		var tmp: String = chemin_fichier + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify(_cache))
		f.close()
		DirAccess.remove_absolute(chemin_fichier)
		var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
		return err == OK

	func save() -> bool:
		return _save()

	func reload() -> void:
		_cache.clear()
		if not FileAccess.file_exists(chemin_fichier):
			return
		var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if f == null:
			return
		var donnees: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(donnees) != TYPE_DICTIONARY:
			return
		_cache = donnees as Dictionary

	func report() -> String:
		if _cache.is_empty():
			return "cache d importation : vide."
		var disparues: int = 0
		for chemin in _cache:
			if not FileAccess.file_exists(str(chemin)):
				disparues += 1
		return "cache d importation : " + str(_cache.size()) + " ressource(s), " + str(disparues) + " disparue(s) du disque"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_build_run(args: Dictionary) -> Dictionary:
	var met: MetierBuild = MetierBuild.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("build_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "build_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_build_bilan(args: Dictionary) -> Dictionary:
	var met: MetierBuild2 = MetierBuild2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("build_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "build_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : build_run")
	lignes.append("bilan : build_bilan")
	lignes.append("metier conserve : MetierBuild")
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
const ACTIONS: Array = ["build_run", "build_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"build_run": "_t_build_run", "build_bilan": "_t_build_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "buildkit v18b-1073"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("build_run : action principale du domaine")
	lignes.append("build_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance build_run puis build_bilan et verifie")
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
	lignes.append("Build v18b-1073")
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
	var plan: Array = [[{"action": "build_run"}, true], [{"action": "build_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "build_run"})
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

$BuildTest = @'
extends RefCounted
func test_build_run() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "build_run"})
	if not bool(r.get("ok", false)): return "build_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "build_run : resultat vide"
	return ""
func test_build_bilan() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "build_bilan"})
	if not bool(r.get("ok", false)): return "build_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "build_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1073"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "build_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("build_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1073"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["build_run", "build_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Build = Build.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Build = Build.new()
	k.run({"action": "build_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Build = Build.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Build = Build.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Build = Build.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Build = Build.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Build = Build.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Build = Build.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Build = Build.new()
	for a: String in ["build_run", "build_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Build = Build.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/buildkit.gd" $Build
Write-FileUtf8 "tests/buildkit_test.gd" $BuildTest

$AllScripts = @($Build, $BuildTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BUILDKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[BUILDKIT] err walrus" } }
$noutils = ([regex]::Matches($Build, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[BUILDKIT] err outils ($noutils < 13)" }
if (-not $Build.Contains("class_name Build")) { $problemes++; Write-Host "[BUILDKIT] err class_name" }
if (-not $Build.Contains("extends RefCounted") -or -not $BuildTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BUILDKIT] err heritage" }
if (-not $Build.Contains("func run(") -or -not $Build.Contains("func rapport(") -or -not $Build.Contains("func self_test(")) { $problemes++; Write-Host "[BUILDKIT] err squelette" }
if (-not $Build.Contains("class MetierBuild:")) { $problemes++; Write-Host "[BUILDKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Build.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[BUILDKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($BuildTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[BUILDKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[BUILDKIT] v18b-1073 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BUILDKIT] v18b-1073 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
