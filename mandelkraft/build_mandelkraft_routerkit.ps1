# ============================================================================
#  v6.52 : corrections : (1) class_name CircuitBreaker renomme NetBreaker
#  (collision globale avec le CircuitBreaker de breakerkit, meme class_name
#  sur ai/core et ai/net) ; test renomme tests/net_breaker_test.gd (le test
#  de breakerkit ecrasait le notre, Write-FileUtf8 ne reecrit jamais) ;
#  (2) backoff_policy_test : String(Array) et String(float) n existent pas,
#  remplaces par str(). RE-COPIER ce monolithe.
# ============================================================================


#  v6.48 : extension : CircuitBreaker (coupe-circuit reseau : ferme / ouvert /
#  mi_ouvert, seuil d echecs, repos avant sonde, horloge injectable) + 7 tests
#  headless. verification etendue a CircuitBreaker.
#  v6.47 : extension : RetryBudget (budget de tentatives reseau a jetons,
#  horloge injectable, remplissage temporel) + 7 tests headless.
#  verification etendue aux 14 scripts.
#  v6.45 : correction : virgules manquantes ligne 1640 dans AllScripts (OllamaClient,SagaClient SagaStream,SagaStreamTest). RE-COPIER ce monolithe.

#  v6.44 : re-livraison a l identique du corps v6.42 (copie locale corrompue chez Jules, virgule manquante ligne 1638).

# ============================================================================
#  v6.42 : FUSION de build_mandelkraft_llmkit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_routerkit.ps1 - MONOLITHE ROUTEUR DE MODELES v6.22
#  v6.37 : fusion du monolithe quotakit (accord de Jules) : meme domaine
#  appels aux modeles (le routeur choisit, BackoffPolicy replanifie,
#  RateLimiter plafonne la frequence). Contenu du module et des tests
#  conserve a l identique ; TOOL quota_check et commande /quota inchanges.
#  L ancien build_mandelkraft_quotakit.ps1 doit etre SUPPRIME du dossier
#  generateur.
#  v6.33 : fusion du monolithe backoffkit (accord de Jules) : meme domaine
#  replis (le routeur ecarte un modele a 3 echecs, BackoffPolicy calcule
#  les delais de reessai exponentiels). Contenu du module et des tests
#  conserve a l identique ; chemin de backoff_policy.gd inchange : TOOL
#  backoff_plan inchange. L ancien build_mandelkraft_backoffkit.ps1 doit
#  etre SUPPRIME du dossier generateur.
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/model_router.gd : ModelRouter (class_name, RefCounted) :
#     routeur de modeles avec repli (feuille de route : centraliser les
#     requetes, rediriger selon la charge, repli automatique vers un modele
#     de secours en cas de surcharge ou de defaillance) :
#     * register_chain(tache, modeles) : chaine ordonnee de 1 a 4 modeles par
#       type de tache (code, analyse, planification, defaut), doublon de
#       tache = remplacement, plafond 16 chaines ;
#     * pick(tache, charge) : choisit le modele de tete ; charge 0-100,
#       seuil 70 : saut vers le modele suivant (degradation) ; les modeles
#       en echec repetes (3 echecs consecutifs) sont ecarter automatiquement ;
#     * report_failure / reset_failures : gestion des echecs consecutifs ;
#     * history plafonne a 32 decisions, stats(), chaines par defaut en
#       constante (defaut : modele local puis modele cloud) ;
#     * instance partagee static shared() (motif telemetry), aucun reseau :
#       testable headless.
#   - tests/model_router_test.gd : 8 tests headless (aucun appel reseau :
#     le routeur ne fait que choisir, l execution reste dans les modules
#     existants).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.22 (TOOL
#  route_pick) et par build_mandelkraft_ui.ps1 v6.22 (commande /route,
#  element de menu 36).
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[ROUTERKIT] installation du module routeur + replis + quotas v6.37..." -ForegroundColor Cyan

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
# 1. model_router.gd : routeur de modeles avec repli (class_name ModelRouter)
# ---------------------------------------------------------------------------
$ModelRouter = @'
class_name ModelRouter
extends RefCounted
## ModelRouter : routeur de modeles avec repli automatique.
##  - register_chain(tache, modeles) : chaine ordonnee de 1 a 4 modeles par
##    type de tache ; doublon de tache = remplacement ; plafond 16 chaines ;
##  - pick(tache, charge) : modele de tete ; charge 0-100, seuil 70 : saut
##    vers le modele suivant (degradation) ; les modeles en echec repetes
##    (3 echecs consecutifs) sont ecarter automatiquement ;
##  - report_failure / reset_failures : gestion des echecs consecutifs ;
##  - history plafonne a 32 decisions, stats(), chaines par defaut en
##    constante (defaut : modele local puis modele cloud).
## typage strict, ascii, aucun reseau : le routeur ne fait que choisir.

const MAX_CHAINS: int = 16
const MAX_MODELS: int = 4
const MAX_TACHE: int = 32
const FAIL_LIMIT: int = 3
const CHARGE_SEUIL: int = 70
const HISTORY_MAX: int = 32

const DEFAULT_CHAINS: Dictionary = {"defaut": ["qwen2.5-coder:1.5b", "gemini-2.0-flash", "gemini-flash-latest"]}

var _chains: Dictionary = {}
var _failures: Dictionary = {}
var _history: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/core/model_router.gd").new()
	return _shared_inst

func _init() -> void:
	for k in DEFAULT_CHAINS:
		_chains[String(k)] = (DEFAULT_CHAINS[k] as Array).duplicate()

func register_chain(tache: String, modeles: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if tache.is_empty() or tache.length() > MAX_TACHE:
		out["error"] = "tache vide ou trop longue (32 maximum)"
		return out
	if (modeles as Array).size() < 1 or (modeles as Array).size() > MAX_MODELS:
		out["error"] = "chaine de 1 a " + str(MAX_MODELS) + " modeles attendue"
		return out
	for m in modeles:
		var nom: String = String(m)
		if nom.is_empty() or nom.length() > 64:
			out["error"] = "nom de modele vide ou trop long (64 maximum)"
			return out
	if _chains.size() >= MAX_CHAINS and not _chains.has(tache):
		out["error"] = "plafond de chaines atteint (" + str(MAX_CHAINS) + ")"
		return out
	_chains[tache] = (modeles as Array).duplicate()
	out["ok"] = true
	return out

func chain_for(tache: String) -> Array:
	if _chains.has(tache):
		return (_chains[tache] as Array).duplicate()
	if _chains.has("defaut"):
		return (_chains["defaut"] as Array).duplicate()
	return []

func pick(tache: String, charge: int = 0) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "model": "", "rang": 0, "degrade": false}
	var chaine: Array = chain_for(tache)
	if (chaine as Array).is_empty():
		out["error"] = "aucune chaine pour la tache : " + tache
		return out
	var rang: int = 0
	var degrade: bool = false
	if int(charge) >= CHARGE_SEUIL and (chaine as Array).size() > 1:
		degrade = true
		rang = 1
	while rang < (chaine as Array).size():
		var candidat: String = String(chaine[rang])
		var cle: String = tache + "|" + candidat
		if int(_failures.get(cle, 0)) < FAIL_LIMIT:
			out["ok"] = true
			out["model"] = candidat
			out["rang"] = rang
			out["degrade"] = degrade
			_history.append({"tache": tache, "model": candidat, "charge": int(charge), "degrade": degrade})
			while _history.size() > HISTORY_MAX:
				_history.remove_at(0)
			return out
		rang += 1
	out["error"] = "aucun modele disponible pour : " + tache
	return out

func report_failure(tache: String, model: String) -> bool:
	if tache.is_empty() or model.is_empty():
		return false
	var cle: String = tache + "|" + model
	var n: int = int(_failures.get(cle, 0)) + 1
	_failures[cle] = n
	return n >= FAIL_LIMIT

func reset_failures(tache: String) -> int:
	var remis: int = 0
	var cles: Array = []
	for k in _failures:
		if tache.is_empty() or String(k).begins_with(tache + "|"):
			cles.append(String(k))
	for k in cles:
		_failures.erase(k)
		remis += 1
	return remis

func history() -> Array:
	return _history.duplicate(true)

func stats() -> Dictionary:
	var total_modeles: int = 0
	var echecs_actifs: int = 0
	for k in _chains:
		total_modeles += (_chains[k] as Array).size()
	for k in _failures:
		if int(_failures[k]) > 0:
			echecs_actifs += 1
	return {"chaines": _chains.size(), "modeles": total_modeles, "echecs_actifs": echecs_actifs, "decisions": _history.size()}
'@
Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\core\model_router.gd" $ModelRouter

# ---------------------------------------------------------------------------
# 2. tests/model_router_test.gd : 8 tests headless (aucun appel reseau).
# ---------------------------------------------------------------------------
$ModelRouterTest = @'
extends RefCounted
## tests de ModelRouter : chaines par defaut, enregistrement, degradation
## par charge, ecartement apres echecs repetes, reset, historique, stats.
## aucun reseau : le routeur ne fait que choisir.

func _mr() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/model_router.gd").new()

