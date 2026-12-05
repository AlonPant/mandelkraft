#  v6.44 : journalkit absorbe (traces horodatees).
#  v6.44 : liveops absorbe (exploitation).
# ============================================================================
#  build_mandelkraft_telemkit.ps1 - MONOLITHE OBSERVABILITE v6.36
#  v6.36 : fusion du monolithe logkit (accord de Jules) : meme domaine
#  observabilite : le journal structure LogKit rejoint la telemetrie et les
#  compteurs ; modules et tests inchanges, chemins inchanges. L ancien
#  build_mandelkraft_logkit.ps1 doit etre SUPPRIME du dossier de build.
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/telemetry.gd : TelemTelemetry (class_name, RefCounted) :
#     * telemetrie de l IDE : tampons circulaires PRE-ALLOUES par metrique
#       (fenetre 256 echantillons, ecriture O(1), AUCUNE allocation par
#       enregistrement), compteurs entiers, moyennes par fenetre glissante ;
#     * instance partagee par static shared() (motif heavy_runner) :
#       l interface et les TOOLs voient les MEMES compteurs ; metriques
#       standard fps et ram_mo declarees a la creation ;
#     * plafond 16 metriques + 16 compteurs, instantane snapshot(),
#       rapport lisible report(), vidage JSON atomique user:// seul
#       (tmp puis rename), reset par metrique.
#   - tests/telemetry_test.gd : 7 tests headless (declaration et
#     enregistrement, bouclage du tampon circulaire, compteurs, metrique
#     inconnue, plafond 16, instantane, vidage atomique).
#  v6.33 (tout le contenu v6.19 conserve, aucune regression) : fusion
#     accordee par Jules : metricskit -> telemkit (meme domaine
#     observabilite : la telemetrie et les compteurs d activite se
#     consultent cote a cote) ; sections 3 et 4 ajoutees.
#  branche dans l IDE par build_mandelkraft_ui.ps1 v6.19 (/telem, releve
#  automatique fps / ram toutes les 60 images) et build_mandelkraft_servers
#  .ps1 v6.19 (TOOL telem_snapshot).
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

Write-Host "[TELEMKIT] installation du module telemetrie + metriques v6.33..." -ForegroundColor Cyan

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
# 1. telemetry.gd : tampons circulaires de metriques (class_name TelemTelemetry)
# ---------------------------------------------------------------------------
$TelemTelemetry = @'
class_name TelemTelemetry
extends RefCounted

## telemetrie de l IDE : tampons circulaires pre-alloues par metrique
## (fenetre 256 echantillons, ecriture O(1), aucune allocation par
## enregistrement), compteurs entiers, moyennes par fenetre glissante,
## instantane et vidage JSON atomique. instance partagee par static
## shared() : l interface et les TOOLs voient les MEMES compteurs.
## PIEGE EVITE : les PackedFloat64Array passent par valeur en Godot 4,
## chaque tampon modifie est reecrit dans le dictionnaire.
## typage strict, ascii.

const MAX_METRIQUES: int = 16
const MAX_COMPTEURS: int = 16
const FENETRE: int = 256
const TMP_SUFFIX: String = ".tmp"

static var _shared_inst: TelemTelemetry = null

static func shared() -> TelemTelemetry:
	## instance unique partagee (motif heavy_runner) : metriques standard
	## fps et ram_mo declarees a la creation.
	if _shared_inst == null:
		_shared_inst = TelemTelemetry.new()
		_shared_inst.declare("fps")
		_shared_inst.declare("ram_mo")
	return _shared_inst

var _buffers: Dictionary = {}
var _cursors: Dictionary = {}
var _counts: Dictionary = {}
var _counters: Dictionary = {}

func declare(nom: String) -> bool:
	## declare une metrique (tampon circulaire pre-alloue, rempli de zeros).
	var n: String = nom.strip_edges()
	if n == "":
		return false
	if _buffers.has(n):
		return true
	if _buffers.size() >= MAX_METRIQUES:
		return false
	var buf: PackedFloat64Array = PackedFloat64Array()
	buf.resize(FENETRE)
	_buffers[n] = buf
	_cursors[n] = 0
	_counts[n] = 0
	return true

func record(nom: String, valeur: float) -> bool:
	## enregistre un echantillon (ecriture O(1), bouclage automatique).
	if not _buffers.has(nom):
		return false
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	buf[cur] = valeur
	_buffers[nom] = buf
	_cursors[nom] = (cur + 1) % FENETRE
	_counts[nom] = int(_counts[nom]) + 1
	return true

func counter(nom: String, delta: int = 1) -> int:
	## incremente un compteur entier (cree a la premiere utilisation).
	var n: String = nom.strip_edges()
	if n == "":
		return -1
	if not _counters.has(n):
		if _counters.size() >= MAX_COMPTEURS:
			return -1
		_counters[n] = 0
	_counters[n] = int(_counters[n]) + delta
	return int(_counters[n])

func counter_value(nom: String) -> int:
	return int(_counters.get(nom, 0))

func count(nom: String) -> int:
	return int(_counts.get(nom, 0))

func last(nom: String) -> float:
	if not _buffers.has(nom) or int(_counts[nom]) == 0:
		return 0.0
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	return buf[(cur - 1 + FENETRE) % FENETRE]

func mean(nom: String, fenetre: int = FENETRE) -> float:
	if not _buffers.has(nom):
		return 0.0
	var total: int = int(_counts[nom])
	if total == 0:
		return 0.0
	var n: int = mini(mini(fenetre, total), FENETRE)
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	var somme: float = 0.0
	var i: int = 0
	while i < n:
		somme += buf[(cur - 1 - i + 2 * FENETRE) % FENETRE]
		i += 1
	return somme / float(n)

func snapshot() -> Dictionary:
	## instantane complet : {nom: {moyenne, dernier, echantillons, compteur}}.
	var out: Dictionary = {}
	for cle in _buffers.keys():
		var nom: String = String(cle)
		out[nom] = {"moyenne": mean(nom), "dernier": last(nom), "echantillons": count(nom)}
	for cle2 in _counters.keys():
		var nom2: String = String(cle2)
		if out.has(nom2):
			(out[nom2] as Dictionary)["compteur"] = int(_counters[cle2])
		else:
			out[nom2] = {"compteur": int(_counters[cle2])}
	return out

func report() -> String:
	## instantane lisible (interface et TOOL).
	var snap: Dictionary = snapshot()
	var lignes: PackedStringArray = PackedStringArray()
	for cle in snap.keys():
		var nom: String = String(cle)
		var e: Dictionary = snap[cle]
		if (e as Dictionary).has("compteur"):
			lignes.append(nom + " : compteur " + str(int((e as Dictionary)["compteur"])))
		else:
			lignes.append(nom + " : dernier " + String.num(float((e as Dictionary).get("dernier", 0.0)), 1) + ", moyenne " + String.num(float((e as Dictionary).get("moyenne", 0.0)), 1) + ", " + str(int((e as Dictionary).get("echantillons", 0))) + " echantillon(s)")
	if lignes.size() == 0:
		return "telemetrie vide (aucune metrique enregistree)"
	return "\n".join(lignes)

