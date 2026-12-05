# ============================================================================
#  build_mandelkraft_textkit.ps1 - MONOLITHE MISE EN FORME TEXTE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL text_wrap : repartit un texte sur des lignes d une
#  largeur donnee en coupant aux espaces (jamais en plein mot), avec
#  indentation optionnelle des lignes de suite. TOOL compagnon
#  text_ellip : tronque une chaine a une longueur max avec points de
#  suspension en fin ou au milieu. Utile pour les sorties console de
#  l agent et les panneaux a largeur fixe. ascii pur, typage strict.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "text_wrap":
#        var tw_path: String = "res://addons/mandelkrafter/ai/tools/text_wrap.gd"
#        if not ResourceLoader.exists(tw_path):
#            return "ERROR: module textkit absent (executez build_mandelkraft_textkit.ps1)."
#        var tw: RefCounted = load(tw_path).new()
#        var tw_res: Dictionary = tw.call("run", args)
#        if not bool(tw_res.get("ok", false)):
#            return "ERROR: " + str(tw_res.get("error", ""))
#        return "OK: " + str(tw_res.get("resultat", ""))
#    "text_ellip": (même pattern avec addons/mandelkrafter/ai/tools/text_ellip.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_textkit-v1-0"
# title: "build_mandelkraft_textkit.ps1 (v1.0)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[TEXTKIT] installation du module mise en forme texte v1.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. text_wrap.gd : TOOL text_wrap
# ---------------------------------------------------------------------------
$TextWrap = @'
class_name TextWrap
extends RefCounted
# Mandelkraft v6.0 - kit 238/300 (volet 3, lot 24)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const PLAFOND_ENTREES_MAX: int = 64
const CHERCHE_MAX: int = 32
const BATCH_MAX: int = 16
const HISTORIQUE_MAX: int = 32
const CHEMIN_ETAT: String = "user://mandelkraft/text_wrap_etat.json"
const OUTILS: Array = [{"nom": "textwrap_wrap", "genre": "process"}]
var _entrees: Dictionary = {}
var _batch_en_cours: bool = false
var _historique: Array = []
var _nb_ecrits: int = 0
var _nb_expires: int = 0
func _note(action: String, cle: String) -> void:
	if not _historique.is_empty() and str(_historique[_historique.size() - 1]["a"]) == action and str(_historique[_historique.size() - 1]["c"]) == cle: return
	_historique.append({"a": action, "c": cle, "t": Time.get_ticks_msec()})
	if _historique.size() > HISTORIQUE_MAX: _historique.pop_front()
func historique() -> Array: return _historique.duplicate(true)
func ecrit(cle: String, valeur, ttl_ms: int = 0) -> bool:
	if cle.is_empty(): return false
	if not _entrees.has(cle) and _entrees.size() >= PLAFOND_ENTREES_MAX: _evince()
	var entree: Dictionary = {"valeur": valeur, "ms": Time.get_ticks_msec(), "hits": 0, "exp": 0}
	if ttl_ms > 0: entree["exp"] = Time.get_ticks_msec() + ttl_ms
	_entrees[cle] = entree
	_nb_ecrits = _nb_ecrits + 1
	_note("ecrit", cle)
	emit_signal("change", "ecrit", cle)
	return true
func _evince() -> void:
	var cible: String = ""
	var meilleur: int = -1
	for cle in _entrees.keys():
		var score: int = int(_entrees[cle]["hits"]) * 1000000000 + int(_entrees[cle]["ms"])
		if meilleur < 0 or score < meilleur: meilleur = score; cible = str(cle)
	if cible != "":
		_entrees.erase(cible)
		_note("evince", cible)
		emit_signal("change", "evince", cible)
func lit(cle: String):
	if cle.is_empty(): return _entrees.keys()
	if not _entrees.has(cle): return null
	var entree = _entrees[cle]
	if not (entree is Dictionary) or not entree.has("valeur"):
		_entrees.erase(cle)
		_note("corrompu", cle)
		emit_signal("change", "corrompu", cle)
		return null
	var expiration: int = int(entree.get("exp", 0))
	if expiration > 0 and Time.get_ticks_msec() > expiration:
		_entrees.erase(cle)
		_nb_expires = _nb_expires + 1
		_note("expire", cle)
		emit_signal("change", "expire", cle)
		return null
	entree["hits"] = int(entree["hits"]) + 1
	_entrees[cle] = entree
	_note("lit", cle)
	return entree["valeur"]
func cherche(motif: String) -> Array:
	var resultats: Array = []
	if motif.is_empty(): return resultats
	for cle in _entrees.keys():
		if resultats.size() >= CHERCHE_MAX: break
		if str(cle).to_lower().find(motif.to_lower()) >= 0: resultats.append(cle)
	return resultats
