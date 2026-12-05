#  v6.44 : heavykit absorbe (execution lourde).
# ============================================================================
#  build_mandelkraft_perf.ps1 - MONOLITHE MODES DE RESSOURCES (PERF)
#  Mandelkraft v6.3 : execute par build_mandelkraft_base.ps1 (liste blanche,
#  ordre alphabetique). n ecrase jamais un fichier existant.
#  Apporte (aucun fichier existant reecrit ici) :
#   - addons/mandelkrafter/ai/core/perf_guard.gd : class_name PerfGuard (extends Node, pas
#     un autoload, instancie par main.gd). modes selectionnables pour une
#     machine modeste : eco / equilibre / performance / auto. leviers :
#     plafond de tours de l agent (set_max_turns), parallelisme ollama et
#     duree de garde des modeles via les variables MK_NUM_PARALLEL et
#     MK_KEEP_ALIVE lues par OllamaClient.ensure_server au lancement du
#     serveur (valeurs natives 1 / 5m conservees sans ce module, mise a
#     jour du monolithe servers). en mode auto : surveillance de la
#     memoire disponible (OS.get_memory_info) toutes les 5 s, retrograde
#     en eco sous 1200 mo, retour au mode choisi au-dessus de 2200 mo
#     (hysteresis) : l ordinateur reste utilisable, le developpement
#     n est jamais bloque.
#   - tests/perf_guard_test.gd : 4 tests (coherence des profils, choix du
#     mode selon la memoire, application du mode eco, refus d un mode
#     inconnu), executes par /tests (TOOL run_tests).
#  v6.34 : fusion du monolithe benchmarkkit (accord de Jules) : meme
#  domaine performances (PerfGuard surveille les ressources, BenchmarkSuite
#  mesure les durees) ; section verification standard ajoutee (ascii,
#  walrus, accolades sur les 4 scripts). Contenu des modules et tests
#  conserve a l identique ; chemins inchanges : TOOLs bench_run et
#  bench_report, commande /bench inchanges. L ancien
#  build_mandelkraft_benchmarkkit.ps1 doit etre SUPPRIME du dossier
#  generateur.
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

Write-Host "[PERF] Generation du garde-fou de ressources (modes eco / equilibre / performance / auto)..." -ForegroundColor Cyan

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
# 1. PerfGuard (addons/mandelkrafter/ai/core/perf_guard.gd)
#    class_name (pas un autoload). typage strict, ascii sans accents, tabs.
# ---------------------------------------------------------------------------
$PerfGuard = @'
class_name PerfGuard
extends Node
## PerfGuard : modes de ressources selectionnables (eco, equilibre,
## performance, auto) pour une machine modeste (8 go ram, gtx 960).
## leviers : plafond de tours de l agent, parallelisme ollama et duree
## de garde des modeles (variables MK_NUM_PARALLEL et MK_KEEP_ALIVE,
## lues par OllamaClient.ensure_server ; valeurs natives 1 / 5m
## conservees si ces variables sont absentes). en mode auto, surveille
## la memoire disponible toutes les 5 s : retrograde en eco sous 1200
## mo, revient au mode choisi au-dessus de 2200 mo (hysteresis). pas un
## autoload : instancie par main.gd, utilisable seul dans les tests.

signal perf_event(msg: String)

const MODE_ECO: String = "eco"
const MODE_EQUILIBRE: String = "equilibre"
const MODE_PERFORMANCE: String = "performance"
const MODE_AUTO: String = "auto"
const SEUIL_BAS_MO: int = 1200
const SEUIL_HAUT_MO: int = 2200
const PROBE_INTERVAL: float = 5.0

var chosen_mode: String = MODE_EQUILIBRE
var effective_mode: String = MODE_EQUILIBRE
var auto_adjust: bool = false
var _probe: float = 0.0

static func get_profiles() -> Dictionary:
	## leviers par mode : tours de l agent, requetes ollama paralleles,
	## garde des modeles en memoire, threads du pool de travaux.
	return {
		"eco": {"max_turns": 30, "num_parallel": 1, "keep_alive": "2m", "pool_threads": 1},
		"equilibre": {"max_turns": 60, "num_parallel": 1, "keep_alive": "5m", "pool_threads": 2},
		"performance": {"max_turns": 150, "num_parallel": 2, "keep_alive": "15m", "pool_threads": 3}
	}

static func mode_names() -> PackedStringArray:
	return PackedStringArray([MODE_ECO, MODE_EQUILIBRE, MODE_PERFORMANCE, MODE_AUTO])

static func pick_auto_mode(available_mb: int) -> String:
	## choisit le mode selon la memoire disponible (methode pure, testee).
	if available_mb <= SEUIL_BAS_MO:
		return MODE_ECO
	if available_mb <= SEUIL_HAUT_MO:
		return MODE_EQUILIBRE
	return MODE_PERFORMANCE

func set_mode(new_mode: String) -> String:
	## applique un mode (eco, equilibre, performance, auto) et renvoie un
	## resume affichable. mode inconnu : erreur explicite, rien ne change.
	if not mode_names().has(new_mode):
		return "ERROR: mode inconnu : " + new_mode + " (modes : eco, equilibre, performance, auto)"
	if new_mode == MODE_AUTO:
		auto_adjust = true
		chosen_mode = pick_auto_mode(available_mb())
		effective_mode = chosen_mode
	else:
		auto_adjust = false
		chosen_mode = new_mode
		effective_mode = new_mode
	return _apply_effective()

