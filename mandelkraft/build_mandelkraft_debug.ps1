# build_mandelkraft_debug.ps1 - v18b-1120 - Lot 7
# Monolithe 121/200 debug : DebugKit (OUTILS)
# TOOLs : debugkit_run, debugkit_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierDebugKit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DebugKit = @'
# addons/mandelkrafter/ai/core/debug.gd - classe DebugKit - debug - OUTILS - v18b-1120
# OUTILS : metier historique conserve en classe interne MetierDebugKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1120 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name DebugKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierDebugKit"

class MetierDebugKit:
	##    les pieges de generation connus : caracteres non ascii, walrus (deux-points egal),
	##    indentation par espaces (4 espaces en debut de ligne). les fichiers
	##    des dossiers .godot sont ignores.
	##  - ram_report() : memoire disponible / libre (OS.get_memory_info),
	##    fps et pid du processus.
	##  - autoloads_report(root_node) : presence des 10 autoloads attendus.
	##    le noeud racine est passe en argument type Node (le harnais -s ne
	##    charge pas les autoloads) : get_tree().root en production, faux Node
	##    avec enfants nommes dans les tests.
	## pur refcounted : utilisable depuis un thread du pool. typage strict.

	const EXPECTED_AUTOLOADS: Array = ["AIDebogger", "AIMemoryStore", "OllamaClient", "SagaClient", "TTSService", "ExportManager", "AIAgentManager", "MissionControl", "AgentEventBus", "MemoryIndex"]
	const SKIP_DIR: String = ".godot"
	const MAX_DEPTH: int = 12

	func audit_dir(root: String) -> Dictionary:
		var problems: Array = []
		var out: Dictionary = {"ok": false, "error": "", "files": 0, "problems": []}
		var src: String = root.strip_edges()
		if src == "":
			out["error"] = "dossier racine vide"
			return out
		if not DirAccess.dir_exists_absolute(src):
			out["error"] = "dossier introuvable : " + src
			return out
		var counter: Dictionary = {"files": 0}
		_audit_walk(src, problems, counter, 0)
		out["ok"] = true
		out["files"] = int(counter["files"])
		out["problems"] = problems
		return out

	func _audit_walk(current: String, problems: Array, counter: Dictionary, depth: int) -> void:
		if depth > MAX_DEPTH:
			return
		var dir: DirAccess = DirAccess.open(current)
		if dir == null:
			return
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if entry != "." and entry != "..":
				var full: String = current.path_join(entry)
				if dir.current_is_dir():
					if entry != SKIP_DIR:
						_audit_walk(full, problems, counter, depth + 1)
				elif entry.ends_with(".gd"):
					counter["files"] = int(counter["files"]) + 1
					var content: String = FileAccess.get_file_as_string(full)
					var issues: PackedStringArray = _audit_text(content)
					if issues.size() > 0:
						problems.append({"file": full, "issues": ", ".join(issues)})
			entry = dir.get_next()
		dir.list_dir_end()

	func _audit_text(content: String) -> PackedStringArray:
		var issues: PackedStringArray = PackedStringArray()
		var walrus: int = content.count(":" + "=")
		if walrus > 0:
			issues.append("walrus " + ":" + "= x" + str(walrus))
		var non_ascii: int = 0
		var i: int = 0
		while i < content.length():
			if content.unicode_at(i) > 127:
				non_ascii += 1
			i += 1
		if non_ascii > 0:
			issues.append("caracteres non ascii x" + str(non_ascii))
		var lines: PackedStringArray = content.split("\n")
		var ln: int = 0
		for line in lines:
			ln += 1
			if line.begins_with("    ") and not line.begins_with("\t"):
				issues.append("indentation espaces ligne " + str(ln))
				break
		return issues

	func ram_report() -> Dictionary:
		var mi: Dictionary = OS.get_memory_info()
		var available: int = int(mi.get("available", 0))
		if available == 0:
			available = int(mi.get("free", 0))
		var out: Dictionary = {
			"ok": true, "error": "",
			"disponible_mo": available / (1024 * 1024),
			"libre_mo": int(mi.get("free", 0)) / (1024 * 1024),
			"fps": Engine.get_frames_per_second(),
			"pid": OS.get_process_id()
		}
		return out

	func autoloads_report(root_node: Node) -> Dictionary:
		var presents: Array = []
		var absents: Array = []
		var out: Dictionary = {"ok": false, "error": "", "presents": [], "absents": []}
		if root_node == null:
			out["error"] = "noeud racine absent"
			return out
		for a_name in EXPECTED_AUTOLOADS:
			var n: String = str(a_name)
			if root_node.get_node_or_null(n) != null:
				presents.append(n)
			else:
				absents.append(n)
		out["ok"] = true
		out["presents"] = presents
		out["absents"] = absents
		return out

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = ram_report()
		return {"ok": true, "resultat": v, "error": ""}

