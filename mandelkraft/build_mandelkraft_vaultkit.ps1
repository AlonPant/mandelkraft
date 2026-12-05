#  v6.44 : vaultkit - bibliothques de snippets et de signets,
#  separees de promptkit (decoupage).
# 3. snip_vault.gd : bibliotheque de snippets (class_name SnipVault)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. pur refcounted : utilisable depuis un thread du pool.
# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# en-tete standard reconstruit : ancrage CWD, cible et ecriture UTF-8.
# ---------------------------------------------------------------------------
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProjetKit = $PSScriptRoot; if ([string]::IsNullOrEmpty($ProjetKit)) { $ProjetKit = (Get-Location).Path }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit
$TargetDir = "mandelkraft"
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path -Parent $full; if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$SnipVault = @'
class_name SnipVault
extends RefCounted
## SnipVault : bibliotheque de fragments de code reutilisables, artefact
## de confiance partage entre l agent et l interface.
##  - fichier user://ia/snippets.json : {"snippets": [{"nom": "...",
##    "code": "...", "tags": ["a", "b"], "date": "..."}]} ;
##  - add(nom, code, tags) : enregistre ou met a jour un fragment (meme
##    nom = remplacement) ; get_snippet, list_all, search, remove ;
##  - un fichier absent ou corrompu retombe sur un coffre vide.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var vault_path: String = "user://ia/snippets.json"

func _load_vault() -> Array:
	var out: Array = []
	if not FileAccess.file_exists(vault_path):
		return out
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(vault_path)) != OK:
		return out
	var parsed: Variant = parser.data
	if not (parsed is Dictionary):
		return out
	var items: Variant = parsed.get("snippets", [])
	if not (items is Array):
		return out
	for it in items:
		if it is Dictionary and it.has("nom") and it.has("code"):
			var tags: Array = []
			var raw_tags: Variant = it.get("tags", [])
			if raw_tags is Array:
				for tg in raw_tags:
					tags.append(String(tg))
			out.append({"nom": String(it["nom"]), "code": String(it["code"]), "tags": tags, "date": String(it.get("date", ""))})
	return out

