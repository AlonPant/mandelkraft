# ============================================================================
#  v6.42 : FUSION de build_mandelkraft_backupkit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_rollbackkit.ps1 - MONOLITHE ROLLBACK v6.28
#  (RETOUR ARRIERE APRES 3 ESSAIS IDENTIQUES EN ECHEC, PONT SUR PROOFLOOP)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/rollback_store.gd : RollbackStore
#     (class_name, RefCounted) : garde-fou d ecriture de l agent.
#     snapshot(chemin, contenu) enregistre l etat d un fichier AVANT
#     modification (plafond 8 instantanes par fichier, 64 fichiers,
#     empreinte sha256 HashingContext, horloge injectable).
#     note_failure(chemin, empreinte) transmet l echec au pont ProofLoop
#     (monolithe proofkit, injectable) ; rollback_needed(chemin, empreinte)
#     renvoie vrai quand la boucle de preuve signale 3 essais IDENTIQUES
#     en echec (should_try_alternative) ET qu un instantane existe :
#     l agent doit alors restaurer au lieu de re-essayer la meme
#     strategie. restore(chemin) RENVOIE le contenu de l instantane le
#     plus recent SANS ecrire (convention historykit : l appelant ecrit),
#     consomme l instantane restaure ; snapshots(chemin) metadonnees,
#     fichiers triee, count, clear, clear_all, report. aucun reseau :
#     testable headless.
#   - tests/rollback_store_test.gd : 8 tests headless (dont un pont reel
#     sur ProofLoop du monolithe proofkit).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.28 (TOOLs
#  rollback_snapshot et rollback_restore) et par build_mandelkraft_ui.ps1
#  v6.28 (commande /rollback, element de menu 57).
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

#  v6.32 : fusion du monolithe proofkit (accord de Jules) : meme domaine,
#  la boucle de preuve et le retour arriere (RollbackStore ponte deja
#  ProofLoop : 3 essais identiques en echec = restauration). Contenu du
#  module et des tests conserve a l identique ; chemin de proof_loop.gd
#  inchange : TOOLs proof_note et heart_status (servers) et commande
#  /proof (ui) inchanges. L ancien build_mandelkraft_proofkit.ps1 doit
#  etre SUPPRIME du dossier generateur.
Write-Host "[ROLLBACKKIT] installation du module rollback v6.32..." -ForegroundColor Cyan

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
# 1. rollback_store.gd : instantanes + pont ProofLoop (class_name RollbackStore)
# ---------------------------------------------------------------------------
$RollbackStore = @'
class_name RollbackStore
extends RefCounted
## RollbackStore : garde-fou d ecriture de l agent. snapshot(chemin,
## contenu) memorise l etat d un fichier AVANT modification (plafond
## 8 instantanes par fichier, 64 fichiers, empreinte sha256, horloge
## injectable). note_failure(chemin, empreinte) transmet l echec au pont
## ProofLoop (injectable) ; rollback_needed(chemin, empreinte) renvoie
## vrai quand la boucle de preuve signale 3 essais identiques en echec
## ET qu un instantane existe : restaurer au lieu de re-essayer.
## restore(chemin) renvoie le contenu de l instantane le plus recent
## SANS ecrire (l appelant ecrit) et le consomme. ascii pur,
## typage strict, testable headless.

const MAX_PAR_FICHIER: int = 8
const MAX_FICHIERS: int = 64

var proof: RefCounted = null
var horloge: Callable = Callable()

var _piles: Dictionary = {}

func _now() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

func _empreinte(texte: String) -> String:
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(texte.to_utf8_buffer())
	return h.finish().hex_encode()