func dump(path: String) -> Dictionary:
	## vidage JSON atomique (tmp puis rename), confinement user://.
	var out: Dictionary = {"ok": false, "error": "", "path": "", "metriques": 0}
	var p: String = path.strip_edges()
	if p == "" or not p.begins_with("user://"):
		out["error"] = "chemin refuse : user:// seul"
		return out
	var f: FileAccess = FileAccess.open(p + TMP_SUFFIX, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + p
		return out
	f.store_string(JSON.stringify(snapshot()))
	f.close()
	DirAccess.remove_absolute(p)
	var err: int = DirAccess.rename_absolute(p + TMP_SUFFIX, p)
	if err != OK:
		out["error"] = "renommage impossible : " + p
		return out
	out["ok"] = true
	out["path"] = p
	out["metriques"] = snapshot().size()
	return out

func reset(nom: String) -> bool:
	## remet a zero une metrique (tampon, curseur et compteur d echantillons).
	if not _buffers.has(nom):
		return false
	var buf: PackedFloat64Array = _buffers[nom]
	var i: int = 0
	while i < FENETRE:
		buf[i] = 0.0
		i += 1
	_buffers[nom] = buf
	_cursors[nom] = 0
	_counts[nom] = 0
	return true

func metrics() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for cle in _buffers.keys():
		out.append(String(cle))
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/telemetry.gd" $TelemTelemetry

# ---------------------------------------------------------------------------
# 2. tests/telemetry_test.gd : 7 tests headless (instance isolee, dossier
#    user://tmp_telemetry_test/ nettoye).
# ---------------------------------------------------------------------------
$TelemetryTest = @'
extends RefCounted
## tests de TelemTelemetry : declaration, bouclage du tampon circulaire,
## compteurs, metrique inconnue, plafond, instantane, vidage atomique.

const TMP: String = "user://tmp_telemetry_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP + "telemetry.json")
	DirAccess.remove_absolute(TMP)

func _init() -> void:
	_clean()

func test_declare_et_record() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if not bool(t.call("declare", "fps")):
		return "la declaration devrait reussir"
	if not bool(t.call("record", "fps", 60.0)):
		return "l enregistrement devrait reussir"
	if float(t.call("last", "fps")) != 60.0:
		return "dernier echantillon attendu 60.0"
	if int(t.call("count", "fps")) != 1:
		return "un echantillon attendu"
	return ""

func test_anneau() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "m")
	var i: int = 0
	while i < 266:
		t.call("record", "m", float(i))
		i += 1
	if int(t.call("count", "m")) != 256:
		return "le tampon devrait etre sature a 256 echantillons"
	if float(t.call("last", "m")) != 265.0:
		return "dernier echantillon attendu 265.0"
	var moyenne: float = float(t.call("mean", "m"))
	if moyenne < 137.0 or moyenne > 138.0:
		return "moyenne des 256 derniers (10 a 265) attendue 137.5 : " + String.num(moyenne, 2)
	var moyenne10: float = float(t.call("mean", "m", 10))
	if moyenne10 < 260.0 or moyenne10 > 261.0:
		return "moyenne de la fenetre 10 (256 a 265) attendue 260.5 : " + String.num(moyenne10, 2)
	return ""

func test_compteur() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if int(t.call("counter", "erreurs")) != 1:
		return "premier increment attendu 1"
	if int(t.call("counter", "erreurs", 4)) != 5:
		return "increment de 4 attendu, total 5"
	if int(t.call("counter_value", "erreurs")) != 5:
		return "valeur de compteur attendue 5"
	return ""

func test_metrique_inconnue() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	if bool(t.call("record", "absente_xyz", 1.0)):
		return "l enregistrement d une metrique inconnue devrait echouer"
	if float(t.call("last", "absente_xyz")) != 0.0:
		return "dernier attendu 0.0 pour une metrique inconnue"
	if float(t.call("mean", "absente_xyz")) != 0.0:
		return "moyenne attendue 0.0 pour une metrique inconnue"
	if int(t.call("reset", "absente_xyz")) != 0:
		return "le reset d une metrique inconnue devrait echouer"
	return ""

func test_plafond() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	var i: int = 0
	while i < 16:
		if not bool(t.call("declare", "metrique_" + str(i))):
			return "la declaration " + str(i) + " devrait reussir"
		i += 1
	if bool(t.call("declare", "metrique_16")):
		return "la 17e metrique devrait etre refusee (plafond 16)"
	return ""

func test_instantane() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "fps")
	t.call("record", "fps", 60.0)
	t.call("counter", "sauvegardes", 2)
	var snap: Dictionary = t.call("snapshot")
	if not snap.has("fps"):
		return "fps attendu dans l instantane"
	if not snap.has("sauvegardes"):
		return "sauvegardes attendu dans l instantane"
	var e: Dictionary = snap["fps"]
	if int(e.get("echantillons", 0)) != 1:
		return "un echantillon attendu pour fps"
	return ""

func test_dump() -> String:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/telemetry.gd").new()
	t.call("declare", "fps")
	t.call("record", "fps", 60.0)
	var r1: Dictionary = t.call("dump", "res://interdit.json")
	if bool(r1.get("ok", true)):
		return "un vidage hors user:// devrait etre refuse"
	DirAccess.make_dir_recursive_absolute(TMP)
	var r2: Dictionary = t.call("dump", TMP + "telemetry.json")
	if not bool(r2.get("ok", false)):
		return "vidage attendu ok : " + String(r2.get("error", ""))
	var f: FileAccess = FileAccess.open(TMP + "telemetry.json", FileAccess.READ)
	if f == null:
		return "le fichier vide devrait exister"
	var parse: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parse) != TYPE_DICTIONARY:
		return "le vidage devrait etre un json valide"
	if not (parse as Dictionary).has("fps"):
		return "fps attendu dans le vidage"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/telemetry_test.gd" $TelemetryTest

# ---------------------------------------------------------------------------
# 3. metrics_store.gd : compteurs d activite par evenement (class_name MetricsStore)
# ---------------------------------------------------------------------------
$MetricsStore = @'
class_name MetricsStore
extends RefCounted
## MetricsStore : compteurs d activite par evenement + historique horodate.
## record(evenement, quantite 1-1000), counter(evenement), events triee,
## top(n) par compte decroissant, recent(n) historique plafonne 256, reset,
## report. persistance automatique user://ia/metrics.json atomique (tmp puis
## rename), fichier corrompu = store vide. evenement [a-z0-9_] 32 caracteres,
## plafond 64 evenements. horloge injectable. distinct de telemkit
## (telemetrie systeme). aucun reseau, aucun arbre de scene : testable
## headless. ascii pur, typage strict.