func _save_vault(items: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(vault_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture du coffre impossible : " + vault_path
		return out
	wf.store_string(JSON.stringify({"snippets": items}))
	wf.close()
	out["ok"] = true
	return out

func _parse_tags(tags: String) -> Array:
	var clean: Array = []
	for tg in tags.split(","):
		var t: String = String(tg).strip_edges().to_lower()
		if t != "" and not clean.has(t):
			clean.append(t)
	return clean

func add(nom: String, code: String, tags: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "remplace": false}
	var n: String = nom.strip_edges()
	if n == "":
		out["error"] = "nom de snippet vide"
		return out
	if code.strip_edges() == "":
		out["error"] = "code de snippet vide"
		return out
	var items: Array = _load_vault()
	var entry: Dictionary = {"nom": n, "code": code, "tags": _parse_tags(tags), "date": Time.get_datetime_string_from_system()}
	var replaced: bool = false
	var kept: Array = []
	for it in items:
		if String(it.get("nom", "")) == n:
			replaced = true
			kept.append(entry)
		else:
			kept.append(it)
	if not replaced:
		kept.append(entry)
	var res: Dictionary = _save_vault(kept)
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	out["remplace"] = replaced
	return out

func get_snippet(nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "snippet": {}}
	var n: String = nom.strip_edges()
	for it in _load_vault():
		if String(it.get("nom", "")) == n:
			out["ok"] = true
			out["snippet"] = it
			return out
	out["error"] = "snippet introuvable : " + n
	return out

func list_all() -> Dictionary:
	var items: Array = _load_vault()
	var resume: Array = []
	for it in items:
		var td: Dictionary = it
		resume.append({"nom": String(td.get("nom", "")), "tags": td.get("tags", []), "lignes": String(td.get("code", "")).split("\n").size()})
	return {"ok": true, "error": "", "snippets": resume}

func search(requete: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "resultats": []}
	var q: String = requete.strip_edges().to_lower()
	if q == "":
		out["error"] = "requete de recherche vide"
		return out
	var found: Array = []
	for it in _load_vault():
		var td: Dictionary = it
		if String(td.get("nom", "")).to_lower().contains(q):
			found.append(String(td.get("nom", "")))
			continue
		for tg in td.get("tags", []):
			if String(tg).to_lower().contains(q):
				found.append(String(td.get("nom", "")))
				break
	out["ok"] = true
	out["resultats"] = found
	return out

func remove(nom: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var n: String = nom.strip_edges()
	var kept: Array = []
	var removed: bool = false
	for it in _load_vault():
		if String(it.get("nom", "")) == n:
			removed = true
		else:
			kept.append(it)
	if not removed:
		out["error"] = "snippet introuvable : " + n
		return out
	var res: Dictionary = _save_vault(kept)
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/snip_vault.gd" $SnipVault

# ---------------------------------------------------------------------------
# 4. tests/snip_vault_test.gd : 4 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau, aucun autoload).
# ---------------------------------------------------------------------------
$SnipVaultTest = @'
extends RefCounted
## tests de SnipVault : aller-retour disque, mise a jour, recherche,
## suppression. aucun reseau, aucun autoload.

const TMP_VAULT: String = "user://tmp_snip_vault_test.json"

func _fresh() -> RefCounted:
	var sv: RefCounted = load("res://addons/mandelkrafter/ai/tools/snip_vault.gd").new()
	sv.set("vault_path", TMP_VAULT)
	return sv

func _clean() -> void:
	DirAccess.remove_absolute(TMP_VAULT)

func test_add_et_get() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	var r: Dictionary = sv.call("add", "tween cam", "var t: Tween = create_tween()", "godot, camera")
	if not bool(r.get("ok", false)):
		_clean()
		return "add attendu ok : " + String(r.get("error", ""))
	var sv2: RefCounted = _fresh()
	var g: Dictionary = sv2.call("get_snippet", "tween cam")
	_clean()
	if not bool(g.get("ok", false)):
		return "snippet attendu apres relecture"
	var sn: Dictionary = g.get("snippet", {})
	if String(sn.get("code", "")) != "var t: Tween = create_tween()":
		return "code attendu apres relecture"
	var tags: Array = sn.get("tags", [])
	if tags.size() != 2 or String(tags[0]) != "godot":
		return "tags attendus : godot, camera"
	return ""

func test_mise_a_jour() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "patch", "ancien code", "outils")
	var up: Dictionary = sv.call("add", "patch", "nouveau code", "outils, patchs")
	if not bool(up.get("ok", false)) or not bool(up.get("remplace", false)):
		_clean()
		return "un deuxieme add du meme nom devrait remplacer"
	var l: Dictionary = sv.call("list_all")
	var items: Array = l.get("snippets", [])
	_clean()
	if items.size() != 1:
		return "un seul snippet devrait rester, obtenu : " + str(items.size())
	if String(items[0].get("nom", "")) != "patch":
		return "le snippet patch devrait rester"
	return ""

func test_recherche() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "tween cam", "code a", "godot, camera")
	sv.call("add", "levenshtein", "code b", "texte, dico")
	var vide: Dictionary = sv.call("search", "   ")
	if bool(vide.get("ok", false)):
		_clean()
		return "une requete vide devrait etre refusee"
	var par_nom: Dictionary = sv.call("search", "TWEEN")
	var par_tag: Dictionary = sv.call("search", "dico")
	_clean()
	if int(par_nom.get("resultats", []).size()) != 1:
		return "recherche par nom insensible a la casse attendue"
	if int(par_tag.get("resultats", []).size()) != 1 or String(par_tag.get("resultats", [])[0]) != "levenshtein":
		return "recherche par tag attendue"
	return ""

func test_remove_et_liste() -> String:
	_clean()
	var sv: RefCounted = _fresh()
	sv.call("add", "a", "code a", "")
	sv.call("add", "b", "code b", "")
	var bad: Dictionary = sv.call("remove", "inconnu")
	if bool(bad.get("ok", false)):
		_clean()
		return "supprimer un snippet inconnu devrait echouer"
	var r: Dictionary = sv.call("remove", "a")
	if not bool(r.get("ok", false)):
		_clean()
		return "remove attendu ok : " + String(r.get("error", ""))
	var l: Dictionary = sv.call("list_all")
	var items: Array = l.get("snippets", [])
	_clean()
	if items.size() != 1 or String(items[0].get("nom", "")) != "b":
		return "seul le snippet b devrait rester"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/snip_vault_test.gd" $SnipVaultTest
# ---------------------------------------------------------------------------
# 5. bookmark_store.gd : signets annotes (class_name BookmarkStore)
# ---------------------------------------------------------------------------
$BookmarkStore = @'
class_name BookmarkStore
extends RefCounted
## BookmarkStore : signets annotes (chemin + ligne + note). add (doublon =
## mise a jour de la note), remove, list_all trie par chemin puis ligne,
## for_file, search (insensible a la casse sur chemin et note), count,
## clear. persistance user://ia/bookmarks.json atomique (tmp puis rename),
## fichier corrompu = store vide puis recree. plafond 256 signets, note
## 200 caracteres. aucun reseau, aucun arbre de scene : testable headless.
## ascii pur, typage strict.

const MAX_SIGNETS: int = 256
const MAX_NOTE: int = 200
const CHEMIN: String = "user://ia/bookmarks.json"

var _signets: Dictionary = {}

func _cle(chemin: String, ligne: int) -> String:
	return chemin + "|" + str(ligne)

func add(chemin: String, ligne: int, note: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var c: String = chemin.strip_edges()
	if c == "":
		out["error"] = "chemin vide"
		return out
	if ligne < 1:
		out["error"] = "ligne invalide (>= 1)"
		return out
	var n: String = note.strip_edges()
	if n.length() > MAX_NOTE:
		out["error"] = "note trop longue (plafond " + str(MAX_NOTE) + ")"
		return out
	var cle: String = _cle(c, ligne)
	if not _signets.has(cle) and _signets.size() >= MAX_SIGNETS:
		out["error"] = "plafond de signets atteint (" + str(MAX_SIGNETS) + ")"
		return out
	_signets[cle] = {"chemin": c, "ligne": ligne, "note": n}
	_save()
	out["ok"] = true
	return out

func remove(chemin: String, ligne: int) -> bool:
	var cle: String = _cle(chemin.strip_edges(), ligne)
	if not _signets.has(cle):
		return false
	_signets.erase(cle)
	_save()
	return true

func list_all() -> Array:
	var out: Array = []
	for k in _signets:
		out.append(_signets[k])
	out.sort_custom(Callable(self, "_tri"))
	return out

func _tri(a: Dictionary, b: Dictionary) -> bool:
	var ca: String = String(a.get("chemin", ""))
	var cb: String = String(b.get("chemin", ""))
	if ca == cb:
		return int(a.get("ligne", 0)) < int(b.get("ligne", 0))
	return ca < cb

func for_file(chemin: String) -> Array:
	var c: String = chemin.strip_edges()
	var out: Array = []
	for k in _signets:
		var s: Dictionary = _signets[k] as Dictionary
		if String(s.get("chemin", "")) == c:
			out.append(s)
	out.sort_custom(Callable(self, "_tri"))
	return out

func search(mot: String) -> Array:
	var m: String = mot.to_lower()
	var out: Array = []
	if m == "":
		return out
	for k in _signets:
		var s: Dictionary = _signets[k] as Dictionary
		if String(s.get("chemin", "")).to_lower().contains(m) or String(s.get("note", "")).to_lower().contains(m):
			out.append(s)
	out.sort_custom(Callable(self, "_tri"))
	return out

func count() -> int:
	return _signets.size()

func clear() -> void:
	_signets = {}
	_save()

func _save() -> void:
	DirAccess.make_dir_recursive_absolute("user://ia")
	var tmp: String = CHEMIN + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_signets))
	f.close()
	DirAccess.remove_absolute(CHEMIN)
	DirAccess.rename_absolute(tmp, CHEMIN)