func snapshot(chemin: String, contenu: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if chemin.strip_edges() == "":
		out["error"] = "chemin obligatoire"
		return out
	if not _piles.has(chemin) and _piles.size() >= MAX_FICHIERS:
		out["error"] = "plafond de fichiers suivis atteint (" + str(MAX_FICHIERS) + ")"
		return out
	if not _piles.has(chemin):
		_piles[chemin] = []
	var pile: Array = _piles[chemin] as Array
	if pile.size() >= MAX_PAR_FICHIER:
		pile.pop_at(0)
	pile.append({"contenu": contenu, "horodatage": _now(), "empreinte": _empreinte(contenu)})
	out["ok"] = true
	out["profondeur"] = pile.size()
	return out

func note_failure(chemin: String, empreinte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "rollback_conseille": false}
	if chemin.strip_edges() == "" or empreinte.strip_edges() == "":
		out["error"] = "chemin et empreinte obligatoires"
		return out
	out["ok"] = true
	if proof == null:
		return out
	if proof.has_method("record_attempt"):
		proof.call("record_attempt", empreinte, "echec")
	if proof.has_method("should_try_alternative") and bool(proof.call("should_try_alternative", empreinte)):
		out["rollback_conseille"] = true
	return out

func rollback_needed(chemin: String, empreinte: String) -> bool:
	if proof == null:
		return false
	if not proof.has_method("should_try_alternative"):
		return false
	if not bool(proof.call("should_try_alternative", empreinte)):
		return false
	if not _piles.has(chemin):
		return false
	var pile: Array = _piles[chemin] as Array
	return not pile.is_empty()

func restore(chemin: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "contenu": "", "horodatage": 0}
	if not _piles.has(chemin):
		out["error"] = "aucun instantane pour ce chemin : " + chemin
		return out
	var pile: Array = _piles[chemin] as Array
	if pile.is_empty():
		out["error"] = "pile vide pour ce chemin : " + chemin
		return out
	var dernier: Dictionary = pile.pop_back() as Dictionary
	out["ok"] = true
	out["contenu"] = String(dernier.get("contenu", ""))
	out["horodatage"] = int(dernier.get("horodatage", 0))
	out["empreinte"] = String(dernier.get("empreinte", ""))
	if pile.is_empty():
		_piles.erase(chemin)
	return out

func snapshots(chemin: String) -> Array:
	if not _piles.has(chemin):
		return []
	var out: Array = []
	var pile: Array = _piles[chemin] as Array
	for s in pile:
		var sd: Dictionary = s as Dictionary
		out.append({"horodatage": int(sd.get("horodatage", 0)), "empreinte": String(sd.get("empreinte", ""))})
	return out

func fichiers() -> Array:
	var out: Array = _piles.keys()
	out.sort()
	return out

func count() -> int:
	var n: int = 0
	for k in _piles:
		var pile: Array = _piles[k] as Array
		n += pile.size()
	return n

func clear(chemin: String) -> bool:
	if not _piles.has(chemin):
		return false
	_piles.erase(chemin)
	return true

func clear_all() -> void:
	_piles = {}

func report() -> String:
	if _piles.is_empty():
		return "rollback : aucun instantane."
	var lignes: Array = []
	var ks: Array = _piles.keys()
	ks.sort()
	for k in ks:
		var pile: Array = _piles[k] as Array
		lignes.append(String(k) + " (" + str(pile.size()) + " instantane(s))")
	var pont: String = "inactif"
	if proof != null:
		pont = "actif"
	return "rollback (" + str(count()) + " instantanes, pont proofloop " + pont + ") : " + ", ".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/rollback_store.gd" $RollbackStore

# ---------------------------------------------------------------------------
# 2. rollback_store_test.gd : 8 tests headless (pont reel sur ProofLoop)
# ---------------------------------------------------------------------------
$RollbackStoreTest = @'
extends RefCounted
## tests headless de RollbackStore (rollbackkit). le test du pont utilise
## le ProofLoop REEL du monolithe proofkit (instance fraiche, jamais
## l instance partagee). dossier d essai user://mk_rollbackkit_test/
## nettoye recursivement.

const TMP: String = "user://mk_rollbackkit_test"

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
	DirAccess.make_dir_recursive_absolute(TMP)

func _rb() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/rollback_store.gd").new()

func test_snapshot_et_restore() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var s: Dictionary = rb.call("snapshot", TMP + "/a.gd", "version 1")
	if not bool(s.get("ok", false)):
		return "snapshot refuse : " + String(s.get("error", ""))
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if not bool(r.get("ok", false)):
		return "restore refuse : " + String(r.get("error", ""))
	if String(r.get("contenu", "")) != "version 1":
		return "le contenu restaure devrait etre l instantane"
	if int(rb.call("count")) != 0:
		return "restore devrait consommer l instantane"
	return ""

func test_restore_sans_snapshot() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var r: Dictionary = rb.call("restore", TMP + "/inconnu.gd")
	if bool(r.get("ok", true)):
		return "restore sans instantane devrait echouer"
	if not String(r.get("error", "")).contains("aucun instantane"):
		return "message inattendu : " + String(r.get("error", ""))
	return ""

func test_dernier_instantane_gagne() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	rb.call("snapshot", TMP + "/a.gd", "v1")
	rb.call("snapshot", TMP + "/a.gd", "v2")
	rb.call("snapshot", TMP + "/a.gd", "v3")
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if String(r.get("contenu", "")) != "v3":
		return "restore devrait rendre le dernier instantane"
	var r2: Dictionary = rb.call("restore", TMP + "/a.gd")
	if String(r2.get("contenu", "")) != "v2":
		return "le second restore devrait rendre l avant-dernier"
	return ""

func test_plafond_par_fichier() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var i: int = 0
	while i < 12:
		rb.call("snapshot", TMP + "/a.gd", "v" + str(i))
		i += 1
	if int(rb.call("count")) != 8:
		return "le plafond de 8 instantanes par fichier devrait tenir, obtenu : " + str(int(rb.call("count")))
	var snaps: Array = rb.call("snapshots", TMP + "/a.gd")
	if snaps.size() != 8:
		return "snapshots devrait lister 8 metadonnees"
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if String(r.get("contenu", "")) != "v11":
		return "le plus ancien devrait avoir ete evince (pop_front)"
	return ""

func test_pont_proofloop() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var proof: RefCounted = load("res://addons/mandelkrafter/ai/core/proof_loop.gd").new()
	rb.set("proof", proof)
	rb.call("snapshot", TMP + "/a.gd", "etat sain")
	var emp: String = "essai-identique-1"
	var n1: Dictionary = rb.call("note_failure", TMP + "/a.gd", emp)
	if not bool(n1.get("ok", false)):
		return "note_failure refuse : " + String(n1.get("error", ""))
	if bool(n1.get("rollback_conseille", true)):
		return "un seul echec ne devrait pas conseiller le rollback"
	rb.call("note_failure", TMP + "/a.gd", emp)
	var n3: Dictionary = rb.call("note_failure", TMP + "/a.gd", emp)
	if not bool(n3.get("rollback_conseille", false)):
		return "3 echecs identiques devraient conseiller le rollback"
	if not bool(rb.call("rollback_needed", TMP + "/a.gd", emp)):
		return "rollback_needed devrait confirmer avec un instantane present"
	var r: Dictionary = rb.call("restore", TMP + "/a.gd")
	if String(r.get("contenu", "")) != "etat sain":
		return "le rollback devrait rendre l etat sain"
	return ""

func test_rollback_needed_sans_pont() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	rb.call("snapshot", TMP + "/a.gd", "x")
	if bool(rb.call("rollback_needed", TMP + "/a.gd", "emp")):
		return "sans pont, rollback_needed devrait renvoyer faux"
	return ""

func test_gardes() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var s1: Dictionary = rb.call("snapshot", "", "x")
	if bool(s1.get("ok", true)):
		return "un chemin vide devrait etre refuse"
	var n1: Dictionary = rb.call("note_failure", "", "")
	if bool(n1.get("ok", true)):
		return "note_failure sans chemin ni empreinte devrait etre refuse"
	var c1: bool = bool(rb.call("clear", TMP + "/inconnu.gd"))
	if c1:
		return "clear d un chemin inconnu devrait echouer"
	return ""

func test_plafond_fichiers_et_report() -> String:
	_wipe()
	var rb: RefCounted = _rb()
	var i: int = 0
	var refuse: bool = false
	while i < 70:
		var s: Dictionary = rb.call("snapshot", TMP + "/f" + str(i) + ".gd", "x")
		if not bool(s.get("ok", false)):
			refuse = true
			break
		i += 1
	if not refuse:
		return "le plafond de 64 fichiers suivis devrait finir par refuser"
	var fs: Array = rb.call("fichiers")
	if fs.size() != 64:
		return "64 fichiers suivis attendus, obtenus : " + str(fs.size())
	var rep: String = String(rb.call("report"))
	if not rep.contains("64"):
		return "le report devrait compter les fichiers suivis"
	rb.call("clear_all")
	if int(rb.call("count")) != 0:
		return "clear_all devrait vider les piles"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/rollback_store_test.gd" $RollbackStoreTest

# ---------------------------------------------------------------------------
# 3. proof_loop.gd : boucle de preuve (class_name ProofLoop)
# ---------------------------------------------------------------------------
$ProofLoop = @'
class_name ProofLoop
extends RefCounted

## boucle de preuve : chaque modification de code est testee immediatement
## par le banc headless et le resultat est journalise par empreinte de patch.
## trois echecs IDENTIQUES (meme empreinte) = boucle d auto-correction
## detectee : une strategie alternative est exige avant de reessayer.
## aucune ecriture disque, aucun reseau, testable headless.
## typage strict, ascii pur.

const MAX_HISTORY: int = 64
const MAX_IDENTIQUES: int = 3

static var _shared_inst: ProofLoop = null

static func shared() -> ProofLoop:
	## instance unique partagee (motif telemetry) : les TOOLs de l agent et
	## l interface voient le MEME historique d essais.
	if _shared_inst == null:
		_shared_inst = ProofLoop.new()
	return _shared_inst

var _echecs: Dictionary = {}
var _proves: Dictionary = {}
var _history: Array = []

func record_attempt(empreinte: String, resultat: String) -> Dictionary:
	## journalise un essai : resultat "" = preuve, sinon message d echec.
	## rend {ok, prouve, alternative} ou {ok: false, error}.
	var out: Dictionary = {"ok": false, "error": "", "prouve": false, "alternative": false}
	if empreinte.strip_edges() == "":
		out["error"] = "empreinte vide (hachez le patch ou le fichier modifie)"
		return out
	var entree: Dictionary = {"empreinte": empreinte, "ok": resultat.strip_edges() == "", "date": Time.get_datetime_string_from_system(false, true), "message": resultat.strip_edges().substr(0, 200)}
	_history.append(entree)
	while _history.size() > MAX_HISTORY:
		_history.pop_at(0)
	if entree["ok"]:
		_proves[empreinte] = true
		_echecs[empreinte] = 0
		out["ok"] = true
		out["prouve"] = true
		return out
	var n: int = int(_echecs.get(empreinte, 0)) + 1
	_echecs[empreinte] = n
	out["ok"] = true
	out["alternative"] = n >= MAX_IDENTIQUES
	return out

func is_proven(empreinte: String) -> bool:
	## au moins un essai reussi sur cette empreinte.
	return empreinte != "" and _proves.has(empreinte)

func should_try_alternative(empreinte: String) -> bool:
	## contremesure de la boucle d auto-correction : 3 echecs identiques.
	return empreinte != "" and int(_echecs.get(empreinte, 0)) >= MAX_IDENTIQUES

func failure_count(empreinte: String) -> int:
	return int(_echecs.get(empreinte, 0))

func stats() -> Dictionary:
	## {essais, prouvees, echecs, en_alternative}.
	var en_alt: int = 0
	for empreinte in _echecs.keys():
		if should_try_alternative(String(empreinte)):
			en_alt += 1
	var ok_total: int = 0
	for e in _history:
		var entree: Dictionary = e
		if bool(entree.get("ok", false)):
			ok_total += 1
	return {"essais": _history.size(), "prouvees": ok_total, "echecs": _history.size() - ok_total, "en_alternative": en_alt}

func history() -> Array:
	## copie de l historique (la plus ancienne en premier).
	var copie: Array = []
	for e in _history:
		copie.append(e)
	return copie

func reset() -> void:
	_echecs = {}
	_proves = {}
	_history = []
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/proof_loop.gd" $ProofLoop

# ---------------------------------------------------------------------------
# 4. tests/proof_loop_test.gd : 8 tests headless.
# ---------------------------------------------------------------------------
$ProofLoopTest = @'
extends RefCounted
## tests de la boucle de preuve : preuve, echec simple, 3 echecs identiques,
## empreintes independantes, empreinte vide, plafond d historique, reset,
## stats.

func _pl() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/proof_loop.gd").new()

func test_preuve() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "abc123", "")
	if not bool(r.get("ok", false)):
		return "essai ok attendu : " + String(r.get("error", ""))
	if not bool(r.get("prouve", false)):
		return "un essai sans erreur devrait prouver l empreinte"
	if not bool(p.call("is_proven", "abc123")):
		return "is_proven attendu vrai"
	return ""