const MAX_EVENEMENTS: int = 64
const MAX_HISTORIQUE: int = 256
const CHEMIN: String = "user://ia/metrics.json"

var _horloge: Callable = Callable()
var _compteurs: Dictionary = {}
var _historique: Array = []

func set_horloge(h: Callable) -> void:
	_horloge = h

func _t() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func record(evenement: String, quantite: int = 1) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var nom: String = evenement.strip_edges()
	if nom == "" or nom.length() > 32:
		out["error"] = "evenement invalide (1 a 32 caracteres)"
		return out
	for j: int in range(nom.length()):
		var c: int = nom.unicode_at(j)
		if not ((c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95):
			out["error"] = "evenement limite a [a-z0-9_]"
			return out
	if not _compteurs.has(nom) and _compteurs.size() >= MAX_EVENEMENTS:
		out["error"] = "plafond d evenements atteint (" + str(MAX_EVENEMENTS) + ")"
		return out
	var q: int = clampi(quantite, 1, 1000)
	_compteurs[nom] = int(_compteurs.get(nom, 0)) + q
	_historique.append({"evenement": nom, "quantite": q, "quand": _t()})
	if _historique.size() > MAX_HISTORIQUE:
		_historique.pop_at(0)
	_save()
	out["ok"] = true
	return out

func counter(evenement: String) -> int:
	return int(_compteurs.get(evenement, 0))

func events() -> Array:
	var out: Array = _compteurs.keys()
	out.sort()
	return out

func top(n: int) -> Array:
	var out: Array = []
	for k in _compteurs:
		out.append({"evenement": String(k), "compte": int(_compteurs[k])})
	out.sort_custom(Callable(self, "_tri_compte"))
	if n >= 0 and n < out.size():
		out = out.slice(0, n)
	return out

func _tri_compte(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("compte", 0)) > int(b.get("compte", 0))

func recent(n: int) -> Array:
	var out: Array = _historique.duplicate(true)
	out.reverse()
	if n >= 0 and n < out.size():
		out = out.slice(0, n)
	return out

func reset() -> void:
	_compteurs = {}
	_historique = []
	_save()

func _save() -> void:
	DirAccess.make_dir_recursive_absolute("user://ia")
	var tmp: String = CHEMIN + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"compteurs": _compteurs, "historique": _historique}))
	f.close()
	DirAccess.remove_absolute(CHEMIN)
	DirAccess.rename_absolute(tmp, CHEMIN)

func reload() -> void:
	_compteurs = {}
	_historique = []
	if not FileAccess.file_exists(CHEMIN):
		return
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		_compteurs = (donnees as Dictionary).get("compteurs", {}) as Dictionary
		_historique = (donnees as Dictionary).get("historique", []) as Array

func report() -> String:
	var lignes: Array = []
	for e in top(10):
		var ed: Dictionary = e as Dictionary
		lignes.append(String(ed.get("evenement", "")) + " : " + str(int(ed.get("compte", 0))))
	if lignes.is_empty():
		return "metriques : aucun evenement."
	return "metriques : " + " ; ".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/metrics_store.gd" $MetricsStore

# ---------------------------------------------------------------------------
# 4. metrics_store_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$MetricsStoreTest = @'
extends RefCounted
## tests de MetricsStore : 8 tests headless.

const CHEMIN: String = "user://ia/metrics.json"

func _ms() -> RefCounted:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/core/metrics_store.gd").new()
	m.call("reset")
	return m

func _wipe() -> void:
	DirAccess.remove_absolute(CHEMIN)

func test_record_et_counter() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "fichiers_ecrits")
	m.call("record", "fichiers_ecrits", 3)
	if m.call("counter", "fichiers_ecrits") != 4:
		return "le compteur devrait valoir 4"
	if m.call("counter", "inconnu") != 0:
		return "un evenement inconnu devrait valoir 0"
	return ""

func test_top_trie() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "a", 1)
	m.call("record", "b", 5)
	m.call("record", "c", 3)
	var t: Array = m.call("top", 2)
	if t.size() != 2:
		return "top 2 attendu"
	if String((t[0] as Dictionary).get("evenement", "")) != "b":
		return "le compte le plus eleve devrait venir en premier"
	if String((t[1] as Dictionary).get("evenement", "")) != "c":
		return "le second devrait suivre l ordre decroissant"
	return ""

func test_evenement_invalide() -> String:
	_wipe()
	var m: RefCounted = _ms()
	if bool((m.call("record", "MAJUSCULE") as Dictionary).get("ok", true)):
		return "les majuscules devraient etre refusees"
	if bool((m.call("record", "avec espace") as Dictionary).get("ok", true)):
		return "les espaces devraient etre refuses"
	if bool((m.call("record", "") as Dictionary).get("ok", true)):
		return "un evenement vide devrait etre refuse"
	return ""

func test_plafond_evenements() -> String:
	_wipe()
	var m: RefCounted = _ms()
	var i: int = 0
	while i < 64:
		m.call("record", "ev_" + str(i))
		i += 1
	var r: Dictionary = m.call("record", "ev_deborde")
	if bool(r.get("ok", true)):
		return "le 65e evenement devrait etre refuse"
	return ""

func test_historique_plafonne() -> String:
	_wipe()
	var m: RefCounted = _ms()
	var i2: int = 0
	while i2 < 260:
		m.call("record", "boucle")
		i2 += 1
	if (m.call("recent", -1) as Array).size() != 256:
		return "l historique devrait etre plafonne a 256"
	var premiers: Array = m.call("recent", 1)
	if int((premiers[0] as Dictionary).get("quand", 0)) == 0:
		return "l historique devrait etre horodate"
	return ""

func test_persistance() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "persiste", 7)
	var m2: RefCounted = load("res://addons/mandelkrafter/ai/core/metrics_store.gd").new()
	m2.call("reload")
	if m2.call("counter", "persiste") != 7:
		return "le compteur devrait survivre a une nouvelle instance"
	return ""

func test_fichier_corrompu() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute("user://ia")
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var m: RefCounted = _ms()
	if m.call("counter", "persiste") != 0:
		return "un fichier corrompu devrait donner un store vide"
	var r: Dictionary = m.call("record", "recree")
	if not bool(r.get("ok", false)):
		return "le store devrait se recreer apres corruption"
	return ""