func reload() -> void:
	_signets = {}
	if not FileAccess.file_exists(CHEMIN):
		return
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		_signets = donnees
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/bookmark_store.gd" $BookmarkStore

# ---------------------------------------------------------------------------
# 6. bookmark_store_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$BookmarkStoreTest = @'
extends RefCounted
## tests de BookmarkStore : 8 tests headless.

const CHEMIN: String = "user://ia/bookmarks.json"

func _bs() -> RefCounted:
	var b: RefCounted = load("res://addons/mandelkrafter/ai/core/bookmark_store.gd").new()
	b.call("clear")
	return b

func _wipe() -> void:
	DirAccess.remove_absolute(CHEMIN)

func test_add() -> String:
	_wipe()
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("add", "res://a.gd", 12, "point d entree")
	if not bool(r.get("ok", false)):
		return "add devrait reussir : " + String(r.get("error", ""))
	if b.call("count") != 1:
		return "1 signet attendu"
	return ""

func test_doublon_mise_a_jour() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 12, "ancienne note")
	var r: Dictionary = b.call("add", "res://a.gd", 12, "nouvelle note")
	if not bool(r.get("ok", false)):
		return "un doublon devrait mettre a jour la note"
	if b.call("count") != 1:
		return "le doublon ne devrait pas creer un 2e signet"
	var liste: Array = b.call("list_all")
	if String((liste[0] as Dictionary).get("note", "")) != "nouvelle note":
		return "la note devrait avoir ete remplacee"
	return ""