func test_echec_simple() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "abc123", "2 tests en echec")
	if not bool(r.get("ok", false)):
		return "echec journalise attendu : " + String(r.get("error", ""))
	if bool(r.get("prouve", true)):
		return "un echec ne devrait pas prouver"
	if bool(p.call("is_proven", "abc123")):
		return "is_proven attendu faux"
	if bool(r.get("alternative", true)):
		return "un seul echec ne devrait pas exiger d alternative"
	if int(p.call("failure_count", "abc123")) != 1:
		return "compteur d echecs attendu 1"
	return ""

func test_trois_echecs_identiques() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "boucle", "echec 1")
	p.call("record_attempt", "boucle", "echec 1")
	var r3: Dictionary = p.call("record_attempt", "boucle", "echec 1")
	if not bool(r3.get("alternative", false)):
		return "3 echecs identiques devraient exiger une strategie alternative"
	if not bool(p.call("should_try_alternative", "boucle")):
		return "should_try_alternative attendu vrai"
	return ""

func test_empreintes_independantes() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	var r: Dictionary = p.call("record_attempt", "b", "echec")
	if bool(r.get("alternative", true)):
		return "une empreinte neuve devrait partir de zero"
	if not bool(p.call("should_try_alternative", "a")):
		return "l empreinte a devrait rester en alternative"
	p.call("record_attempt", "a", "")
	if not bool(p.call("is_proven", "a")):
		return "un essai ok devrait prouver malgre les echecs passes"
	return ""

