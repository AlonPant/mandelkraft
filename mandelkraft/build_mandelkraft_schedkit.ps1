#  v6.44 : todokit absorbe (taches).
#  v6.43 : cronkit absorbe (planification cron).
#  v6.39 : fusion accordee par Jules : timetrackkit -> schedkit (TimeTracker + ses
#  8 tests rejoignent la planification, meme domaine temps et taches) ; sections
#  renumerotees 1 a 8, verification etendue aux 6 scripts.
# ============================================================================
#  build_mandelkraft_schedkit.ps1 - MONOLITHE ORDONNANCEUR DE TACHES v6.19
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/scheduler.gd : Scheduler (class_name, RefCounted) :
#     * ordonnanceur de taches de l IDE : file de taches nommees avec
#       priorite (basse / normale / haute, les hautes passent devant) et
#       budget de temps conseille (bornes 100 - 60000 ms) ;
#     * dispatch par poll() sur le fil principal : au plus 2 taches actives
#       a la fois (contrainte 8 Go de RAM), deleguees au pool de threads
#       partage (HeavyRunner du monolithe heavykit) ou executees en repli
#       synchrone explicite (force_sync, usage test ou pool absent) ;
#     * JAMAIS de load dans un thread : le callable est construit par
#       l appelant AVANT la soumission (regle permanente du projet) ;
#     * resultats horodates (duree reelle, budget depasse ou non),
#       plafond 64 taches (file + actives) et 64 resultats (rotation),
#       tag unique, annulation des taches encore en file.
#   - tests/scheduler_test.gd : 8 tests headless (soumission synchrone,
#     tag vide, callable invalide, priorite inconnue, budget borne,
#     ordre de file par priorite via faux pool, annulation, depassement
#     de budget).
#  v6.34 : fusion du monolithe taskboard (accord de Jules) : meme domaine
#  planification (Scheduler ordonnance les taches, TaskBoard porte le plan
#  de taches de la mission). Contenu du module et des tests conserve a
#  l identique ; chemin de task_board.gd inchange : TOOLs plan_set,
#  plan_list et plan_done, commande /plan inchanges. L ancien
#  build_mandelkraft_taskboard.ps1 doit etre SUPPRIME du dossier generateur.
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

Write-Host "[SCHEDKIT] installation du module planification + temps v6.39..." -ForegroundColor Cyan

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
# 1. scheduler.gd : ordonnanceur de taches (class_name Scheduler)
# ---------------------------------------------------------------------------
$Scheduler = @'
class_name Scheduler
extends RefCounted

## ordonnanceur de taches de l IDE : file de taches nommees avec priorite
## (basse / normale / haute) et budget de temps conseille. dispatch par
## poll() sur le fil principal : au plus MAX_ACTIFS taches deleguees au
## pool de threads partage (HeavyRunner du monolithe heavykit) ou executees
## en repli synchrone explicite (force_sync, usage test ou pool absent).
## JAMAIS de load dans un thread : le callable est construit par l appelant
## AVANT la soumission. resultats horodates (duree reelle, budget depasse
## ou non). plafond 64 taches, tag unique, annulation en file.
## typage strict, ascii.

const MAX_TACHES: int = 64
const MAX_DONE: int = 64
const MAX_ACTIFS: int = 2
const BUDGET_MIN: int = 100
const BUDGET_MAX: int = 60000
const PRIORITES: Array = ["basse", "normale", "haute"]
const PRIO_RANG: Dictionary = {"basse": 0, "normale": 1, "haute": 2}

## force_sync : vrai = jamais de pool (repli synchrone force, usage test).
var force_sync: bool = false
## pool injectable (test) : sinon HeavyRunner partage si present.
var pool: Object = null
var _queue: Array = []
var _pending: Dictionary = {}
var _done: Array = []
var _depasses: int = 0

func submit(tag: String, callable: Callable, priorite: String = "normale", budget_ms: int = 5000) -> Dictionary:
	## met une tache en file (triee par priorite, ordre d arrivee conserve
	## a priorite egale). rend {ok, budget} ou {ok: false, error}.
	var out: Dictionary = {"ok": false, "error": "", "budget": 0}
	var t: String = tag.strip_edges()
	if t == "":
		out["error"] = "tag manquant"
		return out
	if not callable.is_valid():
		out["error"] = "callable invalide"
		return out
	if not PRIORITES.has(priorite):
		out["error"] = "priorite inconnue : " + priorite
		return out
	if _queue.size() + _pending.size() >= MAX_TACHES:
		out["error"] = "file pleine (64 taches)"
		return out
	var budget: int = clampi(budget_ms, BUDGET_MIN, BUDGET_MAX)
	var rang: int = int(PRIO_RANG.get(priorite, 1))
	var pos: int = _queue.size()
	var i: int = 0
	while i < _queue.size():
		var e: Dictionary = _queue[i]
		if int(PRIO_RANG.get(String(e.get("prio", "normale")), 1)) < rang:
			pos = i
			break
		i += 1
	_queue.insert(pos, {"tag": t, "callable": callable, "prio": priorite, "budget": budget})
	out["ok"] = true
	out["budget"] = budget
	return out