func test_remove() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 5, "x")
	if not b.call("remove", "res://a.gd", 5):
		return "remove devrait reussir sur un signet existant"
	if b.call("remove", "res://a.gd", 5):
		return "remove devrait echouer sur un signet absent"
	return ""

func test_liste_triee() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://b.gd", 2, "b2")
	b.call("add", "res://a.gd", 9, "a9")
	b.call("add", "res://a.gd", 3, "a3")
	var liste: Array = b.call("list_all")
	if liste.size() != 3:
		return "3 signets attendus"
	if String((liste[0] as Dictionary).get("chemin", "")) != "res://a.gd":
		return "le tri par chemin devrait venir d abord"
	if int((liste[0] as Dictionary).get("ligne", 0)) != 3:
		return "le tri par ligne devrait suivre dans le meme chemin"
	return ""

func test_for_file() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 1, "un")
	b.call("add", "res://a.gd", 2, "deux")
	b.call("add", "res://b.gd", 1, "autre")
	var liste: Array = b.call("for_file", "res://a.gd")
	if liste.size() != 2:
		return "2 signets attendus pour ce fichier"
	return ""

func test_search() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://parseur.gd", 10, "regex principale")
	b.call("add", "res://autre.gd", 20, "a revoir")
	var r1: Array = b.call("search", "PARSEUR")
	if r1.size() != 1:
		return "la recherche insensible a la casse devrait trouver le chemin"
	var r2: Array = b.call("search", "revoir")
	if r2.size() != 1:
		return "la recherche devrait trouver la note"
	if not (b.call("search", "") as Array).is_empty():
		return "un mot vide devrait retourner une liste vide"
	return ""

func test_persistance() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 7, "persiste")
	var b2: RefCounted = load("res://addons/mandelkrafter/ai/core/bookmark_store.gd").new()
	b2.call("reload")
	if b2.call("count") != 1:
		return "le signet devrait survivre a une nouvelle instance"
	var liste: Array = b2.call("list_all")
	if String((liste[0] as Dictionary).get("note", "")) != "persiste":
		return "la note rechargee devrait correspondre"
	return ""

func test_refus() -> String:
	_wipe()
	var b: RefCounted = _bs()
	if bool((b.call("add", "  ", 1, "x") as Dictionary).get("ok", true)):
		return "un chemin vide devrait etre refuse"
	if bool((b.call("add", "res://a.gd", 0, "x") as Dictionary).get("ok", true)):
		return "une ligne 0 devrait etre refusee"
	var grosse: String = ""
	var i: int = 0
	while i < 21:
		grosse += "0123456789"
		i += 1
	if bool((b.call("add", "res://a.gd", 1, grosse) as Dictionary).get("ok", true)):
		return "une note au-dela du plafond devrait etre refusee"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/bookmark_store_test.gd" $BookmarkStoreTest
# ---------------------------------------------------------------------------

# ============================================================================
#  build_mandelkraft_contextkit.ps1 - MONOLITHE ANTI-DERIVE v6.42 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/context_compactor.gd : ContextCompactor
#     (class_name, RefCounted) : anti-derive contextuelle des agents.
#     Compaction d un historique de messages trop long : resume synthetique
#     (objectif conserve, tours anterieurs compresses, dernieres observations
#     intactes), plafond de caracteres, statistiques avant / apres.
#     Pur calcul, aucun fichier, aucun reseau.
#   - tests/context_compactor_test.gd : 8 tests headless.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"

Write-Host "[CONTEXTKIT] installation du monolithe anti-derive v6.42..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

$ContextCompactor = @'
class_name ContextCompactor
extends RefCounted

## anti-derive contextuelle des agents mandelkraft.
## compacte un historique trop long en resume synthetique : objectif conserve,
## tours anterieurs compresses (premiere ligne de chacun), dernieres
## observations intactes. pur calcul, aucun fichier, aucun reseau.

const PLAFOND_DEFAUT: int = 6000
const GARDER_DERNIERS: int = 3

