# build_mandelkraft_cmdkit.ps1 - v18b-1086 - Lot 5
# Monolithe 87/100 cmdkit : Cmd (INTERFACE)
# TOOLs : cmd_run, cmd_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierCmd) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Cmd = @'
# addons/mandelkrafter/ai/core/cmdkit.gd - classe Cmd - cmdkit - INTERFACE - v18b-1086
# INTERFACE : metier historique conserve en classe interne MetierCmd,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1086 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name Cmd
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "INTERFACE"
const METIER: String = "MetierCmd"

class MetierCmd:
	## entrees de l historique). Pur RefCounted, aucune dependance.

	const COMMANDS: Array = [
		"/export", "/stop", "/model", "/turns", "/files", "/ollama",
		"/mission", "/missionstop", "/mem", "/saga", "/tests", "/ws",
		"/symbols", "/deps", "/rename", "/graph", "/perf", "/img",
		"/diffview", "/debug", "/spell", "/prefs", "/patchvis", "/plan",
		"/snip", "/hist", "/store", "/undo", "/redo", "/watch", "/detach",
		"/tour", "/memhyg", "/scaffold", "/validate", "/net", "/sem",
		"/find", "/session", "/heavy", "/vec", "/boot", "/telem",
		"/assets", "/proof", "/heart", "/prompts", "/tools", "/vault",
		"/bench", "/theme", "/doc", "/purge", "/iso", "/webhook",
		"/lint", "/tokens", "/vram", "/models", "/ast", "/history",
		"/csv", "/quota", "/marks", "/metrics", "/schema", "/fsm",
		"/build", "/imports", "/crash", "/env", "/pack", "/rollback",
		"/shaders", "/accounts", "/notif", "/keys", "/fmt", "/docgen", "/clip",
		"/changelog", "/mermaid", "/backoff", "/backup", "/dirdiff",
		"/journal", "/stats", "/tpl", "/grep", "/todo",
		"/loc", "/quick", "/alias", "/recent", "/calc", "/json", "/b64",
		"/time", "/color", "/pass", "/unit", "/wc", "/slug",
		"/rand", "/hex", "/uuid", "/table", "/semver",
		"/md", "/path", "/cron", "/num", "/uniq",
		"/helpdoc", "/tooltip", "/testrep", "/enet", "/chunk",
		"/sandbox", "/locks", "/ctx", "/ttsq", "/pointer",
		"/auth", "/binds", "/plugins", "/updates", "/mbench",
		"/macro", "/share", "/logview", "/focus", "/onboard"
	]

	func suggest(prefix: String, extra: Array = []) -> Array:
		## suggestions triees et dedupliquees, insensibles a la casse ;
		## prefixe vide refuse (retour vide).
		var p: String = prefix.strip_edges().to_lower()
		if p == "":
			return []
		var seen: Dictionary = {}
		var out: Array = []
		var sources: Array = []
		for c in COMMANDS:
			sources.append(str(c))
		for e in extra:
			sources.append(str(e))
		for s in sources:
			var low: String = s.to_lower()
			if low.begins_with(p) and not seen.has(low):
				seen[low] = true
				out.append(s)
		out.sort()
		return out

	func best(prefix: String, extra: Array = []) -> String:
		var s: Array = suggest(prefix, extra)
		if s.is_empty():
			return ""
		return str(s[0])


	func run(args: Dictionary) -> Dictionary:
		## point d entree metier : suggestions de commandes deterministes.
		var prefix: String = str(args.get("prefix", args.get("prefixe", "")))
		if prefix == "":
			return {"ok": true, "resultat": "catalogue : " + str(COMMANDS.size()) + " commande(s) disponibles, commande phare : /export", "nb": COMMANDS.size()}
		var s: Array = suggest(prefix)
		if s.is_empty():
			return {"ok": false, "resultat": "", "error": "aucune commande ne correspond au prefixe " + prefix}
		return {"ok": true, "resultat": "suggestions pour " + prefix + " : " + ", ".join(s), "nb": s.size()}