func test_empreinte_vide() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "", "")
	if bool(r.get("ok", true)):
		return "une empreinte vide devrait etre refusee"
	if bool(p.call("is_proven", "")):
		return "une empreinte vide ne devrait jamais etre prouvee"
	if bool(p.call("should_try_alternative", "")):
		return "une empreinte vide ne devrait jamais etre en alternative"
	return ""

func test_plafond_historique() -> String:
	var p: RefCounted = _pl()
	var i: int = 0
	while i < 70:
		p.call("record_attempt", "emp_" + str(i), "")
		i += 1
	var h: Array = p.call("history")
	if h.size() != 64:
		return "historique attendu plafonne a 64, obtenu : " + str(h.size())
	var premiere: Dictionary = h[0]
	if String(premiere.get("empreinte", "")) != "emp_6":
		return "les plus anciens devraient partir en premier (emp_6 attendu)"
	return ""

func test_reset() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("reset")
	if bool(p.call("should_try_alternative", "a")):
		return "apres reset, aucun echec ne devrait rester"
	if not (p.call("history") as Array).is_empty():
		return "apres reset, l historique devrait etre vide"
	return ""

func test_stats() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "b", "")
	var s: Dictionary = p.call("stats")
	if int(s.get("essais", 0)) != 4:
		return "4 essais attendus, obtenu : " + str(s.get("essais", 0))
	if int(s.get("prouvees", 0)) != 1:
		return "1 essai prouve attendu"
	if int(s.get("echecs", 0)) != 3:
		return "3 echecs attendus"
	if int(s.get("en_alternative", 0)) != 1:
		return "1 empreinte en alternative attendue"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/proof_loop_test.gd" $ProofLoopTest