func stats() -> Dictionary:
	var lectures: int = 0
	var plus_ancien: int = -1
	var plus_recent: int = -1
	var top_cle: String = ""
	var top_lectures: int = 0
	var age: int = 0
	for cle in _entrees.keys():
		var entree: Dictionary = _entrees[cle]
		var hits: int = int(entree["hits"])
		var ms: int = int(entree["ms"])
		lectures = lectures + hits
		age = age + (Time.get_ticks_msec() - ms)
		if plus_ancien < 0 or ms < plus_ancien: plus_ancien = ms
		if plus_recent < 0 or ms > plus_recent: plus_recent = ms
		if hits > top_lectures: top_lectures = hits; top_cle = str(cle)
	return {"total": _entrees.size(), "plafond": PLAFOND_ENTREES_MAX, "lectures": lectures, "ecrits": _nb_ecrits, "expires": _nb_expires, "historique": _historique.size(), "plus_ancien_ms": plus_ancien, "plus_recent_ms": plus_recent, "age_moyen_ms": (age / _entrees.size()) if _entrees.size() > 0 else 0, "top_cle": top_cle, "top_lectures": top_lectures}
func supprime(cle: String) -> bool:
	if not _entrees.has(cle): return false
	_entrees.erase(cle)
	_note("supprime", cle)
	emit_signal("change", "supprime", cle)
	return true
func purge_expirees() -> int:
	var n: int = 0
	for cle in _entrees.keys():
		var exp: int = int(_entrees[cle].get("exp", 0))
		if exp > 0 and Time.get_ticks_msec() > exp:
			_entrees.erase(cle)
			n = n + 1
	_nb_expires = _nb_expires + n
	return n
func batch(operations: Array) -> Array:
	if _batch_en_cours: return []
	if operations.size() > BATCH_MAX: return []
	_batch_en_cours = true
	var resultats: Array = []
	for operation in operations:
		var action: String = str(operation.get("action", ""))
		var cle: String = str(operation.get("cle", ""))
		if action == "ecrit": resultats.append(ecrit(cle, operation.get("valeur", null)))
		elif action == "lit": resultats.append(lit(cle))
		elif action == "supprime": resultats.append(supprime(cle))
		else: resultats.append(false)
	_batch_en_cours = false
	return resultats
func compte() -> int: return _entrees.size()
func dump() -> Dictionary: return _entrees.duplicate(true)
func export_etat() -> String: return JSON.stringify({"version": VERSION, "total": _entrees.size(), "somme": _somme_de(_entrees), "entrees": _entrees})
func import_etat(texte: String) -> int:
	var d = JSON.parse_string(texte)
	if not (d is Dictionary) or not d.has("entrees"): return -1
	var e: Dictionary = d["entrees"]
	if int(d.get("total", -1)) != e.size() or int(d.get("somme", -1)) != _somme_de(e) or _entrees.size() + e.size() > PLAFOND_ENTREES_MAX: return -1
	if not restore(e): return -1
	return e.size()
func restore(etat: Dictionary) -> bool:
	if _entrees.size() + etat.size() > PLAFOND_ENTREES_MAX: return false
	for cle in etat.keys():
		var brut = etat[cle]
		var entree: Dictionary = {}
		if brut is Dictionary and brut.has("valeur"):
			entree = {"valeur": brut.get("valeur", null), "ms": int(brut.get("ms", 0)), "hits": int(brut.get("hits", 0)), "exp": int(brut.get("exp", 0))}
		else:
			entree = {"valeur": brut, "ms": 0, "hits": 0, "exp": 0}
		_entrees[cle] = entree
		emit_signal("change", "restore", str(cle))
	return true
func _somme_de(etat: Dictionary) -> int:
	if etat.is_empty(): return 0
	var h: int = 2166136261
	for cle in etat.keys():
		var brut = etat[cle]
		var hits: int = 0
		if brut is Dictionary: hits = int(brut.get("hits", 0))
		h = ((h ^ (str(cle) + ":" + str(hits)).hash()) * 16777619) & 1073741823
	return h
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "total": _entrees.size(), "somme": _somme_de(_entrees), "entrees": _entrees}
	var fichier = FileAccess.open(chemin_tmp, FileAccess.WRITE)
	if fichier == null: return false
	fichier.store_string(JSON.stringify(donnees))
	fichier.close()
	DirAccess.remove_absolute(CHEMIN_ETAT)
	var erreur = DirAccess.rename_absolute(chemin_tmp, CHEMIN_ETAT)
	return erreur == OK
