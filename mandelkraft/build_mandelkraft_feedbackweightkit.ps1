# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe feedbackweightkit
# Module cible : addons/mandelkrafter/ai/core/feedback_weight.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_feedbackweightkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 422/500 feedbackweightkit : FeedbackWeight (IA V5 - AMELIORATION CONTINUE LOCALE)
# ponderation des lecons : confirmations font monter, infirmations descendent, decroissance temporelle declaree, tri par poids, plafonds.
# TOOLs : feedbackweight_update, feedbackweight_list, feedbackweight_decay, feedbackweight_export, feedbackweight_import, aide, reset, version (8 TOOL(s))
# (v1-2) feedbackweight_export / feedbackweight_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : lessonskit, ctxselectkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "feedbackweight_list":
#       var fw_path: String = "res://addons/mandelkrafter/ai/core/feedback_weight.gd"
#       if not ResourceLoader.exists(fw_path):
#           return "ERROR: module feedbackweightkit absent (executez build_mandelkraft_feedbackweightkit.ps1)."
#       var fw_inst: RefCounted = load(fw_path).new()
#       var fw_res: Dictionary = fw_inst.call("run", args)
#       if not bool(fw_res.get("ok", false)):
#           return "ERROR: " + String(fw_res.get("error", ""))
#       return "OK: " + String(fw_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FeedbackWeight = @'
# addons/mandelkrafter/ai/core/feedback_weight.gd - classe FeedbackWeight - Kit 422 feedbackweightkit - lot 43 - IA V5 - v1-2
# lecons ponderees : poids 0-100, confirmations et infirmations, decroissance temporelle declaree.
class_name FeedbackWeight
extends RefCounted

const MARQUEUR: String = "feedbackweightkit-v1-2"

const POIDS_DEFAUT: int = 50
const POIDS_MIN: int = 0
const POIDS_MAX: int = 100
const PAS_DEFAUT: int = 10
const PLAFOND_LECONS: int = 128

var chemin_fichier: String = "user://ia/feedbackweightkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var lecons: Dictionary = {}
var compteur: int = 0

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_feedbackweight_update(args: Dictionary) -> Dictionary:
	## met a jour le poids d une lecon : confirme fait monter, infirme fait descendre.
	var texte: String = str(args.get("texte", "")).strip_edges()
	var event: String = str(args.get("event", "")).strip_edges()
	var pas: int = int(args.get("pas", PAS_DEFAUT))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	if event != "confirme" and event != "infirme":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "event inconnu : " + event + " (confirme ou infirme)"}
	if pas < 1 or pas > 50:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "pas hors bornes (1 - 50)"}
	var lid: String = ""
	var cles: Array = lecons.keys()
	cles.sort()
	for c: String in cles:
		var l: Dictionary = lecons[c] as Dictionary
		if str(l.get("texte", "")) == texte:
			lid = c
			break
	if lid == "":
		if lecons.size() >= PLAFOND_LECONS:
			return {"ok": false, "resultat": "", "error": "plafond lecons atteint"}
		compteur += 1
		lid = "l" + str(compteur)
		lecons[lid] = {"texte": texte, "poids": POIDS_DEFAUT}
	var l2: Dictionary = lecons[lid] as Dictionary
	var poids: int = int(l2.get("poids", POIDS_DEFAUT))
	poids = poids + pas if event == "confirme" else poids - pas
	poids = clampi(poids, POIDS_MIN, POIDS_MAX)
	l2["poids"] = poids
	lecons[lid] = l2
	_sauver()
	return {"ok": true, "resultat": "lecon " + lid + " : poids " + str(poids), "error": "", "id": lid, "poids": poids}