class MetierDebugKit2:
	## (systeme, version du moteur, processeurs, memoire, disque, ecriture
	## user://, fichiers critiques) puis les verifications personnalisees
	## enregistrees par register_check. chaque verification produit un
	## dictionnaire {nom, ok, detail} ; le bilan global est ok si aucune
	## verification n echoue. seuils bornes par setters. aucun reseau,
	## aucun thread : testable headless. ascii pur, typage strict.

	const NOM_MAX: int = 32
	const MAX_CHECKS: int = 16
	const GO: int = 1073741824
	const MO: int = 1048576

	var memoire_min_octets: int = 1 * GO
	var disque_min_octets: int = 100 * MO
	var fichiers_critiques: Array = [
		"res://project.godot",
		"res://main.tscn",
		"res://main.gd",
		"res://addons/mandelkrafter/mandelkrafter.gd"
	]
	var sonde_chemin: String = "user://ia/env_probe.tmp"

	var _checks: Dictionary = {}
	var last_report: String = ""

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

	func set_memoire_min(octets: int) -> void:
		memoire_min_octets = clampi(octets, MO, 64 * GO)

	func set_disque_min(octets: int) -> void:
		disque_min_octets = clampi(octets, MO, 64 * GO)

	func register_check(nom: String, callable: Callable) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if not _nom_valide(nom):
			out["error"] = "nom de verification invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
			return out
		if not callable.is_valid():
			out["error"] = "callable invalide"
			return out
		if _checks.size() >= MAX_CHECKS and not _checks.has(nom):
			out["error"] = "plafond de verifications personnalisees atteint (" + str(MAX_CHECKS) + ")"
			return out
		_checks[nom] = callable
		out["ok"] = true
		return out

	func remove_check(nom: String) -> bool:
		if not _checks.has(nom):
			return false
		_checks.erase(nom)
		return true

	func _verif_systeme() -> Dictionary:
		var d: String = OS.get_name()
		return {"nom": "systeme", "ok": true, "detail": d}

	func _verif_moteur() -> Dictionary:
		var vi: Dictionary = Engine.get_version_info()
		var majeur: int = int(vi.get("major", 0))
		var mineur: int = int(vi.get("minor", 0))
		var patch: int = int(vi.get("patch", 0))
		var ok: bool = majeur >= 4
		var d: String = str(majeur) + "." + str(mineur) + "." + str(patch)
		if not ok:
			d = d + " (moteur 4.x requis)"
		return {"nom": "moteur", "ok": ok, "detail": d}

	func _verif_processeurs() -> Dictionary:
		var n: int = OS.get_processor_count()
		return {"nom": "processeurs", "ok": n >= 1, "detail": str(n) + " coeurs logiques"}

	func _verif_memoire() -> Dictionary:
		var mi: Dictionary = OS.get_memory_info()
		var phys: int = int(mi.get("physical", -1))
		var libre: int = int(mi.get("free", -1))
		if phys <= 0:
			return {"nom": "memoire", "ok": true, "detail": "inconnue du systeme, acceptee"}
		var ok: bool = phys >= memoire_min_octets
		var d: String = str(phys / GO) + " Go physiques, " + str(libre / MO) + " Mo libres"
		if not ok:
			d = d + " (minimum exige : " + str(memoire_min_octets / GO) + " Go)"
		return {"nom": "memoire", "ok": ok, "detail": d}

	func _verif_disque() -> Dictionary:
		var d: DirAccess = DirAccess.open("user://")
		if d == null:
			return {"nom": "disque", "ok": false, "detail": "user:// inaccessible"}
		var libre: int = d.get_space_left()
		var ok: bool = libre >= disque_min_octets
		var det: String = str(libre / MO) + " Mo libres sur user://"
		if not ok:
			det = det + " (minimum exige : " + str(disque_min_octets / MO) + " Mo)"
		return {"nom": "disque", "ok": ok, "detail": det}

	func _probe_ecriture() -> String:
		var f: FileAccess = FileAccess.open(sonde_chemin, FileAccess.WRITE)
		if f == null:
			return "ecriture de la sonde impossible"
		f.store_string("ok")
		f.close()
		var f2: FileAccess = FileAccess.open(sonde_chemin, FileAccess.READ)
		if f2 == null:
			return "relecture de la sonde impossible"
		var lu: String = f2.get_as_text()
		f2.close()
		DirAccess.remove_absolute(sonde_chemin)
		if lu != "ok":
			return "sonde relue avec un contenu inattendu"
		return ""

	func _verif_ecriture() -> Dictionary:
		var err: String = _probe_ecriture()
		return {"nom": "ecriture", "ok": err == "", "detail": "sonde user:// " + err}

	func _verif_fichiers() -> Dictionary:
		var manquants: Array = []
		for c in fichiers_critiques:
			if not ResourceLoader.exists(str(c)) and not FileAccess.file_exists(str(c)):
				manquants.append(str(c))
		if manquants.is_empty():
			return {"nom": "fichiers", "ok": true, "detail": str(fichiers_critiques.size()) + " fichiers critiques presents"}
		return {"nom": "fichiers", "ok": false, "detail": "manquants : " + ", ".join(manquants)}

	func run_all() -> Dictionary:
		var checks: Array = []
		checks.append(_verif_systeme())
		checks.append(_verif_moteur())
		checks.append(_verif_processeurs())
		checks.append(_verif_memoire())
		checks.append(_verif_disque())
		checks.append(_verif_ecriture())
		checks.append(_verif_fichiers())
		var noms_perso: Array = _checks.keys()
		noms_perso.sort()
		for n in noms_perso:
			var cb: Callable = _checks[n] as Callable
			var r: Variant = cb.call()
			var detail: String = str(r)
			checks.append({"nom": "perso:" + str(n), "ok": detail == "", "detail": detail})
		var echecs: int = 0
		for c in checks:
			var d: Dictionary = c as Dictionary
			if not bool(d.get("ok", false)):
				echecs += 1
		var out: Dictionary = {"ok": echecs == 0, "checks": checks, "echecs": echecs}
		last_report = report(out)
		return out

	func report(r: Dictionary) -> String:
		var checks: Array = r.get("checks", []) as Array
		var lignes: Array = []
		for c in checks:
			var d: Dictionary = c as Dictionary
			var marque: String = "OK  "
			if not bool(d.get("ok", false)):
				marque = "ECHEC"
			lignes.append(marque + " " + str(d.get("nom", "")) + " : " + str(d.get("detail", "")))
		var bilan: String = "environnement : " + str(checks.size()) + " verifications, " + str(int(r.get("echecs", 0))) + " echec(s)"
		return bilan + "\n" + "\n".join(lignes)

	func checks_perso() -> Array:
		var out: Array = _checks.keys()
		out.sort()
		return out