# ---------------------------------------------------------------------------
# --- sections fusionnees depuis build_mandelkraft_backupkit.ps1 (contenu byte-exact, v6.42) ---
# 1. backup_rotator.gd : sauvegardes horodatees avec rotation (class_name BackupRotator)
# ---------------------------------------------------------------------------
$BackupRotator = @'
class_name BackupRotator
extends RefCounted

## sauvegardes horodatees d un dossier avec rotation : snapshot, list,
## restore, prune ; copie recursive bornee (profondeur 6, plafond 512
## fichiers, exclusions .godot/.git/*.bak/*.tmp/dossiers caches) ; les
## snapshots d un nom sont gardes aux 10 derniers. aucun reseau, aucun arbre
## de scene.

const PROFONDEUR_MAX: int = 6
const PLAFOND_FICHIERS: int = 512
const ROTATION: int = 10

var racine: String = "user://ia/backups"

func _stamp() -> String:
	var d: Dictionary = Time.get_datetime_dict_from_system()
	var base: String = "%04d%02d%02d_%02d%02d%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0)), int(d.get("hour", 0)), int(d.get("minute", 0)), int(d.get("second", 0))]
	return base + "_" + "%010d" % (Time.get_ticks_usec() % 10000000000)

func _scan(dossier: String, base: String, profondeur: int, out: Array) -> int:
	if profondeur > PROFONDEUR_MAX or out.size() >= PLAFOND_FICHIERS:
		return out.size()
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return out.size()
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not nom.begins_with("."):
			var plein: String = dossier.path_join(nom)
			var relatif: String = plein.substr(base.length())
			if d.current_is_dir():
				if nom != ".godot" and nom != ".git":
					_scan(plein, base, profondeur + 1, out)
			else:
				if not nom.ends_with(".bak") and not nom.ends_with(".tmp"):
					if out.size() < PLAFOND_FICHIERS:
						out.append({"rel": relatif, "plein": plein})
		nom = d.get_next()
	d.list_dir_end()
	return out.size()