func describe() -> String:
	## resume affichable : mode courant, leviers, memoire disponible.
	var auto_txt: String = ""
	if auto_adjust:
		auto_txt = " (auto)"
	var prof: Dictionary = _profile()
	var avail: int = available_mb()
	return "perf : mode " + effective_mode + auto_txt + ", agent " + str(int(prof.get("max_turns", 60))) + " tours, ollama " + str(int(prof.get("num_parallel", 1))) + " requete(s) parallele(s), garde " + str(prof.get("keep_alive", "5m")) + ", ram disponible " + str(avail) + " mo."

func available_mb() -> int:
	## memoire disponible en mo (repli sur free, 0 si inconnu).
	var info: Dictionary = OS.get_memory_info()
	var bytes: int = int(info.get("available", 0))
	if bytes <= 0:
		bytes = int(info.get("free", 0))
	if bytes <= 0:
		return 0
	return int(bytes / 1048576)

func _process(delta: float) -> void:
	if not auto_adjust:
		return
	_probe += delta
	if _probe < PROBE_INTERVAL:
		return
	_probe = 0.0
	var avail: int = available_mb()
	if avail <= 0:
		return
	if avail <= SEUIL_BAS_MO and effective_mode != MODE_ECO:
		var previous: String = effective_mode
		effective_mode = MODE_ECO
		perf_event.emit("ram disponible " + str(avail) + " mo : passage en eco (depuis " + previous + ").")
		_apply_effective()
	elif avail >= SEUIL_HAUT_MO and effective_mode != chosen_mode:
		effective_mode = chosen_mode
		perf_event.emit("ram disponible " + str(avail) + " mo : retour au mode " + chosen_mode + ".")
		_apply_effective()

func _apply_effective() -> String:
	## applique les leviers du mode effectif : variables d environnement
	## lues par OllamaClient.ensure_server, plafond de tours de l agent.
	var prof: Dictionary = _profile()
	OS.set_environment("MK_NUM_PARALLEL", str(int(prof.get("num_parallel", 1))))
	OS.set_environment("MK_KEEP_ALIVE", str(prof.get("keep_alive", "5m")))
	var mgr: Node = _agent_manager()
	if mgr != null:
		mgr.call("set_max_turns", int(prof.get("max_turns", 60)))
	return describe()

func _agent_manager() -> Node:
	## acces protege a l autoload AIAgentManager (fonctionne aussi hors
	## arbre, pour les tests headless).
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	var root: Window = loop.root
	if root == null:
		return null
	return root.get_node_or_null("AIAgentManager")

func _profile() -> Dictionary:
	var profiles: Dictionary = get_profiles()
	var prof: Dictionary = {}
	var pv: Variant = profiles.get(effective_mode, {})
	if pv is Dictionary:
		prof = pv
	return prof
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/perf_guard.gd" $PerfGuard

# ---------------------------------------------------------------------------
# 2. Tests du garde-fou (res://tests/perf_guard_test.gd)
# ---------------------------------------------------------------------------
$PerfGuardTest = @'
extends RefCounted
## Tests du garde-fou de ressources PerfGuard : coherence des profils,
## choix du mode selon la memoire, application du mode eco (variables
## d environnement lues par OllamaClient), refus d un mode inconnu.
## chaque methode test_ renvoie "" si le test passe, sinon le message.

func _make_guard() -> Node:
	var script: GDScript = load("res://addons/mandelkrafter/ai/core/perf_guard.gd")
	if script == null:
		return null
	return script.new()

func test_profils_coherents() -> String:
	var profiles: Dictionary = PerfGuard.get_profiles()
	if profiles.size() != 3:
		return "3 modes attendus (eco, equilibre, performance), obtenu : " + str(profiles.size())
	var eco: Dictionary = {}
	var equi: Dictionary = {}
	var perf: Dictionary = {}
	var ev: Variant = profiles.get("eco", {})
	if ev is Dictionary:
		eco = ev
	var qv: Variant = profiles.get("equilibre", {})
	if qv is Dictionary:
		equi = qv
	var pv: Variant = profiles.get("performance", {})
	if pv is Dictionary:
		perf = pv
	if int(eco.get("max_turns", 0)) > int(equi.get("max_turns", 0)) or int(equi.get("max_turns", 0)) > int(perf.get("max_turns", 0)):
		return "les tours doivent croitre de eco a performance"
	if int(eco.get("num_parallel", 0)) != 1:
		return "le mode eco doit limiter ollama a 1 requete parallele"
	return ""

func test_choix_auto_selon_memoire() -> String:
	if PerfGuard.pick_auto_mode(500) != "eco":
		return "500 mo disponible devrait donner eco"
	if PerfGuard.pick_auto_mode(1500) != "equilibre":
		return "1500 mo disponible devrait donner equilibre"
	if PerfGuard.pick_auto_mode(4000) != "performance":
		return "4000 mo disponible devrait donner performance"
	return ""

func test_mode_eco_applique() -> String:
	var guard: Node = _make_guard()
	if guard == null:
		return "perf_guard.gd introuvable"
	var summary: String = str(guard.call("set_mode", "eco"))
	if not summary.contains("eco"):
		return "le resume devrait mentionner le mode eco : " + summary
	if OS.get_environment("MK_NUM_PARALLEL") != "1":
		return "le mode eco devrait fixer MK_NUM_PARALLEL a 1"
	if OS.get_environment("MK_KEEP_ALIVE") != "2m":
		return "le mode eco devrait fixer MK_KEEP_ALIVE a 2m"
	return ""

func test_mode_inconnu_refuse() -> String:
	var guard: Node = _make_guard()
	if guard == null:
		return "perf_guard.gd introuvable"
	guard.call("set_mode", "equilibre")
	var err: String = str(guard.call("set_mode", "turbo"))
	if not err.begins_with("ERROR"):
		return "un mode inconnu devrait etre refuse, obtenu : " + err
	if OS.get_environment("MK_NUM_PARALLEL") != "1":
		return "le mode equilibre devrait fixer MK_NUM_PARALLEL a 1"
	return ""