func poll() -> int:
	## fil principal uniquement : recolte les resultats du pool termines,
	## puis dispatche la file (au plus MAX_ACTIFS taches actives).
	_recolte()
	while _pending.size() < MAX_ACTIFS and _queue.size() > 0:
		var e: Dictionary = _queue.pop_at(0)
		_lance(e)
	return _done.size()

func cancel(tag: String) -> bool:
	## annule une tache encore en file (faux si deja lancee ou inconnue).
	var i: int = 0
	while i < _queue.size():
		var e: Dictionary = _queue[i]
		if String(e.get("tag", "")) == tag:
			_queue.remove_at(i)
			return true
		i += 1
	return false

func queue_tags() -> PackedStringArray:
	## tags de la file, dans l ordre de dispatch prevu.
	var out: PackedStringArray = PackedStringArray()
	for e in _queue:
		out.append(String((e as Dictionary).get("tag", "")))
	return out

func queue_count() -> int:
	return _queue.size()

func pending_count() -> int:
	return _pending.size()

func done_count() -> int:
	return _done.size()

func depassements() -> int:
	return _depasses

func take_results() -> Array:
	## rend les resultats prets et vide la file.
	var out: Array = _done
	var vide: Array = []
	_done = vide
	return out

func stats() -> Dictionary:
	return {"file": _queue.size(), "actives": _pending.size(), "resultats": _done.size(), "depassements": _depasses}

func _resolve_pool() -> Object:
	if pool != null:
		return pool
	var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
	if ResourceLoader.exists(hr_path):
		return load(hr_path).call("shared")
	return null

func _recolte() -> void:
	var p: Object = _resolve_pool()
	if force_sync or p == null:
		return
	p.call("poll")
	var results: Dictionary = p.call("results")
	for cle in results.keys():
		var tag: String = String(cle)
		if not tag.begins_with("sched_"):
			continue
		tag = tag.trim_prefix("sched_")
		if not _pending.has(tag):
			continue
		var e: Dictionary = _pending[tag]
		_pending.erase(tag)
		_ajoute_resultat(tag, results[cle], int(e.get("budget", BUDGET_MIN)), Time.get_ticks_msec() - int(e.get("debut", 0)))

func _lance(e: Dictionary) -> void:
	var tag: String = String(e.get("tag", ""))
	var callable: Callable = e.get("callable", Callable())
	var budget: int = int(e.get("budget", BUDGET_MIN))
	var p: Object = _resolve_pool()
	if not force_sync and p != null:
		var job: int = int(p.call("run", "sched_" + tag, callable))
		if job >= 0:
			_pending[tag] = {"job": job, "budget": budget, "debut": Time.get_ticks_msec()}
			return
	# repli synchrone explicite : pool absent, plein ou force_sync.
	var debut: int = Time.get_ticks_msec()
	var res: Variant = callable.call()
	_ajoute_resultat(tag, res, budget, Time.get_ticks_msec() - debut)

func _ajoute_resultat(tag: String, res: Variant, budget: int, duree: int) -> void:
	var depasse: bool = duree > budget
	if depasse:
		_depasses += 1
	if typeof(res) == TYPE_DICTIONARY and (res as Dictionary).has("error"):
		_done.append({"tag": tag, "ok": false, "error": String((res as Dictionary).get("error", "")), "duree_ms": duree, "budget_depasse": depasse})
	else:
		_done.append({"tag": tag, "ok": true, "resultat": res, "duree_ms": duree, "budget_depasse": depasse})
	while _done.size() > MAX_DONE:
		_done.remove_at(0)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/scheduler.gd" $Scheduler

# ---------------------------------------------------------------------------
# 2. tests/scheduler_test.gd : 8 tests headless (faux pool, aucun reseau).
# ---------------------------------------------------------------------------
$SchedulerTest = @'
extends RefCounted
## tests du Scheduler : soumission synchrone, gardes, budget borne, ordre
## de file par priorite (faux pool), annulation, depassement de budget.

class FauxPool extends RefCounted:
	## faux pool de threads : accepte les travaux sans les executer.
	var ids: int = 0

	func run(tag: String, callable: Callable) -> int:
		ids += 1
		return ids

	func poll() -> void:
		pass

	func results() -> Dictionary:
		return {}

func _job_const() -> int:
	return 42

func _job_lent() -> int:
	var debut: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - debut < 150:
		pass
	return 1

func test_submit_sync() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("force_sync", true)
	var r: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"))
	if not bool(r.get("ok", false)):
		return "soumission attendue ok : " + String(r.get("error", ""))
	s.call("poll")
	var res: Array = s.call("take_results")
	if res.size() != 1:
		return "un resultat attendu, obtenu : " + str(res.size())
	var d: Dictionary = res[0]
	if int(d.get("resultat", 0)) != 42:
		return "resultat attendu 42"
	if bool(d.get("budget_depasse", true)):
		return "le budget ne devrait pas etre depasse"
	return ""

func test_tag_vide() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "  ", Callable(self, "_job_const"))
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	if String(r.get("error", "")) == "":
		return "l erreur devrait etre explicite"
	return ""

func test_callable_invalide() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "t1", Callable(self, "methode_absente_xyz"))
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	return ""

func test_priorite_inconnue() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"), "urgente")
	if bool(r.get("ok", true)):
		return "une priorite inconnue devrait etre refusee"
	return ""