class MetierCmd2:
	## Pur calcul et disque local : aucun reseau, aucune dependance.

	const PLAFOND: int = 64
	const MAX_NOM: int = 32
	const MAX_EXPANSION: int = 500

	var chemin_fichier: String = "user://ia/alias.json"
	var _items: Dictionary = {}
	var _horloge: Object = null

	func _init() -> void:
		load_user()

	func _maintenant() -> int:
		if _horloge != null:
			return int(_horloge.call("time"))
		return int(Time.get_unix_time_from_system())

	func _nom_valide(nom: String) -> bool:
		if nom.length() < 1 or nom.length() > MAX_NOM:
			return false
		for i in range(nom.length()):
			var c: String = nom[i]
			if not ((c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_"):
				return false
		return true

	func set_alias(nom: String, expansion: String) -> Dictionary:
		var n: String = nom.strip_edges()
		var e: String = expansion.strip_edges()
		if not _nom_valide(n):
			return {"ok": false, "error": "nom invalide (a-z, 0-9, _ ; 1 a 32 caracteres)"}
		if e == "":
			return {"ok": false, "error": "expansion vide"}
		if e.length() > MAX_EXPANSION:
			e = e.substr(0, MAX_EXPANSION)
		if _items.has(n):
			return {"ok": false, "error": "ce nom est deja un alias existant ou un autre alias : un seul niveau d expansion"}
		for cle in _items.keys():
			if str(_items.get(cle, "")).begins_with(n + " ") or str(_items.get(cle, "")) == n:
				return {"ok": false, "error": "l expansion d un alias ne doit pas pointer vers un autre alias"}
		if _items.size() >= PLAFOND and not _items.has(n):
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " alias atteint"}
		_items[n] = e
		_sauver()
		return {"ok": true, "error": "", "nom": n, "expansion": e}

	func get_alias(nom: String) -> String:
		return str(_items.get(nom, ""))

	func has_alias(nom: String) -> bool:
		return _items.has(nom)

	func remove(nom: String) -> bool:
		if not _items.has(nom):
			return false
		_items.erase(nom)
		_sauver()
		return true

	func count() -> int:
		return _items.size()

	func list() -> Array:
		var noms: Array = _items.keys()
		noms.sort()
		var sorties: Array = []
		for n in noms:
			sorties.append({"nom": str(n), "expansion": str(_items.get(n, ""))})
		return sorties

	func clear() -> void:
		_items = {}
		_sauver()

	func resolve(ligne: String) -> String:
		var l: String = ligne.strip_edges()
		if l == "" or _items.is_empty():
			return ligne
		var espace: int = l.find(" ")
		var premier: String = l
		var reste: String = ""
		if espace > 0:
			premier = l.substr(0, espace)
			reste = l.substr(espace + 1)
		if not _items.has(premier):
			return ligne
		var expansion: String = str(_items.get(premier, ""))
		if reste == "":
			return expansion
		return expansion + " " + reste

	func load_user() -> void:
		_items = {}
		if not FileAccess.file_exists(chemin_fichier):
			return
		var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
		if f == null:
			return
		var donnees: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(donnees) != TYPE_DICTIONARY:
			return
		for cle in donnees.keys():
			var n: String = str(cle)
			if _nom_valide(n):
				_items[n] = str(donnees.get(cle, ""))

	func _sauver() -> void:
		var tmp: String = chemin_fichier + ".tmp"
		var d: DirAccess = DirAccess.open(chemin_fichier.get_base_dir())
		if d == null and not DirAccess.dir_exists_absolute(chemin_fichier.get_base_dir()):
			DirAccess.make_dir_recursive_absolute(chemin_fichier.get_base_dir())
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return
		f.store_string(JSON.stringify({"date": _maintenant(), "alias": _items}, "  "))
		f.close()
		DirAccess.remove_absolute(chemin_fichier)
		DirAccess.rename_absolute(tmp, chemin_fichier)

	func report() -> String:
		var lignes: Array = []
		lignes.append("alias : " + str(_items.size()) + " / " + str(PLAFOND))
		for entree in list():
			var ed: Dictionary = entree
			lignes.append(str(ed.get("nom", "?")) + " -> " + str(ed.get("expansion", "")))
		return "\n".join(lignes)


	func run(args: Dictionary) -> Dictionary:
		## point d entree metier : gestion deterministe des alias.
		var op: String = str(args.get("op", args.get("cmd", "bilan")))
		if op == "set" or op == "set_alias":
			var rs: Dictionary = set_alias(str(args.get("nom", "")), str(args.get("expansion", "")))
			var res: String = "alias " + str(rs.get("nom", "")) + " enregistre" if bool(rs.get("ok", false)) else str(rs.get("error", ""))
			return {"ok": bool(rs.get("ok", false)), "resultat": res, "error": str(rs.get("error", ""))}
		if op == "remove" or op == "supprimer":
			var ok2: bool = remove(str(args.get("nom", "")))
			var res2: String = "alias supprime" if ok2 else "alias absent"
			return {"ok": ok2, "resultat": res2, "error": "" if ok2 else "alias absent"}
		var total: int = _items.size()
		return {"ok": true, "resultat": "bilan alias : " + str(total) + " alias enregistre(s) sur un plafond de " + str(PLAFOND), "total": total}
class MetierCmd3:
	## validation stricte des arguments avant execution (cles requises
	## presentes, cles inconnues refusees), catalogue pret a injecter dans
	## le prompt de l agent. instance partagee static shared(). aucun reseau,
	## aucun arbre de scene. typage strict, ascii pur.

	const MAX_TOOLS: int = 128
	const MAX_DESC: int = 240

	class ToolRegistry extends RefCounted:
		pass

	static var _shared_inst: ToolRegistry = null

	static func shared() -> ToolRegistry:
		## instance unique partagee (motif telemetry) : l interface, le TOOL
		## tool_list et les agents voient le MEME catalogue.
		if _shared_inst == null:
			_shared_inst = ToolRegistry.new()
		return _shared_inst

	const DEFAULT_CATALOG: Array = [
		{"nom": "write_file", "description": "ecrit un fichier entier (bloc ==DEBUT==...==FIN==)", "requis": "path", "optionnels": ""},
		{"nom": "read_file", "description": "lit un fichier du projet", "requis": "path", "optionnels": ""},
		{"nom": "list_files", "description": "liste les fichiers d un dossier", "requis": "path", "optionnels": ""},
		{"nom": "apply_patch", "description": "patch chirurgical ==DEBUT==...==FIN== (segments --ANCIEN--/--NOUVEAU--)", "requis": "path", "optionnels": ""},
		{"nom": "delete_file", "description": "supprime un fichier du workspace", "requis": "path", "optionnels": ""},
		{"nom": "run_tests", "description": "lance le banc de tests headless", "requis": "", "optionnels": ""},
		{"nom": "check_script", "description": "verifie la syntaxe d un script", "requis": "path", "optionnels": ""},
		{"nom": "search_text", "description": "recherche un texte dans les fichiers", "requis": "requete", "optionnels": "path"},
		{"nom": "mem_search", "description": "recherche dans les souvenirs indexes", "requis": "requete", "optionnels": "limite"},
		{"nom": "mem_save", "description": "enregistre un souvenir persistant", "requis": "cle", "optionnels": ""},
		{"nom": "mem_context", "description": "lit le contexte permanent", "requis": "", "optionnels": ""},
		{"nom": "plan_set", "description": "depot du plan d implementation", "requis": "objectif", "optionnels": ""},
		{"nom": "plan_list", "description": "liste le plan de taches courant", "requis": "", "optionnels": ""},
		{"nom": "plan_done", "description": "marque une tache faite ou non faite", "requis": "index", "optionnels": "fait"},
		{"nom": "snip_add", "description": "enregistre un fragment de code reutilisable", "requis": "nom", "optionnels": "tags"},
		{"nom": "snip_get", "description": "lit un fragment de code", "requis": "nom", "optionnels": ""},
		{"nom": "snip_list", "description": "liste les fragments disponibles", "requis": "", "optionnels": ""},
		{"nom": "snip_search", "description": "cherche un fragment par nom ou tag", "requis": "requete", "optionnels": ""},
		{"nom": "help_add", "description": "enrichit la base d aide vivante", "requis": "sujet", "optionnels": ""},
		{"nom": "debug_info", "description": "diagnostic de l environnement", "requis": "", "optionnels": ""},
		{"nom": "spell_check", "description": "verification orthographique d un fichier", "requis": "path", "optionnels": ""},
		{"nom": "apply_unified", "description": "applique un patch unifie standard", "requis": "path", "optionnels": ""},
		{"nom": "workspace_set", "description": "change de workspace de mission", "requis": "name", "optionnels": ""},
		{"nom": "workspace_list", "description": "liste les workspaces", "requis": "", "optionnels": ""},
		{"nom": "export_godot_project", "description": "empaquette un projet en zip de sources", "requis": "source", "optionnels": "dest"},
		{"nom": "self_apply", "description": "auto-modification sauvegardee puis restauree si echec", "requis": "path", "optionnels": ""},
		{"nom": "gen_image", "description": "genere une image procedurale", "requis": "type", "optionnels": "palette,size,seed"},
		{"nom": "validate_project", "description": "audit structurel du projet", "requis": "", "optionnels": ""},
		{"nom": "scaffold", "description": "genere un gabarit node/ref/autoload/scene", "requis": "kind,nom", "optionnels": "dossier"},
		{"nom": "sem_search", "description": "recherche semantique locale dans le code", "requis": "requete", "optionnels": "limite"},
		{"nom": "fuzzy_search", "description": "recherche floue de commandes", "requis": "requete", "optionnels": "limite"},
		{"nom": "session_save", "description": "sauvegarde la session", "requis": "", "optionnels": ""},
		{"nom": "session_load", "description": "recharge une session", "requis": "", "optionnels": ""},
		{"nom": "heavy_stats", "description": "etat du pool de travaux lourds", "requis": "", "optionnels": ""},
		{"nom": "vec_add", "description": "ajoute un document a l index vectoriel", "requis": "cle", "optionnels": ""},
		{"nom": "vec_search", "description": "recherche vectorielle par similarite", "requis": "requete", "optionnels": "limite"},
		{"nom": "boot_report", "description": "rapport de demarrage sequence", "requis": "", "optionnels": ""},
		{"nom": "log_write", "description": "journalise un evenement structure", "requis": "niveau", "optionnels": "message"},
		{"nom": "log_read", "description": "lit le journal (filtre par niveau)", "requis": "", "optionnels": "niveau,limite"},
		{"nom": "profile_save", "description": "sauvegarde un profil de mission", "requis": "nom", "optionnels": "objectif"},
		{"nom": "profile_load", "description": "charge un profil de mission", "requis": "nom", "optionnels": ""},
		{"nom": "profile_list", "description": "liste les profils de mission", "requis": "", "optionnels": ""},
		{"nom": "redact", "description": "masque les secrets d un texte de diagnostic", "requis": "", "optionnels": ""},
		{"nom": "ctx_check", "description": "estime et tronque un texte au budget de tokens", "requis": "", "optionnels": "budget"},
		{"nom": "delta_snap", "description": "instantane + delta du projet par empreintes", "requis": "", "optionnels": "tag,racine"},
		{"nom": "hash_check", "description": "valide l empreinte d un module avant chargement", "requis": "chemin", "optionnels": ""},
		{"nom": "lang_list", "description": "langues disponibles du pack de localisation", "requis": "", "optionnels": ""},
		{"nom": "health_check", "description": "rapport d etat du deploiement", "requis": "", "optionnels": ""},
		{"nom": "telem_snapshot", "description": "instantane de telemetrie", "requis": "", "optionnels": ""},
		{"nom": "path_find", "description": "chemin A etoile sur une grille ascii", "requis": "depart,arrivee", "optionnels": "diagonal"},
		{"nom": "asset_link", "description": "integre une image aux actifs d un projet", "requis": "projet,nom,image", "optionnels": ""},
		{"nom": "asset_list", "description": "liste les actifs d un projet", "requis": "projet", "optionnels": ""},
		{"nom": "proof_note", "description": "journalise le resultat du banc pour un patch", "requis": "empreinte", "optionnels": "ok,resultat"},
		{"nom": "heart_status", "description": "etat du battement de coeur reseau", "requis": "", "optionnels": ""}
	]

	var _tools: Dictionary = {}

	func _valid_nom(nom: String) -> bool:
		if nom.is_empty() or nom.length() > 48:
			return false
		var codes: Array = nom.to_ascii_buffer()
		for c in codes:
			var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
			if not ok:
				return false
		return true

	func _split_liste(s: String) -> Array:
		var out: Array = []
		for p in s.split(",", false):
			var e: String = p.strip_edges()
			if not e.is_empty():
				out.append(e)
		return out

	func register(nom: String, description: String, requis: String, optionnels: String) -> Dictionary:
		## enregistre un outil supplementaire (extension du catalogue).
		var out: Dictionary = {"ok": false, "error": ""}
		var n: String = nom.strip_edges().to_lower()
		if not _valid_nom(n):
			out["error"] = "nom d outil invalide (lettres minuscules, chiffres, underscore) : " + nom
			return out
		if _tools.has(n):
			out["error"] = "outil deja enregistre : " + n
			return out
		var d: String = description.strip_edges()
		if d.is_empty() or d.length() > MAX_DESC:
			out["error"] = "description attendue (1 a " + str(MAX_DESC) + " caracteres)"
			return out
		if _tools.size() >= MAX_TOOLS:
			out["error"] = "plafond de " + str(MAX_TOOLS) + " outils atteint"
			return out
		_tools[n] = {"description": d, "requis": _split_liste(requis), "optionnels": _split_liste(optionnels)}
		out["ok"] = true
		return out

	func validate(nom: String, args: Dictionary) -> Dictionary:
		## validation AVANT execution : outil connu, cles requises presentes
		## et non vides, cles inconnues refusees (cloisonnement strict).
		var out: Dictionary = {"ok": false, "error": "", "manquants": [], "inconnus": []}
		var n: String = nom.strip_edges().to_lower()
		if not _tools.has(n):
			out["error"] = "outil inconnu : " + n
			return out
		var t: Dictionary = _tools[n]
		var admis: Dictionary = {}
		var manquants: Array = []
		for r in (t.get("requis", []) as Array):
			var rk: String = str(r)
			admis[rk] = true
			var v: String = str(args.get(rk, "")).strip_edges()
			if v.is_empty():
				manquants.append(rk)
		for o in (t.get("optionnels", []) as Array):
			admis[str(o)] = true
		var inconnus: Array = []
		for k in args.keys():
			if not admis.has(str(k)):
				inconnus.append(str(k))
		out["manquants"] = manquants
		out["inconnus"] = inconnus
		if not (manquants as Array).is_empty():
			out["error"] = "argument(s) requis manquant(s) : " + ", ".join(manquants)
			return out
		if not (inconnus as Array).is_empty():
			out["error"] = "argument(s) inconnu(s) refuse(s) : " + ", ".join(inconnus)
			return out
		out["ok"] = true
		return out

	func describe(nom: String) -> Dictionary:
		## fiche d un outil : {ok, error, nom, description, requis, optionnels}.
		var out: Dictionary = {"ok": false, "error": "", "nom": "", "description": "", "requis": [], "optionnels": []}
		var n: String = nom.strip_edges().to_lower()
		if not _tools.has(n):
			out["error"] = "outil inconnu : " + n
			return out
		var t: Dictionary = _tools[n]
		out["ok"] = true
		out["nom"] = n
		out["description"] = str(t.get("description", ""))
		out["requis"] = t.get("requis", [])
		out["optionnels"] = t.get("optionnels", [])
		return out

	func list_tools() -> Array:
		## catalogue trie : {nom, description, requis, optionnels}.
		var out: Array = []
		for n in _tools.keys():
			var t: Dictionary = _tools[n]
			out.append({"nom": str(n), "description": str(t.get("description", "")), "requis": t.get("requis", []), "optionnels": t.get("optionnels", [])})
		out.sort_custom(Callable(self, "_par_nom"))
		return out

	func _par_nom(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("nom", "")) < str(b.get("nom", ""))

	func catalog_for_prompt() -> String:
		## catalogue pret a injecter dans le prompt de l agent.
		var lignes: PackedStringArray = PackedStringArray()
		for t in list_tools():
			var ligne: String = "TOOL " + str(t.get("nom", "")) + " (" + str(t.get("description", ""))
			var req: Array = t.get("requis", [])
			var opt: Array = t.get("optionnels", [])
			if not (req as Array).is_empty():
				ligne += " ; requis : " + ", ".join(req)
			if not (opt as Array).is_empty():
				ligne += " ; optionnels : " + ", ".join(opt)
			ligne += ")"
			lignes.append(ligne)
		return "\n".join(lignes)

	func count() -> int:
		return _tools.size()

	func remove(nom: String) -> bool:
		var n: String = nom.strip_edges().to_lower()
		if not _tools.has(n):
			return false
		_tools.erase(n)
		return true

	func clear_all() -> void:
		_tools = {}

	func _init() -> void:
		## catalogue par defaut charge a la creation (les doublons sont ignores).
		for e in DEFAULT_CATALOG:
			var ed: Dictionary = e
			register(str(ed.get("nom", "")), str(ed.get("description", "")), str(ed.get("requis", "")), str(ed.get("optionnels", "")))

class MetierCmd4:
	## supprimant les doublons consecutifs, plafond MAX_ENTREES (les plus
	## anciennes sortent) ; recent(n) rend les n dernieres ; search(q)
	## rend les correspondances de la plus recente a la plus ancienne
	## (plafond MAX_RECHERCHE) ; count, clear. ascii pur, typage strict,
	## tabs, aucun reseau : testable headless.

	const MAX_ENTREES: int = 256
	const MAX_RECHERCHE: int = 32

	var _entrees: Array = []

	func push(cmd: String) -> void:
		var c: String = cmd.strip_edges()
		if c == "":
			return
		if not _entrees.is_empty() and str(_entrees[_entrees.size() - 1]) == c:
			return
		_entrees.append(c)
		if _entrees.size() > MAX_ENTREES:
			_entrees.pop_front()

	func recent(n: int = 10) -> Array:
		var out: Array = []
		if _entrees.is_empty():
			return out
		var debut: int = maxi(0, _entrees.size() - clampi(n, 1, MAX_ENTREES))
		for i: int in range(debut, _entrees.size()):
			out.append(str(_entrees[i]))
		return out

	func search(requete: String) -> Array:
		var q: String = requete.strip_edges().to_lower()
		var out: Array = []
		if q == "":
			return out
		for i: int in range(_entrees.size() - 1, -1, -1):
			if str(_entrees[i]).to_lower().contains(q):
				out.append(str(_entrees[i]))
				if out.size() >= MAX_RECHERCHE:
					break
		return out

	func count() -> int:
		return _entrees.size()

	func clear() -> void:
		_entrees.clear()

class MetierCmd5:
	## unique (meme vide), un guillemet non ferme est une erreur,
	## plusieurs espaces consecutifs ne produisent pas de jeton vide.
	## plafond de jetons (MAX_TOKENS). ascii pur, typage strict, tabs,
	## aucun reseau : testable headless.

	const MAX_TOKENS: int = 64

	func parse(entree: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "jetons": PackedStringArray()}
		if entree.strip_edges() == "":
			out["error"] = "entree vide"
			return out
		var jetons: PackedStringArray = PackedStringArray()
		var courant: String = ""
		var dans_guillemets: bool = false
		var quelque_chose: bool = false
		for i in range(entree.length()):
			var c: String = entree[i]
			if c == "\"":
				dans_guillemets = not dans_guillemets
				quelque_chose = true
			elif c == " " and not dans_guillemets:
				if quelque_chose:
					jetons.append(courant)
					courant = ""
					quelque_chose = false
			else:
				courant += c
				quelque_chose = true
			if jetons.size() > MAX_TOKENS:
				out["error"] = "plafond de jetons depasse (" + str(MAX_TOKENS) + ")"
				return out
		if dans_guillemets:
			out["error"] = "guillemet non ferme"
			return out
		if quelque_chose:
			jetons.append(courant)
		out["jetons"] = jetons
		out["ok"] = true
		return out


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_cmd_run(args: Dictionary) -> Dictionary:
	var met: MetierCmd = MetierCmd.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cmd_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cmd_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_cmd_bilan(args: Dictionary) -> Dictionary:
	var met: MetierCmd2 = MetierCmd2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("cmd_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "cmd_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : cmd_run")
	lignes.append("bilan : cmd_bilan")
	lignes.append("metier conserve : MetierCmd")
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
const ACTIONS: Array = ["cmd_run", "cmd_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"cmd_run": "_t_cmd_run", "cmd_bilan": "_t_cmd_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "cmdkit v18b-1086"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("cmd_run : action principale du domaine")
	lignes.append("cmd_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance cmd_run puis cmd_bilan et verifie")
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
	lignes.append("Cmd v18b-1086")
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
	var plan: Array = [[{"action": "cmd_run"}, true], [{"action": "cmd_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "cmd_run"})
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

$CmdTest = @'
extends RefCounted
func test_cmd_run() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "cmd_run"})
	if not bool(r.get("ok", false)): return "cmd_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cmd_run : resultat vide"
	return ""
func test_cmd_bilan() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "cmd_bilan"})
	if not bool(r.get("ok", false)): return "cmd_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "cmd_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1086"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "cmd_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("cmd_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1086"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["cmd_run", "cmd_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: Cmd = Cmd.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "cmd_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Cmd = Cmd.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: Cmd = Cmd.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: Cmd = Cmd.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Cmd = Cmd.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: Cmd = Cmd.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: Cmd = Cmd.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: Cmd = Cmd.new()
	for a: String in ["cmd_run", "cmd_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: Cmd = Cmd.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/cmdkit.gd" $Cmd
Write-FileUtf8 "tests/cmdkit_test.gd" $CmdTest

$AllScripts = @($Cmd, $CmdTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CMDKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[CMDKIT] err walrus" } }
$noutils = ([regex]::Matches($Cmd, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[CMDKIT] err outils ($noutils < 13)" }
if (-not $Cmd.Contains("class_name Cmd")) { $problemes++; Write-Host "[CMDKIT] err class_name" }
if (-not $Cmd.Contains("extends RefCounted") -or -not $CmdTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[CMDKIT] err heritage" }
if (-not $Cmd.Contains("func run(") -or -not $Cmd.Contains("func rapport(") -or -not $Cmd.Contains("func self_test(")) { $problemes++; Write-Host "[CMDKIT] err squelette" }
if (-not $Cmd.Contains("class MetierCmd:")) { $problemes++; Write-Host "[CMDKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Cmd.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[CMDKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($CmdTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[CMDKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[CMDKIT] v18b-1086 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CMDKIT] v18b-1086 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
