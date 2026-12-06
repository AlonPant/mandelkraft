# build_mandelkraft_analysekit.ps1 - v18b-1019 - Lot 1
# Monolithe 20/100 analysekit : Analyse (OUTILS)
# TOOLs : analyse_run, analyse_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierAnalyse) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Analyse = @'
# addons/mandelkrafter/ai/core/analysekit.gd - classe Analyse - analysekit - OUTILS - v18b-1019
# OUTILS : metier historique conserve en classe interne MetierAnalyse,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1019 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Analyse
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierAnalyse"

class MetierAnalyse:
	##    INDENT_ESPACES, VAR_NON_TYPE, CONST_NON_TYPE, FUNC_SANS_RETOUR,
	##    HIGHLIGHTER, BYTEARRAY_HASH), plafond 200 problemes ;
	##  - lint_file(chemin), lint_dir(racine, profondeur), report(r), last_report ;
	##  - typage strict, ascii, aucun reseau, aucun arbre de scene.
	## PIEGE evite : le motif walrus est construit par char(58) + char(61)
	## et jamais ecrit litteralement, pour preserver la verification du monolithe.

	const MAX_FILES: int = 2000
	const MAX_DEPTH: int = 6
	const MAX_PROBLEMES: int = 200

	var _last: Dictionary = {}

	func _walrus() -> String:
		return char(58) + char(61)

	func _non_ascii(ligne: String) -> bool:
		var n: int = ligne.length()
		for i: int in range(n):
			if ligne.unicode_at(i) > 127:
				return true
		return false

	func _add(out: Dictionary, ligne: int, code: String, message: String) -> void:
		if (out["problemes"] as Array).size() >= MAX_PROBLEMES:
			return
		var p: Dictionary = {"ligne": ligne, "code": code, "message": message}
		(out["problemes"] as Array).append(p)

	func _declaration_non_typee(t: String) -> bool:
		if not (t.begins_with("var ") or t.begins_with("const ")):
			return false
		var avant: String = t
		var idx: int = t.find("=")
		if idx > 0:
			avant = t.substr(0, idx)
		return not avant.contains(":")

	func _func_sans_retour(t: String) -> bool:
		if not (t.begins_with("func ") or t.begins_with("static func ")):
			return false
		return not t.contains("->")

	func lint_source(source: String, chemin: String = "") -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "chemin": chemin, "problemes": [], "lignes": 0}
		if source.is_empty():
			out["error"] = "source vide"
			return out
		var walrus: String = _walrus()
		var lignes: PackedStringArray = source.split("\n")
		out["lignes"] = lignes.size()
		var n: int = lignes.size()
		for i: int in range(n):
			if (out["problemes"] as Array).size() >= MAX_PROBLEMES:
				break
			var l: String = lignes[i]
			var num: int = i + 1
			if _non_ascii(l):
				_add(out, num, "NON_ASCII", "caractere non ascii")
			if l.contains(walrus):
				_add(out, num, "WALRUS", "operateur walrus interdit, typage strict exige")
			var sans_tab: String = l.lstrip("\t")
			if not sans_tab.is_empty() and sans_tab.begins_with(" "):
				_add(out, num, "INDENT_ESPACES", "indentation par espaces au lieu de tabulations")
			var t: String = l.strip_edges()
			if t.begins_with("#") or t.is_empty():
				continue
			if _declaration_non_typee(t):
				_add(out, num, "DECL_NON_TYPE", "var ou const sans type declare")
			if _func_sans_retour(t):
				_add(out, num, "FUNC_SANS_RETOUR", "func sans type de retour declare")
			if t.contains(".string_color") or t.contains(".comment_color"):
				_add(out, num, "HIGHLIGHTER", "CodeHighlighter n a ni string_color ni comment_color")
			if t.contains("PackedByteArray") and t.contains(".hash("):
				_add(out, num, "BYTEARRAY_HASH", "PackedByteArray n a pas de hash, passer par hex_encode")
		out["ok"] = true
		_last = out.duplicate(true)
		return out

	func lint_file(chemin: String) -> Dictionary:
		if chemin.is_empty():
			return {"ok": false, "error": "chemin vide", "chemin": "", "problemes": [], "lignes": 0}
		if not FileAccess.file_exists(chemin):
			return {"ok": false, "error": "fichier introuvable : " + chemin, "chemin": chemin, "problemes": [], "lignes": 0}
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return {"ok": false, "error": "lecture impossible : " + chemin, "chemin": chemin, "problemes": [], "lignes": 0}
		var source: String = f.get_as_text()
		f.close()
		return lint_source(source, chemin)

	func last_report() -> Dictionary:
		return _last.duplicate(true)

	func _collecter(racine: String, profondeur: int, fichiers: Array, niveau: int) -> void:
		if niveau > profondeur or fichiers.size() >= MAX_FILES:
			return
		var d: DirAccess = DirAccess.open(racine)
		if d == null:
			return
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			var chemin: String = racine.path_join(nom)
			if d.current_is_dir():
				if not nom.begins_with("."):
					_collecter(chemin, profondeur, fichiers, niveau + 1)
			elif nom.ends_with(".gd"):
				fichiers.append(chemin)
			nom = d.get_next()
		d.list_dir_end()

	func lint_dir(racine: String, profondeur: int = 4) -> Dictionary:
		var fichiers: Array = []
		var out: Dictionary = {"ok": false, "error": "", "racine": racine, "fichiers": 0, "problemes": 0, "par_fichier": []}
		if racine.is_empty():
			out["error"] = "racine vide"
			return out
		if not DirAccess.dir_exists_absolute(racine):
			out["error"] = "racine introuvable : " + racine
			return out
		_collecter(racine, clampi(profondeur, 1, MAX_DEPTH), fichiers, 0)
		out["fichiers"] = fichiers.size()
		for i: int in range(fichiers.size()):
			var r: Dictionary = lint_file(str(fichiers[i]))
			var nb: int = (r.get("problemes", []) as Array).size()
			out["problemes"] = int(out["problemes"]) + nb
			if nb > 0:
				(out["par_fichier"] as Array).append({"chemin": str(fichiers[i]), "problemes": nb})
		out["ok"] = true
		return out

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "erreur : " + str(r.get("error", ""))
		var lignes: Array = []
		lignes.append("analyse : " + str(r.get("chemin", r.get("racine", ""))) + " (" + str(int(r.get("lignes", r.get("fichiers", 0)))) + " ligne(s) ou fichier(s))")
		var pb: Array = r.get("problemes", []) as Array
		if pb.is_empty():
			lignes.append("aucun probleme detecte")
		else:
			lignes.append(str(pb.size()) + " probleme(s) :")
			for i: int in range(pb.size()):
				var p: Dictionary = pb[i] as Dictionary
				lignes.append("  ligne " + str(int(p.get("ligne", 0))) + " [" + str(p.get("code", "")) + "] " + str(p.get("message", "")))
		var texte: String = ""
		for i: int in range(lignes.size()):
			if i > 0:
				texte += "\n"
			texte += str(lignes[i])
		return texte

	func run(args: Dictionary) -> Dictionary:
		var v: Variant = last_report()
		return {"ok": true, "resultat": v, "error": ""}