func test_budget_clamp() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r1: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"), "normale", 999999)
	if int(r1.get("budget", 0)) != 60000:
		return "le budget devrait etre borne a 60000"
	var r2: Dictionary = s.call("submit", "t2", Callable(self, "_job_const"), "normale", 1)
	if int(r2.get("budget", 0)) != 100:
		return "le budget devrait etre borne a 100"
	return ""

func test_ordre_file() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("pool", FauxPool.new())
	var r1: Dictionary = s.call("submit", "a_basse", Callable(self, "_job_const"), "basse")
	var r2: Dictionary = s.call("submit", "b_haute", Callable(self, "_job_const"), "haute")
	var r3: Dictionary = s.call("submit", "c_normale", Callable(self, "_job_const"), "normale")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)) or not bool(r3.get("ok", false)):
		return "les trois soumissions devraient etre acceptees"
	var tags: PackedStringArray = s.call("queue_tags")
	if tags.size() != 3:
		return "trois taches attendues en file, obtenu : " + str(tags.size())
	if String(tags[0]) != "b_haute" or String(tags[1]) != "c_normale" or String(tags[2]) != "a_basse":
		return "ordre attendu haute, normale, basse : " + " ".join(tags)
	s.call("poll")
	if int(s.call("pending_count")) != 2:
		return "deux taches actives attendues, obtenu : " + str(int(s.call("pending_count")))
	if int(s.call("queue_count")) != 1:
		return "une tache devrait rester en file"
	return ""

func test_cancel() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("pool", FauxPool.new())
	s.call("submit", "t1", Callable(self, "_job_const"))
	s.call("submit", "t2", Callable(self, "_job_const"))
	if not bool(s.call("cancel", "t1")):
		return "l annulation en file devrait reussir"
	if bool(s.call("cancel", "inconnu_xyz")):
		return "l annulation d un tag inconnu devrait echouer"
	if int(s.call("queue_count")) != 1:
		return "une tache devrait rester en file apres annulation"
	return ""

func test_depassement() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("force_sync", true)
	s.call("submit", "lent", Callable(self, "_job_lent"), "normale", 100)
	s.call("poll")
	var res: Array = s.call("take_results")
	if res.size() != 1:
		return "un resultat attendu"
	var d: Dictionary = res[0]
	if not bool(d.get("budget_depasse", false)):
		return "le budget devrait etre signale depasse"
	if int(s.call("depassements")) != 1:
		return "un depassement attendu au compteur"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/scheduler_test.gd" $SchedulerTest

# ---------------------------------------------------------------------------
# 3. task_board.gd : plan de taches (class_name TaskBoard)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. pur refcounted : utilisable depuis un thread du pool.
# ---------------------------------------------------------------------------
$TaskBoard = @'
class_name TaskBoard
extends RefCounted
## TaskBoard : plan de taches persistant, artefact de confiance partage
## entre l agent et l interface.
##  - fichier user://ia/plan.json : {"objectif": "...", "date": "...",
##    "taches": [{"texte": "...", "fait": false}, ...]} ;
##  - set_plan(objectif, taches) : remplace le plan courant (decomposition
##    deposee par l architecte) ; add_task, set_done, remove_done ;
##  - summary() : "objectif - x/y tache(s)" pour la barre d etat ;
##  - un fichier absent ou corrompu retombe sur un plan vide (aucun
##    blocage du developpement).
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var board_path: String = "user://ia/plan.json"

func _load_board() -> Dictionary:
	var out: Dictionary = {"objectif": "", "date": "", "taches": []}
	if not FileAccess.file_exists(board_path):
		return out
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(board_path)) != OK:
		return out
	var parsed: Variant = parser.data
	if parsed is Dictionary:
		var obj: Variant = parsed.get("objectif", "")
		if obj is String:
			out["objectif"] = String(obj)
		var tches: Variant = parsed.get("taches", [])
		if tches is Array:
			var clean: Array = []
			for t in tches:
				if t is Dictionary and t.has("texte"):
					clean.append({"texte": String(t["texte"]), "fait": bool(t.get("fait", false))})
			out["taches"] = clean
	return out

