class_name SpellCheck
extends RefCounted
## SpellCheck : correcteur orthographique francais pour les commentaires
## des .gd et le contenu des .md.
##  - dictionnaire integre de mots courants + vocabulaire technique du
##    projet, stockes SANS accents (comparaison sur forme pliee ascii) ;
##  - dictionnaire personnel persistant user://ia/dico_perso.json
##    (add_personal, listable par perso_summary) ;
##  - les mots de moins de 3 lettres et les mots contenant un chiffre sont
##    ignores (identifiants, nombres, versions) ;
##  - suggest(mot, limite) : distance de Levenshtein <= 2 (DP 2 lignes).
## le pliage des accents passe par des echappements unicode GDScript :
## ce fichier reste en ascii pur (regle du projet). typage strict.

var perso_path: String = "user://ia/dico_perso.json"
var _words_regex: RegEx = null
var _regex_pool: RefCounted = null

const SOURCE: String = "\u00e0\u00e2\u00e4\u00e9\u00e8\u00ea\u00eb\u00ee\u00ef\u00f4\u00f6\u00f9\u00fb\u00fc\u00e7\u00ff\u00c0\u00c2\u00c4\u00c9\u00c8\u00ca\u00cb\u00ce\u00cf\u00d4\u00d6\u00d9\u00db\u00dc\u00c7"
const TARGET: String = "aaaeeeeiioouuucyAAAEEEEIIOOUUUC"
const MAX_DISTANCE: int = 2

const DICO: Array = ["abord", "absent", "accepte", "active", "activer", "affiche", "afficher", "affichage", "agent", "agents", "ainsi", "aleatoire", "alors", "arborescence", "arret", "argument", "arguments", "attention", "aucun", "augmente", "aussi", "autre", "autres", "automatique", "autour", "available", "avoir", "barre", "besoin", "bien", "bilan", "bilans", "bonne", "bonjour", "boucle", "bouton", "cache", "calcul", "capacite", "caractere", "caracteres", "cas", "cependant", "ceci", "cela", "celle", "celui", "chaque", "charge", "chargement", "chargements", "cherche", "chemin", "chemins", "chez", "choix", "classe", "classes", "cle", "cles", "code", "colonne", "commentaire", "commentaires", "comme", "complet", "complete", "completion", "compris", "connexion", "constante", "constantes", "contenu", "contenus", "contraire", "correct", "correcte", "correcteur", "correctif", "correctifs", "couleur", "couleurs", "dans", "debut", "deja", "demarrage", "depuis", "derniere", "des", "descendant", "desactive", "desactiver", "deux", "devrait", "dictionnaire", "diff", "difference", "differences", "different", "differentes", "direct", "disponible", "disponibles", "doit", "donc", "donnee", "donnees", "dossier", "dossiers", "duree", "ecriture", "egal", "elle", "elles", "empeche", "encore", "enfin", "ensuite", "entier", "entre", "erreur", "erreurs", "est", "estimation", "estimer", "etant", "etre", "exemple", "existe", "exploitation", "export", "exporte", "exporter", "execution", "executer", "fenetre", "fenetres", "fichier", "fichiers", "flux", "fonction", "fonctions", "format", "formation", "genere", "generer", "generation", "grace", "grand", "grande", "greffon", "greffons", "ici", "identifiant", "identifiants", "impossible", "inclus", "index", "inference", "informatique", "initialisation", "injecte", "injection", "invalide", "jamais", "journal", "jusqu", "lancement", "ligne", "lignes", "limite", "local", "locale", "lors", "lorsque", "lui", "malgre", "manuelle", "maximum", "memoire", "menu", "menus", "merci", "message", "messages", "mesure", "mise", "mode", "modele", "modeles", "moderne", "modification", "module", "modules", "moins", "monolithe", "monolithes", "mots", "moyenne", "neanmoins", "nombre", "nombreux", "nomme", "non", "note", "nouveau", "nouveaux", "obtenu", "obtenue", "onglet", "onglets", "onze", "option", "options", "ordre", "orthographe", "outils", "parametre", "parametres", "parce", "parcourt", "pareil", "parfois", "partie", "partiel", "partielle", "pendant", "pense", "pent", "perdre", "permet", "peut", "peuvent", "pire", "plusieurs", "plutot", "police", "pour", "pourquoi", "pourtant", "present", "probleme", "problemes", "processus", "projet", "projets", "puisque", "quand", "quatre", "que", "quel", "quelle", "question", "qui", "quoi", "racine", "reglage", "reglages", "regle", "regler", "reponse", "requete", "requetes", "reste", "restauration", "retour", "reussite", "reutilise", "sauvegarde", "script", "scripts", "section", "sections", "selon", "semaine", "serveur", "seulement", "signal", "signaux", "soit", "souvenir", "souvenirs", "souvent", "sous", "structure", "suggestion", "suggestions", "sur", "surtout", "tache", "taches", "taille", "tant", "temps", "test", "tests", "texte", "textes", "toujours", "tous", "toute", "toutefois", "toutes", "tout", "tres", "trouve", "typage", "type", "types", "une", "unique", "valeur", "valeurs", "variable", "variables", "version", "versions", "vers", "verification", "verifie", "verifier", "veut", "vitesse", "voire", "votre", "vous"]

