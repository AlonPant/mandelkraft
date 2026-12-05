#  v6.43 : decoupage : net_heartbeat et remote_jobs transferes dans netkit.

# ============================================================================
#  v6.42 : FUSION de build_mandelkraft_notifykit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_healthkit.ps1 - MONOLITHE SANTE DES DEPLOIEMENTS v6.18
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/health_kit.gd : HealthKit (class_name, RefCounted) :
#     * rapports d etat de l IDE (sante des deploiements) : RAM
#       disponible en Mo (contrainte 1 Go libre), fps, pid, temps de
#       marche, objets / noeuds / orphelins (Performance), presence du
#       client ollama local ;
#     * verdict OK / ALERTE (seuil RAM 1024 Mo, seuil orphelins 1) ;
#     * rapport lisible multi-lignes pour la console et l agent ;
#     * historique circulaire persiste user://ia/health_history.json
#       (20 instantanes horodates, ecriture atomique tmp puis rename,
#       validation typeof avant cast) ; journalisation via LogKit si
#       present (module absent = silencieux).
#   - tests/test_health_kit.gd : 7 tests headless (structure du rapport,
#     verdict, instantane + historique, rotation, purge, rapport lisible,
#     valeurs reelles positives).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.18 (TOOL
#  health_check, protocole documente).
#  v6.34 : fusion du monolithe heartkit (accord de Jules) : meme domaine
#  sante (HealthKit surveille la sante des deploiements, NetHeartbeat
#  surveille la sante des pairs reseau). Contenu du module et des tests
#  conserve a l identique ; chemin de net_heartbeat.gd inchange : TOOL
#  heart_status et commande /heart inchanges. L ancien
#  build_mandelkraft_heartkit.ps1 doit etre SUPPRIME du dossier generateur.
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

Write-Host "[HEALTHKIT] installation du module sante des deploiements v6.18..." -ForegroundColor Cyan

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
# 1. health_kit.gd : sante des deploiements (class_name HealthKit)
# ---------------------------------------------------------------------------
$HealthKit = @'
class_name HealthKit
extends RefCounted

## rapports d etat de l IDE (sante des deploiements) : RAM disponible en
## Mo (contrainte 1 Go libre), fps, pid, temps de marche, objets / noeuds
## / orphelins (Performance), presence du client ollama local. verdict
## OK / ALERTE. historique circulaire persiste user://ia/health_history.json
## (20 instantanes horodates, ecriture atomique tmp puis rename).

const MAX_HISTORY: int = 20
const SEUIL_RAM_MO: int = 1024
const SEUIL_ORPHELINS: int = 1

var history_path: String = "user://ia/health_history.json"

func health_check() -> Dictionary:
	## instantane de sante : mesures reelles du moteur et du processus.
	var ram: Dictionary = OS.get_memory_info()
	var dispo: int = int(ram.get("available", 0))
	if dispo <= 0:
		dispo = int(ram.get("free", 0))
	var out: Dictionary = {
		"ram_mo": int(dispo / (1024 * 1024)),
		"fps": Engine.get_frames_per_second(),
		"pid": OS.get_process_id(),
		"uptime_s": int(Time.get_ticks_msec() / 1000),
		"objets": Performance.get_monitor(Performance.OBJECT_COUNT),
		"noeuds": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"orphelins": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"ollama": _ollama_state()
	}
	return out

func verdict(check: Dictionary) -> String:
	## verdict de sante : OK, ou ALERTE avec le motif (RAM sous le seuil
	## de 1024 Mo libres, ou noeuds orphelins).
	var ram_mo: int = int(check.get("ram_mo", 0))
	var orphelins: int = int(check.get("orphelins", 0))
	if ram_mo > 0 and ram_mo < SEUIL_RAM_MO:
		return "ALERTE : " + str(ram_mo) + " Mo libres (seuil " + str(SEUIL_RAM_MO) + " Mo)"
	if orphelins >= SEUIL_ORPHELINS:
		return "ALERTE : " + str(orphelins) + " noeud(s) orphelin(s)"
	return "OK"