func snapshot(dossier: String, nom: String) -> Dictionary:
	if nom.strip_edges() == "" or not nom.is_valid_filename():
		return {"ok": false, "error": "nom de sauvegarde invalide", "stamp": "", "total": 0}
	var src: DirAccess = DirAccess.open(dossier)
	if src == null:
		return {"ok": false, "error": "dossier source absent : " + dossier, "stamp": "", "total": 0}
	var fichiers: Array = []
	_scan(dossier, dossier, 0, fichiers)
	if fichiers.is_empty():
		return {"ok": false, "error": "dossier source vide (rien a sauvegarder)", "stamp": "", "total": 0}
	var stamp: String = _stamp()
	var dest_dir: String = racine.path_join(nom).path_join(stamp)
	var total: int = 0
	for e in fichiers:
		var f: Dictionary = e
		var cible: String = dest_dir + String(f.get("rel", ""))
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		var erreur: Error = DirAccess.copy_absolute(String(f.get("plein", "")), cible)
		if erreur == OK:
			total += 1
	var manifeste: Dictionary = {"nom": nom, "stamp": stamp, "total": total, "fichiers": []}
	for e in fichiers:
		var f: Dictionary = e
		var taille: int = 0
		var fa: FileAccess = FileAccess.open(String(f.get("plein", "")), FileAccess.READ)
		if fa != null:
			taille = fa.get_length()
			fa.close()
		manifeste["fichiers"].append({"chemin": String(f.get("rel", "")), "taille": taille})
	var fm: FileAccess = FileAccess.open(dest_dir.path_join("manifeste.json"), FileAccess.WRITE)
	if fm != null:
		fm.store_string(JSON.stringify(manifeste))
		fm.close()
	prune(nom, ROTATION)
	return {"ok": true, "error": "", "stamp": stamp, "total": total}

func list(nom: String) -> Array:
	var sorties: Array = []
	var d: DirAccess = DirAccess.open(racine.path_join(nom))
	if d == null:
		return sorties
	d.list_dir_begin()
	var s: String = d.get_next()
	while s != "":
		if d.current_is_dir() and not s.begins_with("."):
			sorties.append(s)
		s = d.get_next()
	d.list_dir_end()
	sorties.sort()
	sorties.reverse()
	return sorties