func test_chaine_defaut() -> String:
	var r: RefCounted = _mr()
	var p: Dictionary = r.call("pick", "tache_inconnue", 0)
	if not bool(p.get("ok", false)):
		return "la chaine par defaut devrait repondre : " + String(p.get("error", ""))
	if String(p.get("model", "")) != "qwen2.5-coder:1.5b":
		return "modele de tete de la chaine par defaut attendu"
	if bool(p.get("degrade", true)):
		return "aucune degradation attendue a charge nulle"
	return ""

func test_register_et_pick() -> String:
	var r: RefCounted = _mr()
	var reg: Dictionary = r.call("register_chain", "code", ["modele_a", "modele_b"])
	if not bool(reg.get("ok", false)):
		return "enregistrement attendu ok : " + String(reg.get("error", ""))
	var p: Dictionary = r.call("pick", "code", 10)
	if not bool(p.get("ok", false)) or String(p.get("model", "")) != "modele_a":
		return "le modele de tete de la chaine code est attendu"
	if int(p.get("rang", -1)) != 0:
		return "rang 0 attendu"
	return ""

func test_register_refus() -> String:
	var r: RefCounted = _mr()
	var vide: Dictionary = r.call("register_chain", "", ["modele_a"])
	if bool(vide.get("ok", true)):
		return "une tache vide devrait etre refusee"
	var trop: Dictionary = r.call("register_chain", "code", ["a", "b", "c", "d", "e"])
	if bool(trop.get("ok", true)):
		return "une chaine de 5 modeles devrait etre refusee (4 maximum)"
	var vide2: Dictionary = r.call("register_chain", "code", [])
	if bool(vide2.get("ok", true)):
		return "une chaine vide devrait etre refusee"
	return ""

func test_plafond_chaines() -> String:
	var r: RefCounted = _mr()
	var i: int = 0
	while i < 15:
		var reg: Dictionary = r.call("register_chain", "tache_" + str(i), ["modele_x"])
		if not bool(reg.get("ok", false)):
			return "les 15 chaines supplementaires devraient passer : " + String(reg.get("error", ""))
		i += 1
	var trop: Dictionary = r.call("register_chain", "tache_en_trop", ["modele_x"])
	if bool(trop.get("ok", true)):
		return "la 17e chaine devrait etre refusee (plafond 16)"
	var remp: Dictionary = r.call("register_chain", "tache_0", ["modele_y"])
	if not bool(remp.get("ok", false)):
		return "remplacer une chaine existante devrait rester possible"
	var p: Dictionary = r.call("pick", "tache_0", 0)
	if String(p.get("model", "")) != "modele_y":
		return "la chaine remplacee devrait etre utilisee"
	return ""

func test_degradation_charge() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b", "modele_c"])
	var p: Dictionary = r.call("pick", "code", 80)
	if not bool(p.get("ok", false)):
		return "pick attendu ok : " + String(p.get("error", ""))
	if String(p.get("model", "")) != "modele_b" or not bool(p.get("degrade", false)):
		return "a charge 80 le modele suivant est attendu (degradation)"
	var p2: Dictionary = r.call("pick", "code", 70)
	if String(p2.get("model", "")) != "modele_b":
		return "le seuil de degradation est attendu a 70"
	var p3: Dictionary = r.call("pick", "code", 69)
	if String(p3.get("model", "")) != "modele_a":
		return "a charge 69 le modele de tete est attendu"
	return ""

func test_ecartement_echecs() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b"])
	var ecarte: bool = false
	var i: int = 0
	while i < 3:
		ecarte = bool(r.call("report_failure", "code", "modele_a"))
		i += 1
	if not ecarte:
		return "le 3e echec consecutif devrait ecarter le modele"
	var p: Dictionary = r.call("pick", "code", 0)
	if String(p.get("model", "")) != "modele_b":
		return "le modele sain devrait etre choisi apres ecartement"
	return ""

func test_reset_failures() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b"])
	r.call("report_failure", "code", "modele_a")
	r.call("report_failure", "code", "modele_a")
	var n: int = int(r.call("reset_failures", "code"))
	if n != 1:
		return "1 cle d echec remise a zero attendue, obtenu : " + str(n)
	var p: Dictionary = r.call("pick", "code", 0)
	if String(p.get("model", "")) != "modele_a":
		return "le modele devrait revenir en tete apres reset"
	return ""

func test_history_et_stats() -> String:
	var r: RefCounted = _mr()
	r.call("pick", "code", 0)
	r.call("pick", "code", 80)
	r.call("pick", "code", 5)
	var h: Array = r.call("history")
	if (h as Array).size() != 3:
		return "3 decisions attendues dans l historique"
	var s: Dictionary = r.call("stats")
	if int(s.get("chaines", 0)) < 2:
		return "au moins 2 chaines attendues (defaut + code)"
	var modeles: int = int(s.get("modeles", 0))
	if modeles < 3:
		return "au moins 3 modeles attendus au total"
	if int(s.get("decisions", 0)) != 3:
		return "3 decisions attendues dans les stats"
	return ""
'@
Write-FileUtf8 "$TargetDir\tests\model_router_test.gd" $ModelRouterTest
# ---------------------------------------------------------------------------
# 3. backoff_policy.gd : replis exponentiels (class_name BackoffPolicy)
# ---------------------------------------------------------------------------
$BackoffPolicy = @'
class_name BackoffPolicy
extends RefCounted

## BackoffPolicy : repli exponentiel pur, AUCUN reseau. Calcule les delais
## d attente (millisecondes) pour chaque essai : delai initial, facteur 2,
## plafond. Jitter deterministe par graine (evite les tempetes de
## reconnexions synchronisees). Partage par netkit, remotekit et les
## appels de modeles distants.

const FACTEUR: int = 2
const DELAI_DEFAUT_MS: int = 500
const DELAI_MAX_DEFAUT_MS: int = 30000
const ESSAIS_MAX_DEFAUT: int = 6
const MAX_ESSAIS_CALCUL: int = 32

## Plan complet : delais en ms pour les essais 1..essais. Garde-fous :
## essais <= 0 = plan vide ; essais plafonne a MAX_ESSAIS_CALCUL ;
## delai_initial <= 0 = defaut ; delai_max < delai_initial = delai_initial.
func plan(essais: int, delai_initial_ms: int = DELAI_DEFAUT_MS, delai_max_ms: int = DELAI_MAX_DEFAUT_MS) -> Array:
	var out: Array = []
	if essais <= 0:
		return out
	var n: int = essais
	if n > MAX_ESSAIS_CALCUL:
		n = MAX_ESSAIS_CALCUL
	var init: int = delai_initial_ms
	if init <= 0:
		init = DELAI_DEFAUT_MS
	var plafond: int = delai_max_ms
	if plafond < init:
		plafond = init
	var courant: int = init
	var i: int = 0
	while i < n:
		out.append(courant)
		courant = courant * FACTEUR
		if courant > plafond:
			courant = plafond
		i += 1
	return out

## Delai en ms pour un essai donne (essai 1 = premier essai manque).
func delai_pour(essai: int, delai_initial_ms: int = DELAI_DEFAUT_MS, delai_max_ms: int = DELAI_MAX_DEFAUT_MS) -> int:
	if essai <= 0:
		return 0
	var p: Array = plan(essai, delai_initial_ms, delai_max_ms)
	if p.is_empty():
		return 0
	return int(p[p.size() - 1])

## Faut-il reessayer apres un echec sur l essai donne (1 = premier essai) ?
func doit_reessayer(essai: int, essais_max: int = ESSAIS_MAX_DEFAUT) -> bool:
	if essais_max <= 0:
		return false
	return essai < essais_max

## Somme des delais d un plan (temps total d attente avant abandon).
func total_plan(delais: Array) -> int:
	var total: int = 0
	for d: Variant in delais:
		total += int(d)
	return total

## Jitter deterministe : multiplie chaque delai par un facteur entre 1.0
## et 1.5 derive d une graine (aucun hasard global, reproductible).
func ajoute_jitter(delais: Array, graine: int) -> Array:
	var out: Array = []
	var etat: int = graine
	if etat <= 0:
		etat = 1
	for d: Variant in delais:
		etat = (etat * 1103515245 + 12345) % 2147483648
		var facteur: float = 1.0 + float(etat % 5000) / 10000.0
		out.append(int(float(int(d)) * facteur))
	return out

## Rapport texte une ligne pour les fenetres et les TOOLs.
func report(essais_max: int, delai_initial_ms: int, delai_max_ms: int) -> String:
	return "backoff : " + String.num(essais_max) + " essai(s) max, " + String.num(delai_initial_ms) + " ms initial, plafond " + String.num(delai_max_ms) + " ms"
'@
Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\net\backoff_policy.gd" $BackoffPolicy

# ---------------------------------------------------------------------------
# 4. tests/backoff_policy_test.gd : 8 tests headless (aucun reseau).
# ---------------------------------------------------------------------------
$BackoffPolicyTest = @'
extends RefCounted

## tests headless de BackoffPolicy (backoffkit v6.31). pur calcul :
## aucun disque, aucun reseau, aucun dossier d essai.

func _make() -> BackoffPolicy:
	return BackoffPolicy.new()