func report() -> String:
	## rapport lisible multi-lignes (console, fenetre, agent).
	var check: Dictionary = health_check()
	var out: String = "sante de l ide :\n"
	out += "ram disponible : " + str(int(check.get("ram_mo", 0))) + " Mo\n"
	out += "fps : " + str(int(check.get("fps", 0))) + "\n"
	out += "pid : " + str(int(check.get("pid", 0))) + ", marche depuis " + str(int(check.get("uptime_s", 0))) + " s\n"
	out += "objets : " + str(int(check.get("objets", 0))) + ", noeuds : " + str(int(check.get("noeuds", 0))) + ", orphelins : " + str(int(check.get("orphelins", 0))) + "\n"
	out += "client ollama : " + String(check.get("ollama", "inconnu")) + "\n"
	out += "verdict : " + verdict(check)
	return out

func save_snapshot() -> Dictionary:
	## ajoute l instantane courant a l historique circulaire (20 max,
	## ecriture atomique tmp puis rename) et le journalise via LogKit si
	## present.
	var check: Dictionary = health_check()
	var hist: Array = _load_history()
	var entree: Dictionary = {"date": Time.get_datetime_string_from_system(false, true), "check": check, "verdict": verdict(check)}
	hist.append(entree)
	while hist.size() > MAX_HISTORY:
		hist.pop_at(0)
	_persist_history(hist)
	_journalise(entree)
	return check

func history() -> Array:
	## historique des instantanes (du plus ancien au plus recent).
	return _load_history()

func clear() -> bool:
	## supprime l historique persiste.
	if FileAccess.file_exists(history_path):
		DirAccess.remove_absolute(history_path)
		return true
	return false

func _load_history() -> Array:
	## charge l historique (validation typeof avant tout cast).
	if not FileAccess.file_exists(history_path):
		return []
	var f: FileAccess = FileAccess.open(history_path, FileAccess.READ)
	if f == null:
		return []
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_ARRAY:
		return []
	return data

func _persist_history(hist: Array) -> bool:
	## ecriture atomique (tmp puis rename).
	var dir: String = history_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = history_path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(hist))
	f.close()
	if FileAccess.file_exists(history_path):
		DirAccess.remove_absolute(history_path)
	return DirAccess.rename_absolute(tmp, history_path) == OK

func _ollama_state() -> String:
	## presence du client ollama local (autoload) : present / absent.
	var ml: Variant = Engine.get_main_loop()
	var tree: SceneTree = ml as SceneTree
	if tree == null:
		return "inconnu"
	if tree.root.get_node_or_null("OllamaClient") != null:
		return "present"
	return "absent"

func _journalise(entree: Dictionary) -> void:
	## une ligne dans le journal structure (module logkit, silencieux si
	## absent).
	var lk_path: String = "res://addons/mandelkrafter/ai/core/log_kit.gd"
	if not ResourceLoader.exists(lk_path):
		return
	var lk: RefCounted = load(lk_path).new()
	var niveau: String = "info"
	if String(entree.get("verdict", "OK")) != "OK":
		niveau = "warning"
	lk.call("write", niveau, "sante : " + String(entree.get("verdict", "OK")) + " (" + str(int((entree.get("check", {}) as Dictionary).get("ram_mo", 0))) + " Mo libres)")
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/health_kit.gd" $HealthKit

# ---------------------------------------------------------------------------
# 2. test_health_kit.gd : 7 tests headless
# ---------------------------------------------------------------------------
$TestHealth = @'
extends RefCounted

## tests du HealthKit : structure du rapport, verdict, instantane +
## historique, rotation, purge, rapport lisible, valeurs reelles.
## fichier d historique dedie, purge a chaque test.

const TMP_HIST: String = "user://tmp_healthkit_test_historique.json"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/health_kit.gd").new()
	k.set("history_path", TMP_HIST)
	k.call("clear")
	return k

func _purge() -> void:
	if FileAccess.file_exists(TMP_HIST):
		DirAccess.remove_absolute(TMP_HIST)

func test_structure() -> String:
	var k: RefCounted = _make_kit()
	var check: Dictionary = k.call("health_check")
	var cles: Array = ["ram_mo", "fps", "pid", "uptime_s", "objets", "noeuds", "orphelins", "ollama"]
	var i: int = 0
	while i < cles.size():
		if not check.has(cles[i]):
			return "l instantane devrait contenir la cle " + String(cles[i])
		i += 1
	if int(check.get("pid", 0)) <= 0:
		return "le pid du processus devrait etre positif"
	if String(check.get("ollama", "")) == "":
		return "l etat du client ollama devrait etre renseigne"
	k.call("clear")
	return ""