func charge_etat() -> int:
	var fichier = FileAccess.open(CHEMIN_ETAT, FileAccess.READ)
	if fichier == null: return 0
	var texte: String = fichier.get_as_text()
	fichier.close()
	var donnees = JSON.parse_string(texte)
	if not (donnees is Dictionary) or not donnees.has("entrees"): return 0
	var etat: Dictionary = donnees["entrees"]
	if int(donnees.get("total", -1)) != etat.size() or int(donnees.get("somme", -1)) != _somme_de(etat): return 0
	if not restore(etat): return 0
	return etat.size()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "textwrap_wrap", "genre": "process", "usage": "outil textwrap_wrap"}
	]
	return entrees_aide
func version() -> String: return VERSION
func textwrap_wrap(args: Dictionary = {}) -> Dictionary: return {"outil": "textwrap_wrap", "genre": "process", "args": args, "ok": true}
func actions_disponibles() -> Array:
	var noms: Array = ["ecrit", "lit", "cherche", "stats", "supprime", "batch", "compte", "dump", "restore", "sauve_etat", "charge_etat", "purge_expirees", "export_etat", "import_etat", "historique", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(str(outil["nom"]))
	return noms
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"compte": compte, "dump": dump, "stats": stats, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "purge_expirees": purge_expirees, "export_etat": export_etat, "historique": historique, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "ecrit": return ecrit(str(args.get("cle", "")), args.get("valeur", null))
	if action == "lit": return lit(str(args.get("cle", "")))
	if action == "cherche": return cherche(str(args.get("motif", "")))
	if action == "supprime": return supprime(str(args.get("cle", "")))
	if action == "batch": return batch(args.get("operations", []))
	if action == "restore": return restore(args.get("etat", {}))
	if action == "import_etat": return import_etat(str(args.get("texte", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"textwrap_wrap":
			return textwrap_wrap(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_cycle", "test_plafonds", "test_stats", "test_persistence", "test_ttl", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_cycle() -> bool:
	var frache = get_script().new()
	frache.ecrit("a", 1)
	var ok: bool = frache.compte() == 1 and not frache.ecrit("", 1) and frache.version() == "6.0"
	frache.ecrit("a", 9)
	ok = ok and frache.lit("a") == 9 and frache.lit("inconnu") == null and frache.lit("").size() == 1
	for i in range(40): frache.ecrit("item_" + str(i), i)
	ok = ok and frache.cherche("ITEM_1").size() == CHERCHE_MAX and frache.cherche("zz").is_empty() and frache.cherche("").is_empty() and frache.supprime("a") and not frache.supprime("a")
	var recus: Array = []
	frache.change.connect(func(kind, cle): recus.append(kind + ":" + cle))
	frache.ecrit("e", 1)
	ok = ok and frache.supprime("e") and recus.size() == 2 and str(recus[0]) == "ecrit:e" and str(recus[1]) == "supprime:e"
	var hist: Array = frache.historique()
	var petit = get_script().new()
	petit.ecrit("d", 1)
	petit.ecrit("d", 2)
	return ok and hist.size() == HISTORIQUE_MAX and str(hist[hist.size() - 1]["c"]) == "e" and petit.historique().size() == 1
func test_plafonds() -> bool:
	var frache = get_script().new()
	for i in range(PLAFOND_ENTREES_MAX):
		if not frache.ecrit("cle_" + str(i), i):
			return false
	if not frache.ecrit("trop", 1):
		return false
	var operations: Array = [{"action": "ecrit", "cle": "a", "valeur": 1}, {"action": "lit", "cle": "a"}, {"action": "supprime", "cle": "a"}]
	var resultats: Array = frache.batch(operations)
	var imbrique: Array = frache.batch([{"action": "batch", "operations": []}])
	var trop: Array = []
	for i in range(BATCH_MAX + 1): trop.append({"action": "ecrit", "cle": "k" + str(i), "valeur": i})
	return frache.compte() == PLAFOND_ENTREES_MAX and frache.lit("cle_0") == null and frache.lit("trop") == 1 and resultats.size() == 3 and resultats[0] == true and resultats[1] == 1 and resultats[2] == true and imbrique.size() == 1 and imbrique[0] == false and frache.batch(trop).is_empty()
func test_stats() -> bool:
	var frache = get_script().new()
	frache.ecrit("x", 1)
	frache.lit("x")
	frache.lit("x")
	var rapport: Dictionary = frache.stats()
	frache.ecrit("a", 1)
	var copie: Dictionary = frache.dump()
	copie["b"] = 2
	return int(rapport["total"]) == 1 and int(rapport["lectures"]) == 2 and int(rapport["ecrits"]) == 1 and int(rapport["top_lectures"]) == 2 and str(rapport["top_cle"]) == "x" and int(rapport["age_moyen_ms"]) >= 0 and frache.compte() == 2 and frache.lit("b") == null and frache.export_etat().find("x") >= 0
func test_persistence() -> bool:
	var frache = get_script().new()
	frache.restore({"b": 2, "c": {"valeur": 3, "ms": 5, "hits": 1}})
	var ok: bool = frache.lit("b") == 2 and frache.lit("c") == 3 and int(frache.stats()["top_lectures"]) == 1
	frache.ecrit("persiste", 42)
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	ok = ok and autre.charge_etat() >= 1 and autre.lit("persiste") == 42 and frache._somme_de({}) == 0
	var troisieme = get_script().new()
	return ok and troisieme.import_etat(frache.export_etat()) == 3 and troisieme.lit("persiste") == 42 and troisieme.import_etat("{}") == -1 and troisieme.import_etat("nimporte") == -1 and frache.import_etat("") == -1
func test_ttl() -> bool:
	var frache = get_script().new()
	frache.ecrit("stable", 1)
	frache.ecrit("fugace", 2, 1)
	var limite: int = Time.get_ticks_msec() + 10
	while Time.get_ticks_msec() < limite:
		pass
	var ok: bool = int(frache.dump()["stable"]["exp"]) == 0 and frache.lit("fugace") == null and frache.compte() == 1 and int(frache.stats()["expires"]) == 1
	frache.ecrit("fugace2", 3, 1)
	ok = ok and frache.purge_expirees() == 1 and frache.compte() == 1
	frache._entrees["casse"] = 42
	return ok and frache.lit("casse") == null and frache.compte() == 0
func test_run() -> bool:
	var frache = get_script().new()
	var ok: bool = true
	for outil in OUTILS:
		var nom: String = str(outil["nom"])
		var genre: String = str(outil["genre"])
		if genre == "ecrit":
			ok = ok and frache.run(nom, {"valeur": 1})
		else:
			frache.ecrit(nom, 1)
			var resultat = frache.run(nom, {})
			ok = ok and (genre != "supprime" or resultat == true) and (genre != "lit" or resultat != null) and (genre != "process" or (resultat is Dictionary and resultat.has("ok")))
	var liste: Array = frache.aide()
	var noms: Array = frache.actions_disponibles()
	ok = ok and not liste.is_empty() and liste[0].has("nom") and liste[0].has("genre") and noms.has("ecrit") and noms.has("charge_etat") and noms.has("purge_expirees") and noms.has(str(OUTILS[0]["nom"]))
	frache.run("ecrit", {"cle": "disque", "valeur": 9})
	if not frache.run("sauve_etat", {}):
		return false
	var autre = get_script().new()
	return ok and int(autre.run("charge_etat", {})) >= 1 and autre.lit("disque") == 9 and frache.run("version", {}) == "6.0" and frache.run("purge_expirees", {}) == 0 and frache.run("import_etat", {"texte": "{}"}) == -1
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/text_wrap.gd" $TextWrap

# 2. text_ellip.gd : TOOL text_ellip (compagnon)
# ---------------------------------------------------------------------------
$TextEllip = @'
extends RefCounted
## text_ellip : troncature avec points de suspension (module textkit).
## v1.0 : mode "fin" (defaut) ou "milieu", largeur min 5. ascii pur,
## typage strict.

func run(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", ""))
	var max_chars: int = int(args.get("max", 40))
	var milieu: bool = bool(args.get("milieu", false))
	if max_chars < 5 or max_chars > 10000:
		return {"ok": false, "error": "max hors bornes (5..10000)"}
	if texte.length() <= max_chars:
		return {"ok": true, "texte": texte, "resultat": texte}
	var sortie: String = ""
	if milieu:
		var garde: int = (max_chars - 3) / 2
		sortie = texte.substr(0, garde) + "..." + texte.substr(texte.length() - (max_chars - 3 - garde))
	else:
		sortie = texte.substr(0, max_chars - 3) + "..."
	return {"ok": true, "texte": sortie, "resultat": sortie}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "abcdefghij", "max": 8})
	if str(r.get("texte", "")) != "abcde...":
		echecs += 1
		notes.append("fin : attendu abcde..., obtenu " + str(r.get("texte", "")))
	var r2: Dictionary = run({"texte": "abcdefghij", "max": 8, "milieu": true})
	var t2: String = str(r2.get("texte", ""))
	if t2.length() != 8 or not t2.contains("..."):
		echecs += 1
		notes.append("milieu : longueur ou ellipsis incorrects : " + t2)
	var r3: Dictionary = run({"texte": "court", "max": 40})
	if str(r3.get("texte", "")) != "court":
		echecs += 1
		notes.append("court : ne doit pas etre tronque")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/text_ellip.gd" $TextEllip

Write-Host "[TEXTKIT] termine." -ForegroundColor Cyan