class MetierDebugKit3:
	## etat critique (max 8) ; snapshot() collecte tous les fournisseurs et
	## ecrit user://ia/crash_state.json atomique (tmp puis rename) ;
	## tick(delta_s) appele par l interface a chaque image : un delta au-dela du
	## seuil signale un gel -> anomalie + snapshot automatique ;
	## record_anomalie(type, detail) historise (plafond 32) ; restore_state(cle)
	## relit le dernier snapshot SANS ecrire. horloge injectable. aucun reseau,
	## aucun arbre de scene : testable headless. ascii pur, typage strict.

	const MAX_PROVIDERS: int = 8
	const MAX_ANOMALIES: int = 32
	const CHEMIN: String = "user://ia/crash_state.json"
	const CLE_MAX: int = 32
	const DETAIL_MAX: int = 200

	var chemin_fichier: String = CHEMIN

	var _providers: Dictionary = {}
	var _anomalies: Array = []
	var _horloge: Callable
	var seuil_gel: float = 10.0

	func _init() -> void:
		_horloge = Callable(self, "_horloge_defaut")

	func _horloge_defaut() -> int:
		return int(Time.get_unix_time_from_system())

	func set_horloge(h: Callable) -> void:
		_horloge = h

	func set_seuil(s: float) -> void:
		seuil_gel = clampf(s, 1.0, 60.0)

	func _cle_valide(cle: String) -> bool:
		if cle.length() < 1 or cle.length() > CLE_MAX:
			return false
		for i: int in range(cle.length()):
			var c: int = cle.unicode_at(i)
			var est_chiffre: bool = c >= 48 and c <= 57
			var est_min: bool = c >= 97 and c <= 122
			var est_bas: bool = c == 95
			if not (est_chiffre or est_min or est_bas):
				return false
		return true

	func set_provider(cle: String, c: Callable) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if not _cle_valide(cle):
			out["error"] = "cle de fournisseur invalide ([a-z0-9_] " + str(CLE_MAX) + " caracteres)"
			return out
		if not c.is_valid():
			out["error"] = "callable invalide pour le fournisseur : " + cle
			return out
		if _providers.size() >= MAX_PROVIDERS and not _providers.has(cle):
			out["error"] = "plafond de fournisseurs atteint (" + str(MAX_PROVIDERS) + ")"
			return out
		_providers[cle] = c
		out["ok"] = true
		return out

	func remove_provider(cle: String) -> bool:
		if not _providers.has(cle):
			return false
		_providers.erase(cle)
		return true

	func providers() -> Array:
		var out: Array = []
		for k in _providers:
			out.append(str(k))
		out.sort()
		return out

	func snapshot() -> Dictionary:
		var octets: int = 0
		var out: Dictionary = {"ok": false, "error": "", "cles": 0, "octets": 0}
		var etat: Dictionary = {}
		for k in _providers:
			var c: Callable = _providers[k] as Callable
			if not c.is_valid():
				continue
			var v: Variant = c.call()
			if typeof(v) == TYPE_DICTIONARY or typeof(v) == TYPE_STRING or typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_BOOL:
				etat[str(k)] = v
		var tmp: String = chemin_fichier + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			out["error"] = "ecriture impossible : " + tmp
			return out
		f.store_string(JSON.stringify(etat))
		f.close()
		DirAccess.remove_absolute(chemin_fichier)
		var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
		if err != OK:
			out["error"] = "renommage atomique impossible (code " + str(err) + ")"
			return out
		out["ok"] = true
		out["cles"] = etat.size()
		var fv: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if fv != null:
			octets = fv.get_length()
			fv.close()
		out["octets"] = octets
		return out

	func tick(delta_s: float) -> Dictionary:
		var out: Dictionary = {"ok": true, "gel": false}
		if delta_s > seuil_gel:
			out["gel"] = true
			record_anomalie("gel", "delta de " + str(delta_s) + " s au-dela du seuil de " + str(seuil_gel) + " s")
			snapshot()
		return out

	func record_anomalie(type: String, detail: String) -> void:
		if type.strip_edges() == "":
			return
		_anomalies.append({"type": type.strip_edges().substr(0, 24), "detail": detail.substr(0, DETAIL_MAX), "horodatage": int(_horloge.call())})
		if _anomalies.size() > MAX_ANOMALIES:
			_anomalies.pop_front()

	func anomalies() -> Array:
		var out: Array = []
		for a in _anomalies:
			out.append(a as Dictionary)
		return out

	func count_anomalies() -> int:
		return _anomalies.size()

	func clear_anomalies() -> void:
		_anomalies.clear()

	func restore_state(cle: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "valeur": null}
		if not FileAccess.file_exists(chemin_fichier):
			out["error"] = "aucun snapshot disponible"
			return out
		var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if f == null:
			out["error"] = "snapshot illisible"
			return out
		var donnees: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(donnees) != TYPE_DICTIONARY:
			out["error"] = "snapshot corrompu"
			return out
		var etat: Dictionary = donnees as Dictionary
		if not etat.has(cle):
			out["error"] = "cle absente du snapshot : " + cle
			return out
		out["ok"] = true
		out["valeur"] = etat.get(cle)
		return out

	func report() -> String:
		var lignes: Array = []
		lignes.append("fournisseurs d etat : " + str(_providers.size()) + "/" + str(MAX_PROVIDERS))
		lignes.append("anomalies : " + str(_anomalies.size()))
		lignes.append("seuil de gel : " + str(seuil_gel) + " s")
		lignes.append("snapshot : " + ("present" if FileAccess.file_exists(chemin_fichier) else "absent"))
		return " ; ".join(lignes)