func test_verdict() -> String:
	var k: RefCounted = _make_kit()
	if String(k.call("verdict", {"ram_mo": 4096, "orphelins": 0})) != "OK":
		return "4 Go libres sans orphelin devrait etre OK"
	if not String(k.call("verdict", {"ram_mo": 512, "orphelins": 0})).contains("ALERTE"):
		return "512 Mo libres devrait declencher une alerte"
	if not String(k.call("verdict", {"ram_mo": 4096, "orphelins": 2})).contains("orphelin"):
		return "des noeuds orphelins devraient declencher une alerte"
	if String(k.call("verdict", {})) == "":
		return "un instantane vide devrait rendre un verdict non vide"
	k.call("clear")
	return ""

func test_snapshot_et_history() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_snapshot")
	k.call("save_snapshot")
	var hist: Array = k.call("history")
	if hist.size() != 2:
		return "l historique devrait contenir 2 instantanes"
	var e: Dictionary = hist[0]
	if String(e.get("date", "")) == "":
		return "chaque instantane devrait etre horodate"
	if String(e.get("verdict", "")) == "":
		return "chaque instantane devrait porter un verdict"
	if not FileAccess.file_exists(TMP_HIST):
		return "l historique devrait etre persiste sur disque"
	k.call("clear")
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 23:
		k.call("save_snapshot")
		i += 1
	var hist: Array = k.call("history")
	if hist.size() != 20:
		return "l historique circulaire devrait plafonner a 20, obtenu : " + str(hist.size())
	k.call("clear")
	return ""

func test_purge() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_snapshot")
	if not bool(k.call("clear")):
		return "la purge d un historique existant devrait reussir"
	if bool(k.call("clear")):
		return "la purge d un historique deja vide devrait echouer"
	if (k.call("history") as Array).size() != 0:
		return "l historique devrait etre vide apres purge"
	_purge()
	return ""

func test_rapport_lisible() -> String:
	var k: RefCounted = _make_kit()
	var rep: String = String(k.call("report"))
	if not rep.contains("ram"):
		return "le rapport devrait mentionner la ram"
	if not rep.contains("verdict"):
		return "le rapport devrait se terminer par un verdict"
	if not rep.contains("OK") and not rep.contains("ALERTE"):
		return "le verdict devrait etre OK ou ALERTE"
	k.call("clear")
	return ""

func test_valeurs_reelles() -> String:
	var k: RefCounted = _make_kit()
	var check: Dictionary = k.call("health_check")
	if int(check.get("ram_mo", -1)) < 0:
		return "la ram disponible devrait etre positive ou nulle"
	if int(check.get("uptime_s", -1)) < 0:
		return "le temps de marche devrait etre positif ou nul"
	k.call("clear")
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_health_kit.gd" $TestHealth

# 1. notification_center.gd : notifications priorisees (class_name NotificationCenter)
# ---------------------------------------------------------------------------
$NotificationCenter = @'
class_name NotificationCenter
extends RefCounted
## NotificationCenter : centre de notifications de l IDE. notify(titre,
## detail, priorite, categorie) avec priorite info / avertissement /
## erreur, categorie [a-z0-9_] 32 caracteres, file plafonnee 128
## (pop_front), dedoublonnage de la notification non lue identique
## consecutive, identifiants auto-increments, marquage lu / non lu,
## filtres par categorie et priorite, recherche insensible a la casse,
## compteurs par priorite, horloge injectable. ascii pur, typage strict,
## testable headless.

const MAX_NOTIFS: int = 128
const DETAIL_MAX: int = 200
const NOM_MAX: int = 32
const PRIORITES: Array = ["info", "avertissement", "erreur"]

var horloge: Callable = Callable()

var _notifs: Array = []
var _suivant: int = 1

func _now() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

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