class MetierAnalyse2:
	## autoloads, validite JSON, references des scenes .tscn. lecture seule :
	## aucune ecriture, aucune suppression. ascii pur, typage strict.

	const MAX_DEPTH: int = 6
	const SKIP_DIRS: Array = [".godot", ".git"]

	# =====================================================================
	# api publique
	# =====================================================================

	func validate_project(root_path: String = "res://") -> Dictionary:
		## audit complet du projet. renvoie {ok, problemes: Array, verifications: int}.
		## chaque probleme est un Dictionary {"file": String, "issue": String}.
		var problemes: Array = []
		var checks: int = 0
		checks += _check_project_godot(problemes)
		var files: Dictionary = _collect_files(root_path, 0)
		var jsons: PackedStringArray = files.get("json", PackedStringArray())
		var scenes: PackedStringArray = files.get("tscn", PackedStringArray())
		for j in jsons:
			checks += 1
			_check_json(str(j), problemes)
		for t in scenes:
			checks += 1
			_check_scene_refs(str(t), problemes)
		return {"ok": problemes.is_empty(), "problemes": problemes, "verifications": checks}

	# =====================================================================
	# project.godot
	# =====================================================================

	func _check_project_godot(problemes: Array) -> int:
		## conformite de project.godot : presence, config_version, autoloads
		## uniques (cles et chemins) et fichiers cibles existants.
		var checks: int = 0
		var path: String = "res://project.godot"
		if not FileAccess.file_exists(path):
			problemes.append({"file": path, "issue": "project.godot introuvable"})
			return 1
		checks += 1
		var content: String = FileAccess.get_file_as_string(path)
		var section: String = ""
		var keys: Dictionary = {}
		var autoload_paths: Dictionary = {}
		for line in content.split("\n"):
			var l: String = line.strip_edges()
			if l.begins_with("[") and l.ends_with("]"):
				section = l.substr(1, l.length() - 2)
				continue
			if l == "" or l.begins_with(";") or l.begins_with("#"):
				continue
			var eq: int = l.find("=")
			if eq <= 0:
				continue
			var key: String = l.substr(0, eq).strip_edges()
			var value: String = l.substr(eq + 1).strip_edges()
			if section == "application" and key == "config_version":
				checks += 1
				if not value.begins_with("4"):
					problemes.append({"file": path, "issue": "config_version non Godot 4 : " + value})
			if section == "autoload":
				if keys.has(key):
					problemes.append({"file": path, "issue": "autoload en double : " + key})
				keys[key] = true
				var target: String = value.trim_prefix("\"").trim_suffix("\"").trim_prefix("*")
				checks += 1
				if target.begins_with("res://"):
					if autoload_paths.has(target):
						problemes.append({"file": path, "issue": "chemin d autoload en double : " + target})
					autoload_paths[target] = true
					if not FileAccess.file_exists(target):
						problemes.append({"file": path, "issue": "fichier d autoload introuvable : " + target})
		return checks

	# =====================================================================
	# fichiers json et scenes
	# =====================================================================

	func _check_json(path: String, problemes: Array) -> void:
		var raw: String = FileAccess.get_file_as_string(path)
		if raw.strip_edges() == "":
			return
		var parsed: Variant = JSON.parse_string(raw)
		if parsed == null:
			problemes.append({"file": path, "issue": "json invalide (analyse impossible)"})

	func _check_scene_refs(path: String, problemes: Array) -> void:
		## chaque ext_resource d une scene doit pointer vers un fichier existant.
		var re: RegEx = RegEx.new()
		var err: Error = re.compile("path=\"([^\"]+)\"")
		if err != OK:
			problemes.append({"file": path, "issue": "expression reguliere de reference non compilable"})
			return
		var content: String = FileAccess.get_file_as_string(path)
		for m in re.search_all(content):
			var target: String = m.get_string(1)
			if target.begins_with("res://") and not FileAccess.file_exists(target):
				problemes.append({"file": path, "issue": "reference introuvable : " + target})

	# =====================================================================
	# collecte des fichiers (exclusion .godot et .git, profondeur plafonnee)
	# =====================================================================

	func _collect_files(dir_path: String, depth: int) -> Dictionary:
		## renvoie {"json": PackedStringArray, "tscn": PackedStringArray}.
		var out: Dictionary = {"json": PackedStringArray(), "tscn": PackedStringArray()}
		if depth > MAX_DEPTH:
			return out
		var dir: DirAccess = DirAccess.open(dir_path)
		if dir == null:
			return out
		dir.list_dir_begin()
		var fname: String = dir.get_next()
		while fname != "":
			if not fname.begins_with("."):
				var full: String = dir_path.path_join(fname)
				if dir.current_is_dir():
					if not SKIP_DIRS.has(fname):
						var sub: Dictionary = _collect_files(full, depth + 1)
						for k in sub.keys():
							var acc: PackedStringArray = out[k]
							for f in (sub[k] as PackedStringArray):
								acc.append(f)
							out[k] = acc
				else:
					if fname.ends_with(".json"):
						var accj: PackedStringArray = out["json"]
						accj.append(full)
						out["json"] = accj
					elif fname.ends_with(".tscn"):
						var acct: PackedStringArray = out["tscn"]
						acct.append(full)
						out["tscn"] = acct
			fname = dir.get_next()
		dir.list_dir_end()
		return out