'@
Write-FileUtf8 "tests/perf_guard_test.gd" $PerfGuardTest

# ---------------------------------------------------------------------------
# 3. benchmark_suite.gd : banc de performances (class_name BenchmarkSuite)
# ---------------------------------------------------------------------------
$BenchmarkSuite = @'
class_name BenchmarkSuite
extends RefCounted
## BenchmarkSuite : banc de performances interne de l IDE.
##  - register(nom, callable, iterations) : enregistre un banc (nom
##    identifiant de 48 caracteres maximum, callable valide, iterations
##    bornees 1-1000, doublon refuse, plafond 32 bancs) ;
##  - busy_check : callable injectable retournant vrai quand une activite
##    lourde est en cours (agent en train de modifier le code, indexation) :
##    tout run est alors refuse (jamais de benchmark pendant une ecriture) ;
##  - run(nom) : chronometrage Time.get_ticks_usec par iteration avec une
##    iteration d echauffement non comptee ; historique plafonne a 64 ;
##  - run_all / report / results / clear_results / remove / count / reset.
## typage strict, ascii, aucun reseau, aucun arbre de scene.

var busy_check: Callable = Callable()

const MAX_BENCHS: int = 32
const MAX_RESULTS: int = 64
const MAX_NOM: int = 48

var _benchs: Dictionary = {}
var _results: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/core/benchmark_suite.gd").new()
	return _shared_inst

func register(nom: String, callable: Callable, iterations: int = 10) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if nom.is_empty() or nom.length() > MAX_NOM:
		out["error"] = "nom de banc vide ou trop long (48 maximum)"
		return out
	if not callable.is_valid():
		out["error"] = "callable invalide"
		return out
	if _benchs.has(nom):
		out["error"] = "banc deja enregistre : " + nom
		return out
	if _benchs.size() >= MAX_BENCHS:
		out["error"] = "plafond de bancs atteint (" + str(MAX_BENCHS) + ")"
		return out
	_benchs[nom] = {"callable": callable, "iterations": clampi(iterations, 1, 1000)}
	out["ok"] = true
	return out

func remove(nom: String) -> bool:
	return _benchs.erase(nom)

func count() -> int:
	return _benchs.size()

func list_benchs() -> Array:
	var out: Array = []
	for k in _benchs:
		out.append(str(k))
	out.sort()
	return out

func run(nom: String) -> Dictionary:
	var min_us: int = -1
	var max_us: int = 0
	var out: Dictionary = {"ok": false, "error": "", "nom": nom, "iterations": 0, "min_us": 0, "moy_us": 0.0, "max_us": 0, "total_ms": 0.0}
	if busy_check.is_valid():
		var busy: bool = bool(busy_check.call())
		if busy:
			out["error"] = "activite lourde en cours : benchmark refuse"
			return out
	if not _benchs.has(nom):
		out["error"] = "banc inconnu : " + nom
		return out
	var bench: Dictionary = _benchs[nom]
	var fn: Callable = bench["callable"]
	var iters: int = int(bench["iterations"])
	fn.call()
	var total_us: int = 0
	var i: int = 0
	while i < iters:
		var t0: int = Time.get_ticks_usec()
		fn.call()
		var duree: int = Time.get_ticks_usec() - t0
		if min_us < 0 or duree < min_us:
			min_us = duree
		if duree > max_us:
			max_us = duree
		total_us += duree
		i += 1
	out["ok"] = true
	out["iterations"] = iters
	out["min_us"] = min_us
	out["max_us"] = max_us
	out["moy_us"] = float(total_us) / float(iters)
	out["total_ms"] = float(total_us) / 1000.0
	_results.append(out)
	while _results.size() > MAX_RESULTS:
		_results.remove_at(0)
	return out

func run_all() -> Array:
	var out: Array = []
	for nom in list_benchs():
		out.append(run(str(nom)))
	return out

func results() -> Array:
	return _results.duplicate(true)

func report() -> String:
	if _results.is_empty():
		return "aucun resultat de benchmark"
	var lignes: Array = []
	lignes.append("banc | iterations | min_us | moy_us | max_us | total_ms")
	for r in _results:
		var d: Dictionary = r
		if not bool(d.get("ok", false)):
			lignes.append(str(d.get("nom", "?")) + " : ERREUR " + str(d.get("error", "")))
			continue
		lignes.append(str(d.get("nom", "?")) + " | " + str(int(d.get("iterations", 0))) + " | " + str(int(d.get("min_us", 0))) + " | " + str(d.get("moy_us", 0.0)) + " | " + str(int(d.get("max_us", 0))) + " | " + str(d.get("total_ms", 0.0)))
	return "\n".join(lignes)

func clear_results() -> void:
	_results.clear()

func reset() -> void:
	_benchs.clear()
	_results.clear()
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/benchmark_suite.gd" $BenchmarkSuite

# ---------------------------------------------------------------------------
# 4. tests/benchmark_suite_test.gd : 8 tests headless (callables
#    deterministes, aucune temporisation, aucun arbre de scene).
# ---------------------------------------------------------------------------
$BenchmarkSuiteTest = @'
extends RefCounted
## tests de BenchmarkSuite : enregistrement, doublons, plafond, mesures,
## refus pendant une activite lourde, historique et rapport. aucun reseau.

var _sink: int = 0

func _bs() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/benchmark_suite.gd").new()

func _bench_calcul() -> void:
	var total: int = 0
	var i: int = 0
	while i < 200:
		total += i * 2
		i += 1
	_sink = total

func test_register_et_liste() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + str(r.get("error", ""))
	if int(b.call("count")) != 1:
		return "compte 1 attendu"
	var noms: Array = b.call("list_benchs")
	if (noms as Array).size() != 1 or str(noms[0]) != "calcul":
		return "liste de bancs attendue : calcul"
	return ""