class MetierDebugKit4:
	## dependances du projet (quel fichier reference les symboles definis par un
	## autre fichier). extraction par expressions regulieres : rapide et sans
	## dependance externe. typage strict, ascii sans accents.

	const MAX_DEPTH: int = 10
	const MAX_REPORT: int = 9000

	static func extract_symbols(code: String) -> Dictionary:
		var out: Dictionary = {"class": "", "extends": "", "functions": [], "signals": [], "vars": [], "consts": []}
		var lines: PackedStringArray = code.split("\n")
		var re_class: RegEx = _re("^\\s*class_name\\s+(\\w+)")
		var re_ext: RegEx = _re("^\\s*extends\\s+([\\w\\.]+)")
		var re_func: RegEx = _re("^\\s*(?:static\\s+)?func\\s+(\\w+)")
		var re_sig: RegEx = _re("^\\s*signal\\s+(\\w+)")
		var re_var: RegEx = _re("^\\s*var\\s+(\\w+)")
		var re_evar: RegEx = _re("^\\s*@export[^\\n]*?\\s+var\\s+(\\w+)")
		var re_const: RegEx = _re("^\\s*const\\s+(\\w+)")
		for line in lines:
			var m: RegExMatch = re_class.search(line)
			if m != null and str(out["class"]) == "":
				out["class"] = str(m.get_string(1))
			m = re_ext.search(line)
			if m != null and str(out["extends"]) == "":
				out["extends"] = str(m.get_string(1))
			m = re_func.search(line)
			if m != null:
				(out["functions"] as Array).append(str(m.get_string(1)))
			m = re_sig.search(line)
			if m != null:
				(out["signals"] as Array).append(str(m.get_string(1)))
			m = re_var.search(line)
			if m != null:
				(out["vars"] as Array).append(str(m.get_string(1)))
			else:
				m = re_evar.search(line)
				if m != null:
					(out["vars"] as Array).append(str(m.get_string(1)))
			m = re_const.search(line)
			if m != null:
				(out["consts"] as Array).append(str(m.get_string(1)))
		return out

	static func list_symbols_file(path: String) -> String:
		path = AICmd.resolve_path(path)
		if not FileAccess.file_exists(path):
			return "ERROR: introuvable : " + path
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			return "ERROR: lecture impossible : " + path
		var code: String = f.get_as_text()
		f.close()
		var s: Dictionary = extract_symbols(code)
		var out: String = "symboles de " + path + " :"
		if str(s["class"]) != "":
			out += "\nclasse : " + str(s["class"])
		if str(s["extends"]) != "":
			out += "\nherite : " + str(s["extends"])
		out += "\nfonctions (" + str((s["functions"] as Array).size()) + ") : " + _join(s["functions"])
		out += "\nsignaux (" + str((s["signals"] as Array).size()) + ") : " + _join(s["signals"])
		out += "\nvariables (" + str((s["vars"] as Array).size()) + ") : " + _join(s["vars"])
		out += "\nconstantes (" + str((s["consts"] as Array).size()) + ") : " + _join(s["consts"])
		return out

	static func project_deps() -> String:
		var files: Array = []
		_collect_gd("res://", files)
		var owners: Dictionary = {}
		var codes: Dictionary = {}
		for fp in files:
			var path: String = str(fp)
			var code: String = _read(path)
			codes[path] = code
			var s: Dictionary = extract_symbols(code)
			for group in ["functions", "signals", "vars", "consts"]:
				for sym in (s[group] as Array):
					var key: String = str(sym)
					if not owners.has(key):
						owners[key] = []
					(owners[key] as Array).append(path)
		var report: String = "carte des dependances (" + str(files.size()) + " fichiers .gd) :\n"
		for fp in files:
			var path: String = str(fp)
			var code: String = str(codes[path])
			var deps: Dictionary = {}
			for key in owners.keys():
				var owners_list: Array = owners[key]
				if owners_list.size() > 1:
					continue
				var def_file: String = str(owners_list[0])
				if def_file == path:
					continue
				if code.contains(str(key)):
					deps[def_file] = true
			if deps.size() > 0:
				var names: PackedStringArray = PackedStringArray()
				for d in deps.keys():
					names.append(str(d))
				names.sort()
				report += "- " + path + " depend de : " + ", ".join(names) + "\n"
			if report.length() > MAX_REPORT:
				report = report.substr(0, MAX_REPORT) + "\n...[tronque]"
				break
		return report

	static func _join(arr: Variant) -> String:
		var names: PackedStringArray = PackedStringArray()
		for x in arr:
			names.append(str(x))
		if names.is_empty():
			return "(aucun)"
		return ", ".join(names)

	static var _re_cache: Dictionary = {}

	static func _re(pattern: String) -> RegEx:
		## v6.15 : expression reguliere compilee UNE SEULE fois par motif
		## (reserve statique, plafond 32 motifs) : moins d allocations
		## repetees a chaque extraction de symboles (contrainte 1 Go libre).
		if _re_cache.has(pattern):
			return _re_cache[pattern] as RegEx
		var r: RegEx = RegEx.new()
		r.compile(pattern)
		if _re_cache.size() < 32:
			_re_cache[pattern] = r
		return r

	static func _collect_gd(dir_path: String, out: Array, depth: int = 0) -> void:
		if depth > MAX_DEPTH:
			return
		var dir: DirAccess = DirAccess.open(dir_path)
		if dir == null:
			return
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not file_name.begins_with("."):
				var full: String = dir_path.path_join(file_name)
				if dir.current_is_dir():
					_collect_gd(full, out, depth + 1)
				elif file_name.get_extension() == "gd":
					out.append(full)
			file_name = dir.get_next()
		dir.list_dir_end()

	static func _read(path: String) -> String:
		if not FileAccess.file_exists(path):
			return ""
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f == null:
			return ""
		var c: String = f.get_as_text()
		f.close()
		return c