func notify(titre: String, detail: String, priorite: String = "info", categorie: String = "general") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "id": 0, "doublon": false}
	if titre.strip_edges() == "":
		out["error"] = "titre obligatoire"
		return out
	if not PRIORITES.has(priorite):
		out["error"] = "priorite invalide (info, avertissement, erreur) : " + priorite
		return out
	if not _nom_valide(categorie):
		out["error"] = "categorie invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
		return out
	var d: String = detail.substr(0, DETAIL_MAX)
	if not _notifs.is_empty():
		var derniere: Dictionary = _notifs[_notifs.size() - 1] as Dictionary
		if not bool(derniere.get("lue", true)) and String(derniere.get("titre", "")) == titre.strip_edges() and String(derniere.get("detail", "")) == d and String(derniere.get("categorie", "")) == categorie:
			derniere["horodatage"] = _now()
			derniere["priorite"] = priorite
			out["ok"] = true
			out["id"] = int(derniere.get("id", 0))
			out["doublon"] = true
			return out
	if _notifs.size() >= MAX_NOTIFS:
		_notifs.pop_at(0)
	var n: Dictionary = {
		"id": _suivant,
		"titre": titre.strip_edges(),
		"detail": d,
		"priorite": priorite,
		"categorie": categorie,
		"lue": false,
		"horodatage": _now()
	}
	_suivant += 1
	_notifs.append(n)
	out["ok"] = true
	out["id"] = int(n["id"])
	return out

func non_lues() -> int:
	var n: int = 0
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if not bool(d.get("lue", true)):
			n += 1
	return n

func mark_read(id: int) -> bool:
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if int(d.get("id", 0)) == id:
			d["lue"] = true
			return true
	return false

func mark_all_read() -> int:
	var n: int = 0
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if not bool(d.get("lue", true)):
			d["lue"] = true
			n += 1
	return n

func remove(id: int) -> bool:
	for i: int in range(_notifs.size()):
		var d: Dictionary = _notifs[i] as Dictionary
		if int(d.get("id", 0)) == id:
			_notifs.remove_at(i)
			return true
	return false

func list(categorie: String = "", priorite: String = "", lues_seules: bool = false) -> Array:
	## notifications du plus recent au plus ancien, filtres optionnels.
	var out: Array = []
	var i: int = _notifs.size()
	while i > 0:
		i -= 1
		var d: Dictionary = (_notifs[i] as Dictionary).duplicate()
		if categorie != "" and String(d.get("categorie", "")) != categorie:
			continue
		if priorite != "" and String(d.get("priorite", "")) != priorite:
			continue
		if lues_seules and not bool(d.get("lue", false)):
			continue
		out.append(d)
	return out

func search(mot: String) -> Array:
	var m: String = mot.strip_edges().to_lower()
	var out: Array = []
	if m == "":
		return out
	var i: int = _notifs.size()
	while i > 0:
		i -= 1
		var d: Dictionary = (_notifs[i] as Dictionary).duplicate()
		var texte: String = (String(d.get("titre", "")) + " " + String(d.get("detail", ""))).to_lower()
		if texte.contains(m):
			out.append(d)
	return out

func categories() -> Array:
	var vu: Dictionary = {}
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		vu[String(d.get("categorie", ""))] = true
	var out: Array = vu.keys()
	out.sort()
	return out

func compteurs() -> Dictionary:
	var out: Dictionary = {"info": 0, "avertissement": 0, "erreur": 0}
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		var p: String = String(d.get("priorite", "info"))
		if out.has(p):
			out[p] = int(out[p]) + 1
	return out

func clear() -> void:
	_notifs = []

func count() -> int:
	return _notifs.size()

func report() -> String:
	var c: Dictionary = compteurs()
	return "notifications : " + str(_notifs.size()) + " (" + str(non_lues()) + " non lue(s)) ; info " + str(int(c.get("info", 0))) + ", avertissement " + str(int(c.get("avertissement", 0))) + ", erreur " + str(int(c.get("erreur", 0))) + " ; categories : " + ", ".join(categories())
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/notification_center.gd" $NotificationCenter

# ---------------------------------------------------------------------------
# 2. notification_center_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$NotificationCenterTest = @'
extends RefCounted
## tests headless de NotificationCenter (notifykit). horloge injectee pour
## des horodatages deterministes. aucun reseau, aucun thread.

func _nc() -> RefCounted:
	var n: RefCounted = load("res://addons/mandelkrafter/ai/core/notification_center.gd").new()
	n.set("horloge", Callable(self, "_horloge"))
	return n

