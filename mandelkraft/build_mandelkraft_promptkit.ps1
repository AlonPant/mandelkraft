#  v6.44 : decoupage : snip_vault et bookmark_store transferes dans vaultkit.
#  v6.43 : contextkit absorbe (contexte et anti-derive).
# ============================================================================
#  build_mandelkraft_promptkit.ps1 - MONOLITHE BIBLIOTHEQUE DE PROMPTS v6.21
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  v6.37 : fusion du monolithe bookmarkkit (accord de Jules) : meme domaine
#  bibliotheques de contenu reutilisable (prompts, snippets et signets
#  annotes, tous persistes dans user://ia/ avec plafonds tournants).
#  Contenu du module et des tests conserve a l identique ; TOOLs bookmark_*
#  et commande /marks inchanges. L ancien build_mandelkraft_bookmarkkit.ps1
#  doit etre SUPPRIME du dossier generateur.
#  contenu :
#   - addons/mandelkrafter/ai/core/prompt_library.gd : PromptLibrary (class_name, RefCounted) :
#     bibliotheque de prompts versionnes par role (feuille de route :
#     PromptLibrary, centralisation et versionnage des patrons de requetes
#     des roles d agents au lieu de prompts codes en dur dans les scripts) :
#     * register(role, contenu) : enregistre OU MET A JOUR (la version est
#       incrementee automatiquement, la date rafraichie) ;
#     * get_prompt(role) / format_for_agent(role) : lecture, format pret a
#       injecter dans le prompt d un agent ;
#     * list_roles() / list_role_names() / search(mot) / remove / count /
#       clear / reload (relecture a chaud apres surcharge du chemin) ;
#     * persistance user://ia/prompts.json atomique (tmp puis rename),
#       fichier absent ou corrompu = bibliotheque vide puis recree ;
#     * role valide (lettres minuscules, chiffres, underscore, 32 car max),
#       contenu non vide plafonne 8000 caracteres, plafond 64 prompts ;
#     * instance partagee static shared() (motif telemetry), aucun reseau,
#       aucun arbre de scene : testable headless.
#   - tests/prompt_library_test.gd : 8 tests headless (dossier isole nettoye).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.21 (TOOLs
#  prompt_get et prompt_list) et par build_mandelkraft_ui.ps1 v6.21
#  (commande /prompts).
#  v6.34 : fusion du monolithe snippets (accord de Jules) : meme domaine
#  bibliotheques de contenu reutilisable (PromptLibrary versionne les
#  prompts par role, SnipVault stocke les snippets de code). Contenu du
#  module et des tests conserve a l identique ; chemin de snip_vault.gd
#  inchange : TOOLs snip_add, snip_get, snip_list, snip_search, commande
#  /snip inchanges. L ancien build_mandelkraft_snippets.ps1 doit etre
#  SUPPRIME du dossier generateur.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[PROMPTKIT] installation du module prompts + snippets + signets v6.37..." -ForegroundColor Cyan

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

# ---------------------------------------------------------------------------
# 1. prompt_library.gd : prompts versionnes par role (class_name PromptLibrary)
# ---------------------------------------------------------------------------
$PromptLibrary = @'
class_name PromptLibrary
extends RefCounted

## bibliotheque de prompts versionnes par role : centralisation et
## versionnage des consignes systeme des agents (architecte, codeur, qa)
## au lieu de prompts codes en dur. persistance atomique, fichier absent
## ou corrompu = bibliotheque vide. instance partagee static shared().
## aucun reseau, aucun arbre de scene. typage strict, ascii pur.

const MAX_PROMPTS: int = 64
const MAX_CONTENT: int = 8000
const MAX_ROLE_LEN: int = 32

static var _shared_inst: PromptLibrary = null

static func shared() -> PromptLibrary:
	## instance unique partagee (motif telemetry) : l interface, les TOOLs
	## prompt_get / prompt_list et les agents voient la MEME bibliotheque.
	if _shared_inst == null:
		_shared_inst = PromptLibrary.new()
	return _shared_inst

var prompts_path: String = "user://ia/prompts.json"
var _prompts: Dictionary = {}