const CODE: Array = ["aabb", "acceptdialog", "add", "add_child", "add_item", "add_text", "addons", "ai", "anchor", "api", "apply", "array", "ascii", "autoload", "autoloads", "await", "bat", "bbcode", "bool", "bom", "button", "callable", "canvas", "cfg", "checkbox", "check", "chr", "class", "class_name", "client", "color", "config", "configfile", "connect", "const", "container", "control", "count", "create", "debug", "default", "dict", "dictionary", "diff", "diffengine", "diffview", "dir", "diraccess", "dispatch", "dico", "editor", "elif", "else", "emit", "engine", "enum", "env", "error", "etc", "event", "export", "extends", "false", "file", "fileaccess", "files", "file_exists", "float", "flush", "for", "fps", "func", "gd", "gdscript", "saga", "get", "get_node", "godot", "gui", "hash", "headless", "http", "https", "hunk", "id", "if", "img", "index", "int", "is", "join", "json", "keep_alive", "key", "label", "launch", "lcs", "left", "levenshtein", "line", "lineedit", "log", "loop", "mandelkraft", "match", "max", "mem", "memory", "menu", "menubar", "mission", "missioncontrol", "mutex", "name", "ndjson", "new", "node", "null", "o", "object", "ollama", "optionbutton", "ollamaclient", "pack", "packed", "packedbytearray", "packedstringarray", "panel", "param", "parse", "patch", "path", "path_join", "perf", "perfguard", "pid", "png", "poll", "popup", "popupmenu", "prefs", "prefskit", "process", "progressbar", "project", "ps", "psi", "psx", "push_color", "ram", "read", "regex", "reload", "remap", "rename", "replace", "req", "request", "res", "resource", "resourceloader", "restore", "return", "rich", "richtextlabel", "right", "root", "rpc", "rt", "run", "save", "scan", "script", "scroll", "search", "self", "selfmod", "server", "servers", "session", "set", "signal", "size", "spell", "spellcheck", "spinbox", "sse", "start", "static", "stop", "stream", "string", "strip", "sub", "tab", "tabs", "target", "task", "test", "tests", "text", "textedit", "thread", "timeout", "tls", "tool", "tools", "true", "tts", "turns", "type", "ui", "unicode", "unified", "unzip", "update", "url", "utf", "vbox", "vector", "version", "view", "void", "walrus", "while", "width", "window", "windowtitle", "with", "write", "yaml", "yield", "zip", "zippacker"]

func fold(text: String) -> String:
	var out: String = text
	var i: int = 0
	while i < SOURCE.length():
		out = out.replace(SOURCE[i], TARGET[i])
		i += 1
	return out

func _is_known(word: String, perso: Dictionary) -> bool:
	if DICO.has(word) or CODE.has(word) or perso.has(word):
		return true
	var singular: String = word.substr(0, word.length() - 1)
	if word.ends_with("s") and word.length() > 3 and (DICO.has(singular) or CODE.has(singular) or perso.has(singular)):
		return true
	return false

func _make_words_regex() -> RegEx:
	## fabrique l expression reguliere des mots (factory de la reserve).
	var re: RegEx = RegEx.new()
	if re.compile("[a-z0-9]+") != OK:
		return null
	return re

func _get_words_regex() -> RegEx:
	## expression reguliere compilee UNE SEULE fois puis reutilisee :
	## reserve ObjectPool du monolithe heavykit si present, instance
	## directe sinon (moins d allocations repetees, contrainte 1 Go).
	if _words_regex != null:
		return _words_regex
	var pool_path: String = "res://addons/mandelkrafter/ai/core/object_pool.gd"
	if _regex_pool == null and ResourceLoader.exists(pool_path):
		var p: RefCounted = load(pool_path).new()
		p.call("setup", Callable(self, "_make_words_regex"))
		_regex_pool = p
	if _regex_pool != null:
		var obj: Variant = _regex_pool.call("acquire")
		if obj is RegEx:
			_words_regex = obj
	if _words_regex == null:
		_words_regex = _make_words_regex()
	return _words_regex