var _t: int = 1000

func _horloge() -> int:
	_t += 1
	return _t

func test_notify_et_non_lues() -> String:
	var n: RefCounted = _nc()
	var r: Dictionary = n.call("notify", "build termine", "export ok en 42 s", "info", "build")
	if not bool(r.get("ok", false)):
		return "notify refuse : " + String(r.get("error", ""))
	if int(r.get("id", 0)) != 1:
		return "le premier identifiant devrait valoir 1"
	if int(n.call("non_lues")) != 1:
		return "une notification non lue attendue"
	if int(n.call("count")) != 1:
		return "count devrait valoir 1"
	return ""

func test_dedoublonnage_consecutif() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "gel detecte", "fil principal", "erreur", "crash")
	n.call("notify", "gel detecte", "fil principal", "erreur", "crash")
	if int(n.call("count")) != 1:
		return "le doublon consecutif devrait rafraichir l existante"
	var r3: Dictionary = n.call("notify", "gel detecte", "autre detail", "erreur", "crash")
	if not bool(r3.get("ok", false)) or int(n.call("count")) != 2:
		return "un detail different devrait creer une nouvelle notification"
	return ""

func test_gardes() -> String:
	var n: RefCounted = _nc()
	var r1: Dictionary = n.call("notify", "", "detail")
	if bool(r1.get("ok", true)):
		return "un titre vide devrait etre refuse"
	var r2: Dictionary = n.call("notify", "titre", "detail", "urgente")
	if bool(r2.get("ok", true)):
		return "une priorite inconnue devrait etre refusee"
	var r3: Dictionary = n.call("notify", "titre", "detail", "info", "MAUVAIS Nom")
	if bool(r3.get("ok", true)):
		return "une categorie invalide devrait etre refusee"
	if int(n.call("count")) != 0:
		return "aucune notification refusee ne devrait etre ajoutee"
	return ""

func test_detail_tronque() -> String:
	var n: RefCounted = _nc()
	var long: String = ""
	var i: int = 0
	while i < 300:
		long += "a"
		i += 1
	n.call("notify", "titre", long)
	var l: Array = n.call("list")
	var d: Dictionary = l[0] as Dictionary
	if String(d.get("detail", "")).length() != 200:
		return "le detail devrait etre tronque a 200 caracteres"
	return ""

func test_mark_read() -> String:
	var n: RefCounted = _nc()
	var r: Dictionary = n.call("notify", "a", "d")
	var id: int = int(r.get("id", 0))
	if not bool(n.call("mark_read", id)):
		return "mark_read devrait reussir"
	if int(n.call("non_lues")) != 0:
		return "plus de non lue apres mark_read"
	if bool(n.call("mark_read", 999)):
		return "mark_read d un identifiant inconnu devrait echouer"
	n.call("notify", "b", "d")
	if int(n.call("mark_all_read")) != 1:
		return "mark_all_read devrait marquer la nouvelle notification"
	return ""

func test_list_filtres() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "un", "d", "info", "build")
	n.call("notify", "deux", "d", "erreur", "crash")
	n.call("notify", "trois", "d", "info", "crash")
	var tout: Array = n.call("list")
	if tout.size() != 3:
		return "3 notifications attendues"
	var premier: Dictionary = tout[0] as Dictionary
	if String(premier.get("titre", "")) != "trois":
		return "list devrait commencer par la plus recente"
	var crash: Array = n.call("list", "crash")
	if crash.size() != 2:
		return "le filtre categorie devrait rendre 2 notifications"
	var err: Array = n.call("list", "", "erreur")
	if err.size() != 1:
		return "le filtre priorite devrait rendre 1 notification"
	var lues: Array = n.call("list", "", "", true)
	if not lues.is_empty():
		return "aucune notification lue attendue"
	return ""

func test_search_et_categories() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "build termine", "export ok", "info", "build")
	n.call("notify", "memoire basse", "8 Go atteints", "avertissement", "perf")
	if n.call("search", "EXPORT").size() != 1:
		return "la recherche devrait etre insensible a la casse"
	if n.call("search", "inexistant").size() != 0:
		return "aucun resultat attendu pour un mot absent"
	var cats: Array = n.call("categories")
	if cats.size() != 2 or String(cats[0]) != "build":
		return "categories devrait etre triee et dedupliquee"
	return ""