func _save_board(board: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(board_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture du plan impossible : " + board_path
		return out
	wf.store_string(JSON.stringify(board))
	wf.close()
	out["ok"] = true
	return out

func set_plan(objectif: String, taches: Array) -> Dictionary:
	var clean: Array = []
	for t in taches:
		var txt: String = String(t).strip_edges()
		if txt != "":
			clean.append({"texte": txt, "fait": false})
	var board: Dictionary = {"objectif": objectif.strip_edges(), "date": Time.get_datetime_string_from_system(), "taches": clean}
	var res: Dictionary = _save_board(board)
	res["taches"] = clean.size()
	return res

func add_task(texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "total": 0}
	var txt: String = texte.strip_edges()
	if txt == "":
		out["error"] = "texte de tache vide"
		return out
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	tches.append({"texte": txt, "fait": false})
	board["taches"] = tches
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	out["total"] = tches.size()
	return out

func set_done(index: int, fait: bool) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	if index < 1 or index > tches.size():
		out["error"] = "index hors limites (1-" + str(tches.size()) + ")"
		return out
	var entry: Dictionary = tches[index - 1]
	entry["fait"] = fait
	tches[index - 1] = entry
	board["taches"] = tches
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	return out

func remove_done() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "retirees": 0}
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	var kept: Array = []
	var retired: int = 0
	for t in tches:
		var td: Dictionary = t
		if bool(td.get("fait", false)):
			retired += 1
		else:
			kept.append(td)
	board["taches"] = kept
	var res: Dictionary = _save_board(board)
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	out["retirees"] = retired
	return out

func list_tasks() -> Dictionary:
	var board: Dictionary = _load_board()
	var out: Dictionary = {"ok": true, "error": "", "objectif": String(board["objectif"]), "taches": board["taches"]}
	return out

func summary() -> String:
	var board: Dictionary = _load_board()
	var tches: Array = board["taches"]
	var done: int = 0
	for t in tches:
		if bool(t.get("fait", false) if t is Dictionary else false):
			done += 1
	var obj: String = String(board["objectif"])
	if obj == "":
		obj = "(aucun objectif)"
	return obj + " - " + str(done) + "/" + str(tches.size()) + " tache(s)"
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/task_board.gd" $TaskBoard

# ---------------------------------------------------------------------------
# 4. tests/task_board_test.gd : 4 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau, aucun autoload).
# ---------------------------------------------------------------------------
$TaskBoardTest = @'
extends RefCounted
## tests de TaskBoard : aller-retour disque, coche/decoche, ajout,
## resume. aucun reseau, aucun autoload.

const TMP_BOARD: String = "user://tmp_task_board_test.json"

func _fresh() -> RefCounted:
	var tb: RefCounted = load("res://addons/mandelkrafter/ai/core/task_board.gd").new()
	tb.set("board_path", TMP_BOARD)
	return tb

func _clean() -> void:
	DirAccess.remove_absolute(TMP_BOARD)

func test_set_et_liste() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	var r: Dictionary = tb.call("set_plan", "construire l editeur", ["creer l onglet", "brancher les signaux", "ecrire les tests"])
	if not bool(r.get("ok", false)):
		_clean()
		return "set_plan attendu ok : " + String(r.get("error", ""))
	var tb2: RefCounted = _fresh()
	var l: Dictionary = tb2.call("list_tasks")
	_clean()
	if String(l.get("objectif", "")) != "construire l editeur":
		return "objectif attendu apres relecture"
	var tches: Array = l.get("taches", [])
	if tches.size() != 3:
		return "3 taches attendues, obtenu : " + str(tches.size())
	if bool(tches[0].get("fait", true)):
		return "les taches nouvelles devraient etre non faites"
	return ""

func test_coche_et_decoche() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	tb.call("set_plan", "objectif", ["a", "b"])
	var d: Dictionary = tb.call("set_done", 2, true)
	if not bool(d.get("ok", false)):
		_clean()
		return "set_done attendu ok : " + String(d.get("error", ""))
	var bad: Dictionary = tb.call("set_done", 9, true)
	if bool(bad.get("ok", false)):
		_clean()
		return "un index hors limites devrait etre refuse"
	var l: Dictionary = tb.call("list_tasks")
	var tches: Array = l.get("taches", [])
	_clean()
	if not bool(tches[1].get("fait", false)):
		return "la tache 2 devrait etre cochee"
	return ""

func test_ajout_et_purge() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	tb.call("set_plan", "objectif", ["a"])
	tb.call("add_task", "b")
	tb.call("set_done", 1, true)
	var p: Dictionary = tb.call("remove_done")
	if int(p.get("retirees", 0)) != 1:
		_clean()
		return "1 tache terminee devrait etre retiree"
	var l: Dictionary = tb.call("list_tasks")
	var tches: Array = l.get("taches", [])
	_clean()
	if tches.size() != 1 or String(tches[0].get("texte", "")) != "b":
		return "seule la tache b devrait rester"
	return ""

func test_resume() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	var vide: String = tb.call("summary")
	if not vide.contains("(aucun objectif)"):
		_clean()
		return "un plan vide devrait afficher aucun objectif : " + vide
	tb.call("set_plan", "mission test", ["a", "b", "c"])
	tb.call("set_done", 1, true)
	var s: String = tb.call("summary")
	_clean()
	if not s.contains("mission test") or not s.contains("1/3"):
		return "resume attendu mission test - 1/3, obtenu : " + s
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/task_board_test.gd" $TaskBoardTest

# 5. time_tracker.gd : suivi du temps par tache (class_name TimeTracker)
# ---------------------------------------------------------------------------
$TimeTracker = @'
class_name TimeTracker
extends RefCounted
## TimeTracker : temps passe par tache. start ouvre une session (une seule
## active : redemarrer stoppe la precedente), stop la clot avec la duree.
## les sessions sont plafonnees a MAX_SESSIONS (rotation). horloge
## injectable (Callable unix time) pour des tests deterministes.
## persistance atomique (tmp puis rename) user://ia/timetrack.json ;
## fichier absent ou corrompu = etat vide. typage strict, ascii, tabs.

const MAX_SESSIONS: int = 256
const MAX_TACHE: int = 64
const CHEMIN: String = "user://ia/timetrack.json"

var chemin_fichier: String = CHEMIN
var horloge: Callable = Callable()
var active: Dictionary = {}
var sessions: Array = []
var last_report: Dictionary = {}

func _maintenant() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

func _read_json() -> Dictionary:
	if not FileAccess.file_exists(chemin_fichier):
		return {}
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return {}
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data

func _write_json(data: Dictionary) -> bool:
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		last_report = {"ok": false, "error": "ecriture impossible : " + tmp}
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
	if err != OK:
		last_report = {"ok": false, "error": "rename impossible : " + str(err)}
		return false
	last_report = {"ok": true, "error": ""}
	return true

func load_store() -> void:
	var data: Dictionary = _read_json()
	var brut: Variant = data.get("sessions", [])
	if typeof(brut) != TYPE_ARRAY:
		sessions = []
		active = {}
		return
	var propres: Array = []
	for s: Variant in brut:
		if typeof(s) == TYPE_DICTIONARY and (s as Dictionary).has("tache") and (s as Dictionary).has("debut") and (s as Dictionary).has("fin"):
			propres.append(s)
	sessions = propres.slice(0, MAX_SESSIONS)
	active = {}

func save_store() -> bool:
	return _write_json({"sessions": sessions, "active": active})

func start(tache: String) -> bool:
	if tache.strip_edges() == "" or tache.length() > MAX_TACHE:
		last_report = {"ok": false, "error": "tache vide ou trop longue (max 64)"}
		return false
	if not active.is_empty():
		stop()
	active = {"tache": tache, "debut": _maintenant()}
	return true

func stop() -> Dictionary:
	if active.is_empty():
		last_report = {"ok": false, "error": "aucune session active"}
		return {}
	var fin: int = _maintenant()
	var session: Dictionary = {"tache": String(active.get("tache", "")), "debut": int(active.get("debut", 0)), "fin": fin}
	sessions.push_front(session)
	while sessions.size() > MAX_SESSIONS:
		sessions.pop_back()
	active = {}
	return session

func total(tache: String) -> int:
	var somme: int = 0
	for s: Variant in sessions:
		var sess: Dictionary = s
		if String(sess.get("tache", "")) == tache:
			somme += int(sess.get("fin", 0)) - int(sess.get("debut", 0))
	return somme

func tasks() -> Array:
	var noms: Array = []
	for s: Variant in sessions:
		var nom: String = String((s as Dictionary).get("tache", ""))
		if not noms.has(nom):
			noms.append(nom)
	noms.sort()
	return noms

func list_sessions() -> Array:
	return sessions.duplicate()

func clear() -> void:
	sessions.clear()
	active = {}

func count() -> int:
	return sessions.size()

func report() -> String:
	var noms: Array = tasks()
	if noms.is_empty():
		return "temps : (aucune session)"
	var lignes: Array = []
	for n: Variant in noms:
		lignes.append(String(n) + " : " + str(int(total(String(n)))) + " s")
	return "temps (" + str(sessions.size()) + " sessions) :\n" + "\n".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/time_tracker.gd" $TimeTracker


# ---------------------------------------------------------------------------
# 6. tests/time_tracker_test.gd : 8 tests headless (fichier temporaire
#    user:// nettoye, horloge injectee, aucun reseau).
# ---------------------------------------------------------------------------
$TimeTrackerTest = @'
extends RefCounted
## tests de TimeTracker : start/stop, total par tache, rotation, taches
## triees, tache vide refusee, redemarrage implicite, persistance,
## fichier corrompu. horloge injectee pour des durees deterministes.

const TMP: String = "user://mk_timetrackkit_test/timetrack.json"

var heure: int = 1000

func _horloge() -> int:
	heure += 10
	return heure

func _fresh() -> RefCounted:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_timetrackkit_test")
	heure = 1000
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/time_tracker.gd")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	r.set("horloge", Callable(self, "_horloge"))
	return r

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")

func test_start_stop() -> String:
	var t: RefCounted = _fresh()
	if not bool(t.call("start", "code")):
		return "start devrait reussir"
	var s: Dictionary = t.call("stop")
	if s.is_empty() or int(s.get("fin", 0)) - int(s.get("debut", 0)) != 10:
		return "la session devrait durer 10 s (horloge injectee) : " + str(s)
	_clean()
	return ""

func test_stop_sans_start() -> String:
	var t: RefCounted = _fresh()
	if not t.call("stop").is_empty():
		return "stop sans start devrait rendre une session vide"
	_clean()
	return ""

func test_total_par_tache() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "code")
	t.call("stop")
	t.call("start", "code")
	t.call("stop")
	t.call("start", "tests")
	t.call("stop")
	if int(t.call("total", "code")) != 20:
		return "le total de code devrait valoir 20 s : " + str(t.call("total", "code"))
	if int(t.call("total", "tests")) != 10:
		return "le total de tests devrait valoir 10 s"
	_clean()
	return ""