func test_plan_exponentiel() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(4, 500, 30000)
	if p.size() != 4:
		return "4 delais attendus : " + String.num(p.size())
	if int(p[0]) != 500 or int(p[1]) != 1000 or int(p[2]) != 2000 or int(p[3]) != 4000:
		return "progression 500 1000 2000 4000 attendue : " + str(p)
	return ""

func test_plafond() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(8, 5000, 20000)
	if int(p[2]) != 20000 or int(p[7]) != 20000:
		return "plafond 20000 attendu des le 3e essai : " + str(p)
	return ""

func test_gardes() -> String:
	var bp: BackoffPolicy = _make()
	if not bp.plan(0).is_empty():
		return "0 essai devrait donner un plan vide"
	if not bp.plan(-3).is_empty():
		return "essais negatif devrait donner un plan vide"
	var p: Array = bp.plan(3, -1, 100)
	if int(p[0]) != BackoffPolicy.DELAI_DEFAUT_MS:
		return "delai initial negatif devrait retomber sur le defaut : " + str(p)
	var p2: Array = bp.plan(2, 1000, 100)
	if int(p2[0]) != 1000 or int(p2[1]) != 1000:
		return "plafond inferieur a l initial devrait valoir l initial : " + str(p2)
	var gros: Array = bp.plan(1000, 500, 30000)
	if gros.size() != BackoffPolicy.MAX_ESSAIS_CALCUL:
		return "plafond d essais attendu " + String.num(BackoffPolicy.MAX_ESSAIS_CALCUL) + " : " + String.num(gros.size())
	return ""

func test_delai_pour() -> String:
	var bp: BackoffPolicy = _make()
	if bp.delai_pour(0) != 0:
		return "essai 0 devrait donner 0"
	if bp.delai_pour(1, 500, 30000) != 500:
		return "premier essai attendu 500"
	if bp.delai_pour(3, 500, 30000) != 2000:
		return "troisieme essai attendu 2000"
	if bp.delai_pour(1, 500, 300) != 300:
		return "plafond sous l initial devrait plafonner le premier essai"
	return ""

func test_doit_reessayer() -> String:
	var bp: BackoffPolicy = _make()
	if not bp.doit_reessayer(1, 6):
		return "apres le premier essai, reessai attendu"
	if not bp.doit_reessayer(5, 6):
		return "apres le 5e essai sur 6, reessai attendu"
	if bp.doit_reessayer(6, 6):
		return "apres le dernier essai, aucun reessai attendu"
	if bp.doit_reessayer(1, 0):
		return "essais_max 0 devrait interdire tout reessai"
	return ""

func test_total_plan() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(4, 500, 30000)
	if bp.total_plan(p) != 7500:
		return "total 7500 attendu : " + String.num(bp.total_plan(p))
	if bp.total_plan([]) != 0:
		return "plan vide devrait totaliser 0"
	return ""

func test_jitter_deterministe() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(3, 1000, 30000)
	var j1: Array = bp.ajoute_jitter(p, 42)
	var j2: Array = bp.ajoute_jitter(p, 42)
	if j1 != j2:
		return "meme graine devrait donner le meme jitter"
	if j1 == p:
		return "le jitter devrait modifier les delais"
	var i: int = 0
	while i < j1.size():
		if int(j1[i]) < int(p[i]) or int(j1[i]) > int(p[i]) * 15 / 10:
			return "jitter attendu entre 1.0 et 1.5 fois le delai : " + str(j1) + " vs " + str(p)
		i += 1
	var j3: Array = bp.ajoute_jitter(p, 0)
	if int(j3[0]) <= 0:
		return "graine nulle devrait rester utilisable"
	return ""

func test_report() -> String:
	var bp: BackoffPolicy = _make()
	var r: String = bp.report(6, 500, 30000)
	if not r.contains("6 essai") or not r.contains("500 ms") or not r.contains("30000 ms"):
		return "rapport attendu avec les trois valeurs : " + r
	return ""

func run_all() -> Dictionary:
	var tests: Array = [
		["plan_exponentiel", test_plan_exponentiel],
		["plafond", test_plafond],
		["gardes", test_gardes],
		["delai_pour", test_delai_pour],
		["doit_reessayer", test_doit_reessayer],
		["total_plan", test_total_plan],
		["jitter_deterministe", test_jitter_deterministe],
		["report", test_report]
	]
	var passes: int = 0
	var echecs: Array = []
	for t: Array in tests:
		var r: String = String(t[1].call())
		if r == "":
			passes += 1
		else:
			echecs.append(String(t[0]) + " : " + r)
	return {"total": tests.size(), "passes": passes, "echecs": echecs.size(), "echoues": echecs}
'@
Write-FileUtf8 "$TargetDir\tests\backoff_policy_test.gd" $BackoffPolicyTest

# ---------------------------------------------------------------------------
# 5. rate_limiter.gd : quotas a fenetre glissante (class_name RateLimiter)
# ---------------------------------------------------------------------------
$RateLimiter = @'
class_name RateLimiter
extends RefCounted
## RateLimiter : quotas par categorie a fenetre glissante. configure() fixe
## les plafonds minute et heure d une categorie ; allow() consomme un ticket
## et refuse au-dela (fenetre glissante 60 s / 3600 s) ; usage() compte sans
## consommer ; reset, reset_all, categories triees, report. une categorie
## non configuree est REFUSEE (cloisonnement strict). horloge injectable
## (msec) pour tests deterministes. aucun reseau, aucun arbre de scene.
## ascii pur, typage strict.

const MAX_CATEGORIES: int = 32
const MAX_EVENEMENTS: int = 512

var _horloge: Callable = Callable()
var _limites: Dictionary = {}
var _history: Dictionary = {}

func set_horloge(h: Callable) -> void:
	_horloge = h

func _msec() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return Time.get_ticks_msec()

func configure(categorie: String, max_minute: int, max_heure: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var nom: String = categorie.strip_edges()
	if nom == "" or nom.length() > 32:
		out["error"] = "categorie invalide (1 a 32 caracteres)"
		return out
	if not _limites.has(nom) and _limites.size() >= MAX_CATEGORIES:
		out["error"] = "plafond de categories atteint (" + str(MAX_CATEGORIES) + ")"
		return out
	_limites[nom] = {"minute": clampi(max_minute, 1, 10000), "heure": clampi(max_heure, 1, 100000)}
	if not _history.has(nom):
		_history[nom] = []
	out["ok"] = true
	return out

func allow(categorie: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "minute": 0, "heure": 0}
	if not _limites.has(categorie):
		out["error"] = "categorie non configuree : " + categorie
		return out
	var maintenant: int = _msec()
	var h: Array = (_history[categorie] as Array).duplicate()
	var gardes: Array = []
	var seuil_h: int = maintenant - 3600000
	for e in h:
		if int(e) >= seuil_h:
			gardes.append(int(e))
	_history[categorie] = gardes
	var minute: int = 0
	var seuil_m: int = maintenant - 60000
	for e in gardes:
		if int(e) >= seuil_m:
			minute += 1
	var heure: int = gardes.size()
	var lim: Dictionary = _limites[categorie] as Dictionary
	out["minute"] = minute
	out["heure"] = heure
	if minute >= int(lim.get("minute", 1)):
		out["error"] = "quota minute atteint pour " + categorie
		return out
	if heure >= int(lim.get("heure", 1)):
		out["error"] = "quota heure atteint pour " + categorie
		return out
	gardes.append(maintenant)
	_history[categorie] = gardes
	out["ok"] = true
	out["minute"] = minute + 1
	out["heure"] = heure + 1
	return out

func usage(categorie: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "minute": 0, "heure": 0, "max_minute": 0, "max_heure": 0}
	if not _limites.has(categorie):
		out["error"] = "categorie non configuree : " + categorie
		return out
	var maintenant: int = _msec()
	var minute: int = 0
	var seuil_m: int = maintenant - 60000
	var seuil_h: int = maintenant - 3600000
	var heure: int = 0
	for e in (_history[categorie] as Array):
		if int(e) >= seuil_h:
			heure += 1
			if int(e) >= seuil_m:
				minute += 1
	var lim: Dictionary = _limites[categorie] as Dictionary
	out["ok"] = true
	out["minute"] = minute
	out["heure"] = heure
	out["max_minute"] = int(lim.get("minute", 0))
	out["max_heure"] = int(lim.get("heure", 0))
	return out

func reset(categorie: String) -> void:
	if _history.has(categorie):
		_history[categorie] = []

func reset_all() -> void:
	for k in _history:
		_history[k] = []

func categories() -> Array:
	var out: Array = _limites.keys()
	out.sort()
	return out

func report() -> String:
	if _limites.is_empty():
		return "quotas : aucune categorie configuree."
	var lignes: Array = []
	for c in categories():
		var u: Dictionary = usage(String(c))
		lignes.append(String(c) + " : " + str(int(u.get("minute", 0))) + "/" + str(int(u.get("max_minute", 0))) + " par minute, " + str(int(u.get("heure", 0))) + "/" + str(int(u.get("max_heure", 0))) + " par heure")
	return "quotas : " + " ; ".join(lignes)
'@
Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\core\rate_limiter.gd" $RateLimiter

# ---------------------------------------------------------------------------
# 6. rate_limiter_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$RateLimiterTest = @'
extends RefCounted
## tests de RateLimiter : 8 tests headless.

var _tic: int = 1000000

func _horloge_test() -> int:
	return _tic

func _avance(ms: int) -> void:
	_tic += ms

func _rl() -> RefCounted:
	var r: RefCounted = load("res://addons/mandelkrafter/ai/core/rate_limiter.gd").new()
	r.call("set_horloge", Callable(self, "_horloge_test"))
	return r

func test_allow_dans_limites() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "ecriture", 3, 10)
	var a1: Dictionary = r.call("allow", "ecriture")
	var a2: Dictionary = r.call("allow", "ecriture")
	if not bool(a1.get("ok", false)) or not bool(a2.get("ok", false)):
		return "les 2 premiers appels devraient passer"
	if int(a2.get("minute", 0)) != 2:
		return "le compteur minute devrait valoir 2"
	return ""