func regex_stats() -> String:
	## etat de la reserve d expressions regulieres (diagnostic).
	if _regex_pool != null:
		return str(_regex_pool.call("stats"))
	return "reserve absente : instance directe"

func check_text(text: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "mots": [], "lignes": 0}
	var perso: Dictionary = _load_perso()
	var words_regex: RegEx = _get_words_regex()
	if words_regex == null:
		out["error"] = "expression reguliere invalide"
		return out
	var found: Array = []
	var lines: PackedStringArray = fold(text.to_lower()).split("\n")
	var ln: int = 0
	for line in lines:
		ln += 1
		var matches: Array = words_regex.search_all(line)
		for m in matches:
			var w: String = str(m.get_string())
			if w.length() < 3:
				continue
			var has_digit: bool = false
			var ci: int = 0
			while ci < w.length():
				if w.unicode_at(ci) >= 48 and w.unicode_at(ci) <= 57:
					has_digit = true
					break
				ci += 1
			if has_digit:
				continue
			if _is_known(w, perso):
				continue
			found.append({"mot": w, "ligne": ln})
	out["ok"] = true
	out["mots"] = found
	out["lignes"] = ln
	return out

func check_file(path: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "mots": [], "lignes": 0}
	var target: String = path.strip_edges()
	if target == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(target):
		out["error"] = "fichier introuvable : " + target
		return out
	var content: String = FileAccess.get_file_as_string(target)
	var text_to_check: String = content
	if target.ends_with(".gd"):
		var kept: PackedStringArray = PackedStringArray()
		for line in content.split("\n"):
			var hash_pos: int = line.find("#")
			if hash_pos >= 0:
				kept.append(line.substr(hash_pos))
		text_to_check = "\n".join(kept)
	var r: Dictionary = check_text(text_to_check)
	out["ok"] = true
	out["path"] = target
	out["mots"] = r.get("mots", [])
	out["lignes"] = int(r.get("lignes", 0))
	return out

func suggest(word: String, limite: int = 3) -> PackedStringArray:
	var w: String = fold(word.strip_edges().to_lower())
	var best: Array = []
	for entry in DICO:
		var e: String = str(entry)
		var d: int = _levenshtein(w, e)
		if d > 0 and d <= MAX_DISTANCE:
			best.append({"mot": e, "d": d})
	best.sort_custom(func(a, b): return int(a["d"]) < int(b["d"]))
	var out: PackedStringArray = PackedStringArray()
	for b in best:
		if out.size() >= maxi(1, limite):
			break
		out.append(str(b["mot"]))
	return out

func _levenshtein(a: String, b: String) -> int:
	var la: int = a.length()
	var lb: int = b.length()
	if la == 0:
		return lb
	if lb == 0:
		return la
	var prev: PackedInt32Array = PackedInt32Array()
	var curr: PackedInt32Array = PackedInt32Array()
	var j: int = 0
	while j <= lb:
		prev.append(j)
		curr.append(0)
		j += 1
	var i: int = 1
	while i <= la:
		curr[0] = i
		j = 1
		while j <= lb:
			var cost: int = 1
			if a[i - 1] == b[j - 1]:
				cost = 0
			var best: int = prev[j] + 1
			var ins: int = curr[j - 1] + 1
			var sub: int = prev[j - 1] + cost
			if ins < best:
				best = ins
			if sub < best:
				best = sub
			curr[j] = best
			j += 1
		var k: int = 0
		while k <= lb:
			prev[k] = curr[k]
			k += 1
		i += 1
	return curr[lb]

func add_personal(word: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "mot": ""}
	var w: String = fold(word.strip_edges().to_lower())
	if w.length() < 2:
		out["error"] = "mot trop court"
		return out
	var perso: Dictionary = _load_perso()
	perso[w] = true
	var words: Array = perso.keys()
	words.sort()
	var wf: FileAccess = FileAccess.open(perso_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture du dictionnaire personnel impossible : " + perso_path
		return out
	wf.store_string(JSON.stringify(words))
	wf.close()
	out["ok"] = true
	out["mot"] = w
	return out

func _load_perso() -> Dictionary:
	var out: Dictionary = {}
	if not FileAccess.file_exists(perso_path):
		return out
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(perso_path)) != OK:
		return out
	var parsed: Variant = parser.data
	if parsed is Array:
		for w in parsed:
			out[str(w)] = true
	return out

func perso_summary() -> String:
	var perso: Dictionary = _load_perso()
	return "dictionnaire personnel : " + str(perso.size()) + " mot(s) (" + perso_path + ")"