func test_taches_triees() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "zeta")
	t.call("stop")
	t.call("start", "alpha")
	t.call("stop")
	var noms: Array = t.call("tasks")
	if noms.size() != 2 or String(noms[0]) != "alpha":
		return "les taches devraient etre triees : " + str(noms)
	_clean()
	return ""

func test_tache_invalide() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("start", "  ")):
		return "une tache vide devrait etre refusee"
	if bool(t.call("start", "x".repeat(65))):
		return "une tache de plus de 64 caracteres devrait etre refusee"
	_clean()
	return ""

func test_redemarrage_implicite() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "a")
	t.call("start", "b")
	if int(t.call("count")) != 1:
		return "redemarrer devrait clore la session precedente"
	if not t.call("active").is_empty():
		return "la session active devrait etre b"
	_clean()
	return ""

func test_persistance() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "code")
	t.call("stop")
	if not bool(t.call("save_store")):
		return "la sauvegarde devrait reussir"
	var t2: RefCounted = _fresh()
	t2.call("load_store")
	if int(t2.call("count")) != 1:
		return "le rechargement devrait retrouver la session"
	if int(t2.call("total", "code")) != 10:
		return "le total recharge devrait valoir 10 s"
	_clean()
	return ""

func test_corrompu_vide() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_timetrackkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("sessions pas du json ]")
	f.close()
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/time_tracker.gd")
	g.reload()
	var t: RefCounted = g.new()
	t.set("chemin_fichier", TMP)
	t.call("load_store")
	if int(t.call("count")) != 0:
		return "un fichier corrompu devrait donner un etat vide"
	_clean()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/time_tracker_test.gd" $TimeTrackerTest