func test_quota_minute() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "cloud", 2, 100)
	r.call("allow", "cloud")
	r.call("allow", "cloud")
	var a3: Dictionary = r.call("allow", "cloud")
	if bool(a3.get("ok", true)):
		return "le 3e appel dans la minute devrait etre refuse"
	if not String(a3.get("error", "")).contains("minute"):
		return "l erreur devrait mentionner le quota minute"
	return ""

func test_fenetre_glissante() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "cloud", 1, 100)
	r.call("allow", "cloud")
	var a2: Dictionary = r.call("allow", "cloud")
	if bool(a2.get("ok", true)):
		return "le 2e appel immediate devrait etre refuse"
	_avance(61000)
	var a3: Dictionary = r.call("allow", "cloud")
	if not bool(a3.get("ok", false)):
		return "apres 61 s le ticket devrait etre disponible"
	return ""

func test_quota_heure() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "export", 100, 2)
	r.call("allow", "export")
	_avance(61000)
	r.call("allow", "export")
	_avance(61000)
	var a3: Dictionary = r.call("allow", "export")
	if bool(a3.get("ok", true)):
		return "le 3e appel de l heure devrait etre refuse"
	if not String(a3.get("error", "")).contains("heure"):
		return "l erreur devrait mentionner le quota heure"
	return ""

func test_categorie_non_configuree() -> String:
	var r: RefCounted = _rl()
	var a: Dictionary = r.call("allow", "inconnue")
	if bool(a.get("ok", true)):
		return "une categorie non configuree devrait etre refusee"
	return ""

func test_configure_bornage() -> String:
	var r: RefCounted = _rl()
	var c: Dictionary = r.call("configure", "test", 0, -5)
	if not bool(c.get("ok", false)):
		return "configure devrait reussir"
	var u: Dictionary = r.call("usage", "test")
	if int(u.get("max_minute", -1)) != 1 or int(u.get("max_heure", -1)) != 1:
		return "les limites devraient etre bornees a 1"
	return ""

func test_reset() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "ecriture", 1, 100)
	r.call("allow", "ecriture")
	var a2: Dictionary = r.call("allow", "ecriture")
	if bool(a2.get("ok", true)):
		return "le 2e appel devrait etre refuse avant reset"
	r.call("reset", "ecriture")
	var a3: Dictionary = r.call("allow", "ecriture")
	if not bool(a3.get("ok", false)):
		return "apres reset le ticket devrait etre disponible"
	return ""

func test_categories_et_report() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "b", 5, 5)
	r.call("configure", "a", 5, 5)
	var cats: Array = r.call("categories")
	if cats.size() != 2 or String(cats[0]) != "a":
		return "les categories devraient etre triees"
	var texte: String = String(r.call("report"))
	if texte.is_empty() or not texte.contains("a :"):
		return "un rapport lisible est attendu"
	return ""
'@
Write-FileUtf8 "$TargetDir\tests\rate_limiter_test.gd" $RateLimiterTest
# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_llmkit.ps1 (contenu byte-exact, v6.42) ---
# 1. OllamaClient (streaming + liaison processus ollama). Durcissement
#    v6.4.2 anti-orphelins : un seul processus possede a la fois (relance =
#    reutilisation du pid vivant ou nettoyage du pid mort via
#    OS.is_process_running), hote 127.0.0.1 explicite (localhost peut
#    resoudre en ipv6 ::1 que ollama n ecoute pas), remplacement cible
#    du fichier obsolete (marqueur "deja lance par le projet").
# ---------------------------------------------------------------------------
$OllamaClient = @'
extends Node
## OllamaClient : client http de l ia locale (port 11434).
## Generation en flux via httpclient non bloquant : chaque token est
## emis par token_received, la reponse complete par response_received.
## Ollama envoie du json ligne par ligne (ndjson) ; on decoupe le flux
## sur les fins de ligne, jamais au milieu d une sequence utf8.
## Liaison processus : si ollama ne repond pas au demarrage, le projet
## lance "ollama serve" lui-meme (profil eco : num_parallel=1,
## keep_alive=5m, host 127.0.0.1:11434), le sonde toutes les 2 s et
## s y connecte des qu il repond. stop_server l arrete si il est a nous.
## v6.4.2 anti-orphelins : un seul processus lance par le projet a la fois.
## un relancement reutilise le processus vivant (nouvelle fenetre d attente)
## ou nettoie un processus mort avant d en creer un autre (sonde de vie
## OS.is_process_running sur le pid de create_process). hote 127.0.0.1
## explicite : localhost peut resoudre en ipv6 ::1, non ecoute par ollama.

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal models_listed(models: PackedStringArray)
signal state_changed(alive: bool, detail: String)
signal token_received(prompt_id: String, chunk: String)

@export var host: String = "http://127.0.0.1:11434"
@export var default_model: String = "qwen2.5-coder:1.5b"
@export var request_timeout: float = 30.0
@export var idle_timeout: float = 600.0
@export var auto_start_server: bool = true
@export var server_start_timeout: float = 45.0

var alive: bool = false

var _http: HTTPClient = null
var _state: String = "idle"
var _busy: bool = false
var _prompt_id: String = ""
var _model: String = ""
var _prompt: String = ""
var _full: String = ""
var _idle: float = 0.0
var _buffer: PackedByteArray = PackedByteArray()
var _server_pid: int = -1
var _waiting_server: bool = false
var _wait_elapsed: float = 0.0
var _probe_timer: Timer

func _ready() -> void:
	_probe_timer = Timer.new()
	_probe_timer.wait_time = 2.0
	_probe_timer.timeout.connect(_on_probe_tick)
	add_child(_probe_timer)
	refresh_models()

func _process(delta: float) -> void:
	if not _busy:
		return
	_idle += delta
	if _idle > idle_timeout:
		_fail("delai depasse sans donnee ollama (" + str(int(idle_timeout)) + " s).")
		return
	match _state:
		"connecting":
			_poll_connecting()
		"requesting":
			_poll_requesting()
		"reading":
			_poll_reading()

## ---- liaison du serveur ollama au projet ----

func ensure_server() -> void:
	if alive:
		refresh_models()
		return
	if not _waiting_server:
		start_server()

func start_server() -> void:
	if _server_pid != -1:
		if OS.is_process_running(_server_pid):
			_waiting_server = true
			_wait_elapsed = 0.0
			_probe_timer.start()
			state_changed.emit(false, "serveur ollama deja lance par le projet (pid " + str(_server_pid) + "), nouvelle fenetre d attente...")
			var deb0: Node = get_node_or_null("/root/AIDebogger")
			if deb0 != null:
				deb0.log_project("ollama deja lance par le projet (pid " + str(_server_pid) + "), nouvelle fenetre d attente, aucun nouveau processus cree.")
			return
		OS.kill(_server_pid)
		_server_pid = -1
	var num_parallel: String = OS.get_environment("MK_NUM_PARALLEL")
	if num_parallel == "":
		num_parallel = "1"
	var keep_alive: String = OS.get_environment("MK_KEEP_ALIVE")
	if keep_alive == "":
		keep_alive = "5m"
	OS.set_environment("OLLAMA_NUM_PARALLEL", num_parallel)
	OS.set_environment("OLLAMA_KEEP_ALIVE", keep_alive)
	OS.set_environment("OLLAMA_HOST", "127.0.0.1:11434")
	var exe: String = "ollama"
	if OS.has_feature("windows"):
		exe = "ollama.exe"
	var args: PackedStringArray = PackedStringArray(["serve"])
	_server_pid = OS.create_process(exe, args)
	if _server_pid == -1:
		state_changed.emit(false, "lancement d ollama impossible (installe et dans le path ?)")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_error("ollama introuvable : create_process a echoue.")
		return
	_waiting_server = true
	_wait_elapsed = 0.0
	_probe_timer.start()
	state_changed.emit(false, "ollama lance par le projet (pid " + str(_server_pid) + "), attente de reponse...")
	var deb2: Node = get_node_or_null("/root/AIDebogger")
	if deb2 != null:
		deb2.log_project("ollama lance par le projet (pid " + str(_server_pid) + ").")

func stop_server() -> void:
	_probe_timer.stop()
	_waiting_server = false
	if _server_pid != -1:
		OS.kill(_server_pid)
		_server_pid = -1
		alive = false
		state_changed.emit(false, "serveur ollama arrete par le projet.")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("serveur ollama arrete par le projet.")