func test_plafond_et_report() -> String:
	var n: RefCounted = _nc()
	var i: int = 0
	while i < 135:
		n.call("notify", "n" + str(i), "d", "info", "flux")
		i += 1
	if int(n.call("count")) != 128:
		return "le plafond de 128 devrait tenir, obtenu : " + str(int(n.call("count")))
	var tout: Array = n.call("list")
	var premier: Dictionary = tout[0] as Dictionary
	if String(premier.get("titre", "")) != "n134":
		return "les plus anciennes devraient avoir ete evincees"
	if not bool(n.call("remove", int(premier.get("id", 0)))):
		return "remove devrait reussir"
	n.call("clear")
	if int(n.call("count")) != 0:
		return "clear devrait vider la file"
	var rep: String = String(n.call("report"))
	if not rep.contains("notifications : 0"):
		return "le report devrait refleter la file vide"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/notification_center_test.gd" $NotificationCenterTest
# ---------------------------------------------------------------------------
# 3. health_webhook.gd : webhooks de sante (class_name HealthWebhooks)
# ---------------------------------------------------------------------------
$HealthWebhook = @'
class_name HealthWebhooks
extends RefCounted
## HealthWebhooks : webhooks de sante des deploiements.
##  - register(nom, url, events) : abonne un webhook a des evenements
##    (deploy, crash, health, mission) ; plafond 8, doublon refuse ;
##  - build_payload(evenement, donnees) : charge utile normalisee (pure) ;
##  - notify(evenement, donnees) : corps JSON par webhook abonne ; sender
##    injectable (Callable (url, corps) -> Dictionary), sinon mise en file
##    sortante plafonnee a 32 (take_outgoing) ;
##  - history plafonnee 32, stats, clear_history.
## typage strict, ascii : AUCUN appel reseau direct dans ce module.

var sender: Callable = Callable()

const MAX_WEBHOOKS: int = 8
const MAX_HISTORY: int = 32
const MAX_OUT: int = 32
const EVENTS: Array = ["deploy", "crash", "health", "mission"]

var _hooks: Dictionary = {}
var _history: Array = []
var _out: Array = []

static var _shared_inst: RefCounted = null

static func shared() -> RefCounted:
	if _shared_inst == null:
		_shared_inst = load("res://addons/mandelkrafter/ai/net/health_webhook.gd").new()
	return _shared_inst

func _nom_valide(nom: String) -> bool:
	if nom.is_empty() or nom.length() > 32:
		return false
	var rx: RegEx = RegEx.new()
	rx.compile("^[a-z0-9_]+$")
	return rx.search(nom) != null

func register(nom: String, url: String, events: Array) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _nom_valide(nom):
		out["error"] = "nom de webhook invalide (a-z, 0-9, _ ; 32 maximum)"
		return out
	var u: String = url.strip_edges()
	if not (u.begins_with("http://") or u.begins_with("https://")) or u.length() > 256:
		out["error"] = "url invalide (http ou https, 256 caracteres maximum)"
		return out
	if _hooks.has(nom):
		out["error"] = "webhook deja enregistre : " + nom
		return out
	if _hooks.size() >= MAX_WEBHOOKS:
		out["error"] = "plafond de webhooks atteint (" + str(MAX_WEBHOOKS) + ")"
		return out
	var abonnements: Array = []
	for e in events:
		var ev: String = String(e)
		if not (EVENTS as Array).has(ev):
			out["error"] = "evenement inconnu : " + ev
			return out
		if not (abonnements as Array).has(ev):
			abonnements.append(ev)
	if (abonnements as Array).is_empty():
		out["error"] = "au moins un evenement est requis"
		return out
	_hooks[nom] = {"url": u, "events": abonnements}
	out["ok"] = true
	return out

func unregister(nom: String) -> bool:
	return _hooks.erase(nom)

func list_webhooks() -> Array:
	var out: Array = []
	for k in _hooks:
		out.append(String(k))
	out.sort()
	return out

func subscribed(evenement: String) -> Array:
	var out: Array = []
	for k in _hooks:
		var h: Dictionary = _hooks[k]
		if (h.get("events", []) as Array).has(evenement):
			out.append(String(k))
	out.sort()
	return out