func test_doublon_et_nom_refuses() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var dbl: Dictionary = b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	if bool(dbl.get("ok", true)):
		return "un doublon de banc devrait etre refuse"
	var vide: Dictionary = b.call("register", "", Callable(self, "_bench_calcul"), 5)
	if bool(vide.get("ok", true)):
		return "un nom vide devrait etre refuse"
	if int(b.call("count")) != 1:
		return "le compte ne devrait pas bouger apres les refus"
	return ""

func test_plafond_bancs() -> String:
	var b: RefCounted = _bs()
	var i: int = 0
	while i < 32:
		var r: Dictionary = b.call("register", "banc_" + str(i), Callable(self, "_bench_calcul"), 1)
		if not bool(r.get("ok", false)):
			return "les 32 premiers bancs devraient passer : " + str(r.get("error", ""))
		i += 1
	var trop: Dictionary = b.call("register", "banc_en_trop", Callable(self, "_bench_calcul"), 1)
	if bool(trop.get("ok", true)):
		return "le 33e banc devrait etre refuse (plafond 32)"
	if not bool(b.call("remove", "banc_0")):
		return "le retrait d un banc devrait reussir"
	if int(b.call("count")) != 31:
		return "compte 31 attendu apres retrait"
	return ""

func test_callable_invalide() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("register", "banccasse", Callable(), 5)
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	return ""

func test_run_mesures() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var r: Dictionary = b.call("run", "calcul")
	if not bool(r.get("ok", false)):
		return "run attendu ok : " + str(r.get("error", ""))
	if int(r.get("iterations", 0)) != 5:
		return "5 iterations attendues"
	var mn: int = int(r.get("min_us", -1))
	var mx: int = int(r.get("max_us", -1))
	if mn < 0 or mx < mn:
		return "mesures incoherentes : min " + str(mn) + " max " + str(mx)
	if float(r.get("moy_us", -1.0)) < float(mn) or float(r.get("moy_us", 0.0)) > float(mx):
		return "la moyenne devrait rester entre min et max"
	return ""

func test_run_inconnu() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("run", "inexistant")
	if bool(r.get("ok", true)):
		return "un banc inconnu devrait echouer"
	if str(r.get("error", "")).is_empty():
		return "un message d erreur est attendu"
	return ""

func test_busy_refuse() -> String:
	var b: RefCounted = _bs()
	b.set("busy_check", Callable(self, "_toujours_occupe"))
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var r: Dictionary = b.call("run", "calcul")
	if bool(r.get("ok", true)):
		return "un run pendant une activite lourde devrait etre refuse"
	b.set("busy_check", Callable())
	var r2: Dictionary = b.call("run", "calcul")
	if not bool(r2.get("ok", false)):
		return "sans busy_check le run devrait passer : " + str(r2.get("error", ""))
	return ""

func _toujours_occupe() -> bool:
	return true

func test_run_all_results_report() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 2)
	b.call("register", "calcul2", Callable(self, "_bench_calcul"), 2)
	var tous: Array = b.call("run_all")
	if (tous as Array).size() != 2:
		return "run_all devrait retourner 2 resultats"
	var res: Array = b.call("results")
	if (res as Array).size() != 2:
		return "results devrait contenir 2 entrees"
	var rep: String = str(b.call("report"))
	if not rep.contains("calcul"):
		return "le rapport devrait citer les bancs"
	b.call("clear_results")
	if (b.call("results") as Array).size() != 0:
		return "results devrait etre vide apres clear_results"
	b.call("reset")
	if int(b.call("count")) != 0:
		return "compte 0 attendu apres reset"
	return ""
'@
Write-FileUtf8 "tests/benchmark_suite_test.gd" $BenchmarkSuiteTest
# ---------------------------------------------------------------------------
# 5. shader_warm.gd : pre-compilation des shaders (class_name ShaderWarmer)
# ---------------------------------------------------------------------------
$ShaderWarm = @'
class_name ShaderWarmer
extends RefCounted
## ShaderWarmer : pre-compilation (chargement anticipe) des shaders au
## demarrage de l IDE. scan(racine) collecte les .gdshader (profondeur 6,
## plafond 256, dossiers caches ignores). warm_all() demande le chargement
## asynchrone natif (ResourceLoader.load_threaded_request, aucun thread OS
## maison) ; poll_progress() est appele par l interface a chaque image
## (THREAD_LOAD_LOADED -> load_threaded_get ; THREAD_LOAD_FAILED ou
## INVALID_RESOURCE -> echec journalise). warm_sync() charge directement
## sur le fil principal (ResourceLoader.load, jamais dans un thread) :
## utile pour les petits ensembles et les tests deterministes. ascii pur,
## typage strict, testable headless.

const MAX_FICHIERS: int = 256
const PROFONDEUR_MAX: int = 6
const EXTENSION: String = ".gdshader"

var racine: String = "res://"

var _pending_list: Array = []
var _charges: Array = []
var _echecs: Array = []

func _scan(dossier: String, base: String, profondeur: int, chemins: Array) -> void:
	if profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = dossier + "/" + nom
		if d.current_is_dir():
			if not nom.begins_with("."):
				_scan(plein, base, profondeur + 1, chemins)
		else:
			if nom.ends_with(EXTENSION) and chemins.size() < MAX_FICHIERS:
				chemins.append(plein)
		nom = d.get_next()
	d.list_dir_end()

func scan(racine_scan: String = "") -> Array:
	var r: String = racine_scan.strip_edges()
	if r == "":
		r = racine
	var chemins: Array = []
	_scan(r, r, 0, chemins)
	chemins.sort()
	return chemins