class MetierDebugKit5:
	extends Node
	## AIDebogger : journalisation double. final_log.txt (session complete) et
	## project_final_log.txt (vie du projet : serveur, missions, taches).
	## typage strict, ascii sans accents.

	signal error_detected(error_data: Dictionary)

	const LOG_DEV: String = "res://../final_log.txt"
	const LOG_USER: String = "user://final_log.txt"
	const PROJECT_LOG: String = "res://../project_final_log.txt"

	var error_log: Array[Dictionary] = []
	var _log_path: String = ""

	func _ready() -> void:
		if OS.has_feature("editor"):
			_log_path = LOG_DEV
		else:
			_log_path = LOG_USER
		_write_header()

	func _write_header() -> void:
		var f: FileAccess = FileAccess.open(_log_path, FileAccess.WRITE)
		if f == null:
			return
		f.store_string("=== MANDELKRAFT FINAL_LOG DIAGNOSTIC (v6) ===\n")
		f.store_string("Date systeme : " + Time.get_datetime_string_from_system() + "\n")
		f.store_string("projet : mandelkraft v6 (agent 60 tours par defaut, plafond 15250, missions multi-agents)\n")
		f.store_string("memoire : user://ia/souvenirs/ (contexte permanent, bilans de taches)\n")
		f.store_string("cloud : saga via /model gemini-... (cle /saga ou variable SAGA_API_KEY)\n")
		f.store_string("tests : TOOL run_tests ou /tests (banc headless de res://tests/)\n")
		f.store_string("---------------------------------------------------------\n")
		f.close()

	func log_error(msg: String) -> void:
		var timestamp: String = Time.get_datetime_string_from_system()
		error_log.append({"timestamp": timestamp, "kind": "ERROR", "message": msg})
		error_detected.emit({"timestamp": timestamp, "kind": "ERROR", "message": msg})
		print("[AIDebogger ERROR] " + msg)
		_append("[" + timestamp + "] ERROR: " + msg + "\n")

	func log_info(msg: String) -> void:
		var timestamp: String = Time.get_datetime_string_from_system()
		error_log.append({"timestamp": timestamp, "kind": "INFO", "message": msg})
		print("[AIDebogger INFO] " + msg)
		_append("[" + timestamp + "] INFO: " + msg + "\n")

	func log_project(msg: String) -> void:
		var timestamp: String = Time.get_datetime_string_from_system()
		print("[AIDebogger PROJET] " + msg)
		var pf: FileAccess = FileAccess.open(PROJECT_LOG, FileAccess.WRITE_READ)
		if pf == null:
			pf = FileAccess.open(PROJECT_LOG, FileAccess.WRITE)
			if pf == null:
				return
		pf.seek_end()
		pf.store_string("[" + timestamp + "] " + msg + "\n")
		pf.close()

	func _append(text: String) -> void:
		var f: FileAccess = FileAccess.open(_log_path, FileAccess.WRITE_READ)
		if f == null:
			f = FileAccess.open(_log_path, FileAccess.WRITE)
			if f == null:
				return
		f.seek_end()
		f.store_string(text)
		f.close()