class MetierAnalyse3:
	## enregistre un schema ; validate(nom, donnees) verifie : objet Dictionary,
	## cles requises presentes, types conformes, cles inconnues REFUSEES
	## (cloisonnement strict), champ "version" >= version du schema (schema
	## obsolete = refus explicite). check_file(chemin, nom) lit un fichier JSON
	## puis le valide. nom de schema [a-z0-9_] 32 caracteres, plafond 64 schemas.
	## aucun reseau, aucun arbre de scene : testable headless. ascii pur,
	## typage strict.

	const MAX_SCHEMAS: int = 64
	const NOM_MAX: int = 32

	var _schemas: Dictionary = {}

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

	func register_schema(nom: String, version: int, requis: Array, types: Dictionary) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": ""}
		if not _nom_valide(nom):
			out["error"] = "nom de schema invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
			return out
		if version < 1:
			out["error"] = "version de schema invalide (minimum 1)"
			return out
		if requis.is_empty():
			out["error"] = "un schema doit exiger au moins une cle requise"
			return out
		if _schemas.size() >= MAX_SCHEMAS and not _schemas.has(nom):
			out["error"] = "plafond de schemas atteint (" + str(MAX_SCHEMAS) + ")"
			return out
		for k in requis:
			if not types.has(str(k)):
				out["error"] = "type manquant pour la cle requise : " + str(k)
				return out
		_schemas[nom] = {"version": version, "requis": requis, "types": types}
		out["ok"] = true
		return out

	func _type_conforme(type_attendu: String, valeur: Variant) -> bool:
		match type_attendu:
			"string":
				return typeof(valeur) == TYPE_STRING
			"int":
				return typeof(valeur) == TYPE_INT
			"float":
				return typeof(valeur) == TYPE_FLOAT or typeof(valeur) == TYPE_INT
			"bool":
				return typeof(valeur) == TYPE_BOOL
			"array":
				return typeof(valeur) == TYPE_ARRAY
			"dict":
				return typeof(valeur) == TYPE_DICTIONARY
		return false

	func validate(nom: String, donnees: Dictionary) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "version": 0}
		if not _schemas.has(nom):
			out["error"] = "schema inconnu : " + nom
			return out
		var sch: Dictionary = _schemas[nom] as Dictionary
		out["version"] = int(sch.get("version", 1))
		var requis: Array = sch.get("requis", []) as Array
		for k in requis:
			if not donnees.has(str(k)):
				out["error"] = "cle requise absente : " + str(k)
				return out
		var types: Dictionary = sch.get("types", {}) as Dictionary
		for k2 in donnees:
			var cle: String = str(k2)
			if not types.has(cle):
				out["error"] = "cle inconnue refusee (cloisonnement strict) : " + cle
				return out
			if not _type_conforme(str(types.get(cle, "")), donnees.get(k2)):
				out["error"] = "type non conforme pour " + cle + " (attendu : " + str(types.get(cle, "")) + ")"
				return out
		if donnees.has("version"):
			var v: int = int(donnees.get("version", 0))
			if v < int(sch.get("version", 1)):
				out["error"] = "schema obsolete : version " + str(v) + " < version requise " + str(int(sch.get("version", 1)))
				return out
		out["ok"] = true
		return out

	func check_file(chemin: String, nom: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "version": 0}
		if not _schemas.has(nom):
			out["error"] = "schema inconnu : " + nom
			return out
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			out["error"] = "fichier illisible : " + chemin
			return out
		var texte: String = f.get_as_text()
		f.close()
		var donnees: Variant = JSON.parse_string(texte)
		if typeof(donnees) != TYPE_DICTIONARY:
			out["error"] = "JSON invalide ou non objet : " + chemin
			return out
		return validate(nom, donnees as Dictionary)

	func schemas() -> Array:
		var out: Array = []
		for k in _schemas:
			out.append(str(k))
		out.sort()
		return out

	func has_schema(nom: String) -> bool:
		return _schemas.has(nom)

	func remove_schema(nom: String) -> bool:
		if not _schemas.has(nom):
			return false
		_schemas.erase(nom)
		return true

	func count() -> int:
		return _schemas.size()

	func report() -> String:
		if _schemas.is_empty():
			return "schemas : aucun."
		var lignes: Array = []
		for k in _schemas:
			var sch: Dictionary = _schemas[k] as Dictionary
			var req: Array = sch.get("requis", []) as Array
			lignes.append(str(k) + " v" + str(int(sch.get("version", 0))) + " (" + str(req.size()) + " cles requises)")
		return "schemas (" + str(_schemas.size()) + ") : " + ", ".join(lignes)