func warm_all() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "demandes": 0}
	var chemins: Array = scan()
	if chemins.is_empty():
		out["error"] = "aucun shader trouve sous " + racine
		return out
	for c in chemins:
		var chemin: String = str(c)
		ResourceLoader.load_threaded_request(chemin)
		_pending_list.append(chemin)
	out["ok"] = true
	out["demandes"] = _pending_list.size()
	return out

func warm_sync(racine_scan: String = "") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "charges": 0, "echecs": 0}
	var chemins: Array = scan(racine_scan)
	if chemins.is_empty():
		out["error"] = "aucun shader trouve"
		return out
	for c in chemins:
		var chemin: String = str(c)
		var res: Resource = load(chemin)
		if res == null:
			if not _echecs.has(chemin):
				_echecs.append(chemin)
			out["echecs"] = int(out["echecs"]) + 1
		else:
			if not _charges.has(chemin):
				_charges.append(chemin)
			out["charges"] = int(out["charges"]) + 1
	out["ok"] = int(out["echecs"]) == 0
	return out

func poll_progress() -> Dictionary:
	var restants: Array = []
	var out: Dictionary = {"restants": 0, "charges_total": _charges.size(), "echecs_total": _echecs.size(), "nouveaux_charges": 0, "nouveaux_echecs": 0}
	for c in _pending_list:
		var chemin: String = str(c)
		var statut: int = ResourceLoader.load_threaded_get_status(chemin)
		if statut == ResourceLoader.THREAD_LOAD_LOADED:
			var res: Resource = ResourceLoader.load_threaded_get(chemin)
			if res != null and not _charges.has(chemin):
				_charges.append(chemin)
				out["nouveaux_charges"] = int(out["nouveaux_charges"]) + 1
		elif statut == ResourceLoader.THREAD_LOAD_FAILED or statut == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			if not _echecs.has(chemin):
				_echecs.append(chemin)
				out["nouveaux_echecs"] = int(out["nouveaux_echecs"]) + 1
		else:
			restants.append(chemin)
	_pending_list = restants
	out["restants"] = _pending_list.size()
	out["charges_total"] = _charges.size()
	out["echecs_total"] = _echecs.size()
	return out

func is_warmed() -> bool:
	return _pending_list.is_empty()

func loaded() -> Array:
	return _charges.duplicate()

func failed() -> Array:
	return _echecs.duplicate()

func pending() -> Array:
	return _pending_list.duplicate()

func reset() -> void:
	_pending_list = []
	_charges = []
	_echecs = []

func report() -> String:
	var lignes: Array = []
	lignes.append("shaders : " + str(_charges.size()) + " charge(s), " + str(_echecs.size()) + " echec(s), " + str(_pending_list.size()) + " en attente")
	if not _echecs.is_empty():
		lignes.append("echecs : " + ", ".join(_echecs))
	return "\n".join(lignes)
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/shader_warm.gd" $ShaderWarm

# ---------------------------------------------------------------------------
# 6. shader_warm_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$ShaderWarmTest = @'
extends RefCounted
## tests headless de ShaderWarmer (shaderwarm). shaders d essai ecrits dans
## user://mk_shaderwarm_test/ (racine surchargee), chargement synchronise
## via warm_sync (deterministe) ; le chemin asynchrone est teste en gardes
## et comptage de demandes uniquement (aucune attente de frame).

const TMP: String = "user://mk_shaderwarm_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = chemin + "/" + nom
		if d.current_is_dir():
			_rmpath(plein)
		else:
			d.remove(nom)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders")
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders/profond")

func _sw() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/shader_warm.gd").new()

func _ecrire_shader(chemin: String, valide: bool) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if valide:
		f.store_string("shader_type canvas_item;\nvoid fragment() {\n\tCOLOR = vec4(1.0);\n}\n")
	else:
		f.store_string("ceci n est pas un shader ]]")
	f.close()

func test_scan() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	_ecrire_shader(TMP + "/shaders/note.txt", true)
	var sw: RefCounted = _sw()
	var chemins: Array = sw.call("scan", TMP)
	if chemins.size() != 2:
		return "2 shaders attendus au scan, obtenus : " + str(chemins.size())
	var premier: String = str(chemins[0])
	if not premier.ends_with("a.gdshader"):
		return "le scan devrait etre trie"
	return ""

func test_warm_sync_ok() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_sync", TMP)
	if not bool(r.get("ok", false)):
		return "warm_sync devrait reussir : " + str(int(r.get("echecs", 0))) + " echec(s)"
	if int(r.get("charges", 0)) != 2:
		return "2 shaders devraient etre charges, obtenus : " + str(int(r.get("charges", 0)))
	var lus: Array = sw.call("loaded")
	if lus.size() != 2:
		return "loaded devrait compter 2 shaders"
	return ""

func test_warm_sync_echec() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/casse.gdshader", false)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_sync", TMP)
	if bool(r.get("ok", true)):
		return "un shader casse devrait faire echouer warm_sync"
	if int(r.get("echecs", 0)) != 1:
		return "un seul echec attendu, obtenu : " + str(int(r.get("echecs", 0)))
	var fs: Array = sw.call("failed")
	if fs.size() != 1:
		return "failed devrait journaliser l echec"
	return ""

func test_warm_all_demandes() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	_ecrire_shader(TMP + "/shaders/profond/b.gdshader", true)
	var sw: RefCounted = _sw()
	var r: Dictionary = sw.call("warm_all")
	if not bool(r.get("ok", false)):
		return "warm_all devrait accepter les demandes : " + str(r.get("error", ""))
	if int(r.get("demandes", 0)) != 2:
		return "2 demandes attendues, obtenues : " + str(int(r.get("demandes", 0)))
	if bool(sw.call("is_warmed")):
		return "is_warmed devrait etre faux juste apres warm_all"
	var p: Dictionary = sw.call("poll_progress")
	if int(p.get("restants", -1)) < 0:
		return "poll_progress devrait compter les restants"
	sw.call("reset")
	if not bool(sw.call("is_warmed")):
		return "reset devrait vider la file"
	return ""