func _t_feedbackweight_list(args: Dictionary) -> Dictionary:
	## lecons triees par poids decroissant.
	if lecons.is_empty():
		return {"ok": true, "resultat": "aucune lecon", "error": ""}
	var liste: Array = []
	var cles: Array = lecons.keys()
	cles.sort()
	for c: String in cles:
		var l: Dictionary = lecons[c] as Dictionary
		liste.append({"id": c, "texte": str(l.get("texte", "")), "poids": int(l.get("poids", 0))})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["poids"]) > int(b["poids"]))
	var lignes: Array = []
	for e: Dictionary in liste:
		lignes.append(str(e["id"]) + " (" + str(int(e["poids"])) + ") : " + str(e["texte"]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func _t_feedbackweight_decay(args: Dictionary) -> Dictionary:
	## applique la decroissance temporelle declaree : poids ramenes a un pourcentage donne.
	var facteur: int = int(args.get("facteur", 90))
	if facteur < 1 or facteur > 99:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "facteur hors bornes (1 - 99)"}
	var cles: Array = lecons.keys()
	cles.sort()
	for c: String in cles:
		var l: Dictionary = lecons[c] as Dictionary
		l["poids"] = int(l.get("poids", 0)) * facteur / 100
		lecons[c] = l
	_sauver()
	return {"ok": true, "resultat": "decroissance appliquee : poids x " + str(facteur) + " pourcent", "error": ""}

const ACTIONS: Array = ["feedbackweight_update", "feedbackweight_list", "feedbackweight_decay", "feedbackweight_export", "feedbackweight_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"feedbackweight_update": "_t_feedbackweight_update", "feedbackweight_list": "_t_feedbackweight_list", "feedbackweight_decay": "_t_feedbackweight_decay", "feedbackweight_export": "_t_feedbackweight_export", "feedbackweight_import": "_t_feedbackweight_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "feedbackweightkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	lecons.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FeedbackWeight v1-2")
	lignes.append("lecons : " + str(lecons.size()) + "/" + str(PLAFOND_LECONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_feedbackweight_update({"texte": "toujours tester", "event": "confirme"})
	if not bool(r1.get("ok", false)) or int(r1.get("poids", 0)) != POIDS_DEFAUT + PAS_DEFAUT:
		echecs += 1
		notes.append("confirmation attendue")
	var r2: Dictionary = _t_feedbackweight_update({"texte": "x", "event": "peutetre"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("event inconnu accepte")
	var r3: Dictionary = _t_feedbackweight_list({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("list en echec")
	var rex: Dictionary = _t_feedbackweight_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FeedbackWeight = FeedbackWeight.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "lecons": lecons, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("lecons") and typeof(d["lecons"]) == TYPE_DICTIONARY:
		lecons = d["lecons"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_feedbackweight_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_feedbackweight_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

'@

$FeedbackWeightTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_confirme_monte(): echecs += 1
	if not test_infirme_descend(): echecs += 1
	if not test_bornes_poids(): echecs += 1
	if not test_pas_hors_bornes(): echecs += 1
	if not test_list_tri_decroissant(): echecs += 1
	if not test_decay(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FEEDBACKWEIGHTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FEEDBACKWEIGHTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_feedbackweightkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FeedbackWeight:
	return FeedbackWeight.new("user://t_feedbackweightkit/etat.json", Callable())

func test_confirme_monte() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme"})
	if int(r.get("poids", 0)) != FeedbackWeight.POIDS_DEFAUT + FeedbackWeight.PAS_DEFAUT:
		return false
	return true

func test_infirme_descend() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "infirme"})
	if int(r.get("poids", 0)) != FeedbackWeight.POIDS_DEFAUT - FeedbackWeight.PAS_DEFAUT:
		return false
	return true

func test_bornes_poids() -> bool:
	var k: FeedbackWeight = _k()
	for i: int in range(20):
		k.run({"action": "feedbackweight_update", "texte": "a", "event": "infirme"})
	var l: Dictionary = k.lecons["l1"] as Dictionary
	if int(l.get("poids", -1)) != FeedbackWeight.POIDS_MIN:
		return false
	return true

func test_pas_hors_bornes() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme", "pas": 51})
	if bool(r.get("ok", true)):
		return false
	return true

func test_list_tri_decroissant() -> bool:
	var k: FeedbackWeight = _k()
	k.run({"action": "feedbackweight_update", "texte": "faible", "event": "infirme"})
	k.run({"action": "feedbackweight_update", "texte": "fort", "event": "confirme"})
	var r: Dictionary = k.run({"action": "feedbackweight_list"})
	var lignes: PackedStringArray = str(r.get("resultat", "")).split("\n")
	if lignes.size() != 2 or not lignes[0].contains("fort"):
		return false
	return true

func test_list_vide() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_list"})
	if not str(r.get("resultat", "")).contains("aucune lecon"):
		return false
	return true

func test_decay() -> bool:
	var k: FeedbackWeight = _k()
	k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme", "pas": 50})
	k.run({"action": "feedbackweight_decay", "facteur": 50})
	var l: Dictionary = k.lecons["l1"] as Dictionary
	if int(l.get("poids", -1)) != 50:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_feedbackweightkit/persist.json"
	var k1: FeedbackWeight = FeedbackWeight.new(chemin_etat, Callable())
	k1.run({"action": "feedbackweight_update", "texte": "p", "event": "confirme"})
	var k2: FeedbackWeight = FeedbackWeight.new(chemin_etat, Callable())
	if not k2.lecons.has("l1"):
		return false
	return true

func test_self_test() -> bool:
	var k: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "feedbackweight_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "feedbackweight_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "feedbackweight_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "feedbackweight_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "feedbackweight_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/feedback_weight.gd" $FeedbackWeight
Write-FileUtf8 "tests/feedbackweightkit_test.gd" $FeedbackWeightTest

$AllScripts = @($FeedbackWeight, $FeedbackWeightTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FEEDBACKWEIGHTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FEEDBACKWEIGHTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FEEDBACKWEIGHTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FEEDBACKWEIGHTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FEEDBACKWEIGHTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FEEDBACKWEIGHTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FEEDBACKWEIGHTKIT] v1-2 termine : module + test + verification OK - 10 tests"