# ============================================================================
#  build_mandelkraft_cronkit.ps1 - MONOLITHE PLANIFICATION v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/cron_tool.gd : CronTool (class_name,
#     RefCounted) : regles de planification type crontab (min heure jour mois
#     jsemaine ; champs *, nombre, liste a,b, plage a-b, pas */n), calcul des
#     prochaines occurrences a partir d une horloge injectable (tests
#     deterministes), validation ; pur calcul, aucun fichier, aucun reseau ;
#   - tests/cron_tool_test.gd : 8 tests headless.
#   - branchements : TOOL cron_next (agentcorekit), commande /cron (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[CRONKIT] installation du module planification v6.40..." -ForegroundColor Cyan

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

$CronTool = @'
class_name CronTool
extends RefCounted

## regles de planification type crontab pour l agent mandelkraft.
## regle a 5 champs : minute (0-59) heure (0-23) jour (1-31) mois (1-12)
## jour de semaine (0-6, 0 = dimanche). champs : * (joker), nombre,
## liste a,b, plage a-b, pas */n. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

const PAS_MAX: int = 527040

func parse_regle(regle: String) -> Dictionary:
	var champs: PackedStringArray = regle.strip_edges().split(" ", false)
	if champs.size() != 5:
		return {"ok": false, "error": "regle : 5 champs attendus (min heure jour mois jsemaine)"}
	var bornes: Array = [[0, 59], [0, 23], [1, 31], [1, 12], [0, 6]]
	var vals: Array = []
	for i: int in range(5):
		var v: Array = _champ(String(champs[i]), int(bornes[i][0]), int(bornes[i][1]))
		if v.is_empty():
			return {"ok": false, "error": "champ " + str(i + 1) + " invalide : " + String(champs[i])}
		vals.append(v)
	return {"ok": true, "error": "", "vals": vals}

func _champ(c: String, mini: int, maxi: int) -> Array:
	var out: Array = []
	if c == "*":
		return out
	var pas: int = 1
	var corps: String = c
	if c.begins_with("*/"):
		corps = c.substr(2)
		pas = int(corps)
		if pas < 1:
			return []
		corps = "*"
	if corps == "*":
		var k: int = mini
		while k <= maxi:
			if (k - mini) % pas == 0:
				out.append(k)
			k += 1
		return out
	for partie: String in corps.split(","):
		var plage: PackedStringArray = partie.split("-")
		if plage.size() == 2:
			var a: int = int(plage[0])
			var b: int = int(plage[1])
			if a < mini or b > maxi or a > b:
				return []
			var j: int = a
			while j <= b:
				out.append(j)
				j += 1
		else:
			var n: int = int(partie)
			if n < mini or n > maxi:
				return []
			out.append(n)
	return out

func prochaines_depuis(regle: String, epoch: int, nb: int) -> Dictionary:
	var p: Dictionary = parse_regle(regle)
	if not bool(p.get("ok", false)):
		return p
	var vals: Array = p.get("vals", [])
	var limite: int = nb if nb <= 64 else 64
	var dates: Array = []
	var curseur: int = (int(epoch / 60.0) + 1) * 60
	var pas: int = 0
	while dates.size() < limite and pas < PAS_MAX:
		var d: Dictionary = Time.get_datetime_dict_from_unix_time(curseur)
		if _matche(vals, d):
			dates.append(Time.get_unix_time_from_datetime_dict(d))
		curseur += 60
		pas += 1
	if dates.size() < limite:
		return {"ok": false, "error": "aucune occurrence trouvee dans la fenetre de recherche", "dates": []}
	return {"ok": true, "error": "", "dates": dates}

func _matche(vals: Array, d: Dictionary) -> bool:
	var champs: Array = [int(d.get("minute", 0)), int(d.get("hour", 0)), int(d.get("day", 1)), int(d.get("month", 1)), int(d.get("weekday", 0))]
	for i: int in range(5):
		var v: Array = vals[i]
		if not v.is_empty() and not v.has(champs[i]):
			return false
	return true

func prochaines(regle: String, nb: int) -> Dictionary:
	return prochaines_depuis(regle, int(Time.get_unix_time_from_system()), nb)