func test_aucun_shader() -> String:
	_wipe()
	var sw: RefCounted = _sw()
	var r1: Dictionary = sw.call("warm_sync", TMP)
	if bool(r1.get("ok", true)):
		return "warm_sync sans shader devrait echouer"
	if not str(r1.get("error", "")).contains("aucun shader"):
		return "message inattendu : " + str(r1.get("error", ""))
	var r2: Dictionary = sw.call("warm_all")
	if bool(r2.get("ok", true)):
		return "warm_all sans shader devrait echouer"
	return ""

func test_dossiers_caches_ignores() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	DirAccess.make_dir_recursive_absolute(TMP + "/shaders/.cache")
	_ecrire_shader(TMP + "/shaders/.cache/cache.gdshader", true)
	var sw: RefCounted = _sw()
	var chemins: Array = sw.call("scan", TMP)
	if chemins.size() != 1:
		return "les dossiers caches devraient etre ignores, obtenus : " + str(chemins.size())
	return ""

func test_double_scan_sans_doublon() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	var sw: RefCounted = _sw()
	var r1: Dictionary = sw.call("warm_sync", TMP)
	var r2: Dictionary = sw.call("warm_sync", TMP)
	if not bool(r2.get("ok", false)):
		return "un second warm_sync devrait reussir"
	var lus: Array = sw.call("loaded")
	if lus.size() != 1:
		return "loaded ne devrait pas compter de doublon, obtenu : " + str(lus.size())
	return ""

func test_report_et_racine_defaut() -> String:
	_wipe()
	_ecrire_shader(TMP + "/shaders/a.gdshader", true)
	var sw: RefCounted = _sw()
	sw.set("racine", TMP)
	var chemins: Array = sw.call("scan")
	if chemins.size() != 1:
		return "la racine par defaut surchargee devrait servir au scan"
	var r: Dictionary = sw.call("warm_sync")
	var rep: String = str(sw.call("report"))
	if not rep.contains("1 charge(s)"):
		return "le report devrait compter les charges : " + rep
	return ""
'@
Write-FileUtf8 "tests/shader_warm_test.gd" $ShaderWarmTest

# 1. heavy_runner.gd : travaux lourds partages (class_name HeavyRunner)
# ---------------------------------------------------------------------------
$HeavyRunner = @'
class_name HeavyRunner
extends RefCounted
## HeavyRunner : instance unique partagee (static shared) autour du pool de
## threads du multiagent. l interface et les TOOLs voient le MEME pool.
## run delegue au pool (jamais de load dans un thread : charger les scripts
## sur le fil appelant AVANT la soumission), run_now est le repli synchrone
## explicite, poll recupere les resultats sur le fil principal. wait_all
## est bloquant : reserve aux tests headless.

const PLAFOND_RESULTATS: int = 64

static var _shared: HeavyRunner = null

var pool: RefCounted = null
var _results: Array = []
var _soumissions: int = 0
var _syncronnes: int = 0

static func shared() -> HeavyRunner:
	if _shared == null:
		_shared = HeavyRunner.new()
	return _shared

func run(tag: String, callable: Callable) -> int:
	if pool == null:
		return -1
	_soumissions += 1
	return int(pool.call("submit", callable, tag))

func run_now(callable: Callable) -> Variant:
	_syncronnes += 1
	return callable.call()

func poll() -> int:
	if pool == null:
		return 0
	var n: int = int(pool.call("poll"))
	var done: Array = pool.get("completed") as Array
	for e in done:
		var entry: Dictionary = e
		_results.append(entry)
	if done.size() > 0:
		pool.call("clear_completed")
	while _results.size() > PLAFOND_RESULTATS:
		_results.pop_at(0)
	return n

func results() -> Array:
	return _results.duplicate()

func take_results() -> Array:
	var sorties: Array = _results.duplicate()
	_results.clear()
	return sorties

func has_pending() -> bool:
	if pool == null:
		return false
	return bool(pool.call("has_pending"))

func wait_all(timeout_ms: int = 10000) -> void:
	## bloquant : tests headless uniquement.
	if pool == null:
		return
	pool.call("wait_all", timeout_ms)
	poll()

func diff_job(chemin_a: String, chemin_b: String, tag: String = "diff") -> int:
	## lit les deux fichiers et charge le script DiffEngine sur le fil
	## appelant, PUIS soumet le calcul dans le thread. -1 si pool ou
	## module absent.
	if pool == null:
		return -1
	var fa: FileAccess = FileAccess.open(chemin_a, FileAccess.READ)
	if fa == null:
		return -1
	var texte_a: String = fa.get_as_text()
	fa.close()
	var fb: FileAccess = FileAccess.open(chemin_b, FileAccess.READ)
	if fb == null:
		return -1
	var texte_b: String = fb.get_as_text()
	fb.close()
	var cache: LazyCache = LazyCache.new()
	var moteur: GDScript = cache.load_res("res://addons/mandelkrafter/ai/tools/diff_engine.gd") as GDScript
	if moteur == null:
		return -1
	return run(tag, Callable(self, "_calc_diff").bind(moteur, texte_a, texte_b))

func _calc_diff(moteur: GDScript, texte_a: String, texte_b: String) -> Dictionary:
	var m: RefCounted = moteur.new()
	var res: Dictionary = m.call("stats", texte_a, texte_b)
	return res

func stats() -> String:
	return str(_soumissions) + " soumission(s) au pool, " + str(_syncronnes) + " repli(s) synchrone(s), " + str(_results.size()) + " resultat(s) en attente"
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/heavy_runner.gd" $HeavyRunner