func is_server_owned() -> bool:
	return _server_pid != -1

func _on_server_down() -> void:
	if auto_start_server and not _waiting_server:
		start_server()

func _on_probe_tick() -> void:
	_wait_elapsed += _probe_timer.wait_time
	if _wait_elapsed >= server_start_timeout:
		_waiting_server = false
		_probe_timer.stop()
		if _server_pid != -1 and not OS.is_process_running(_server_pid):
			state_changed.emit(false, "processus ollama arrete tout seul (pid " + str(_server_pid) + ") : port occupe ou binaire absent.")
			var debm: Node = get_node_or_null("/root/AIDebogger")
			if debm != null:
				debm.log_project("processus ollama (pid " + str(_server_pid) + ") arrete tout seul, une nouvelle tentative repartira proprement.")
			_server_pid = -1
		state_changed.emit(false, "ollama ne repond pas apres " + str(int(server_start_timeout)) + " s (lancez start_ollama.bat a la main ?).")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("ollama ne repond pas apres " + str(int(server_start_timeout)) + " s.")
		return
	refresh_models()

## ---- generation en flux ----

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client ollama occupe : une requete est deja en cours.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	var parsed: Array = _parse_host()
	var host_name: String = String(parsed[0])
	var host_port: int = int(parsed[1])
	_http = HTTPClient.new()
	var err: int = _http.connect_to_host(host_name, host_port)
	if err != OK:
		alive = false
		state_changed.emit(false, "connexion ollama impossible (" + str(err) + ")")
		error_occurred.emit("connexion ollama impossible (" + str(err) + ").")
		_http = null
		return
	_prompt_id = prompt_id
	_model = chosen
	_prompt = prompt
	_full = ""
	_idle = 0.0
	_buffer = PackedByteArray()
	_busy = true
	_state = "connecting"

func _parse_host() -> Array:
	var raw: String = host
	if raw.begins_with("http://"):
		raw = raw.substr(7)
	elif raw.begins_with("https://"):
		raw = raw.substr(8)
	var bits: PackedStringArray = raw.split(":", false)
	var host_name: String = "127.0.0.1"
	var host_port: int = 11434
	if bits.size() >= 2:
		host_name = bits[0]
		var port_val: int = int(bits[1])
		if port_val > 0:
			host_port = port_val
	elif bits.size() == 1:
		host_name = bits[0]
	return [host_name, host_port]

func _poll_connecting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_CONNECTED:
		_send_request()
	elif st == HTTPClient.STATUS_CONNECTING or st == HTTPClient.STATUS_RESOLVING:
		_http.poll()
	else:
		_fail("connexion ollama refusee (statut " + str(st) + ").")

func _send_request() -> void:
	var payload: Dictionary = {"model": _model, "prompt": _prompt, "stream": true}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json", "Accept: application/x-ndjson"])
	var body: String = JSON.stringify(payload)
	var err: int = _http.request(HTTPClient.METHOD_POST, "/api/generate", headers, body)
	if err != OK:
		_fail("envoi de la requete ollama impossible (" + str(err) + ").")
		return
	_state = "requesting"

func _poll_requesting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_REQUESTING:
		_http.poll()
		return
	if st == HTTPClient.STATUS_BODY:
		var code: int = _http.get_response_code()
		if code != 200:
			_fail("ollama http " + str(code) + " (serveur lance ? modele installe ?).")
			return
		_idle = 0.0
		_state = "reading"
		return
	_fail("requete ollama interrompue (statut " + str(st) + ").")

func _poll_reading() -> void:
	_http.poll()
	var chunk: PackedByteArray = _http.read_response_body_chunk()
	if chunk.size() > 0:
		_idle = 0.0
		_consume(chunk)
	if not _busy:
		return
	var st: int = _http.get_status()
	if st != HTTPClient.STATUS_BODY:
		_flush_buffer()
		_complete_response()

func _consume(chunk: PackedByteArray) -> void:
	_buffer.append_array(chunk)
	var newline_pos: int = _buffer.rfind(10)
	if newline_pos < 0:
		return
	var usable: PackedByteArray = _buffer.slice(0, newline_pos + 1)
	_buffer = _buffer.slice(newline_pos + 1)
	var text: String = usable.get_string_from_utf8()
	var lines: PackedStringArray = text.split("\n", false)
	for line in lines:
		if not _busy:
			break
		_parse_stream_line(line)

func _parse_stream_line(line: String) -> void:
	var trimmed: String = line.strip_edges()
	if trimmed.is_empty():
		return
	var json: JSON = JSON.new()
	if json.parse(trimmed) != OK:
		return
	var data: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		data = parsed
	var token: String = String(data.get("response", ""))
	if token != "":
		_full += token
		token_received.emit(_prompt_id, token)
	if bool(data.get("done", false)):
		_complete_response()

func _flush_buffer() -> void:
	if _buffer.size() == 0:
		return
	var text: String = _buffer.get_string_from_utf8()
	_buffer = PackedByteArray()
	_parse_stream_line(text)

func _complete_response() -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	alive = true
	state_changed.emit(true, "ollama en ligne")
	response_received.emit(_prompt_id, _full)

func _fail(msg: String) -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	alive = false
	state_changed.emit(false, msg)
	error_occurred.emit(msg)

func refresh_models() -> void:
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = request_timeout
	add_child(req)
	req.request_completed.connect(_on_models_done.bind(req))
	var err: int = req.request(host + "/api/tags")
	if err != OK:
		alive = false
		state_changed.emit(false, "ollama injoignable (" + str(err) + ")")
		req.queue_free()
		_on_server_down()

func _on_models_done(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, node: HTTPRequest) -> void:
	node.queue_free()
	if code != 200:
		alive = false
		state_changed.emit(false, "ollama injoignable (" + str(code) + ")")
		_on_server_down()
		return
	alive = true
	if _waiting_server:
		_waiting_server = false
		_wait_elapsed = 0.0
		_probe_timer.stop()
		state_changed.emit(true, "ollama en ligne (lie au projet)")
		var deb: Node = get_node_or_null("/root/AIDebogger")
		if deb != null:
			deb.log_project("ollama en ligne, liaison du processus reussie.")
	else:
		state_changed.emit(true, "ollama en ligne")
	var json: JSON = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		return
	var data: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		data = parsed
	var names: PackedStringArray = PackedStringArray()
	var models: Array = data.get("models", [])
	for m in models:
		var md: Dictionary = m
		names.append(String(md.get("name", "")))
	models_listed.emit(names)