func restore(nom: String, stamp: String, dest: String) -> Dictionary:
	var src_dir: String = racine.path_join(nom).path_join(stamp)
	var d: DirAccess = DirAccess.open(src_dir)
	if d == null:
		return {"ok": false, "error": "snapshot absent : " + nom + "/" + stamp, "total": 0}
	var fichiers: Array = []
	_scan(src_dir, src_dir, 0, fichiers)
	var total: int = 0
	for e in fichiers:
		var f: Dictionary = e
		if String(f.get("rel", "")) == "/manifeste.json":
			continue
		var cible: String = dest + String(f.get("rel", ""))
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		var erreur: Error = DirAccess.copy_absolute(String(f.get("plein", "")), cible)
		if erreur == OK:
			total += 1
	return {"ok": true, "error": "", "total": total}

func prune(nom: String, garder: int) -> int:
	var snaps: Array = list(nom)
	var supprimes: int = 0
	var i: int = garder
	while i < snaps.size():
		var chemin: String = racine.path_join(nom).path_join(String(snaps[i]))
		_rmpath(chemin)
		supprimes += 1
		i += 1
	return supprimes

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

func report() -> String:
	var noms: Array = []
	var d: DirAccess = DirAccess.open(racine)
	if d != null:
		d.list_dir_begin()
		var s: String = d.get_next()
		while s != "":
			if d.current_is_dir() and not s.begins_with("."):
				noms.append(s + " (" + str(list(s).size()) + " snapshot(s))")
			s = d.get_next()
		d.list_dir_end()
		noms.sort()
	return "sauvegardes dans " + racine + " : " + (", ".join(noms) if noms.size() > 0 else "aucune")
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/backup_rotator.gd" $BackupRotator

# ---------------------------------------------------------------------------
# 2. tests/backup_rotator_test.gd : 8 tests headless (dossier isole nettoye).
# ---------------------------------------------------------------------------
$BackupRotatorTest = @'
extends RefCounted
## tests de BackupRotator : snapshot et copie, nom invalide refuse, dossier
## absent refuse, exclusions, rotation, list triee, restore, prune et
## rapport. aucun reseau.

const TMP_DIR: String = "user://mk_backupkit_test"

var _rot: RefCounted = null

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/backup_rotator.gd").new()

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

func _projet() -> String:
	var p: String = TMP_DIR + "/projet"
	DirAccess.make_dir_recursive_absolute(p)
	var f: FileAccess = FileAccess.open(p + "/main.gd", FileAccess.WRITE)
	f.store_string("extends Node" + "\n")
	f.close()
	var f2: FileAccess = FileAccess.open(p + "/notes.txt", FileAccess.WRITE)
	f2.store_string("notes")
	f2.close()
	var f3: FileAccess = FileAccess.open(p + "/main.gd.bak", FileAccess.WRITE)
	f3.store_string("vieux")
	f3.close()
	DirAccess.make_dir_recursive_absolute(p + "/.godot")
	var f4: FileAccess = FileAccess.open(p + "/.godot/cache.txt", FileAccess.WRITE)
	f4.store_string("cache")
	f4.close()
	return p

func _rotateur() -> RefCounted:
	var r: RefCounted = _mod()
	r.set("racine", TMP_DIR + "/backups")
	return r

func test_snapshot_et_copie() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	if not bool(res.get("ok", false)):
		return "le snapshot devrait reussir"
	if int(res.get("total", 0)) != 2:
		return "2 fichiers attendus (main.gd + notes.txt), obtenu : " + str(int(res.get("total", 0)))
	var stamp: String = String(res.get("stamp", ""))
	if stamp.length() != 26:
		return "le stamp devrait faire 26 caracteres"
	var fa: FileAccess = FileAccess.open(TMP_DIR + "/backups/projet/" + stamp + "/main.gd", FileAccess.READ)
	if fa == null:
		return "le fichier copie devrait exister"
	if fa.get_as_text() != "extends Node" + "\n":
		return "le contenu copie devrait correspondre"
	fa.close()
	_wipe()
	return ""

func test_nom_invalide() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var res: Dictionary = r.call("snapshot", _projet(), "")
	if bool(res.get("ok", true)):
		return "un nom vide devrait etre refuse"
	if not String(res.get("error", "")).contains("invalide"):
		return "l erreur devrait etre explicite"
	_wipe()
	return ""