func build_payload(evenement: String, donnees: Variant) -> Dictionary:
	return {"evenement": evenement, "horodatage": Time.get_datetime_string_from_system(true), "donnees": donnees, "source": "mandelkraft"}

func notify(evenement: String, donnees: Variant) -> Array:
	var resultats: Array = []
	for nom in subscribed(evenement):
		var h: Dictionary = _hooks[nom]
		var url: String = String(h.get("url", ""))
		var corps: String = JSON.stringify(build_payload(evenement, donnees))
		var entree: Dictionary = {"nom": nom, "url": url, "evenement": evenement, "ok": false, "erreur": ""}
		if sender.is_valid():
			var r: Variant = sender.call(url, corps)
			if r is Dictionary:
				var rd: Dictionary = r
				entree["ok"] = bool(rd.get("ok", false))
				entree["erreur"] = String(rd.get("error", ""))
			else:
				entree["ok"] = bool(r)
		else:
			if _out.size() < MAX_OUT:
				_out.append({"nom": nom, "url": url, "corps": corps})
			entree["erreur"] = "mise en file sortante (aucun sender injecte)"
		resultats.append(entree)
		_history.append(entree)
		while _history.size() > MAX_HISTORY:
			_history.remove_at(0)
	return resultats

func take_outgoing() -> Array:
	var copie: Array = _out.duplicate(true)
	_out.clear()
	return copie

func history() -> Array:
	return _history.duplicate(true)

func clear_history() -> void:
	_history.clear()

func stats() -> Dictionary:
	return {"webhooks": _hooks.size(), "decisions": _history.size(), "en_file": _out.size()}
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/net/health_webhook.gd" $HealthWebhook

# ---------------------------------------------------------------------------
# 4. tests/health_webhook_test.gd : 8 tests headless (sender injectable).
# ---------------------------------------------------------------------------
$HealthWebhookTest = @'
extends RefCounted
## tests de HealthWebhooks : enregistrement, refus, abonnements, notify
## avec sender injectable, file sortante, historique et stats. aucun reseau.

var _urls_recues: Array = []

func _sender(url: String, corps: String) -> Dictionary:
	_urls_recues.append(url)
	return {"ok": true, "error": "", "corps": corps}

func _hw() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/net/health_webhook.gd").new()

func test_register_et_liste() -> String:
	var h: RefCounted = _hw()
	var r: Dictionary = h.call("register", "surveillance", "https://exemple.local/hook", ["deploy", "health"])
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + String(r.get("error", ""))
	var noms: Array = h.call("list_webhooks")
	if (noms as Array).size() != 1 or String(noms[0]) != "surveillance":
		return "liste de webhooks attendue : surveillance"
	return ""

func test_register_refus() -> String:
	var h: RefCounted = _hw()
	h.call("register", "surveillance", "https://exemple.local/hook", ["deploy"])
	var dbl: Dictionary = h.call("register", "surveillance", "https://exemple.local/autre", ["deploy"])
	if bool(dbl.get("ok", true)):
		return "un doublon de webhook devrait etre refuse"
	var url: Dictionary = h.call("register", "autre", "ftp://exemple.local", ["deploy"])
	if bool(url.get("ok", true)):
		return "une url non http devrait etre refusee"
	var ev: Dictionary = h.call("register", "autre", "https://exemple.local", ["inconnu"])
	if bool(ev.get("ok", true)):
		return "un evenement inconnu devrait etre refuse"
	var vide: Dictionary = h.call("register", "autre", "https://exemple.local", [])
	if bool(vide.get("ok", true)):
		return "un abonnement vide devrait etre refuse"
	var nom: Dictionary = h.call("register", "Nom Invalide", "https://exemple.local", ["deploy"])
	if bool(nom.get("ok", true)):
		return "un nom invalide devrait etre refuse"
	return ""