'@
$OllamaClientPath = "$TargetDir\servers\ollama\ollama_client.gd"
$OllamaClientPath = $OllamaClientPath.Replace('\','/')
if ((Test-Path -LiteralPath $OllamaClientPath) -and -not ([System.IO.File]::ReadAllText($OllamaClientPath).Contains("deja lance par le projet"))) {
    $__DirE = Split-Path -Parent $OllamaClientPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($OllamaClient -and -not $OllamaClient.EndsWith("`n")) { $OllamaClient = $OllamaClient + "`n" }; [System.IO.File]::WriteAllText($OllamaClientPath, $OllamaClient, $Utf8NoBom)
    Write-Host "obsolete, mise a jour v6.4.2 : $OllamaClientPath" -ForegroundColor Yellow
} else {
    Write-FileUtf8 $OllamaClientPath $OllamaClient
}

# ---------------------------------------------------------------------------
# 2. SagaClient : connecteur cloud (autoload, PAS de class_name).
#    memes signaux qu ollamaclient : l agent bascule dessus quand le modele
#    actif commence par "gemini". cle : propriete api_key ou SAGA_API_KEY.
# ---------------------------------------------------------------------------
$SagaClient = @'
extends Node
## SagaClient : connecteur cloud multi-fournisseur (api google Gemini,
## protocol generatecontent, reponse complete, pas de flux ndjson). memes
## signaux qu ollamaclient (response_received, error_occurred,
## token_received, state_changed) : le moteur agent bascule dessus quand le
## modele actif commence par "gemini". fenetre de contexte massive : les
## taches d architecture lourde peuvent partir en cloud, le repetitif reste
## en local. la cle vient de la propriete api_key ou de la variable
## d environnement SAGA_API_KEY. pas de class_name : autoload, acces par
## /root/SagaClient (un class_name du meme nom cacherait l autoload).

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal token_received(prompt_id: String, chunk: String)
signal state_changed(active: bool, detail: String)

@export var api_key: String = ""
@export var default_model: String = "gemini-2.0-flash"
@export var request_timeout: float = 60.0

## v6.25 : catalogue des modeles Gemini (api google) connus du connecteur.
## convention de nommage : la societe et ses modeles gardent le nom Gemini ;
## Saga ne designe que le connecteur du projet (commande /saga, cle
## SAGA_API_KEY, autoload SagaClient). un modele hors catalogue reste
## utilisable : de nouveaux modeles Gemini sortent regulierement.
const KNOWN_MODELS: Array = [
	"gemini-flash-latest",
	"gemini-2.0-flash",
	"gemini-2.0-flash-lite",
	"gemini-2.5-flash",
	"gemini-2.5-flash-lite",
	"gemini-2.5-pro",
	"gemini-3.8-flash",
	"gemini-3.6-flash",
	"gemini-3.5-flash-lite",
	"gemini-4-carbon",
	"gemini-4-argon",
]

func list_models() -> Array:
	return KNOWN_MODELS.duplicate()

func is_known_model(nom: String) -> bool:
	return KNOWN_MODELS.has(nom)

var _busy: bool = false
var _prompt_id: String = ""

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client saga occupe : une requete est deja en cours.")
		return
	var key: String = api_key
	if key == "":
		key = OS.get_environment("SAGA_API_KEY")
	if key == "":
		key = OS.get_environment("GEMINI_API_KEY")
	if key == "":
		state_changed.emit(false, "cle saga absente (api_key ou SAGA_API_KEY)")
		error_occurred.emit("ERROR: cle api saga absente : remplissez /saga <cle> ou la variable d environnement SAGA_API_KEY.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	_prompt_id = prompt_id
	_busy = true
	state_changed.emit(true, "saga : requete vers " + chosen + "...")
	var url: String = "https://generativelanguage.googleapis.com/v1beta/models/" + chosen + ":generateContent?key=" + key
	var payload: Dictionary = {
		"contents": [
			{"role": "user", "parts": [{"text": prompt}]}
		],
		"generationConfig": {"temperature": 0.2, "maxOutputTokens": 8192}
	}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json"])
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = request_timeout
	add_child(req)
	req.request_completed.connect(_on_done.bind(req))
	var err: int = req.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		_busy = false
		req.queue_free()
		state_changed.emit(false, "envoi saga impossible")
		error_occurred.emit("ERROR: envoi de la requete saga impossible (" + str(err) + ").")

func _on_done(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, req: HTTPRequest) -> void:
	req.queue_free()
	_busy = false
	if code != 200:
		state_changed.emit(false, "saga http " + str(code))
		error_occurred.emit("ERROR: saga http " + str(code) + " : " + body.get_string_from_utf8().substr(0, 300))
		return
	var json: JSON = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		error_occurred.emit("ERROR: reponse saga illisible.")
		return
	var root: Dictionary = {}
	var parsed: Variant = json.data
	if parsed is Dictionary:
		root = parsed
	var text_out: String = ""
	var candidates: Array = root.get("candidates", [])
	if candidates.size() > 0:
		var cand: Dictionary = candidates[0]
		var content: Dictionary = {}
		var cval: Variant = cand.get("content", {})
		if cval is Dictionary:
			content = cval
		var parts: Array = content.get("parts", [])
		if parts.size() > 0:
			var part: Dictionary = parts[0]
			text_out = String(part.get("text", ""))
	state_changed.emit(true, "saga en ligne")
	token_received.emit(_prompt_id, text_out)
	response_received.emit(_prompt_id, text_out)
'@
Write-FileUtf8 "$TargetDir\servers\llm\saga_client.gd" $SagaClient

# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# 3. SagaStream (servers/llm/saga_stream.gd) ; fusion v6.35 : anciennement monolithe saga
#    autoload SagaClient repointe ici : pas de class_name (un class_name
#    du meme nom cacherait l autoload), typage strict, ascii sans accents.
# ---------------------------------------------------------------------------
$SagaStream = @'
extends Node
## SagaStream : connecteur cloud saga en flux (server-sent events).
## ce script remplace le fichier derriere l autoload SagaClient via
## build_mandelkraft_saga.ps1 : memes signaux et memes proprietes que
## saga_client.gd (response_received, error_occurred, token_received,
## state_changed ; api_key, default_model, request_timeout,
## generate_completion(prompt_id, prompt, model)). le flux sse envoie une
## ligne data: {json} par fragment ; chaque fragment apporte un delta de
## texte emis par token_received, la reponse complete par response_received
## a la fin du flux. httpclient non bloquant + tls (tls_options.client()),
## poll par frame, decoupage du tampon sur les fins de ligne (octet 10,
## jamais au milieu d une sequence utf8), delai d inactivite 600 s remis a
## zero a chaque fragment. pas de class_name : autoload, acces par
## /root/SagaClient (un class_name du meme nom cacherait l autoload).

signal response_received(prompt_id: String, content: String)
signal error_occurred(error_msg: String)
signal token_received(prompt_id: String, chunk: String)
signal state_changed(active: bool, detail: String)

@export var api_key: String = ""
@export var default_model: String = "gemini-2.0-flash"
@export var request_timeout: float = 60.0
@export var idle_timeout: float = 600.0

const API_HOST: String = "generativelanguage.googleapis.com"
const API_PORT: int = 443
const API_PATH: String = "/v1beta/models/"

var _http: HTTPClient = null
var _state: String = "idle"
var _busy: bool = false
var _prompt_id: String = ""
var _model: String = ""
var _prompt: String = ""
var _key: String = ""
var _full: String = ""
var _idle: float = 0.0
var _buffer: PackedByteArray = PackedByteArray()

func _process(delta: float) -> void:
	if not _busy:
		return
	_idle += delta
	if _idle > idle_timeout:
		_fail("delai depasse sans donnee saga (" + str(int(idle_timeout)) + " s).")
		return
	match _state:
		"connecting":
			_poll_connecting()
		"requesting":
			_poll_requesting()
		"reading":
			_poll_reading()

func generate_completion(prompt_id: String, prompt: String, model: String = "") -> void:
	if _busy:
		error_occurred.emit("client saga occupe : une requete est deja en cours.")
		return
	var key: String = _pick_key()
	if key == "":
		state_changed.emit(false, "cle saga absente (api_key ou SAGA_API_KEY)")
		error_occurred.emit("ERROR: cle api saga absente : remplissez /saga <cle> ou la variable d environnement SAGA_API_KEY.")
		return
	var chosen: String = default_model
	if model != "":
		chosen = model
	var tls: TLSOptions = TLSOptions.client()
	_http = HTTPClient.new()
	var err: int = _http.connect_to_host(API_HOST, API_PORT, tls)
	if err != OK:
		_http = null
		state_changed.emit(false, "connexion saga impossible (" + str(err) + ")")
		error_occurred.emit("ERROR: connexion saga impossible (" + str(err) + ").")
		return
	_prompt_id = prompt_id
	_model = chosen
	_prompt = prompt
	_key = key
	_full = ""
	_idle = 0.0
	_buffer = PackedByteArray()
	_busy = true
	_state = "connecting"
	state_changed.emit(true, "saga : requete en flux vers " + chosen + "...")

func _pick_key() -> String:
	if api_key != "":
		return api_key
	var key: String = OS.get_environment("SAGA_API_KEY")
	if key == "":
		key = OS.get_environment("GEMINI_API_KEY")
	return key

func _poll_connecting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_CONNECTED:
		_send_request()
	elif st == HTTPClient.STATUS_CONNECTING or st == HTTPClient.STATUS_RESOLVING:
		_http.poll()
	else:
		_fail("connexion saga refusee (statut " + str(st) + ").")

func _build_request_path(model: String, key: String) -> String:
	return API_PATH + model + ":streamGenerateContent?alt=sse&key=" + key

func _send_request() -> void:
	var path: String = _build_request_path(_model, _key)
	var payload: Dictionary = {
		"contents": [
			{"role": "user", "parts": [{"text": _prompt}]}
		],
		"generationConfig": {"temperature": 0.2, "maxOutputTokens": 8192}
	}
	var headers: PackedStringArray = PackedStringArray(["Content-Type: application/json", "Accept: text/event-stream"])
	var err: int = _http.request(HTTPClient.METHOD_POST, path, headers, JSON.stringify(payload))
	if err != OK:
		_fail("envoi de la requete saga impossible (" + str(err) + ").")
		return
	_state = "requesting"

func _poll_requesting() -> void:
	var st: int = _http.get_status()
	if st == HTTPClient.STATUS_REQUESTING:
		_http.poll()
		return
	if st == HTTPClient.STATUS_BODY:
		var code: int = _http.get_response_code()
		if code != 200:
			_fail("saga http " + str(code) + " (cle valide ? modele existant ?).")
			return
		_idle = 0.0
		_state = "reading"
		return
	_fail("requete saga interrompue (statut " + str(st) + ").")

func _poll_reading() -> void:
	_http.poll()
	var chunk: PackedByteArray = _http.read_response_body_chunk()
	if chunk.size() > 0:
		_idle = 0.0
		_consume(chunk)
	if not _busy:
		return
	var st: int = _http.get_status()
	if st != HTTPClient.STATUS_BODY:
		_flush_buffer()
		_complete_response()

func _consume(chunk: PackedByteArray) -> void:
	_buffer.append_array(chunk)
	var newline_pos: int = _buffer.rfind(10)
	if newline_pos < 0:
		return
	var usable: PackedByteArray = _buffer.slice(0, newline_pos + 1)
	_buffer = _buffer.slice(newline_pos + 1)
	var text: String = usable.get_string_from_utf8()
	var lines: PackedStringArray = text.split("\n", false)
	for line in lines:
		if not _busy:
			break
		var info: Dictionary = parse_sse_line(line)
		if not bool(info.get("valid", false)):
			continue
		var delta: String = String(info.get("text", ""))
		if delta != "":
			_full += delta
			token_received.emit(_prompt_id, delta)
		if bool(info.get("done", false)):
			_complete_response()
			return

func parse_sse_line(line: String) -> Dictionary:
	## extrait {"valid": bool, "text": String, "done": bool} d une ligne sse.
	## methode pure : testee sans reseau par tests/saga_stream_test.gd.
	var trimmed: String = line.strip_edges()
	if not trimmed.begins_with("data:"):
		return {"valid": false, "text": "", "done": false}
	var raw: String = trimmed.substr(5).strip_edges()
	if raw == "":
		return {"valid": false, "text": "", "done": false}
	var json: JSON = JSON.new()
	if json.parse(raw) != OK:
		return {"valid": false, "text": "", "done": false}
	var root: Dictionary = {}
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return {"valid": false, "text": "", "done": false}
	root = parsed
	var delta: String = ""
	var done: bool = false
	var candidates: Array = root.get("candidates", [])
	if candidates.size() > 0:
		var cand: Dictionary = {}
		var cval: Variant = candidates[0]
		if cval is Dictionary:
			cand = cval
			var finish: String = String(cand.get("finishReason", ""))
			if finish != "":
				done = true
			var content: Dictionary = {}
			var cval2: Variant = cand.get("content", {})
			if cval2 is Dictionary:
				content = cval2
				var parts: Array = content.get("parts", [])
				for p in parts:
					var part: Dictionary = {}
					if p is Dictionary:
						part = p
						delta += String(part.get("text", ""))
	return {"valid": true, "text": delta, "done": done}

func _flush_buffer() -> void:
	if _buffer.size() == 0:
		return
	var text: String = _buffer.get_string_from_utf8()
	_buffer = PackedByteArray()
	var info: Dictionary = parse_sse_line(text)
	if bool(info.get("valid", false)):
		var delta: String = String(info.get("text", ""))
		if delta != "":
			_full += delta
			token_received.emit(_prompt_id, delta)

func _complete_response() -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	state_changed.emit(true, "saga en ligne")
	response_received.emit(_prompt_id, _full)

func _fail(msg: String) -> void:
	if not _busy:
		return
	_busy = false
	_state = "idle"
	_http = null
	state_changed.emit(false, msg)
	error_occurred.emit(msg)
'@
Write-FileUtf8 "$TargetDir\servers\llm\saga_stream.gd" $SagaStream

# ---------------------------------------------------------------------------
# 4. Tests du parseur sse (res://tests/saga_stream_test.gd)
# ---------------------------------------------------------------------------
$SagaStreamTest = @'
extends RefCounted
## Tests du connecteur saga en flux : parseur sse, chemin de requete et
## refus sans cle. aucun reseau : le banc /tests (TOOL run_tests) peut les
## executer sans connexion. chaque methode test_ renvoie "" si le test
## passe, sinon le message d erreur.

var errors: Array = []

func _noter_erreur(msg: String) -> void:
	## recepteur nomme du signal error_occurred (jamais de lambda).
	errors.append(String(msg))

func _make_client() -> Node:
	var script: GDScript = load("res://servers/llm/saga_stream.gd")
	if script == null:
		return null
	return script.new()

func test_sse_delta_texte() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"bonjour\"}]}}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if not bool(info.get("valid", false)):
		return "une ligne sse correcte devrait etre valide"
	if String(info.get("text", "")) != "bonjour":
		return "delta attendu bonjour, obtenu : " + String(info.get("text", ""))
	return ""

func test_sse_fin_de_generation() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"ok\"}]},\"finishReason\":\"STOP\"}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if not bool(info.get("done", false)):
		return "un fragment avec finishReason devrait marquer la fin"
	if String(info.get("text", "")) != "ok":
		return "le texte du fragment final devrait etre conserve"
	return ""

func test_sse_lignes_ignorees() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	if bool(client.parse_sse_line(": keep-alive").get("valid", false)):
		return "un commentaire sse ne devrait pas etre valide"
	if bool(client.parse_sse_line("data: pas du json").get("valid", false)):
		return "un json invalide ne devrait pas etre valide"
	if bool(client.parse_sse_line("event: x").get("valid", false)):
		return "une ligne event ne devrait pas etre valide"
	return ""

func test_sse_fragment_multiparts() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"a\"},{\"text\":\"b\"}]}}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if String(info.get("text", "")) != "ab":
		return "les parts multiples devraient se concatener, obtenu : " + String(info.get("text", ""))
	return ""

func test_chemin_requete_sse() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var path: String = client._build_request_path("gemini-2.0-flash", "ABC")
	if not path.begins_with("/v1beta/models/gemini-2.0-flash:streamGenerateContent"):
		return "chemin sse incorrect : " + path
	if not path.contains("alt=sse"):
		return "le chemin doit demander alt=sse : " + path
	if not path.contains("key=ABC"):
		return "la cle doit etre passee en parametre : " + path
	return ""

func test_cle_absente_refusee() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	client.set("api_key", "")
	OS.set_environment("SAGA_API_KEY", "")
	OS.set_environment("GEMINI_API_KEY", "")
	errors.clear()
	client.error_occurred.connect(_noter_erreur)
	client.generate_completion("t_cle", "coucou")
	if errors.is_empty():
		return "une cle absente devrait emettre error_occurred"
	var msg: String = String(errors[0])
	if not msg.contains("cle"):
		return "le message d erreur devrait mentionner la cle : " + msg
	return ""
'@
Write-FileUtf8 "$TargetDir\tests\saga_stream_test.gd" $SagaStreamTest

# ---------------------------------------------------------------------------
# 5. Bascule idempotente de l autoload SagaClient vers la version en flux.
#    project.godot est ecrit par build_mandelkraft_base.ps1 ; ce patch ne
#    s applique que si l ancienne cible est presente. reversibilite : sans
#    ce monolithe, la base restaure saga_client.gd (non flux).
# ---------------------------------------------------------------------------
$ProjectPath = "$TargetDir\project.godot"
$ProjectPath = $ProjectPath.Replace('\','/')
if (Test-Path -LiteralPath $ProjectPath) {
    $Cfg = [System.IO.File]::ReadAllText($ProjectPath)
    if ($Cfg -match 'SagaClient="\*res://servers/llm/saga_client\.gd"') {
        $NewTarget = 'SagaClient="*res://servers/llm/saga_stream.gd"'
        $Cfg = $Cfg -replace 'SagaClient="\*res://servers/llm/saga_client\.gd"', $NewTarget
        $__DirE = Split-Path -Parent $ProjectPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Cfg -and -not $Cfg.EndsWith("`n")) { $Cfg = $Cfg + "`n" }; [System.IO.File]::WriteAllText($ProjectPath, $Cfg, $Utf8NoBom)
        Write-Host "autoload SagaClient bascule sur le flux sse (saga_stream.gd)." -ForegroundColor Green
    } else {
        Write-Host "autoload SagaClient deja a jour ou absent, project.godot conserve." -ForegroundColor DarkGray
    }
} else {
    Write-Host "[ATTENTION] project.godot absent : lancez build_mandelkraft_base.ps1 en premier." -ForegroundColor Yellow
}
# ---------------------------------------------------------------------------
# 8. retry_budget.gd : budget de tentatives reseau partage
#    (class_name RetryBudget)
# ---------------------------------------------------------------------------
$RetryBudget = @'
class_name RetryBudget
extends RefCounted
## RetryBudget : budget de tentatives pour les appels reseau du routeur
## (ollama, saga). principe : chaque essai consomme un jeton
## (try_take), un succes rend son jeton (refund), les jetons se
## reconstituent avec le temps (remplissage_par_seconde). quand le
## budget est vide, l appelant attend au lieu de marteler le reseau.
## horloge injectable (set_horloge) pour les tests. capacite bornee
## (CAPACITE_MAX). ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const CAPACITE_MAX: int = 64

var capacite: int = 8
var jetons: float = 8.0
var remplissage_par_seconde: float = 1.0

var _horloge: Callable
var _dernier: int = 0

func _init() -> void:
	_horloge = Callable(self, "_horloge_defaut")
	_dernier = int(_horloge.call())

func _horloge_defaut() -> int:
	return int(Time.get_unix_time_from_system())

func set_horloge(h: Callable) -> void:
	_horloge = h
	_dernier = int(_horloge.call())

func set_capacite(c: int) -> void:
	capacite = clampi(c, 1, CAPACITE_MAX)
	jetons = minf(jetons, float(capacite))

func set_remplissage(par_seconde: float) -> void:
	remplissage_par_seconde = clampf(par_seconde, 0.1, 60.0)

func _rafraichir() -> void:
	var maintenant: int = int(_horloge.call())
	var ecoule: float = float(maxi(0, maintenant - _dernier))
	_dernier = maintenant
	jetons = minf(float(capacite), jetons + ecoule * remplissage_par_seconde)

func try_take(n: int = 1) -> bool:
	if n < 1:
		return false
	_rafraichir()
	if jetons >= float(n):
		jetons -= float(n)
		return true
	return false

func refund(n: int = 1) -> void:
	_rafraichir()
	jetons = minf(float(capacite), jetons + float(maxi(0, n)))

func disponible() -> int:
	_rafraichir()
	return int(jetons)

func attendre_suggeree() -> float:
	## secondes a attendre avant le prochain essai si le budget est vide.
	_rafraichir()
	if jetons >= 1.0:
		return 0.0
	if remplissage_par_seconde <= 0.0:
		return 1.0
	return (1.0 - jetons) / remplissage_par_seconde
'@
Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\net\retry_budget.gd" $RetryBudget

# ---------------------------------------------------------------------------
# 9. retry_budget_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$RetryBudgetTest = @'
extends RefCounted
## tests headless de RetryBudget (horloge factaire injectable).
## aucun reseau, aucun thread.

var _tic: int = 1000

func _horloge_test() -> int:
	_tic += 1
	return _tic

func _avancer(secondes: int) -> void:
	_tic += secondes

func _rb() -> RefCounted:
	var rb: RefCounted = load("res://addons/mandelkrafter/ai/net/retry_budget.gd").new()
	rb.call("set_horloge", Callable(self, "_horloge_test"))
	return rb

func test_puiser_jusqua_vide() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 4)
	for i: int in range(4):
		if not bool(rb.call("try_take", 1)):
			return "le jeton " + str(i) + " devrait etre disponible"
	if bool(rb.call("try_take", 1)):
		return "le budget vide ne devrait plus preter"
	if int(rb.call("disponible")) != 0:
		return "budget vide attendu"
	return ""

func test_refund() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 2)
	rb.call("try_take", 2)
	if bool(rb.call("try_take", 1)):
		return "budget vide attendu avant refund"
	rb.call("refund", 1)
	if not bool(rb.call("try_take", 1)):
		return "le jeton rendu devrait etre repris"
	return ""