func test_dossier_absent_ou_vide() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var res: Dictionary = r.call("snapshot", TMP_DIR + "/inexistant", "projet")
	if bool(res.get("ok", true)):
		return "un dossier absent devrait etre refuse"
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "/vide")
	var res2: Dictionary = r.call("snapshot", TMP_DIR + "/vide", "projet")
	if bool(res2.get("ok", true)):
		return "un dossier vide devrait etre refuse"
	if not String(res2.get("error", "")).contains("vide"):
		return "l erreur de dossier vide devrait etre explicite"
	_wipe()
	return ""

func test_exclusions() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	var stamp: String = String(res.get("stamp", ""))
	var d: DirAccess = DirAccess.open(TMP_DIR + "/backups/projet/" + stamp)
	if d == null:
		return "le snapshot devrait exister"
	d.list_dir_begin()
	var noms: Array = []
	var s: String = d.get_next()
	while s != "":
		noms.append(s)
		s = d.get_next()
	d.list_dir_end()
	if noms.has(".godot"):
		return "le dossier .godot devrait etre exclu"
	if noms.has("main.gd.bak"):
		return "les .bak devraient etre exclus"
	if not noms.has("manifeste.json"):
		return "le manifeste devrait etre ecrit"
	_wipe()
	return ""

func test_rotation() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var prem: String = ""
	for i: int in range(12):
		var res: Dictionary = r.call("snapshot", p, "projet")
		if i == 0:
			prem = String(res.get("stamp", ""))
	var snaps: Array = r.call("list", "projet")
	if snaps.size() != 10:
		return "la rotation devrait garder 10 snapshots, obtenu : " + str(snaps.size())
	if snaps.has(prem):
		return "le plus ancien snapshot devrait avoir ete supprime"
	_wipe()
	return ""

func test_list_triee() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	r.call("snapshot", _projet(), "projet")
	var snaps: Array = r.call("list", "projet")
	if snaps.size() != 1:
		return "un snapshot devrait etre liste"
	if snaps.size() > 1:
		if String(snaps[0]) < String(snaps[1]):
			return "le plus recent devrait venir en premier"
	var vide: Array = r.call("list", "inconnu")
	if not vide.is_empty():
		return "un nom inconnu devrait donner une liste vide"
	_wipe()
	return ""

func test_restore() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	var stamp: String = String(res.get("stamp", ""))
	var dest: String = TMP_DIR + "/restaure"
	var res2: Dictionary = r.call("restore", "projet", stamp, dest)
	if not bool(res2.get("ok", false)):
		return "la restauration devrait reussir"
	if int(res2.get("total", 0)) != 2:
		return "2 fichiers restaures attendus (manifeste exclu)"
	var fa: FileAccess = FileAccess.open(dest + "/notes.txt", FileAccess.READ)
	if fa == null:
		return "le fichier restaure devrait exister"
	fa.close()
	var res3: Dictionary = r.call("restore", "projet", "20000101_000000", dest)
	if bool(res3.get("ok", true)):
		return "un stamp inconnu devrait etre refuse"
	_wipe()
	return ""

func test_prune_et_rapport() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	for i: int in range(5):
		r.call("snapshot", p, "projet")
	var supprimes: int = int(r.call("prune", "projet", 2))
	if supprimes != 3:
		return "prune devrait supprimer 3 snapshots, obtenu : " + str(supprimes)
	if r.call("list", "projet").size() != 2:
		return "2 snapshots devraient rester"
	var txt: String = String(r.call("report"))
	if not txt.contains("projet"):
		return "le rapport devrait citer le nom de sauvegarde"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/backup_rotator_test.gd" $BackupRotatorTest

# ---------------------------------------------------------------------------
# 5. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($RollbackStore, $RollbackStoreTest, $ProofLoop, $ProofLoopTest, $BackupRotator,$BackupRotatorTest)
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
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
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
Write-Host "[ROLLBACKKIT] module rollback v6.32 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[ROLLBACKKIT] branchements : TOOLs rollback_snapshot, rollback_restore et proof_note (servers), commandes /rollback et /proof (menus 57 et 29, proofkit fusionne v6.32)." -ForegroundColor Green