func test_reset_et_report() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "x", 2)
	m.call("reset")
	if m.call("counter", "x") != 0:
		return "apres reset les compteurs devraient etre vides"
	var texte: String = String(m.call("report"))
	if not texte.contains("aucun evenement"):
		return "le rapport devrait signaler l absence d evenements"
	m.call("record", "y")
	if not String(m.call("report")).contains("y : 1"):
		return "le rapport devrait lister les evenements"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/metrics_store_test.gd" $MetricsStoreTest
# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# 5. log_kit.gd : journal structure (class_name LogKit) ; fusion v6.36 : anciennement monolithe logkit
# ---------------------------------------------------------------------------
$LogKit = @'
class_name LogKit
extends RefCounted

## journal structure de l IDE : niveaux debug/info/warning/error, horodatage
## et identifiant de thread sur chaque entree. tampon circulaire en memoire
## (croissance lineaire impossible, contrainte 1 Go libre) et persistance
## append (une ligne JSON par entree, jamais de reecriture complete du
## fichier). lecture filtree par niveau avec limite.

const MAX_MEMORY: int = 500
const MAX_LINE: int = 2000
const LEVELS: Array = ["debug", "info", "warning", "error"]

var log_path: String = "user://ia/journal.log"
var min_level: int = 0
var _ring: Array = []

func write(level: String, message: String) -> Dictionary:
	## ecrit une entree horodatee (niveau valide requis). rend
	## {ok, filtre, entree} ou {ok: false, error}.
	if not LEVELS.has(level):
		return {"ok": false, "error": "niveau inconnu : " + level}
	var idx: int = LEVELS.find(level)
	if idx < min_level:
		return {"ok": true, "filtre": true}
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	var entry: Dictionary = {"ts": stamp, "niveau": level, "thread": OS.get_thread_caller_id(), "msg": message.substr(0, MAX_LINE)}
	_ring.append(entry)
	if _ring.size() > MAX_MEMORY:
		_ring.pop_at(0)
	_append_disk(entry)
	return {"ok": true, "filtre": false, "entree": entry}

func read(niveau_min: String, limite: int) -> Array:
	## dernieres entrees de niveau >= niveau_min (copie, du plus ancien
	## au plus recent). limite bornee 1-100.
	var idx_min: int = LEVELS.find(niveau_min)
	if idx_min < 0:
		idx_min = 0
	var n: int = clampi(limite, 1, 100)
	var out: Array = []
	var i: int = _ring.size()
	while i > 0 and out.size() < n:
		i -= 1
		var e: Dictionary = _ring[i]
		if LEVELS.find(String(e.get("niveau", "debug"))) >= idx_min:
			out.push_front(e)
	return out

func entry_count() -> int:
	## nombre d entrees en memoire (tampon circulaire).
	return _ring.size()

func stats() -> String:
	## etat du journal : entrees en memoire, taille du fichier disque.
	var taille: int = 0
	if FileAccess.file_exists(log_path):
		var f: FileAccess = FileAccess.open(log_path, FileAccess.READ)
		if f != null:
			taille = int(f.get_length())
			f.close()
	return "journal : " + str(_ring.size()) + " entree(s) en memoire, " + str(taille) + " octets sur disque, niveau minimal " + String(LEVELS[clampi(min_level, 0, LEVELS.size() - 1)])

func clear() -> void:
	## vide le tampon et supprime le fichier de journal.
	_ring.clear()
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(log_path)