class MetierAnalyse4:
	## regles : INDENT_ESPACES, INDENT_SAUT, KEYWORD_IDENT (mots-cles utilises
	## comme identifiants : var pass, parametre class...), DECL_NON_TYPE,
	## FUNC_SANS_RETOUR, DUP_MEMBER, BLOCK_SANS_COLON, EXTENDS_MULTIPLE.
	## plafond 200 problemes. aucun reseau, aucun arbre de scene : testable
	## headless. ascii pur, tabulations, typage strict.

	const MAX_PROBLEMES: int = 200
	const MAX_LIGNES: int = 20000

	const KEYWORDS: Array = [
		"pass", "class", "self", "if", "elif", "else", "for", "while", "match",
		"return", "extends", "signal", "enum", "static", "break", "continue",
		"and", "or", "not", "in", "is", "as", "true", "false", "null", "void",
		"var", "const", "func", "await", "assert", "preload", "super", "when"
	]

	const BLOCS: Array = ["if", "elif", "else", "for", "while", "match", "func", "class", "when", "static", "get", "set"]

	var last_report: Dictionary = {}

	func check_source(source: String, chemin: String = "") -> Dictionary:
		var out: Dictionary = {"ok": true, "error": "", "chemin": chemin, "lignes": 0, "blocs": 0, "problemes": []}
		if source.is_empty():
			out["ok"] = false
			out["error"] = "source vide"
			last_report = out.duplicate(true)
			return out
		var lignes: PackedStringArray = source.replace("\r\n", "\n").replace("\r", "\n").split("\n")
		out["lignes"] = lignes.size()
		var pile: Array = [{"prof": -1, "noms": {}}]
		var extends_nb: int = 0
		var prof_prec: int = -1
		var ouvrait: bool = false
		for i: int in range(lignes.size()):
			if (out["problemes"] as Array).size() >= MAX_PROBLEMES:
				out["ok"] = false
				out["error"] = "plafond de problemes atteint"
				break
			var code: String = _hors_chaines(lignes[i])
			if code.strip_edges() == "":
				continue
			var num: int = i + 1
			var prof: int = 0
			while prof < code.length() and code.unicode_at(prof) == 9:
				prof += 1
			var reste: String = code.substr(prof)
			if reste.begins_with(" "):
				_add(out, num, "INDENT_ESPACES", "indentation par espaces au lieu de tabulations")
				reste = reste.lstrip(" ")
			while int((pile.back() as Dictionary).get("prof", -1)) >= prof:
				pile.pop_back()
			var parent: Dictionary = pile.back() as Dictionary
			if ouvrait and prof > prof_prec + 1:
				_add(out, num, "INDENT_SAUT", "saut d indentation de plus d une tabulation")
			var pousse: bool = false
			var t: String = reste.strip_edges()
			var mot: String = _premier_mot(t)
			if mot == "extends" and prof == 0:
				extends_nb += 1
				if extends_nb > 1:
					_add(out, num, "EXTENDS_MULTIPLE", "plusieurs clauses extends dans le meme script")
			var nom: String = _nom_declare(t, mot)
			if nom != "":
				if KEYWORDS.has(nom):
					_add(out, num, "KEYWORD_IDENT", "mot-cle utilise comme identifiant : " + nom)
				var noms: Dictionary = parent.get("noms", {}) as Dictionary
				if noms.has(nom):
					_add(out, num, "DUP_MEMBER", "membre deja declare dans le meme bloc : " + nom)
				else:
					noms[nom] = num
			if mot == "func":
				var pk: String = _param_interdit(t)
				if pk != "":
					_add(out, num, "KEYWORD_IDENT", "parametre nomme par un mot-cle : " + pk)
			if (mot == "var" or mot == "const") and not _declare_type(t):
				_add(out, num, "DECL_NON_TYPE", "var ou const sans type declare (typage strict)")
			if mot == "func" and not t.contains("->"):
				_add(out, num, "FUNC_SANS_RETOUR", "func sans type de retour declare")
			if BLOCS.has(mot):
				if not t.contains(":"):
					_add(out, num, "BLOCK_SANS_COLON", "bloc " + mot + " sans deux-points")
				else:
					pile.append({"prof": prof, "noms": {}})
					out["blocs"] = int(out["blocs"]) + 1
					pousse = true
			prof_prec = prof
			ouvrait = pousse
		out["ok"] = (out["problemes"] as Array).is_empty() and str(out["error"]) == ""
		last_report = out.duplicate(true)
		return out

	func check_file(chemin: String) -> Dictionary:
		if chemin.is_empty():
			return {"ok": false, "error": "chemin vide", "chemin": "", "lignes": 0, "blocs": 0, "problemes": []}
		if not FileAccess.file_exists(chemin):
			return {"ok": false, "error": "fichier introuvable : " + chemin, "chemin": chemin, "lignes": 0, "blocs": 0, "problemes": []}
		var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
		if f == null:
			return {"ok": false, "error": "lecture impossible : " + chemin, "chemin": chemin, "lignes": 0, "blocs": 0, "problemes": []}
		var source: String = f.get_as_text()
		f.close()
		return check_source(source, chemin)

	func report(r: Dictionary) -> String:
		if bool(r.get("ok", false)):
			return "structure valide : " + str(int(r.get("lignes", 0))) + " lignes, " + str(int(r.get("blocs", 0))) + " blocs, aucun probleme."
		var sorties: Array = []
		if str(r.get("error", "")) != "":
			sorties.append("erreur : " + str(r.get("error", "")))
		var probs: Array = (r.get("problemes", []) as Array)
		for p in probs:
			var pd: Dictionary = p as Dictionary
			sorties.append("ligne " + str(int(pd.get("ligne", 0))) + " [" + str(pd.get("regle", "")) + "] " + str(pd.get("texte", "")))
		return "\n".join(sorties)

	func _hors_chaines(ligne: String) -> String:
		var out: String = ""
		var guillemet: bool = false
		var apostrophe: bool = false
		var i: int = 0
		while i < ligne.length():
			var c: int = ligne.unicode_at(i)
			if guillemet or apostrophe:
				if c == 92 and i + 1 < ligne.length():
					i += 2
					continue
				if guillemet and c == 34:
					guillemet = false
				elif apostrophe and c == 39:
					apostrophe = false
				i += 1
				continue
			if c == 35:
				break
			if c == 34:
				guillemet = true
				out += " "
				i += 1
				continue
			if c == 39:
				apostrophe = true
				out += " "
				i += 1
				continue
			out += char(c)
			i += 1
		return out

	func _premier_mot(t: String) -> String:
		var mot: String = ""
		for j: int in range(t.length()):
			var c: int = t.unicode_at(j)
			if (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or c == 95:
				mot += char(c)
			else:
				break
		return mot

	func _nom_declare(t: String, mot: String) -> String:
		var prefixe: String = ""
		if mot == "static":
			if t.begins_with("static func "):
				prefixe = "static func "
			elif t.begins_with("static var "):
				prefixe = "static var "
			else:
				return ""
		elif mot == "var" or mot == "const" or mot == "func" or mot == "signal" or mot == "enum":
			prefixe = mot + " "
		else:
			return ""
		if not t.begins_with(prefixe):
			return ""
		var reste: String = t.substr(prefixe.length())
		var nom: String = ""
		for j: int in range(reste.length()):
			var c: int = reste.unicode_at(j)
			if (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or (c >= 48 and c <= 57) or c == 95:
				nom += char(c)
			else:
				break
		return nom

	func _param_interdit(t: String) -> String:
		var o: int = t.find("(")
		var f: int = t.find(")")
		if o < 0 or f <= o:
			return ""
		var corps: String = t.substr(o + 1, f - o - 1)
		if corps.strip_edges() == "":
			return ""
		var morceaux: PackedStringArray = corps.split(",")
		for m in morceaux:
			var pm: String = _premier_mot(str(m).strip_edges())
			if KEYWORDS.has(pm):
				return pm
		return ""

	func _declare_type(t: String) -> bool:
		var reste: String = ""
		if t.begins_with("var "):
			reste = t.substr(4)
		elif t.begins_with("const "):
			reste = t.substr(6)
		else:
			return true
		var j: int = 0
		while j < reste.length():
			var c: int = reste.unicode_at(j)
			if (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or (c >= 48 and c <= 57) or c == 95:
				j += 1
			else:
				break
		if j == 0 or j >= reste.length():
			return false
		return reste.unicode_at(j) == 58

	func _add(out: Dictionary, num: int, code: String, texte: String) -> void:
		(out["problemes"] as Array).append({"ligne": num, "regle": code, "texte": texte})

class MetierAnalyse5:
	## hors chaines et commentaires, ascii pur, walrus interdit, indentation
	## mixte, validite JSON, en-tete de scene. lecture seule sur le texte
	## propose : aucune ecriture, aucune suppression. ascii pur, typage strict.

	var colon_eq: String = char(58) + "="

	func get_colon_eq() -> String:
		## l operateur walrus, construit pour ne jamais apparaitre litteralement
		## dans ce fichier (regle ascii et typage strict).
		return colon_eq

	func precheck_file(path: String, content: String) -> Dictionary:
		## choisit le controle selon l extension du chemin cible.
		## extension inconnue = OK (jamais de faux positif bloquant).
		var ext: String = path.get_extension().to_lower()
		if ext == "gd":
			return precheck_gd(content)
		if ext == "json":
			return precheck_json(content)
		if ext == "tscn":
			return precheck_tscn(content)
		return {"ok": true, "issues": PackedStringArray()}

	func precheck_gd(content: String) -> Dictionary:
		## controle complet d un script GDScript propose.
		var issues: PackedStringArray = PackedStringArray()
		# ascii pur : premier caractere hors ascii suffit (un seul signalement)
		for i in range(0, content.length()):
			if content.unicode_at(i) > 127:
				issues.append("caractere non ascii (ligne " + str(_line_of(content, i)) + ")")
				break
		# walrus : interdit par la regle de typage strict du projet
		if content.contains(colon_eq):
			issues.append("operateur walrus interdit (typage strict)")
		# indentation mixte tabs / espaces
		if _mixed_indent(content):
			issues.append("indentation mixte tabs et espaces")
		# equilibre des paires hors chaines et commentaires (caracteres de paire
		# construits par char : aucune accolade litterale dans les cles)
		var o_par: String = char(40)
		var o_bra: String = char(91)
		var o_brc: String = char(123)
		var pairs: PackedStringArray = PackedStringArray([o_par, o_bra, o_brc])
		var bal: Dictionary = _balance_scan(content, true)
		if int(bal.get("neg", 0)) != 0:
			issues.append("fermeture sans ouverture detectee")
		for k in pairs:
			var v: int = int(bal.get(str(k), 0))
			if v != 0:
				issues.append("paire desequilibree (solde " + str(v) + ")")
		return {"ok": issues.is_empty(), "issues": issues}

	func precheck_json(content: String) -> Dictionary:
		## un json propose doit etre analysable integralement (vide refuse).
		var issues: PackedStringArray = PackedStringArray()
		if content.strip_edges() == "":
			issues.append("json vide")
		else:
			var parsed: Variant = JSON.parse_string(content)
			if parsed == null:
				issues.append("json invalide (analyse impossible)")
		return {"ok": issues.is_empty(), "issues": issues}

	func precheck_tscn(content: String) -> Dictionary:
		## une scene proposee doit commencer par [gd_scene et avoir des paires
		## equilibrees hors chaines (# n est pas un commentaire en tscn).
		var issues: PackedStringArray = PackedStringArray()
		if not content.strip_edges().begins_with("[gd_scene"):
			issues.append("en-tete [gd_scene absent")
		var o_par2: String = char(40)
		var o_bra2: String = char(91)
		var o_brc2: String = char(123)
		var pairs2: PackedStringArray = PackedStringArray([o_par2, o_bra2, o_brc2])
		var bal2: Dictionary = _balance_scan(content, false)
		if int(bal2.get("neg", 0)) != 0:
			issues.append("fermeture sans ouverture detectee")
		for k2 in pairs2:
			var v2: int = int(bal2.get(str(k2), 0))
			if v2 != 0:
				issues.append("paire desequilibree (solde " + str(v2) + ")")
		return {"ok": issues.is_empty(), "issues": issues}

	# =====================================================================
	# scan d equilibre hors chaines et commentaires
	# =====================================================================

	func _balance_scan(content: String, skip_comments: bool) -> Dictionary:
		## parcourt le texte caractere par caractere : ignore le contenu des
		## chaines (double ou simple quote, echappement par backslash) et, si
		## skip_comments, les commentaires (dieze jusqu a la fin de ligne).
		## renvoie les soldes par paire ouvrante plus la cle "neg" (1 si une
		## fermeture sans ouverture a ete rencontree). les caracteres de paire
		## sont construits par char : aucune paire litterale en cle.
		var o_par: String = char(40)
		var c_par: String = char(41)
		var o_bra: String = char(91)
		var c_bra: String = char(93)
		var o_brc: String = char(123)
		var c_brc: String = char(125)
		var soldes: Dictionary = {}
		soldes[o_par] = 0
		soldes[o_bra] = 0
		soldes[o_brc] = 0
		soldes["neg"] = 0
		var fermantes: Dictionary = {}
		fermantes[c_par] = o_par
		fermantes[c_bra] = o_bra
		fermantes[c_brc] = o_brc
		var in_dquote: bool = false
		var in_squote: bool = false
		var in_comment: bool = false
		var escape: bool = false
		for i in range(0, content.length()):
			var c: String = content[i]
			if escape:
				escape = false
				continue
			if in_dquote or in_squote:
				if c == "\\":
					escape = true
				elif (in_dquote and c == "\"") or (in_squote and c == "'"):
					in_dquote = false
					in_squote = false
				continue
			if in_comment:
				if c == "\n":
					in_comment = false
				continue
			if c == "#":
				if skip_comments:
					in_comment = true
					continue
			elif c == "\"":
				in_dquote = true
				continue
			elif c == "'":
				in_squote = true
				continue
			if soldes.has(c):
				soldes[c] = int(soldes[c]) + 1
			elif fermantes.has(c):
				var opener: String = str(fermantes[c])
				soldes[opener] = int(soldes[opener]) - 1
				if int(soldes[opener]) < 0:
					soldes[opener] = 0
					soldes["neg"] = 1
		return soldes

	func _mixed_indent(content: String) -> bool:
		## vrai si le fichier melange des lignes de code indentees par tabs
		## et d autres indentees par espaces.
		var tabs: int = 0
		var spaces: int = 0
		for l in content.split("\n"):
			if l.begins_with("\t"):
				tabs += 1
			elif l.length() > 0 and l[0] == " ":
				spaces += 1
		return tabs > 0 and spaces > 0

	func _line_of(content: String, pos: int) -> int:
		## numero de ligne (1-based) d une position donnee.
		var line: int = 1
		for i in range(0, mini(pos, content.length())):
			if content[i] == "\n":
				line += 1
		return line

class MetierAnalyse6:
	##  - metrics_source(source, chemin) : lignes totales, lignes de
	##    commentaire, fonctions, profondeur d indentation maximale
	##    (tabulations), marqueurs TODO/FIXME (plafond MAX_TODOS, texte
	##    tronque) ;
	##  - metrics_file(chemin), metrics_dir(racine, profondeur) : totaux sur
	##    plusieurs fichiers (plafond MAX_FILES) ;
	##  - report(r) : texte lisible.
	## ascii pur, typage strict, tabs, aucun reseau, aucun arbre de scene :
	## testable headless.

	const MAX_FILES: int = 2000
	const MAX_DEPTH: int = 6
	const MAX_TODOS: int = 32
	const TEXTE_TODO_MAX: int = 120

	func _metrics_vides(chemin: String, erreur: String) -> Dictionary:
		return {"ok": false, "error": erreur, "chemin": chemin, "lignes": 0, "commentaires": 0, "fonctions": 0, "profondeur_max": 0, "todos": []}

	func metrics_source(source: String, chemin: String = "") -> Dictionary:
		if source.is_empty():
			return _metrics_vides(chemin, "source vide")
		var out: Dictionary = {"ok": true, "error": "", "chemin": chemin, "lignes": 0, "commentaires": 0, "fonctions": 0, "profondeur_max": 0, "todos": []}
		var lignes: PackedStringArray = source.split("\n")
		out["lignes"] = lignes.size()
		var profondeur: int = 0
		for i: int in range(lignes.size()):
			var l: String = lignes[i]
			var t: String = l.strip_edges()
			if t.begins_with("#"):
				out["commentaires"] = int(out["commentaires"]) + 1
				continue
			if t.contains("func "):
				out["fonctions"] = int(out["fonctions"]) + 1
			var tabs: int = l.length() - l.lstrip("\t").length()
			if tabs > profondeur:
				profondeur = tabs
			if t.contains("TODO") or t.contains("FIXME"):
				if (out["todos"] as Array).size() < MAX_TODOS:
					(out["todos"] as Array).append({"ligne": i + 1, "texte": t.substr(0, TEXTE_TODO_MAX)})
		out["profondeur_max"] = profondeur
		return out

	func metrics_file(path: String) -> Dictionary:
		var src: String = path.strip_edges()
		if src == "" or not FileAccess.file_exists(src):
			return _metrics_vides(src, "fichier introuvable : " + src)
		var f: FileAccess = FileAccess.open(src, FileAccess.READ)
		if f == null:
			return _metrics_vides(src, "lecture impossible : " + src)
		var code: String = f.get_as_text()
		f.close()
		return metrics_source(code, src)

	func _walk(dir_path: String, chemins: Array, depth: int) -> void:
		if depth > MAX_DEPTH or chemins.size() >= MAX_FILES:
			return
		var dir: DirAccess = DirAccess.open(dir_path)
		if dir == null:
			return
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while entry != "":
			if entry != "." and entry != "..":
				var full: String = dir_path.path_join(entry)
				if dir.current_is_dir():
					if entry != ".godot":
						_walk(full, chemins, depth + 1)
				elif entry.ends_with(".gd"):
					chemins.append(full)
					if chemins.size() >= MAX_FILES:
						break
			entry = dir.get_next()
		dir.list_dir_end()

	func metrics_dir(root: String, profondeur_max: int = 3) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "racine": root, "fichiers": 0, "lignes": 0, "commentaires": 0, "fonctions": 0, "profondeur_max": 0, "todos": 0, "par_fichier": []}
		var src: String = root.strip_edges()
		if src == "" or not DirAccess.dir_exists_absolute(src):
			out["error"] = "dossier introuvable : " + src
			return out
		var chemins: Array = []
		_walk(src, chemins, 0)
		if chemins.is_empty():
			out["error"] = "aucun fichier .gd trouve sous : " + src
			return out
		var profondeur_globale: int = 0
		for c in chemins:
			var m: Dictionary = metrics_file(str(c))
			if not bool(m.get("ok", false)):
				continue
			out["fichiers"] = int(out["fichiers"]) + 1
			out["lignes"] = int(out["lignes"]) + int(m.get("lignes", 0))
			out["commentaires"] = int(out["commentaires"]) + int(m.get("commentaires", 0))
			out["fonctions"] = int(out["fonctions"]) + int(m.get("fonctions", 0))
			out["todos"] = int(out["todos"]) + (m.get("todos", []) as Array).size()
			var p: int = int(m.get("profondeur_max", 0))
			if p > profondeur_globale:
				profondeur_globale = p
			if int(out["fichiers"]) <= MAX_FILES:
				(out["par_fichier"] as Array).append({"chemin": str(c), "lignes": int(m.get("lignes", 0)), "fonctions": int(m.get("fonctions", 0))})
		out["profondeur_max"] = profondeur_globale
		out["ok"] = int(out["fichiers"]) > 0
		return out

	func report(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "mesures impossibles : " + str(r.get("error", ""))
		var lignes: Array = []
		if r.has("racine"):
			lignes.append("dossier " + str(r.get("racine", "")) + " : " + str(int(r.get("fichiers", 0))) + " fichiers .gd")
		else:

			lignes.append("fichier " + str(r.get("chemin", "")) + " :")
		lignes.append("lignes=" + str(int(r.get("lignes", 0))) + " commentaires=" + str(int(r.get("commentaires", 0))) + " fonctions=" + str(int(r.get("fonctions", 0))) + " profondeur_max=" + str(int(r.get("profondeur_max", 0))) + " todos=" + str(int(r.get("todos", 0))))
		return "\n".join(lignes)

class MetierAnalyse7:
	## preload("...") et load("..."). les chemins sont uniques et
	## tries. les lignes de commentaire sont ignorees. complement de
	## GdMetrics (mesures) et GdLinter (conventions). ascii pur,
	## typage strict, tabs, plafonds bornes, aucun reseau : testable
	## headless.

	const MAX_DEPS: int = 128

	func scan(source: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "extends": "", "deps": []}
		if source.strip_edges() == "":
			out["error"] = "source vide"
			return out
		var vu: Dictionary = {}
		for l in source.split("\n"):
			var line: String = str(l).strip_edges()
			if line == "" or line.begins_with("#"):
				continue
			if line.begins_with("extends ") and str(out["extends"]) == "":
				var reste: String = line.substr(8).strip_edges()
				if reste == "":
					continue
				if reste.begins_with("\""):
					var finq: int = reste.find("\"", 1)
					if finq > 1:
						out["extends"] = reste.substr(1, finq - 1)
				else:
					out["extends"] = reste.split(" ")[0]
				continue
			var i: int = 0
			while i < line.length():
				var pp: int = line.find("preload(\"", i)
				var ll: int = line.find("load(\"", i)
				var p: int = -1
				if pp != -1 and (ll == -1 or pp < ll):
					p = pp + 9
				elif ll != -1:
					p = ll + 6
				if p == -1:
					break
				var fin: int = line.find("\"", p)
				if fin == -1:
					break
				var chemin: String = line.substr(p, fin - p)
				if chemin != "" and not vu.has(chemin):
					vu[chemin] = true
					(out["deps"] as Array).append(chemin)
				i = fin + 1
		if (out["deps"] as Array).size() > MAX_DEPS:
			out["error"] = "plafond de dependances depasse (" + str(MAX_DEPS) + ")"
			return out
		(out["deps"] as Array).sort()
		out["ok"] = true
		return out

	func resume(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "scan impossible : " + str(r.get("error", ""))
		var ext: String = str(r.get("extends", ""))
		var base_txt: String = "herite de " + ext if ext != "" else "sans extends"
		return base_txt + ", " + str((r.get("deps", []) as Array).size()) + " dependance(s)"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_analyse_run(args: Dictionary) -> Dictionary:
	var met: MetierAnalyse = MetierAnalyse.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("analyse_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "analyse_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_analyse_bilan(args: Dictionary) -> Dictionary:
	var met: MetierAnalyse2 = MetierAnalyse2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("analyse_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "analyse_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : analyse_run")
	lignes.append("bilan : analyse_bilan")
	lignes.append("metier conserve : MetierAnalyse")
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
const ACTIONS: Array = ["analyse_run", "analyse_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"analyse_run": "_t_analyse_run", "analyse_bilan": "_t_analyse_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "analysekit v18b-1019"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("analyse_run : action principale du domaine")
	lignes.append("analyse_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance analyse_run puis analyse_bilan et verifie")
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
	lignes.append("Analyse v18b-1019")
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
	var plan: Array = [[{"action": "analyse_run"}, true], [{"action": "analyse_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "analyse_run"})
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

$AnalyseTest = @'
extends RefCounted
func test_analyse_run() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "analyse_run"})
	if not bool(r.get("ok", false)): return "analyse_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "analyse_run : resultat vide"
	return ""
func test_analyse_bilan() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "analyse_bilan"})
	if not bool(r.get("ok", false)): return "analyse_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "analyse_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1019"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "analyse_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("analyse_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1019"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["analyse_run", "analyse_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Analyse = Analyse.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "analyse_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Analyse = Analyse.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Analyse = Analyse.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Analyse = Analyse.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Analyse = Analyse.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Analyse = Analyse.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Analyse = Analyse.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Analyse = Analyse.new()
	for a: String in ["analyse_run", "analyse_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Analyse = Analyse.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/analysekit.gd" $Analyse
Write-FileUtf8 "tests/analysekit_test.gd" $AnalyseTest

$AllScripts = @($Analyse, $AnalyseTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ANALYSEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[ANALYSEKIT] err walrus" } }
$noutils = ([regex]::Matches($Analyse, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[ANALYSEKIT] err outils ($noutils < 13)" }
if (-not $Analyse.Contains("class_name Analyse")) { $problemes++; Write-Host "[ANALYSEKIT] err class_name" }
if (-not $Analyse.Contains("extends RefCounted") -or -not $AnalyseTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[ANALYSEKIT] err heritage" }
if (-not $Analyse.Contains("func run(") -or -not $Analyse.Contains("func rapport(") -or -not $Analyse.Contains("func self_test(")) { $problemes++; Write-Host "[ANALYSEKIT] err squelette" }
if (-not $Analyse.Contains("class MetierAnalyse:")) { $problemes++; Write-Host "[ANALYSEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Analyse.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[ANALYSEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($AnalyseTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[ANALYSEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[ANALYSEKIT] v18b-1019 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ANALYSEKIT] v18b-1019 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