# ---------------------------------------------------------------------------
# 2. lazy_cache.gd : cache de chargement (class_name LazyCache)
# ---------------------------------------------------------------------------
$LazyCache = @'
class_name LazyCache
extends RefCounted
## LazyCache : un seul load() par chemin et par instance ; garde
## ResourceLoader.exists (absent = null, sans memoriser l echec) ; plafond
## 64 entrees avec purge des plus anciennes.

const PLAFOND: int = 64

var _cache: Dictionary = {}
var _ordre: Array = []
var _hits: int = 0
var _loads: int = 0

func load_res(chemin: String) -> Resource:
	if _cache.has(chemin):
		_hits += 1
		return _cache[chemin] as Resource
	if not ResourceLoader.exists(chemin):
		return null
	var res: Resource = load(chemin)
	if res == null:
		return null
	_loads += 1
	_cache[chemin] = res
	_ordre.append(chemin)
	while _ordre.size() > PLAFOND:
		var vieux: String = str(_ordre.pop_at(0))
		_cache.erase(vieux)
	return res

func count() -> int:
	return _cache.size()

func clear() -> void:
	_cache.clear()
	_ordre.clear()

func stats() -> String:
	return str(_cache.size()) + " ressource(s) en cache, " + str(_hits) + " reutilisation(s), " + str(_loads) + " chargement(s)"
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/lazy_cache.gd" $LazyCache

# ---------------------------------------------------------------------------
# 3. object_pool.gd : pool d objets reutilisables (class_name ObjectPool)
# ---------------------------------------------------------------------------
$ObjectPool = @'
class_name ObjectPool
extends RefCounted
## ObjectPool : pool d objets reutilisables - factory + reset injectables
## (Callable), acquire/release, plafond d inactives clampi 1-64, compteurs
## created/reused. les objets sont des Variant (RefCounted, Dictionary...) :
## aucun noeud de l arbre de scene.

var plafond_inactives: int = 32
var factory: Callable = Callable()
var reset_fn: Callable = Callable()
var _inactives: Array = []
var created: int = 0
var reused: int = 0

func acquire() -> Variant:
	if _inactives.size() > 0:
		reused += 1
		return _inactives.pop_at(0)
	created += 1
	if factory.is_valid():
		return factory.call()
	return null

func release(obj: Variant) -> void:
	if obj == null:
		return
	if reset_fn.is_valid():
		reset_fn.call(obj)
	var plafond: int = clampi(plafond_inactives, 1, 64)
	while _inactives.size() >= plafond:
		_inactives.pop_at(0)
	_inactives.append(obj)

func inactives() -> int:
	return _inactives.size()

func stats() -> String:
	return str(created) + " objet(s) cree(s), " + str(reused) + " reutilise(s), " + str(_inactives.size()) + " inactif(s)"
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/object_pool.gd" $ObjectPool

# ---------------------------------------------------------------------------
# 4. tests/heavy_runner_test.gd : 10 tests headless (dossier isole nettoye).
# ---------------------------------------------------------------------------
$HeavyRunnerTest = @'
extends RefCounted
## tests de HeavyRunner, LazyCache et ObjectPool : singleton partage,
## repli synchrone, delegation au pool et resultats, pool absent, plafond
## de resultats, stats, diff_job, cache de chargement, pool d objets.
## aucun reseau.

class AgentThreadPool:
	extends RefCounted

	var completed: Array = []
	var _jobs: Array = []
	var _ids: int = 0
	var _lock: Mutex = Mutex.new()

	func submit(callable: Callable, tag: String) -> int:
		_lock.lock()
		_ids += 1
		var identifiant: int = _ids
		_lock.unlock()
		var t: Thread = Thread.new()
		t.start(_travaille.bind({"id": identifiant, "tag": tag, "callable": callable}))
		_jobs.append(t)
		return identifiant

	func _travaille(donnees: Dictionary) -> void:
		var sortie: Variant = (donnees["callable"] as Callable).call()
		_lock.lock()
		completed.append({"id": donnees["id"], "tag": donnees["tag"], "result": sortie})
		_lock.unlock()

	func poll() -> int:
		_lock.lock()
		var n: int = completed.size()
		_lock.unlock()
		return n

	func clear_completed() -> void:
		_lock.lock()
		completed.clear()
		_lock.unlock()
		_join_finis()

	func has_pending() -> bool:
		return not _jobs.is_empty()

	func wait_all(timeout_ms: int = 10000) -> void:
		var limite: int = Time.get_ticks_msec() + timeout_ms
		while Time.get_ticks_msec() < limite:
			_join_finis()
			if _jobs.is_empty():
				break
			OS.delay_msec(10)
		_join_finis()

	func _join_finis() -> void:
		var restants: Array = []
		for t in _jobs:
			var th: Thread = t as Thread
			if th.is_alive():
				restants.append(th)
			else:
				th.wait_to_finish()
		_jobs = restants

const TMP_DIR: String = "user://mk_heavykit_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)
	DirAccess.make_dir_recursive_absolute(TMP_DIR)

func _ecrire(chemin: String, contenu: String) -> void:
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _addition(a: int, b: int) -> int:
	return a + b

func _factory_dict() -> Dictionary:
	return {"v": 1}

func _reset_dict(o: Dictionary) -> void:
	o["v"] = 0

func test_singleton_partage() -> String:
	var s1: HeavyRunner = HeavyRunner.shared()
	var s2: HeavyRunner = HeavyRunner.shared()
	if s1 != s2:
		return "shared() devrait renvoyer la meme instance"
	return ""