func _append_disk(entry: Dictionary) -> void:
	## append d une ligne JSON (READ_WRITE + seek_end si le fichier existe,
	## WRITE sinon) : jamais de reecriture complete.
	var f: FileAccess = null
	if FileAccess.file_exists(log_path):
		f = FileAccess.open(log_path, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
	else:
		f = FileAccess.open(log_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(entry) + "\n")
	f.close()
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/log_kit.gd" $LogKit

# ---------------------------------------------------------------------------
# 6. test_log_kit.gd : 6 tests headless
# ---------------------------------------------------------------------------
$TestLog = @'
extends RefCounted

## tests du LogKit : ecriture, niveaux, filtre, rotation, lecture,
## persistance. fichier de journal dedie, supprime a chaque test.

const TMP_LOG: String = "user://tmp_logkit_test_journal.log"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/log_kit.gd").new()
	k.set("log_path", TMP_LOG)
	k.call("clear")
	return k

func test_write_et_ring() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("write", "info", "demarrage du banc")
	if not bool(r.get("ok", false)) or bool(r.get("filtre", true)):
		return "l ecriture info devrait aboutir sans filtre"
	if int(k.call("entry_count")) != 1:
		return "le tampon devrait contenir 1 entree"
	var e: Dictionary = r.get("entree", {})
	if String(e.get("niveau", "")) != "info" or String(e.get("msg", "")) != "demarrage du banc":
		return "l entree devrait conserver le niveau et le message"
	if int(e.get("thread", -1)) < 0:
		return "l entree devrait porter un identifiant de thread"
	k.call("clear")
	return ""

func test_niveau_inconnu() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("write", "critique", "test")
	if bool(r.get("ok", true)):
		return "un niveau inconnu devrait etre refuse"
	if not String(r.get("error", "")).contains("niveau inconnu"):
		return "l erreur devrait nommer le probleme"
	k.call("clear")
	return ""

func test_filtre_niveau() -> String:
	var k: RefCounted = _make_kit()
	k.set("min_level", 2)
	var r: Dictionary = k.call("write", "debug", "bruit")
	if not bool(r.get("ok", false)) or not bool(r.get("filtre", false)):
		return "un debug sous le niveau minimal devrait etre filtre"
	if int(k.call("entry_count")) != 0:
		return "une entree filtree ne devrait pas entrer dans le tampon"
	var r2: Dictionary = k.call("write", "warning", "alerte")
	if bool(r2.get("filtre", true)):
		return "un warning au niveau minimal devrait passer"
	k.call("clear")
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 505:
		k.call("write", "info", "ligne " + str(i))
		i += 1
	if int(k.call("entry_count")) != 500:
		return "le tampon circulaire devrait plafonner a 500"
	var dernieres: Array = k.call("read", "info", 1)
	if dernieres.size() != 1 or not String((dernieres[0] as Dictionary).get("msg", "")).contains("ligne 504"):
		return "la derniere entree devrait etre conservee"
	k.call("clear")
	return ""

func test_lecture() -> String:
	var k: RefCounted = _make_kit()
	k.call("write", "debug", "un")
	k.call("write", "warning", "deux")
	k.call("write", "error", "trois")
	var tous: Array = k.call("read", "debug", 10)
	if tous.size() != 3:
		return "la lecture debug devrait rendre 3 entrees"
	var graves: Array = k.call("read", "warning", 10)
	if graves.size() != 2:
		return "la lecture warning devrait rendre 2 entrees"
	var une: Array = k.call("read", "error", 10)
	if une.size() != 1 or String((une[0] as Dictionary).get("msg", "")) != "trois":
		return "la lecture error devrait rendre la bonne entree"
	k.call("clear")
	return ""

func test_persistance() -> String:
	var k: RefCounted = _make_kit()
	k.call("write", "info", "premiere")
	k.call("write", "info", "seconde")
	if not FileAccess.file_exists(TMP_LOG):
		return "le fichier de journal devrait exister apres ecriture"
	var f: FileAccess = FileAccess.open(TMP_LOG, FileAccess.READ)
	if f == null:
		return "le fichier de journal devrait etre lisible"
	var contenu: String = f.get_as_text()
	f.close()
	if not contenu.contains("premiere") or not contenu.contains("seconde"):
		return "les deux entrees devraient etre persistees en append"
	if not contenu.contains("niveau"):
		return "chaque ligne devrait etre un objet JSON structure"
	k.call("clear")
	if FileAccess.file_exists(TMP_LOG):
		return "clear devrait supprimer le fichier de journal"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_log_kit.gd" $TestLog

# 1. LiveLog (addons/mandelkrafter/ai/tools/live_log.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. les sources sont une variable surchargeable pour les tests
#    (aucun journal reel en test).
# ---------------------------------------------------------------------------
$LiveLog = @'
class_name LiveLog
extends RefCounted
## LiveLog : lecture des journaux de l IDE et du moteur pour l agent.
##  - tail(chemin, lignes) : extrait des N dernieres lignes d un journal,
##    tronque a MAX_CHARS (aucune reponse geante dans le contexte) ;
##  - read_sources(filtre_erreurs) : lit toutes les sources declarees,
##    optionnellement reduites aux seules lignes d erreur ;
##  - errors_of(texte) : fonction pure de filtrage (ERROR, ECHEC,
##    SCRIPT ERROR, Parse Error).
## les sources sont une variable surchargeable pour les tests.
## typage strict, ascii.

const MAX_LINES: int = 200
const MAX_CHARS: int = 12000

var sources: Dictionary = {
	"session": "res://../final_log.txt",
	"session_user": "user://final_log.txt",
	"projet": "res://../project_final_log.txt",
	"moteur": "user://logs/godot.log"
}

func tail(path: String, lines: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "text": ""}
	var p: String = path.strip_edges()
	if p == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(p):
		out["error"] = "journal introuvable : " + p
		return out
	var n: int = clampi(lines, 1, MAX_LINES)
	var f: FileAccess = FileAccess.open(p, FileAccess.READ)
	if f == null:
		out["error"] = "lecture impossible : " + p
		return out
	var all: PackedStringArray = f.get_as_text().split("\n")
	f.close()
	var start: int = maxi(0, all.size() - n)
	var kept: PackedStringArray = PackedStringArray()
	var i: int = start
	while i < all.size():
		kept.append(all[i])
		i += 1
	var text: String = "\n".join(kept)
	if text.length() > MAX_CHARS:
		text = text.substr(text.length() - MAX_CHARS)
	out["ok"] = true
	out["text"] = text
	return out

func read_sources(filter_errors: bool) -> Dictionary:
	var out: Dictionary = {"ok": true, "error": "", "parts": {}}
	for key in sources.keys():
		var k: String = String(key)
		var path: String = String(sources[k])
		if not FileAccess.file_exists(path):
			continue
		var t: Dictionary = tail(path, MAX_LINES)
		if not bool(t.get("ok", false)):
			continue
		var text: String = String(t.get("text", ""))
		if filter_errors:
			text = errors_of(text)
			if text == "":
				continue
		(out["parts"] as Dictionary)[k] = text
	if (out["parts"] as Dictionary).is_empty():
		(out["parts"] as Dictionary)["info"] = "aucun journal disponible"
	return out

func errors_of(text: String) -> String:
	var kept: PackedStringArray = PackedStringArray()
	for line in text.split("\n"):
		var l: String = line
		if l.contains("ERROR") or l.contains("error") or l.contains("ECHEC") or l.contains("SCRIPT ERROR") or l.contains("Parse Error"):
			kept.append(l)
	return "\n".join(kept)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/live_log.gd" $LiveLog

# ---------------------------------------------------------------------------
# 2. BatchExec (addons/mandelkrafter/ai/tools/batch_exec.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. handlers injectes : aucun autoload requis en test.
# ---------------------------------------------------------------------------
$BatchExec = @'
class_name BatchExec
extends RefCounted
## BatchExec : execution ATOMIQUE d une liste d operations.
## chaque operation = {"outil": String, "target": String, "args": Dictionary}
## ; les handlers sont fournis par un dictionnaire de Callables injecte :
##  - exec(operation) -> Dictionary {ok, error} : applique l operation ;
##  - snapshot(target) -> Variant : instantane AVANT la premiere operation
##    qui touche la cible ;
##  - restore(target, instantane) -> Dictionary {ok, error}.
## au premier echec : plus aucune operation n est executee, tous les
## instantanes sont restaurees, le bilan porte failed_index et rolled_back.
## handlers injectes : testable headless sans autoload ni reseau.
## typage strict, ascii.

func run(ops: Array, handlers: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": true, "error": "", "executed": 0, "results": [], "failed_index": -1, "rolled_back": false}
	if ops.is_empty():
		out["ok"] = false
		out["error"] = "aucune operation fournie"
		return out
	if not handlers.has("exec") or not handlers.has("snapshot") or not handlers.has("restore"):
		out["ok"] = false
		out["error"] = "handlers requis absents (exec, snapshot, restore)"
		return out
	var exec: Callable = handlers["exec"]
	var snapshots: Dictionary = {}
	var i: int = 0
	while i < ops.size():
		var op_v: Variant = ops[i]
		if not (op_v is Dictionary):
			out["ok"] = false
			out["failed_index"] = i
			out["error"] = "operation " + str(i) + " : dictionnaire attendu"
			break
		var op: Dictionary = op_v
		var target: String = String(op.get("target", ""))
		if target != "" and not snapshots.has(target):
			snapshots[target] = handlers["snapshot"].call(target)
		var res: Variant = exec.call(op)
		var resd: Dictionary = {"ok": false, "error": "reponse invalide du handler"}
		if res is Dictionary:
			resd = res
		(out["results"] as Array).append(resd)
		if not bool(resd.get("ok", false)):
			out["ok"] = false
			out["failed_index"] = i
			out["error"] = "operation " + str(i) + " (" + String(op.get("outil", "?")) + ") : " + String(resd.get("error", ""))
			break
		out["executed"] = i + 1
		i += 1
	if not bool(out["ok"]):
		var restored: bool = true
		for target in snapshots.keys():
			var r: Variant = handlers["restore"].call(String(target), snapshots[target])
			if (r is Dictionary) and not bool((r as Dictionary).get("ok", false)):
				restored = false
		out["rolled_back"] = true
		if restored:
			out["error"] += " | retour arriere : ok"
		else:
			out["error"] += " | retour arriere : PARTIEL"
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/batch_exec.gd" $BatchExec

# ---------------------------------------------------------------------------
# 3. PathGuard (addons/mandelkrafter/ai/tools/path_guard.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. pur refcounted : utilisable depuis un thread du pool.
# ---------------------------------------------------------------------------
$PathGuard = @'
class_name PathGuard
extends RefCounted
## PathGuard : confinement des ecritures de l agent (correctif du motif
## d alerte GHSA-p5x8-v25q-qw69 du projet Godot AI : une ecriture confinee
## ne doit jamais sortir des racines autorisees, meme par remontee "..").
##  - normalize : antislash -> slash, double slashes reduites ;
##  - is_confined(chemin, racines) : aucune remontee hors racine ("..")
##    ET le chemin normalise commence par une des racines ;
##  - check_write(chemin, racines, protections) : refus hors racines et
##    refus des chemins proteges (.godot/, project.godot par defaut).
## typage strict, ascii.

const PROTECTED_DEFAULT: Array = [".godot/", "project.godot"]

func normalize(path: String) -> String:
	var p: String = path.strip_edges().replace("\\", "/")
	while p.contains("//"):
		p = p.replace("//", "/")
	return p

func is_confined(path: String, roots: PackedStringArray) -> bool:
	var p: String = normalize(path)
	if p == "":
		return false
	var parts: PackedStringArray = p.split("/", false)
	var depth: int = 0
	for part in parts:
		if part == "..":
			depth -= 1
		elif part != ".":
			depth += 1
		if depth < 0:
			return false
	var found: bool = false
	for r in roots:
		var root: String = normalize(String(r))
		if root != "" and p.begins_with(root):
			found = true
	return found

func check_write(path: String, roots: PackedStringArray, protected_parts: Array = PROTECTED_DEFAULT) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var p: String = normalize(path)
	if not is_confined(p, roots):
		out["error"] = "ecriture hors des racines autorisees : " + p
		return out
	for pr in protected_parts:
		if p.contains(String(pr)):
			out["error"] = "chemin protege : " + String(pr)
			return out
	out["ok"] = true
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/path_guard.gd" $PathGuard

# ---------------------------------------------------------------------------
# 4. tests/live_log_test.gd : 4 tests headless (dossier temporaire nettoye).
# ---------------------------------------------------------------------------
$LiveLogTest = @'
extends RefCounted
## tests de LiveLog : tail sur fichier absent, extrait des dernieres
## lignes, filtrage des erreurs, sources sans journal. aucun reseau.

const TMP_DIR: String = "user://tmp_live_log_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP_DIR + "journal.txt")
	DirAccess.remove_absolute(TMP_DIR)

func _write_journal(lines: int) -> String:
	DirAccess.make_dir_recursive_absolute(TMP_DIR)
	var path: String = TMP_DIR + "journal.txt"
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var i: int = 0
	while i < lines:
		f.store_string("ligne " + str(i) + "\n")
		i += 1
	f.close()
	return path

func test_tail_fichier_absent() -> String:
	_clean()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var r: Dictionary = m.call("tail", TMP_DIR + "absent.txt", 10)
	_clean()
	if bool(r.get("ok", true)):
		return "un journal absent devrait echouer"
	if not String(r.get("error", "")).contains("introuvable"):
		return "l erreur devrait mentionner le journal introuvable"
	return ""

func test_tail_extrait() -> String:
	_clean()
	var path: String = _write_journal(30)
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var r: Dictionary = m.call("tail", path, 10)
	_clean()
	if not bool(r.get("ok", false)):
		return "tail attendu ok : " + String(r.get("error", ""))
	var text: String = String(r.get("text", ""))
	if not text.contains("ligne 29"):
		return "la derniere ligne devrait etre presente"
	if text.contains("ligne 5\n"):
		return "les vieilles lignes ne devraient pas etre dans l extrait"
	return ""

func test_filtrage_erreurs() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var texte: String = "INFO: demarrage\nERROR: parse impossible\nligne banale\nECHEC test x\n"
	var r: String = m.call("errors_of", texte)
	if not r.contains("ERROR") or not r.contains("ECHEC"):
		return "les lignes d erreur devraient etre conservees"
	if r.contains("banale") or r.contains("demarrage"):
		return "les lignes normales devraient etre filtrees"
	return ""

func test_sources_vides() -> String:
	_clean()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	m.set("sources", {"essai": TMP_DIR + "absent.txt"})
	var r: Dictionary = m.call("read_sources", true)
	_clean()
	if not bool(r.get("ok", false)):
		return "read_sources sans journal devrait rester ok"
	if not ((r.get("parts", {}) as Dictionary).has("info")):
		return "une info devrait signaler l absence de journal"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/live_log_test.gd" $LiveLogTest

# ---------------------------------------------------------------------------
# 5. tests/batch_exec_test.gd : 4 tests headless (handlers factices).
# ---------------------------------------------------------------------------
$BatchExecTest = @'
extends RefCounted
## tests de BatchExec sur des handlers factices : handlers absents refuses,
## liste vide refusee, sequence reussie, retour arriere au premier echec.

class FakeHandlers extends RefCounted:
	var calls: Array = []
	var fail_on: int = -1
	var files: Dictionary = {}
	func exec(op: Dictionary) -> Dictionary:
		calls.append(op)
		if calls.size() - 1 == fail_on:
			return {"ok": false, "error": "echec simule"}
		return {"ok": true, "error": ""}
	func snapshot(target: String) -> String:
		return String(files.get(target, ""))
	func restore(target: String, content: String) -> Dictionary:
		files[target] = content
		return {"ok": true, "error": ""}

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/batch_exec.gd").new()

func test_handlers_absents() -> String:
	var m: RefCounted = _make()
	var r: Dictionary = m.call("run", [{"outil": "x"}], {})
	if bool(r.get("ok", true)):
		return "des handlers absents devraient etre refusses"
	if not String(r.get("error", "")).contains("handlers"):
		return "l erreur devrait mentionner les handlers"
	return ""

func test_liste_vide() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	var r: Dictionary = m.call("run", [], {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if bool(r.get("ok", true)):
		return "une liste vide devrait etre refusee"
	if int(h.calls.size()) != 0:
		return "aucune operation ne devrait etre executee"
	return ""

func test_sequence_reussie() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	var ops: Array = [{"outil": "a", "target": "res://x.gd"}, {"outil": "b", "target": "res://y.gd"}]
	var r: Dictionary = m.call("run", ops, {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if not bool(r.get("ok", false)):
		return "sequence attendue ok : " + String(r.get("error", ""))
	if int(r.get("executed", 0)) != 2:
		return "2 operations executees attendues"
	if bool(r.get("rolled_back", true)):
		return "aucun retour arriere attendu"
	return ""

func test_retour_arriere() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	h.fail_on = 1
	var ops: Array = [{"outil": "a", "target": "res://x.gd"}, {"outil": "b", "target": "res://y.gd"}, {"outil": "c", "target": "res://z.gd"}]
	var r: Dictionary = m.call("run", ops, {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if bool(r.get("ok", true)):
		return "la sequence devrait echouer a l operation 1"
	if int(r.get("failed_index", -1)) != 1:
		return "failed_index attendu : 1"
	if int(r.get("executed", -1)) != 1:
		return "seule l operation 0 devrait etre comptee executee"
	if not bool(r.get("rolled_back", false)):
		return "un retour arriere est attendu"
	if int(h.calls.size()) != 2:
		return "l operation 2 ne devrait pas avoir ete executee"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/batch_exec_test.gd" $BatchExecTest

# ---------------------------------------------------------------------------
# 6. tests/path_guard_test.gd : 4 tests headless (aucun disque).
# ---------------------------------------------------------------------------
$PathGuardTest = @'
extends RefCounted
## tests de PathGuard : confinement simple, remontee refusee, hors racines,
## protection de project.godot. aucun disque, aucun reseau.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_guard.gd").new()

func test_confinement_ok() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("is_confined", "res://workspace/x.gd", PackedStringArray(["res://"]))):
		return "un chemin sous res:// devrait etre confine"
	return ""

func test_remontee_refusee() -> String:
	var m: RefCounted = _make()
	if bool(m.call("is_confined", "res://../secret.txt", PackedStringArray(["res://"]))):
		return "une remontee par .. devrait etre refusee"
	if bool(m.call("is_confined", "res://a/../../secret.txt", PackedStringArray(["res://"]))):
		return "une double remontee devrait etre refusee"
	return ""

func test_hors_racines() -> String:
	var m: RefCounted = _make()
	if bool(m.call("is_confined", "user://autre/x.txt", PackedStringArray(["res://", "user://ia/"]))):
		return "un chemin hors des racines devrait etre refuse"
	if not bool(m.call("is_confined", "user://ia/souvenirs/x.json", PackedStringArray(["res://", "user://ia/"]))):
		return "un chemin sous user://ia/ devrait etre confine"
	return ""

func test_protection_project() -> String:
	var m: RefCounted = _make()
	var roots: PackedStringArray = PackedStringArray(["res://"])
	var r1: Dictionary = m.call("check_write", "res://project.godot", roots)
	if bool(r1.get("ok", true)):
		return "project.godot devrait etre protege"
	var r2: Dictionary = m.call("check_write", "res://.godot/cache.txt", roots)
	if bool(r2.get("ok", true)):
		return "le dossier .godot devrait etre protege"
	var r3: Dictionary = m.call("check_write", "res://scripts/x.gd", roots)
	if not bool(r3.get("ok", false)):
		return "un script ordinaire devrait passer : " + String(r3.get("error", ""))
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/path_guard_test.gd" $PathGuardTest

Write-Host "[LIVEOPS] Module pret (live_log + batch_exec + path_guard + 12 tests ; TOOLs logs_read et batch_execute a brancher par le monolithe servers)." -ForegroundColor Green

# 1. journal_store.gd : journal de bord horodate (class_name JournalStore)
# ---------------------------------------------------------------------------
$JournalStore = @'
class_name JournalStore
extends RefCounted

## journal de bord horodate de l agent : add, list, by_tag, search, remove,
## clear, export markdown ; persistance atomique user://ia/journal.json,
## fichier absent ou corrompu = journal vide. aucun reseau, aucun arbre de
## scene.

const PLAFOND: int = 256
const MAX_TEXTE: int = 2000

var _items: Array = []
var _id_suivant: int = 1
var _horloge: Callable = Callable()
var chemin_fichier: String = "user://ia/journal.json"

func _init() -> void:
	load_user()

func _maintenant() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func add(texte: String, tags: String = "") -> Dictionary:
	if texte.strip_edges() == "":
		return {"ok": false, "error": "texte vide", "id": 0}
	var contenu: String = texte
	if contenu.length() > MAX_TEXTE:
		contenu = contenu.substr(0, MAX_TEXTE)
	var props: Array = []
	for morceau in tags.split(","):
		var mot: String = String(morceau).strip_edges().to_lower()
		if mot != "" and not props.has(mot):
			props.append(mot)
	var id: int = _id_suivant
	_id_suivant += 1
	_items.append({"id": id, "date": _maintenant(), "texte": contenu, "tags": props})
	while _items.size() > PLAFOND:
		_items.pop_at(0)
	_sauver()
	return {"ok": true, "error": "", "id": id}

func list(n: int = 20) -> Array:
	var limite: int = clampi(n, 1, PLAFOND)
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0 and sorties.size() < limite:
		sorties.append(_items[i])
		i -= 1
	return sorties

func by_tag(tag: String) -> Array:
	var cible: String = tag.strip_edges().to_lower()
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		if cible != "" and (e.get("tags", []) as Array).has(cible):
			sorties.append(e)
		i -= 1
	return sorties

func search(mot: String) -> Array:
	var mot_bas: String = mot.to_lower()
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		var tags_txt: String = ",".join(e.get("tags", []) as Array)
		if mot_bas == "" or String(e.get("texte", "")).to_lower().contains(mot_bas) or tags_txt.contains(mot_bas):
			sorties.append(e)
		i -= 1
	return sorties

func remove(id: int) -> bool:
	for i: int in range(_items.size()):
		var e: Dictionary = _items[i] as Dictionary
		if int(e.get("id", 0)) == id:
			_items.remove_at(i)
			_sauver()
			return true
	return false

func clear() -> void:
	_items.clear()
	_sauver()

func count() -> int:
	return _items.size()

func export_markdown(chemin: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + chemin, "total": 0}
	f.store_string("# journal de bord\n\n")
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		var ligne: String = "- [" + str(int(e.get("id", 0))) + "] " + String(e.get("texte", ""))
		var tags: Array = e.get("tags", []) as Array
		if tags.size() > 0:
			ligne += " (" + ", ".join(tags) + ")"
		f.store_string(ligne + "\n")
		i -= 1
	f.close()
	return {"ok": true, "error": "", "total": _items.size()}

func load_user() -> void:
	_items.clear()
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var contenu: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(contenu)
	if donnees is Array:
		for e in donnees:
			var d: Dictionary = e
			_items.append(d)
			var idv: int = int(d.get("id", 0))
			if idv >= _id_suivant:
				_id_suivant = idv + 1

func _sauver() -> void:
	var tmp: String = chemin_fichier + ".tmp"
	DirAccess.make_dir_recursive_absolute(chemin_fichier.get_base_dir())
	var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if fw == null:
		return
	fw.store_string(JSON.stringify(_items))
	fw.close()
	DirAccess.remove_absolute(chemin_fichier)
	DirAccess.rename_absolute(tmp, chemin_fichier)

func report() -> String:
	var tags: Dictionary = {}
	for i: int in range(_items.size()):
		var e: Dictionary = _items[i] as Dictionary
		for t in e.get("tags", []) as Array:
			tags[String(t)] = int(tags.get(String(t), 0)) + 1
	return str(_items.size()) + " entree(s) (plafond " + str(PLAFOND) + "), " + str(tags.size()) + " tag(s) distinct(s), fichier : " + chemin_fichier
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/journal_store.gd" $JournalStore

# ---------------------------------------------------------------------------
# 2. tests/journal_store_test.gd : 8 tests headless (dossier isole nettoye).
# ---------------------------------------------------------------------------
$JournalStoreTest = @'
extends RefCounted
## tests de JournalStore : add et ordre, vide refuse, tags plies,
## plafond, recherche et filtre par tag, remove, persistance et corrompu,
## export markdown et rapport. aucun reseau.

const TMP_DIR: String = "user://mk_journalkit_test"

func _store() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/journal_store.gd").new()
	s.set("chemin_fichier", TMP_DIR + "/journal.json")
	s.call("load_user")
	return s

var _t: int = 5000

func _horloge() -> int:
	_t += 1
	return _t

func _store_horloge() -> RefCounted:
	var s: RefCounted = _store()
	s.set("_horloge", Callable(self, "_horloge"))
	return s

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

func test_add_et_ordre() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	var r1: Dictionary = s.call("add", "premiere entree", "travail")
	var r2: Dictionary = s.call("add", "deuxieme entree", "")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "les ajouts devraient reussir"
	var l: Array = s.call("list", 10)
	if l.size() != 2:
		return "2 entrees attendues"
	var premier: Dictionary = l[0] as Dictionary
	if int(premier.get("id", 0)) != int(r2.get("id", 0)):
		return "la plus recente entree devrait venir en premier"
	_wipe()
	return ""

func test_vide_refuse() -> String:
	_wipe()
	var s: RefCounted = _store()
	var r: Dictionary = s.call("add", "   ", "")
	if bool(r.get("ok", true)):
		return "un texte vide devrait etre refuse"
	if not String(r.get("error", "")).contains("vide"):
		return "l erreur devrait etre explicite"
	if int(s.call("count")) != 0:
		return "aucune entree ne devrait exister"
	_wipe()
	return ""

func test_tags_plies() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree taguee", " Trav , travail , ,URGENT ")
	var l: Array = s.call("by_tag", "travail")
	if l.size() != 1:
		return "le tag plie en minuscules devrait filtrer une entree"
	var e: Dictionary = l[0] as Dictionary
	var tags: Array = e.get("tags", [])
	if tags.size() != 2:
		return "les tags vides et doublons devraient partir, obtenu : " + str(tags.size())
	if String(tags[1]) != "urgent":
		return "le tag urgent devrait etre plie en minuscules"
	_wipe()
	return ""

func test_plafond() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	for i: int in range(260):
		s.call("add", "entree " + str(i), "")
	if int(s.call("count")) != 256:
		return "le plafond de 256 devrait tenir"
	var l: Array = s.call("list", 256)
	var derniere: Dictionary = l[l.size() - 1] as Dictionary
	if not String(derniere.get("texte", "")).contains("entree 3"):
		return "les plus anciennes devraient partir d abord"
	_wipe()
	return ""

func test_recherche() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "correction du shader", "travail")
	s.call("add", "reunion de suivi", "reunion")
	var l: Array = s.call("search", "SHADER")
	if l.size() != 1:
		return "la recherche devrait etre insensible a la casse"
	var lt: Array = s.call("search", "reunion")
	if lt.size() != 2:
		return "la recherche devrait couvrir le texte ET les tags"
	_wipe()
	return ""

func test_remove() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	var r: Dictionary = s.call("add", "entree a retirer", "")
	if not s.call("remove", int(r.get("id", 0))):
		return "remove devrait reussir pour un id connu"
	if bool(s.call("remove", 9999)):
		return "remove devrait echouer pour un id inconnu"
	if int(s.call("count")) != 0:
		return "l entree devrait avoir disparu"
	_wipe()
	return ""

func test_persistance_et_corrompu() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree persistee", "travail")
	var s2: RefCounted = _store()
	if int(s2.call("count")) != 1:
		return "une nouvelle instance devrait relire le journal"
	DirAccess.make_dir_recursive_absolute(TMP_DIR)
	var f: FileAccess = FileAccess.open(TMP_DIR + "/journal.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var s3: RefCounted = _store()
	if int(s3.call("count")) != 0:
		return "un fichier corrompu devrait donner un journal vide"
	_wipe()
	return ""

func test_export_et_rapport() -> String:
	_wipe()
	var s: RefCounted = _store_horloge()
	s.call("add", "entree exportee", "travail,urgent")
	var ex: Dictionary = s.call("export_markdown", TMP_DIR + "/export/journal.md")
	if not bool(ex.get("ok", false)):
		return "l export markdown devrait reussir"
	if int(ex.get("total", 0)) != 1:
		return "l export devrait compter 1 entree"
	var f: FileAccess = FileAccess.open(TMP_DIR + "/export/journal.md", FileAccess.READ)
	if f == null:
		return "le fichier exporte devrait exister"
	var txt: String = f.get_as_text()
	f.close()
	if not txt.contains("entree exportee") or not txt.contains("travail, urgent"):
		return "l export devrait contenir le texte et les tags"
	var rep: String = String(s.call("report"))
	if not rep.contains("1 entree"):
		return "le rapport devrait compter les entrees"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/journal_store_test.gd" $JournalStoreTest

# ---------------------------------------------------------------------------
# 7. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($TelemTelemetry, $TelemetryTest, $MetricsStore, $MetricsStoreTest, $LogKit, $TestLog, $BatchExec, $BatchExecTest, $LiveLog, $LiveLogTest, $PathGuard, $PathGuardTest, $JournalStore, $JournalStoreTest)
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
Write-Host "[TELEMKIT] module telemetrie + metriques + journal structure v6.36 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[TELEMKIT] branchements : /telem (ui v6.19), TOOL telem_snapshot (servers v6.19), TOOL metrics_report (servers v6.26), commande /metrics et menu 49 (ui v6.26)." -ForegroundColor Green