func test_refund_plafonne() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 3)
	rb.call("try_take", 1)
	rb.call("refund", 10)
	if int(rb.call("disponible")) != 3:
		return "le refund ne devrait pas depasser la capacite"
	return ""

func test_remplissage_temporel() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 8)
	rb.call("set_remplissage", 2.0)
	rb.call("try_take", 8)
	if bool(rb.call("try_take", 1)):
		return "budget vide attendu"
	_avancer(2)
	if not bool(rb.call("try_take", 1)):
		return "2 secondes a 2 jetons/s devraient rendre 4 jetons (1 requis)"
	return ""

func test_gardes() -> String:
	var rb: RefCounted = _rb()
	if bool(rb.call("try_take", 0)):
		return "try_take(0) devrait refuser"
	if bool(rb.call("try_take", -1)):
		return "try_take(-1) devrait refuser"
	rb.call("set_capacite", 100)
	if int(rb.call("disponible")) > 64:
		return "la capacite devrait etre plafonnee a 64"
	return ""

func test_attendre_suggeree() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 2)
	rb.call("set_remplissage", 1.0)
	rb.call("try_take", 2)
	var att: float = float(rb.call("attendre_suggeree"))
	if att < 0.5 or att > 1.5:
		return "attente d environ 1 s attendue, obtenu : " + str(att)
	rb.call("refund", 1)
	if float(rb.call("attendre_suggeree")) != 0.0:
		return "attente nulle attendue avec un jeton disponible"
	return ""