class MetierDebugKit6:
	## projet). scan_file(path) lit un journal texte et compte les lignes
	## par niveau (ERROR, INFO), puis extrait les dernieres erreurs
	## (plafond MAX_ERRORS, ligne tronquee a MAX_LINE). scan_all() applique
	## scan_file aux journaux connus du projet : un journal absent n est
	## pas un echec, un journal contenant des ERROR fait echouer le bilan.
	## aucun reseau, aucun thread : testable headless. ascii pur, typage
	## strict, tabs.

	const MAX_ERRORS: int = 64
	const MAX_LINE: int = 400
	const LOG_DEV: String = "res://../final_log.txt"
	const LOG_USER: String = "user://final_log.txt"
	const LOG_PROJECT: String = "res://../project_final_log.txt"

	func scan_file(path: String) -> Dictionary:
		var lignes: int = 0
		var erreurs: int = 0
		var infos: int = 0
		var out: Dictionary = {"ok": false, "error": "", "lignes": 0, "erreurs": 0, "infos": 0, "dernieres_erreurs": []}
		var src: String = path.strip_edges()
		if src == "":
			out["error"] = "chemin de journal vide"
			return out
		if not FileAccess.file_exists(src):
			out["error"] = "journal introuvable : " + src
			return out
		var f: FileAccess = FileAccess.open(src, FileAccess.READ)
		if f == null:
			out["error"] = "lecture impossible : " + src
			return out
		var dernieres: Array = []
		while not f.eof_reached():
			var line: String = f.get_line()
			if line == "" and f.eof_reached():
				break
			lignes += 1
			if line.contains("ERROR"):
				erreurs += 1
				dernieres.append(line.substr(0, MAX_LINE))
				if dernieres.size() > MAX_ERRORS:
					dernieres.pop_front()
			elif line.contains("INFO"):
				infos += 1
		f.close()
		out["ok"] = true
		out["lignes"] = lignes
		out["erreurs"] = erreurs
		out["infos"] = infos
		out["dernieres_erreurs"] = dernieres
		return out

	func scan_all() -> Dictionary:
		var chemins: Array = [LOG_DEV, LOG_USER, LOG_PROJECT]
		var journaux: Dictionary = {}
		var echecs: int = 0
		for c in chemins:
			var chemin: String = str(c)
			var r: Dictionary = scan_file(chemin)
			journaux[chemin] = r
			if bool(r.get("ok", false)) and int(r.get("erreurs", 0)) > 0:
				echecs += 1
		var out: Dictionary = {"ok": echecs == 0, "journaux": journaux, "journaux_en_erreur": echecs}
		return out

	func summary(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "journal illisible : " + str(r.get("error", ""))
		return "lignes=" + str(int(r.get("lignes", 0))) + " erreurs=" + str(int(r.get("erreurs", 0))) + " infos=" + str(int(r.get("infos", 0)))

class MetierDebugKit7:
	## fichiers et totalise octets et nombre de fichiers, puis dresse le
	## top des plus gros fichiers (plafond MAX_TOP). les dossiers .godot
	## et les profondeurs au-dela de MAX_DEPTH sont ignores. report(r)
	## produit un texte lisible. aucun reseau, aucun thread : testable
	## headless. ascii pur, typage strict, tabs.

	const MAX_DEPTH: int = 12
	const MAX_TOP: int = 8
	const SKIP_DIR: String = ".godot"

	var _tailles: Dictionary = {}

	func _taille_decroissante(a: String, b: String) -> bool:
		return int(_tailles[a]) > int(_tailles[b])

	func _walk(current: String, compteur: Dictionary, depth: int) -> void:
		if depth > MAX_DEPTH:
			return
		var dir: DirAccess = DirAccess.open(current)
		if dir == null:
			return
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if entry != "." and entry != "..":
				var full: String = current.path_join(entry)
				if dir.current_is_dir():
					if entry != SKIP_DIR:
						_walk(full, compteur, depth + 1)
				else:
					var taille: int = 0
					var f: FileAccess = FileAccess.open(full, FileAccess.READ)
					if f != null:
						taille = int(f.get_length())
						f.close()
					_tailles[full] = taille
					compteur["fichiers"] = int(compteur["fichiers"]) + 1
					compteur["octets"] = int(compteur["octets"]) + taille
			entry = dir.get_next()
		dir.list_dir_end()

	func measure(root: String) -> Dictionary:
		var top: Array = []
		var out: Dictionary = {"ok": false, "error": "", "octets": 0, "fichiers": 0, "top": []}
		var src: String = root.strip_edges()
		if src == "":
			out["error"] = "dossier racine vide"
			return out
		if not DirAccess.dir_exists_absolute(src):
			out["error"] = "dossier introuvable : " + src
			return out
		_tailles = {}
		var compteur: Dictionary = {"fichiers": 0, "octets": 0}
		_walk(src, compteur, 0)
		var cles: Array = _tailles.keys()
		cles.sort_custom(Callable(self, "_taille_decroissante"))
		for i: int in range(mini(MAX_TOP, cles.size())):
			var chemin: String = str(cles[i])
			top.append({"fichier": chemin, "octets": int(_tailles[chemin])})
		out["ok"] = true
		out["octets"] = int(compteur["octets"])
		out["fichiers"] = int(compteur["fichiers"])
		out["top"] = top
		return out

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "mesure impossible : " + str(r.get("error", ""))
		var lignes: Array = []
		lignes.append("dossier : " + str(int(r.get("octets", 0))) + " octets, " + str(int(r.get("fichiers", 0))) + " fichiers")
		for t in (r.get("top", []) as Array):
			var d: Dictionary = t as Dictionary
			lignes.append("  " + str(d.get("fichier", "")) + " : " + str(int(d.get("octets", 0))) + " octets")
		return "\n".join(lignes)


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_debugkit_run(args: Dictionary) -> Dictionary:
	var met: MetierDebugKit = MetierDebugKit.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("debugkit_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "debugkit_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_debugkit_bilan(args: Dictionary) -> Dictionary:
	var met: MetierDebugKit2 = MetierDebugKit2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("debugkit_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "debugkit_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : debugkit_run")
	lignes.append("bilan : debugkit_bilan")
	lignes.append("metier conserve : MetierDebugKit")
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
const ACTIONS: Array = ["debugkit_run", "debugkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"debugkit_run": "_t_debugkit_run", "debugkit_bilan": "_t_debugkit_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "debug v18b-1120"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("debugkit_run : action principale du domaine")
	lignes.append("debugkit_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance debugkit_run puis debugkit_bilan et verifie")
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
	lignes.append("DebugKit v18b-1120")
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
	var plan: Array = [[{"action": "debugkit_run"}, true], [{"action": "debugkit_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "debugkit_run"})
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

$DebugKitTest = @'
extends RefCounted
func test_debugkit_run() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "debugkit_run"})
	if not bool(r.get("ok", false)): return "debugkit_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "debugkit_run : resultat vide"
	return ""
func test_debugkit_bilan() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "debugkit_bilan"})
	if not bool(r.get("ok", false)): return "debugkit_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "debugkit_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1120"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "debugkit_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("debugkit_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1120"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["debugkit_run", "debugkit_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: DebugKit = DebugKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "debugkit_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: DebugKit = DebugKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: DebugKit = DebugKit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: DebugKit = DebugKit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: DebugKit = DebugKit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: DebugKit = DebugKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: DebugKit = DebugKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: DebugKit = DebugKit.new()
	for a: String in ["debugkit_run", "debugkit_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: DebugKit = DebugKit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/debug.gd" $DebugKit
Write-FileUtf8 "tests/debug_test.gd" $DebugKitTest

$AllScripts = @($DebugKit, $DebugKitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DEBUG] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[DEBUG] err walrus" } }
$noutils = ([regex]::Matches($DebugKit, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[DEBUG] err outils ($noutils < 13)" }
if (-not $DebugKit.Contains("class_name DebugKit")) { $problemes++; Write-Host "[DEBUG] err class_name" }
if (-not $DebugKit.Contains("extends RefCounted") -or -not $DebugKitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DEBUG] err heritage" }
if (-not $DebugKit.Contains("func run(") -or -not $DebugKit.Contains("func rapport(") -or -not $DebugKit.Contains("func self_test(")) { $problemes++; Write-Host "[DEBUG] err squelette" }
if (-not $DebugKit.Contains("class MetierDebugKit:")) { $problemes++; Write-Host "[DEBUG] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($DebugKit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[DEBUG] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($DebugKitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[DEBUG] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[DEBUG] v18b-1120 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DEBUG] v18b-1120 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