func _valid_role(role: String) -> bool:
	if role.is_empty() or role.length() > MAX_ROLE_LEN:
		return false
	var codes: Array = role.to_ascii_buffer()
	for c in codes:
		var ok: bool = (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95
		if not ok:
			return false
	return true

func register(role: String, contenu: String) -> Dictionary:
	## enregistre ou met a jour un prompt de role (version incrementee).
	var out: Dictionary = {"ok": false, "error": "", "version": 0, "maj": false}
	var r: String = role.strip_edges().to_lower()
	if not _valid_role(r):
		out["error"] = "role invalide (lettres minuscules, chiffres, underscore, " + str(MAX_ROLE_LEN) + " car max) : " + role
		return out
	var texte: String = contenu.strip_edges()
	if texte.is_empty():
		out["error"] = "contenu vide refuse"
		return out
	if texte.length() > MAX_CONTENT:
		out["error"] = "contenu trop long : " + str(texte.length()) + " caracteres (plafond " + str(MAX_CONTENT) + ")"
		return out
	var maj: bool = _prompts.has(r)
	if not maj and _prompts.size() >= MAX_PROMPTS:
		out["error"] = "plafond de " + str(MAX_PROMPTS) + " prompts atteint"
		return out
	var version: int = 1
	if maj:
		version = int((_prompts[r] as Dictionary).get("version", 1)) + 1
	var date: String = Time.get_datetime_string_from_system(false, true)
	_prompts[r] = {"contenu": texte, "version": version, "date": date}
	var err: String = _save()
	if err != "":
		out["error"] = err
		return out
	out["ok"] = true
	out["version"] = version
	out["maj"] = maj
	return out

func get_prompt(role: String) -> Dictionary:
	## lecture d un prompt : {ok, error, role, contenu, version, date}.
	var out: Dictionary = {"ok": false, "error": "", "role": "", "contenu": "", "version": 0, "date": ""}
	var r: String = role.strip_edges().to_lower()
	if not _prompts.has(r):
		out["error"] = "role inconnu : " + r
		return out
	var e: Dictionary = _prompts[r]
	out["ok"] = true
	out["role"] = r
	out["contenu"] = String(e.get("contenu", ""))
	out["version"] = int(e.get("version", 0))
	out["date"] = String(e.get("date", ""))
	return out

func format_for_agent(role: String) -> String:
	## format pret a injecter dans le prompt d un agent, chaine vide si absent.
	var g: Dictionary = get_prompt(role)
	if not bool(g.get("ok", false)):
		return ""
	return "[" + String(g.get("role", "")) + " v" + str(int(g.get("version", 0))) + ", " + String(g.get("date", "")) + "]\n" + String(g.get("contenu", ""))

func list_roles() -> Array:
	## liste triee des roles : {role, version, taille, date}.
	var out: Array = []
	for r in _prompts.keys():
		var e: Dictionary = _prompts[r]
		out.append({"role": String(r), "version": int(e.get("version", 0)), "taille": String(e.get("contenu", "")).length(), "date": String(e.get("date", ""))})
	out.sort_custom(Callable(self, "_par_role"))
	return out

func _par_role(a: Dictionary, b: Dictionary) -> bool:
	return String(a.get("role", "")) < String(b.get("role", ""))

func list_role_names() -> Array:
	## noms de roles tries, pour les messages d erreur et les listes rapides.
	var out: Array = []
	for r in _prompts.keys():
		out.append(String(r))
	out.sort()
	return out

func search(mot: String) -> Array:
	## roles dont le contenu contient le mot (insensible a la casse).
	var m: String = mot.strip_edges().to_lower()
	var out: Array = []
	if m.is_empty():
		return out
	for r in _prompts.keys():
		var e: Dictionary = _prompts[r]
		if String(e.get("contenu", "")).to_lower().contains(m):
			out.append(String(r))
	out.sort()
	return out

func remove(role: String) -> bool:
	var r: String = role.strip_edges().to_lower()
	if not _prompts.has(r):
		return false
	_prompts.erase(r)
	return _save() == ""

func count() -> int:
	return _prompts.size()

func clear() -> void:
	_prompts = {}
	_save()

func _save() -> String:
	## ecriture atomique tmp puis rename, chaine vide = succes.
	var dir: String = prompts_path.get_base_dir()
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return "dossier inaccessible : " + dir
	var tmp_path: String = prompts_path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return "ecriture temporaire impossible : " + tmp_path
	f.store_string(JSON.stringify({"prompts": _prompts}))
	f.close()
	if d.file_exists(prompts_path):
		d.remove(prompts_path)
	var err: Error = d.rename(tmp_path.get_file(), prompts_path.get_file())
	if err != OK:
		return "rename impossible : " + prompts_path
	return ""

func _load() -> void:
	_prompts = {}
	if not FileAccess.file_exists(prompts_path):
		return
	var f: FileAccess = FileAccess.open(prompts_path, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return
	var p: Variant = data.get("prompts", null)
	if typeof(p) != TYPE_DICTIONARY:
		return
	for r in (p as Dictionary).keys():
		var e: Variant = (p as Dictionary)[r]
		if typeof(e) != TYPE_DICTIONARY:
			continue
		var ed: Dictionary = e
		if typeof(ed.get("contenu", null)) != TYPE_STRING:
			continue
		_prompts[String(r)] = {"contenu": String(ed.get("contenu", "")), "version": int(ed.get("version", 1)), "date": String(ed.get("date", ""))}

func reload() -> void:
	## recharge la bibliotheque depuis prompts_path (apres surcharge du
	## chemin par les tests, ou pour relire le fichier a chaud).
	_load()

func _init() -> void:
	_load()
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/prompt_library.gd" $PromptLibrary

# ---------------------------------------------------------------------------
# 2. tests/prompt_library_test.gd : 8 tests headless (dossier isole).
# ---------------------------------------------------------------------------
$PromptLibraryTest = @'
extends RefCounted
## tests de la PromptLibrary : enregistrement et version, role invalide,
## contenu vide ou trop long, plafond, liste et recherche, retrait,
## persistance, fichier corrompu. dossier isole nettoye.

const TEST_DIR: String = "user://mk_prompt_test"

func _lib() -> RefCounted:
	var l: RefCounted = load("res://addons/mandelkrafter/ai/core/prompt_library.gd").new()
	l.set("prompts_path", TEST_DIR + "/prompts.json")
	l.call("reload")
	return l

func _wipe() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d == null:
		return
	if d.dir_exists("mk_prompt_test"):
		var sub: DirAccess = DirAccess.open(TEST_DIR)
		if sub != null:
			for f in sub.get_files():
				sub.remove(f)
		d.remove("mk_prompt_test")

func _setup() -> void:
	_wipe()
	var d: DirAccess = DirAccess.open("user://")
	if d != null:
		d.make_dir_recursive("mk_prompt_test")

func test_register_et_version() -> String:
	_setup()
	var l: RefCounted = _lib()
	var r: Dictionary = l.call("register", "architecte", "decoupe la demande en etapes.")
	if not bool(r.get("ok", false)):
		return "premier enregistrement attendu ok : " + String(r.get("error", ""))
	if int(r.get("version", 0)) != 1:
		return "version 1 attendue au premier enregistrement"
	var r2: Dictionary = l.call("register", "architecte", "decoupe la demande en etapes atomiques.")
	if not bool(r2.get("ok", false)):
		return "mise a jour attendue ok : " + String(r2.get("error", ""))
	if int(r2.get("version", 0)) != 2 or not bool(r2.get("maj", true)):
		return "version 2 attendue a la mise a jour"
	var g: Dictionary = l.call("get_prompt", "architecte")
	if String(g.get("contenu", "")) != "decoupe la demande en etapes atomiques.":
		return "le contenu le plus recent devrait faire autorite"
	return ""

func test_role_invalide() -> String:
	_setup()
	var l: RefCounted = _lib()
	var cas: Array = ["", "Architecte", "archi-teur", "a b", "x".repeat(33)]
	for c in cas:
		var r: Dictionary = l.call("register", c, "contenu")
		if bool(r.get("ok", true)):
			return "role invalide devrait etre refuse : [" + c + "]"
	return ""

func test_contenu_vide_et_trop_long() -> String:
	_setup()
	var l: RefCounted = _lib()
	var r: Dictionary = l.call("register", "codeur", "   ")
	if bool(r.get("ok", true)):
		return "un contenu vide devrait etre refuse"
	var trop: String = "x".repeat(8001)
	var r2: Dictionary = l.call("register", "codeur", trop)
	if bool(r2.get("ok", true)):
		return "un contenu de 8001 caracteres devrait etre refuse (plafond 8000)"
	var ok: Dictionary = l.call("register", "codeur", "x".repeat(8000))
	if not bool(ok.get("ok", false)):
		return "un contenu de 8000 caracteres devrait passer : " + String(ok.get("error", ""))
	return ""

func test_plafond() -> String:
	_setup()
	var l: RefCounted = _lib()
	var i: int = 0
	while i < 64:
		var r: Dictionary = l.call("register", "role_" + str(i), "contenu " + str(i))
		if not bool(r.get("ok", false)):
			return "enregistrement " + str(i) + " attendu ok : " + String(r.get("error", ""))
		i += 1
	var r2: Dictionary = l.call("register", "en_trop", "contenu")
	if bool(r2.get("ok", true)):
		return "le 65e role devrait etre refuse (plafond 64)"
	if int(l.call("count")) != 64:
		return "64 roles attendus"
	return ""

func test_liste_et_recherche() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "codeur", "ecrit les fonctions demandees.")
	l.call("register", "architecte", "decoupe le probleme.")
	l.call("register", "qa", "verifie la syntaxe.")
	var liste: Array = l.call("list_roles")
	if (liste as Array).size() != 3:
		return "3 roles attendus"
	if String((liste[0] as Dictionary).get("role", "")) != "architecte":
		return "liste triee attendue (architecte en premier)"
	var noms: Array = l.call("list_role_names")
	if String(noms[0]) != "architecte" or String(noms[2]) != "qa":
		return "noms tries attendus"
	var trouve: Array = l.call("search", "SYNTAXE")
	if (trouve as Array).size() != 1 or String(trouve[0]) != "qa":
		return "recherche insensible a la casse attendue sur qa"
	if not (l.call("search", "") as Array).is_empty():
		return "une recherche vide devrait rendre une liste vide"
	return ""

func test_remove_et_count() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "codeur", "contenu")
	if not bool(l.call("remove", "codeur")):
		return "retrait attendu vrai"
	if bool(l.call("remove", "codeur")):
		return "un second retrait devrait echouer (role absent)"
	if int(l.call("count")) != 0:
		return "0 role attendu apres retrait"
	return ""