func test_repli_synchrone() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var r: Variant = hr.run_now(Callable(self, "_addition").bind(20, 22))
	if int(r) != 42:
		return "run_now devrait calculer immediatement"
	if not str(hr.stats()).contains("1 repli"):
		return "les stats devraient compter le repli synchrone"
	return ""

func test_delegation_pool() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	var job: int = hr.run("test_add", Callable(self, "_addition").bind(1, 2))
	if job <= 0:
		return "la soumission devrait renvoyer un identifiant positif"
	pool.wait_all(8000)
	hr.poll()
	var res: Array = hr.results()
	if res.size() != 1:
		return "un resultat attendu"
	var e: Dictionary = res[0] as Dictionary
	if int(e.get("result", 0)) != 3:
		return "le resultat devrait valoir 3"
	var pris: Array = hr.take_results()
	if pris.size() != 1 or hr.results().size() != 0:
		return "take_results devrait vider les resultats"
	return ""

func test_pool_absent() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var job: int = hr.run("test_sans_pool", Callable(self, "_addition").bind(1, 1))
	if job != -1:
		return "sans pool, run devrait renvoyer -1"
	if hr.poll() != 0:
		return "sans pool, poll devrait renvoyer 0"
	if hr.has_pending():
		return "sans pool, aucun travail ne devrait etre en attente"
	return ""

func test_plafond_resultats() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	for i: int in range(70):
		hr.run("plafond", Callable(self, "_addition").bind(i, 0))
	pool.wait_all(20000)
	hr.poll()
	if hr.results().size() != 64:
		return "le plafond de 64 resultats devrait tenir"
	var e: Dictionary = hr.results()[0] as Dictionary
	if int(e.get("result", -1)) != 6:
		return "les plus anciens resultats devraient partir d abord (6 attendu)"
	return ""

func test_stats() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	hr.run("stats", Callable(self, "_addition").bind(1, 1))
	pool.wait_all(8000)
	hr.poll()
	var txt: String = str(hr.stats())
	if not txt.contains("1 soumission"):
		return "les stats devraient compter les soumissions"
	if not txt.contains("1 resultat"):
		return "les stats devraient compter les resultats"
	return ""

func test_diff_job() -> String:
	_wipe()
	var chemin_moteur: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	if not ResourceLoader.exists(chemin_moteur):
		return ""
	_ecrire(TMP_DIR + "/a.txt", "ligne un\nligne deux\n")
	_ecrire(TMP_DIR + "/b.txt", "ligne un\nligne trois\n")
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	var job: int = hr.diff_job(TMP_DIR + "/a.txt", TMP_DIR + "/b.txt", "test_diff")
	if job <= 0:
		return "diff_job devrait soumettre un travail"
	pool.wait_all(8000)
	hr.poll()
	var res: Array = hr.results()
	if res.size() != 1:
		return "un resultat de diff attendu"
	var e: Dictionary = res[0] as Dictionary
	var d: Dictionary = e.get("result", {}) as Dictionary
	if int(d.get("ajouts", -1)) != 1 or int(d.get("suppressions", -1)) != 1:
		return "le diff devrait compter 1 ajout et 1 suppression"
	_wipe()
	return ""

func test_lazy_cache() -> String:
	var c: LazyCache = LazyCache.new()
	var chemin: String = "res://addons/mandelkrafter/ai/tools/heavy_runner.gd"
	var r1: Resource = c.load_res(chemin)
	if r1 == null:
		return "le script devrait se charger"
	var r2: Resource = c.load_res(chemin)
	if r2 != r1:
		return "le cache devrait renvoyer la MEME ressource"
	if not str(c.stats()).contains("1 reutilisation"):
		return "les stats devraient compter la reutilisation"
	if c.load_res("res://inexistant.gd") != null:
		return "un chemin absent devrait renvoyer null"
	if c.count() != 1:
		return "un echec de chargement ne devrait pas etre memorise"
	return ""

func test_object_pool() -> String:
	var p: ObjectPool = ObjectPool.new()
	p.factory = Callable(self, "_factory_dict")
	var o1: Variant = p.acquire()
	if o1 == null:
		return "la factory devrait produire un objet"
	if int(p.created) != 1 or int(p.reused) != 0:
		return "le premier acquire devrait creer"
	p.release(o1)
	var o2: Variant = p.acquire()
	if int(p.reused) != 1:
		return "le second acquire devrait reutiliser l objet libere"
	if int(p.inactives()) != 0:
		return "l objet reutilise devrait sortir des inactifs"
	return ""

func test_object_pool_reset_et_plafond() -> String:
	_wipe()
	var p: ObjectPool = ObjectPool.new()
	p.plafond_inactives = 2
	p.factory = Callable(self, "_factory_dict")
	p.reset_fn = Callable(self, "_reset_dict")
	var a: Variant = p.acquire()
	var b: Variant = p.acquire()
	var c: Variant = p.acquire()
	p.release(a)
	p.release(b)
	p.release(c)
	if int(p.inactives()) != 2:
		return "le plafond d inactives devrait tenir a 2"
	var d: Dictionary = p.acquire() as Dictionary
	if int(d.get("v", -1)) != 0:
		return "le reset devrait remettre l objet a zero a la liberation"
	_wipe()
	return ""
'@
Write-FileUtf8 "tests/heavy_runner_test.gd" $HeavyRunnerTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($PerfGuard, $PerfGuardTest, $BenchmarkSuite, $BenchmarkSuiteTest, $ShaderWarm, $ShaderWarmTest, $HeavyRunner, $HeavyRunnerTest, $LazyCache, $ObjectPool)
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
Write-Host "[PERF] modules garde-fou + banc + shaders v6.38 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[PERF] branchements : TOOLs bench_run et bench_report (servers v6.22), commandes /perf et /bench (ui), PerfGuard modes eco / equilibre / performance / auto." -ForegroundColor Green