func report(r: Dictionary) -> String:
	var dates: Array = r.get("dates", [])
	var morceaux: Array = []
	for e: int in dates:
		var d: Dictionary = Time.get_datetime_dict_from_unix_time(e)
		morceaux.append("%04d-%02d-%02d %02d:%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0)), int(d.get("hour", 0)), int(d.get("minute", 0))])
	return "cron : " + str(morceaux.size()) + " occurrence(s) : " + ", ".join(morceaux)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/cron_tool.gd" $CronTool

$CronToolTest = @'
extends RefCounted

## tests headless du module cronkit (CronTool), horloge injectee deterministe.
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/cron_tool.gd").new()

func _epoch(jour: int, heure: int, minute: int) -> int:
	return Time.get_unix_time_from_datetime_dict({
		"year": 2026, "month": 6, "day": jour,
		"hour": heure, "minute": minute, "second": 0
	})

func test_parse_simple() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse_regle", "30 2 1 1 *")
	if not bool(r.get("ok", false)):
		return "parse : echec " + String(r.get("error", ""))
	return ""

func test_parse_invalide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse_regle", "99 2 1 1 *")
	if bool(r.get("ok", true)):
		return "parse : minute 99 aurait du etre refusee"
	var r2: Dictionary = t.call("parse_regle", "30 2 1 1")
	if bool(r2.get("ok", true)):
		return "parse : 4 champs auraient du etre refuses"
	return ""

func test_prochaines_joker() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 12 * * *", _epoch(10, 8, 0), 3)
	if not bool(r.get("ok", false)):
		return "joker : echec " + String(r.get("error", ""))
	var dates: Array = r.get("dates", [])
	if dates.size() != 3:
		return "joker : 3 dates attendues"
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("hour", 0)) != 12 or int(d1.get("minute", 0)) != 0:
		return "joker : premiere occurrence inattendue"
	return ""

func test_pas_quotidien() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 */6 * * *", _epoch(10, 7, 30), 2)
	var dates: Array = r.get("dates", [])
	if dates.size() != 2:
		return "pas : 2 dates attendues"
	var ecart: int = int(dates[1]) - int(dates[0])
	if ecart != 6 * 3600:
		return "pas : ecart attendu 21600 s, obtenu " + str(ecart)
	return ""

func test_plage() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 9-11 * * *", _epoch(10, 14, 0), 1)
	var dates: Array = r.get("dates", [])
	if dates.size() != 1:
		return "plage : 1 date attendue"
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("day", 0)) != 11 or int(d1.get("hour", 0)) != 9:
		return "plage : occurrence inattendue"
	return ""

func test_jour_semaine() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 0 * * 1", _epoch(10, 12, 0), 1)
	var dates: Array = r.get("dates", [])
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("weekday", 0)) != 1:
		return "jsemaine : attendu lundi"
	return ""

func test_nb_borne() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "* * * * *", _epoch(10, 0, 0), 500)
	if int(r.get("dates", []).size()) > 64:
		return "borne : nb plafonne a 64"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "5 4 * * *", _epoch(10, 0, 0), 1)
	var rep: String = String(t.call("report", r))
	if not rep.begins_with("cron : 1 occurrence(s) : 2026-06-10 04:05"):
		return "report : inattendu " + rep
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/cron_tool_test.gd" $CronToolTest

# ---------------------------------------------------------------------------
# 1. todo_scanner.gd : detection TODO / FIXME / NOTE / HACK / XXX (class_name TodoScanner)
# ---------------------------------------------------------------------------
$TodoScanner = @'
class_name TodoScanner
extends RefCounted

## Detection des marqueurs de travail en attente dans les sources.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const MARQUES: Array = ["TODO", "FIXME", "NOTE", "HACK", "XXX"]
const PLAFOND_ITEMS: int = 500
const PLAFOND_FICHIERS: int = 2000
const PROFONDEUR_MAX: int = 8
const TRONCATURE: int = 160

var last_report: String = ""

func marques() -> Array:
	return MARQUES.duplicate()

func _marque_dans(ligne: String) -> String:
	var mot: String = ""
	var i: int = 0
	while i < ligne.length():
		var c: String = ligne[i]
		if (c >= "A" and c <= "Z") or (c >= "a" and c <= "z"):
			mot = mot + c
		else:
			if mot != "":
				for m in MARQUES:
					if mot == String(m):
						return mot
			mot = ""
		i += 1
	if mot != "":
		for m2 in MARQUES:
			if mot == String(m2):
				return mot
	return ""

func _est_commentaire_gd(ligne: String) -> bool:
	return ligne.strip_edges().begins_with("#")