func test_plafond_webhooks() -> String:
	var h: RefCounted = _hw()
	var i: int = 0
	while i < 8:
		var r: Dictionary = h.call("register", "hook_" + str(i), "https://exemple.local/" + str(i), ["deploy"])
		if not bool(r.get("ok", false)):
			return "les 8 premiers webhooks devraient passer : " + String(r.get("error", ""))
		i += 1
	var trop: Dictionary = h.call("register", "hook_en_trop", "https://exemple.local/x", ["deploy"])
	if bool(trop.get("ok", true)):
		return "le 9e webhook devrait etre refuse (plafond 8)"
	if not bool(h.call("unregister", "hook_0")):
		return "le retrait d un webhook devrait reussir"
	if not bool(h.call("register", "hook_en_trop", "https://exemple.local/x", ["deploy"])):
		return "apres retrait un nouveau webhook devrait passer"
	return ""

func test_subscribed() -> String:
	var h: RefCounted = _hw()
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("register", "sante_hook", "https://exemple.local/s", ["health", "deploy"])
	var dep: Array = h.call("subscribed", "deploy")
	if (dep as Array).size() != 2:
		return "2 webhooks abonnes a deploy attendus"
	var hea: Array = h.call("subscribed", "health")
	if (hea as Array).size() != 1 or String(hea[0]) != "sante_hook":
		return "sante_hook seul attendu sur health"
	if not (h.call("subscribed", "crash") as Array).is_empty():
		return "aucun abonne a crash attendu"
	return ""

func test_build_payload() -> String:
	var h: RefCounted = _hw()
	var p: Dictionary = h.call("build_payload", "deploy", {"version": "1.2.3"})
	if String(p.get("evenement", "")) != "deploy":
		return "evenement attendu dans le payload"
	if String(p.get("source", "")) != "mandelkraft":
		return "source mandelkraft attendue"
	if String(p.get("horodatage", "")).is_empty():
		return "horodatage attendu"
	var d: Dictionary = p.get("donnees", {})
	if String(d.get("version", "")) != "1.2.3":
		return "donnees transmises attendues"
	return ""

func test_notify_sender() -> String:
	var h: RefCounted = _hw()
	h.set("sender", Callable(self, "_sender"))
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy", "crash"])
	var res: Array = h.call("notify", "deploy", {"etat": "ok"})
	if (res as Array).size() != 1:
		return "1 notification attendue"
	var e: Dictionary = res[0]
	if not bool(e.get("ok", false)):
		return "le sender injectable devrait avoir ete appele"
	if (_urls_recues as Array).size() != 1 or String(_urls_recues[0]) != "https://exemple.local/d":
		return "l url du webhook abonne devrait etre appelee"
	if (h.call("notify", "health", {}) as Array).size() != 0:
		return "aucune notification attendue sans abonne a health"
	return ""

func test_file_sortante() -> String:
	var h: RefCounted = _hw()
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("notify", "deploy", {"etat": "ok"})
	var file: Array = h.call("take_outgoing")
	if (file as Array).size() != 1:
		return "1 corps en file sortante attendu"
	var e: Dictionary = file[0]
	if String(e.get("url", "")) != "https://exemple.local/d":
		return "l url devrait accompagner le corps en file"
	if String(e.get("corps", "")).find("deploy") < 0:
		return "le corps JSON devrait contenir l evenement"
	if not (h.call("take_outgoing") as Array).is_empty():
		return "la file devrait etre videe apres take_outgoing"
	return ""

func test_history_et_stats() -> String:
	var h: RefCounted = _hw()
	h.set("sender", Callable(self, "_sender"))
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("notify", "deploy", {})
	h.call("notify", "deploy", {})
	var hist: Array = h.call("history")
	if (hist as Array).size() != 2:
		return "2 entrees d historique attendues"
	var s: Dictionary = h.call("stats")
	if int(s.get("webhooks", 0)) != 1 or int(s.get("decisions", 0)) != 2:
		return "stats incoherentes : " + str(s)
	h.call("clear_history")
	if not (h.call("history") as Array).is_empty():
		return "l historique devrait etre vide apres clear_history"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/health_webhook_test.gd" $HealthWebhookTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($HealthKit, $TestHealth, $NotificationCenter, $NotificationCenterTest, $HealthWebhook, $HealthWebhookTest)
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
Write-Host "[HEALTHKIT] modules sante + coeur reseau + taches distantes v6.38 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[HEALTHKIT] branchements : TOOLs health_check (servers v6.18) et heart_status (servers v6.20), commande /heart (ui v6.20)." -ForegroundColor Green