func compacte(objectif: String, historique: Array, plafond: int = PLAFOND_DEFAUT) -> Dictionary:
	if objectif.is_empty():
		return {"ok": false, "erreur": "objectif vide"}
	if historique.is_empty():
		return {"ok": true, "texte": "objectif : " + objectif, "avant": 0, "apres": objectif.length() + 11, "compacts": 0}
	var avant: int = objectif.length()
	for h in historique:
		avant += String(h).length() + 1
	var garder: int = GARDER_DERNIERS
	if garder > historique.size():
		garder = historique.size()
	var anciens: int = historique.size() - garder
	var lignes: String = "objectif : " + objectif + "\n"
	if anciens > 0:
		lignes += "tours anterieurs (" + str(anciens) + ", compresses) :\n"
		for i in range(anciens):
			var ligne: String = String(historique[i]).split("\n")[0]
			if ligne.length() > 120:
				ligne = ligne.substr(0, 120)
			lignes += "- " + ligne + "\n"
	lignes += "dernieres observations :\n"
	for i in range(anciens, historique.size()):
		lignes += String(historique[i]) + "\n"
	var texte: String = lignes.strip_edges()
	var apres: int = texte.length()
	if apres > plafond:
		texte = texte.substr(apres - plafond, plafond)
		apres = plafond
	return {"ok": true, "texte": texte, "avant": avant, "apres": apres, "compacts": anciens}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "contexte : REFUS " + String(r.get("erreur", "?"))
	return "contexte : " + str(int(r.get("avant", 0))) + " -> " + str(int(r.get("apres", 0))) + " caracteres, " + str(int(r.get("compacts", 0))) + " tour(s) compact(s)"
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/context_compactor.gd" $ContextCompactor

$ContextCompactorTest = @'
extends RefCounted

## tests headless du module contextkit (ContextCompactor). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/context_compactor.gd").new()

func test_objectif_vide() -> String:
	var t: RefCounted = _tool()
	if bool(t.call("compacte", "", []).get("ok", true)):
		return "objectif vide : refus attendu"
	return ""

func test_historique_vide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "faire x", [])
	if not bool(r.get("ok", false)):
		return "historique vide : ok attendu"
	if not String(r.get("texte", "")).begins_with("objectif : faire x"):
		return "historique vide : objectif seul attendu"
	return ""

func test_compaction() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["tour 1 : lecture du fichier principal\ndetail", "tour 2 : patch applique\ndetail", "tour 3 : tests ok", "tour 4 : observation recente", "tour 5 : observation finale"]
	var r: Dictionary = t.call("compacte", "objectif de mission", hist)
	if not bool(r.get("ok", false)):
		return "compaction : echec"
	if int(r.get("compacts", 0)) != 2:
		return "compaction : 2 tours compresses attendus"
	var txt: String = String(r.get("texte", ""))
	if not txt.contains("tour 1 : lecture du fichier principal"):
		return "compaction : premiere ligne du tour 1 attendue"
	if txt.contains("detail"):
		return "compaction : les details des tours anciens doivent disparaitre"
	return ""

func test_dernieres_intactes() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["a", "b", "c", "observation recente\navec detail"]
	var txt: String = String(t.call("compacte", "obj", hist).get("texte", ""))
	if not txt.contains("observation recente\navec detail"):
		return "dernieres observations : intactes attendues"
	return ""

func test_plafond() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["x".repeat(3000), "y".repeat(3000), "z".repeat(3000), "w".repeat(3000)]
	var r: Dictionary = t.call("compacte", "obj", hist, 1000)
	if int(r.get("apres", 0)) > 1000:
		return "plafond : depasse"
	return ""

func test_taille_reduite() -> String:
	var t: RefCounted = _tool()
	var hist: Array = ["tour long ".repeat(100), "tour long 2 ".repeat(100), "tour long 3 ".repeat(100), "court"]
	var r: Dictionary = t.call("compacte", "obj", hist)
	if int(r.get("apres", 99999)) >= int(r.get("avant", 0)):
		return "taille : reduction attendue"
	return ""

func test_report_ok() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "obj", ["a", "b", "c", "d"])
	if not String(t.call("report", r)).contains("tour(s) compact(s)"):
		return "report : format inattendu"
	return ""

func test_report_refus() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("compacte", "", [])
	if not String(t.call("report", r)).begins_with("contexte : REFUS"):
		return "report refus : inattendu"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/context_compactor_test.gd" $ContextCompactorTest

# 3. verification du monolithe
$AllScripts = @($SnipVault, $SnipVaultTest, $BookmarkStore, $BookmarkStoreTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[VAULTKIT] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[VAULTKIT] walrus := detecte : $WalrusBad"
}
Write-Host "[VAULTKIT] verification du monolithe OK" -ForegroundColor Green