func test_capacite_par_defaut() -> String:
	var rb: RefCounted = _rb()
	if int(rb.call("disponible")) != 8:
		return "8 jetons attendus par defaut"
	return ""
'@

# ---------------------------------------------------------------------------
# 8. circuit_breaker.gd : coupe-circuit reseau (class_name NetBreaker)
# ---------------------------------------------------------------------------
$CircuitBreaker = @'
class_name NetBreaker
extends RefCounted
## CircuitBreaker : coupe-circuit pour les appels reseau du routeur
## (ollama, saga), complement de RetryBudget. etats : ferme (appels
## autorises), ouvert (autorise() refuse apres seuil echecs
## consecutifs), mi_ouvert (une sonde autorisee apres repos_s) :
## succes referme, echec rouvre. horloge injectable (set_horloge)
## pour les tests. ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const SEUIL_MAX: int = 64
const REPOS_MAX: int = 3600

var seuil: int = 3
var repos_s: int = 60
var etat: String = "ferme"
var echecs: int = 0

var _ouvert_a: int = 0
var _horloge: Callable

func _init() -> void:
	_horloge = Callable(self, "_horloge_defaut")

func _horloge_defaut() -> int:
	return int(Time.get_unix_time_from_system())

func set_horloge(h: Callable) -> void:
	_horloge = h

func set_seuil(s: int) -> void:
	seuil = clampi(s, 1, SEUIL_MAX)

func set_repos(s: int) -> void:
	repos_s = clampi(s, 1, REPOS_MAX)

func autorise() -> bool:
	if etat == "ferme":
		return true
	if etat == "ouvert":
		if int(_horloge.call()) - _ouvert_a >= repos_s:
			etat = "mi_ouvert"
			return true
		return false
	return true

func succes() -> void:
	echecs = 0
	etat = "ferme"

func echec() -> void:
	if etat == "mi_ouvert":
		_ouvrir()
		return
	echecs += 1
	if echecs >= seuil:
		_ouvrir()

func _ouvrir() -> void:
	etat = "ouvert"
	echecs = seuil
	_ouvert_a = int(_horloge.call())
'@
Write-FileUtf8 "$TargetDir\addons\mandelkrafter\ai\net\circuit_breaker.gd" $CircuitBreaker

# ---------------------------------------------------------------------------
# 9. net_breaker_test.gd : 7 tests headless (NetBreaker, renomme v6.52)
# ---------------------------------------------------------------------------
$CircuitBreakerTest = @'
extends RefCounted
## tests headless de CircuitBreaker. aucun fichier, aucun reseau.

var _t: int = 1000

func _h() -> int:
	return _t

func _cb(seuil: int, repos: int) -> RefCounted:
	var cb: RefCounted = load("res://addons/mandelkrafter/ai/net/circuit_breaker.gd").new()
	cb.call("set_horloge", Callable(self, "_h"))
	cb.call("set_seuil", seuil)
	cb.call("set_repos", repos)
	return cb

func test_ferme_autorise() -> String:
	var cb: RefCounted = _cb(3, 60)
	if not bool(cb.call("autorise")):
		return "un coupe-circuit neuf devrait autoriser"
	if String(cb.get("etat")) != "ferme":
		return "etat initial attendu : ferme"
	return ""

func test_ouverture_apres_seuil() -> String:
	var cb: RefCounted = _cb(3, 60)
	cb.call("echec")
	cb.call("echec")
	if not bool(cb.call("autorise")):
		return "2 echecs sous le seuil devraient rester autorises"
	cb.call("echec")
	if bool(cb.call("autorise")):
		return "3 echecs devraient ouvrir le circuit"
	if String(cb.get("etat")) != "ouvert":
		return "etat attendu : ouvert"
	return ""

func test_sonde_apres_repos() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	if bool(cb.call("autorise")):
		return "le circuit devrait etre ouvert"
	_t += 60
	if not bool(cb.call("autorise")):
		return "apres le repos, une sonde devrait etre autorisee"
	if String(cb.get("etat")) != "mi_ouvert":
		return "etat attendu : mi_ouvert"
	return ""

func test_succes_referme() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	_t += 60
	cb.call("autorise")
	cb.call("succes")
	if String(cb.get("etat")) != "ferme":
		return "un succes en mi_ouvert devrait refermer"
	if int(cb.get("echecs")) != 0:
		return "le compteur d echecs devrait etre remis a zero"
	return ""

func test_echec_en_sonde_rouvre() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	_t += 60
	cb.call("autorise")
	cb.call("echec")
	if String(cb.get("etat")) != "ouvert":
		return "un echec en mi_ouvert devrait rouvrir"
	if bool(cb.call("autorise")):
		return "le circuit rouvert devrait refuser"
	return ""

func test_succes_reset_compteur() -> String:
	var cb: RefCounted = _cb(3, 60)
	cb.call("echec")
	cb.call("echec")
	cb.call("succes")
	cb.call("echec")
	cb.call("echec")
	if String(cb.get("etat")) == "ouvert":
		return "apres un succes, 2 nouveaux echecs ne devraient pas suffire"
	return ""

func test_clamp_seuil() -> String:
	var cb: RefCounted = _cb(0, 0)
	if int(cb.get("seuil")) < 1:
		return "le seuil devrait etre borne a 1 minimum"
	if int(cb.get("repos_s")) < 1:
		return "le repos devrait etre borne a 1 seconde minimum"
	return ""
'@
Write-FileUtf8 "$TargetDir\tests\net_breaker_test.gd" $CircuitBreakerTest

Write-FileUtf8 "$TargetDir\tests\retry_budget_test.gd" $RetryBudgetTest

# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($ModelRouter, $ModelRouterTest, $BackoffPolicy, $BackoffPolicyTest, $RateLimiter, $RateLimiterTest, $OllamaClient, $SagaClient, $SagaStream, $SagaStreamTest, $RetryBudget, $RetryBudgetTest, $CircuitBreaker, $CircuitBreakerTest)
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
Write-Host "[ROUTERKIT] modules routeur + replis + quotas v6.52 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[ROUTERKIT] branchements : TOOL route_pick (servers v6.22), TOOL backoff_plan (servers v6.31), commande /route (ui v6.22)." -ForegroundColor Green