func _scan_fichier(chemin: String, marque: String, out: Array, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var numero: int = 0
	while not f.eof_reached():
		var ligne: String = f.get_line()
		numero += 1
		if ligne == "" and f.eof_reached():
			break
		if chemin.ends_with(".gd") and not _est_commentaire_gd(ligne):
			continue
		var trouve: String = _marque_dans(ligne)
		if trouve == "":
			continue
		if marque != "" and trouve.to_lower() != marque.to_lower():
			continue
		total[0] = int(total[0]) + 1
		if out.size() < PLAFOND_ITEMS:
			var texte: String = ligne.strip_edges()
			if texte.length() > TRONCATURE:
				texte = texte.substr(0, TRONCATURE) + "..."
			out.append({"chemin": chemin, "ligne": numero, "marque": trouve, "texte": texte})
	f.close()

func _scan(dossier: String, marque: String, out: Array, total: Array, fichiers: Array, profondeur: int) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS or profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if entree != ".godot" and entree != ".git" and not entree.begins_with("."):
				_scan(chemin, marque, out, total, fichiers, profondeur + 1)
		else:
			if entree.ends_with(".gd") or entree.ends_with(".md"):
				fichiers.append(chemin)
				_scan_fichier(chemin, marque, out, total)
		entree = d.get_next()
	d.list_dir_end()

func scan(dossier: String, marque: String = "") -> Dictionary:
	if marque != "":
		var connu: bool = false
		for m in MARQUES:
			if String(m).to_lower() == marque.to_lower():
				connu = true
				break
		if not connu:
			return {"ok": false, "error": "marque inconnue : " + marque, "items": [], "total": 0, "fichiers": 0, "plafond": false}
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "items": [], "total": 0, "fichiers": 0, "plafond": false}
	var out: Array = []
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, marque, out, total, fichiers, 0)
	var plafond: bool = int(total[0]) > out.size()
	return {"ok": true, "error": "", "items": out, "total": int(total[0]), "fichiers": fichiers.size(), "plafond": plafond}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + String(res.get("error", ""))
		return last_report
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " marqueur(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	if bool(res.get("plafond", false)):
		lignes.append("plafond de " + str(PLAFOND_ITEMS) + " items atteint")
	for it in res.get("items", []):
		var id: Dictionary = it
		lignes.append("[" + String(id.get("marque", "?")) + "] " + String(id.get("chemin", "?")) + ":" + str(int(id.get("ligne", 0))) + " : " + String(id.get("texte", "")))
	last_report = "\n".join(lignes)
	return last_report
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/todo_scanner.gd" $TodoScanner

# ---------------------------------------------------------------------------
# 2. tests/todo_scanner_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$TodoScannerTest = @'
extends RefCounted

const TMP: String = "user://mk_todokit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/todo_scanner.gd").new()

func _rmpath(chemin: String) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	elif DirAccess.dir_exists_absolute(chemin):
		var d: DirAccess = DirAccess.open(chemin)
		if d != null:
			d.list_dir_begin()
			var e: String = d.get_next()
			while e != "":
				_rmpath(chemin.path_join(e))
				e = d.get_next()
			d.list_dir_end()
		DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _ecrire(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(TMP.path_join(nom), FileAccess.WRITE)
	if f != null:
		f.store_string(contenu)
		f.close()

func test_marque_inconnue() -> String:
	_wipe()
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "URGENT")
	if bool(r.get("ok", true)):
		return "la marque inconnue devrait etre refusee"
	return ""

func test_dossier_absent() -> String:
	_wipe()
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP + "/nullepart", "")
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_todo_commentaire_gd() -> String:
	_wipe()
	_ecrire("a.gd", "# TODO corriger le calcul\nvar x: int = 1\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "un marqueur TODO attendu"
	var items: Array = r.get("items", [])
	var it: Dictionary = items[0]
	if String(it.get("marque", "")) != "TODO":
		return "marque TODO attendue"
	return ""

func test_code_gd_ignore() -> String:
	_wipe()
	_ecrire("b.gd", "var todo: int = 3\n# FIXME plus tard\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "seul le commentaire FIXME devrait compter (le code est ignore)"
	return ""

func test_md_tout_scanne() -> String:
	_wipe()
	_ecrire("c.md", "NOTE : relire cette section\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "le NOTE du markdown devrait etre detecte"
	return ""

func test_filtre_marque() -> String:
	_wipe()
	_ecrire("d.gd", "# TODO un\n# FIXME deux\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "fixme")
	if int(r.get("total", 0)) != 1:
		return "le filtre FIXME devrait trouver une seule entree"
	return ""

func test_plusieurs_marques() -> String:
	_wipe()
	_ecrire("e.gd", "# TODO a\n# FIXME b\n# NOTE c\n# HACK d\n# XXX e\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 5:
		return "cinq marqueurs attendus"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("f.gd", "# HACK a revoir\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	var rep: String = String(t.call("report", r))
	if not rep.contains("HACK"):
		return "le rapport devrait citer la marque HACK"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [
		"test_marque_inconnue", "test_dossier_absent", "test_todo_commentaire_gd",
		"test_code_gd_ignore", "test_md_tout_scanne", "test_filtre_marque",
		"test_plusieurs_marques", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("TODOKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
'@
Write-FileUtf8 "$TargetDir/tests/todo_scanner_test.gd" $TodoScannerTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe (Scheduler + TaskBoard + TimeTracker)
# ---------------------------------------------------------------------------
$AllScripts = @($Scheduler, $SchedulerTest, $TaskBoard, $TaskBoardTest, $TimeTracker, $TimeTrackerTest, $CronTool, $CronToolTest, $TodoScanner, $TodoScannerTest)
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
Write-Host "[SCHEDKIT] modules planification + temps v6.39 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[SCHEDKIT] branchements : poll() fil principal (pool HeavyRunner partage), TOOLs plan_set, plan_list, plan_done, time_report (agentcorekit), commandes /plan et /time (ui) ; fusion v6.39 : timetrackkit -> schedkit (TimeTracker + ses 8 tests rejoignent la planification, meme domaine temps et taches)." -ForegroundColor Green