func test_persistance_aller_retour() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "qa", "pilote le banc de tests headless.")
	var l2: RefCounted = _lib()
	var g: Dictionary = l2.call("get_prompt", "qa")
	if not bool(g.get("ok", false)):
		return "le prompt devrait survivre a une nouvelle instance : " + String(g.get("error", ""))
	if String(g.get("contenu", "")) != "pilote le banc de tests headless.":
		return "contenu recharge inattendu"
	return ""

func test_fichier_corrompu() -> String:
	_setup()
	var f: FileAccess = FileAccess.open(TEST_DIR + "/prompts.json", FileAccess.WRITE)
	if f == null:
		return "impossible de creer le fichier de test"
	f.store_string("pas du json ]]")
	f.close()
	var l: RefCounted = _lib()
	if int(l.call("count")) != 0:
		return "un fichier corrompu devrait rendre une bibliotheque vide"
	var r: Dictionary = l.call("register", "codeur", "contenu neuf")
	if not bool(r.get("ok", false)):
		return "un enregistrement apres corruption devrait recreer le fichier : " + String(r.get("error", ""))
	var l2: RefCounted = _lib()
	if int(l2.call("count")) != 1:
		return "le fichier recree devrait contenir le prompt"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/prompt_library_test.gd" $PromptLibraryTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($PromptLibrary, $PromptLibraryTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus := detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[PROMPTKIT] modules prompts + snippets + signets v6.37 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[PROMPTKIT] branchements : TOOLs prompt_get, prompt_list (servers v6.21), snip_add, snip_get, snip_list, snip_search (servers), commandes /prompts (ui v6.21) et /snip (ui)." -ForegroundColor Green
