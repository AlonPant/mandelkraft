# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe downloadguardkit
# Module cible : addons/mandelkrafter/ai/net/download_guard.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_downloadguardkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 448/500 downloadguardkit : DownloadGuard (RESEAU LOCAL V3)
# garde des telechargements : liste blanche d hotes declares (Ollama registry), taille maximale declaree, validation avant telechargement, journal, plafonds.
# TOOLs : downloadguard_check, downloadguard_export, downloadguard_import, aide, reset, version (6 TOOL(s))
# (v1-2) downloadguard_export / downloadguard_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : netwallkit, modelcardkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "downloadguard_check":
#       var dg_path: String = "res://addons/mandelkrafter/ai/net/download_guard.gd"
#       if not ResourceLoader.exists(dg_path):
#           return "ERROR: module downloadguardkit absent (executez build_mandelkraft_downloadguardkit.ps1)."
#       var dg_inst: RefCounted = load(dg_path).new()
#       var dg_res: Dictionary = dg_inst.call("run", args)
#       if not bool(dg_res.get("ok", false)):
#           return "ERROR: " + String(dg_res.get("error", ""))
#       return "OK: " + String(dg_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DownloadGuard = @'
# addons/mandelkrafter/ai/net/download_guard.gd - classe DownloadGuard - Kit 448 downloadguardkit - lot 45 - RESEAU LOCAL V3 - v1-2
# garde : hotes en liste blanche, taille max par URL, journal des decisions.
class_name DownloadGuard
extends RefCounted

const MARQUEUR: String = "downloadguardkit-v1-2"

const PLAFOND_JOURNAL: int = 128
const TAILLE_DEFAUT_MO: int = 2048

var chemin_fichier: String = "user://ia/downloadguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var hotes: Dictionary = {}
var journal: Array = []
var taille_max_mo: int = TAILLE_DEFAUT_MO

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

func _t_downloadguard_check(args: Dictionary) -> Dictionary:
	## valide une URL avant telechargement : hote en liste blanche + taille declaree <= plafond.
	var url: String = str(args.get("url", "")).strip_edges()
	var taille_mo: int = int(args.get("taille_mo", 0))
	if url == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "url manquante"}
	var hote: String = _hote_de(url)
	var ok_hote: bool = hotes.has(hote) and bool(hotes[hote])
	var ok_taille: bool = taille_mo <= taille_max_mo
	var decision: String = "autorise" if (ok_hote and ok_taille) else "refuse"
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"url": url, "decision": decision, "horodatage": _horodatage()})
	_sauver()
	if not ok_hote:
		return {"ok": true, "resultat": "refuse : hote non liste : " + hote, "error": "", "decision": "refuse"}
	if not ok_taille:
		return {"ok": true, "resultat": "refuse : taille " + str(taille_mo) + " Mo > " + str(taille_max_mo) + " Mo", "error": "", "decision": "refuse"}
	return {"ok": true, "resultat": "autorise : " + url, "error": "", "decision": "autorise"}

func _hote_de(url: String) -> String:
	var reste: String = url
	for prefixe: String in ["https://", "http://"]:
		if reste.begins_with(prefixe):
			reste = reste.substr(prefixe.length())
			break
	var slash: int = reste.find("/")
	return reste.substr(0, slash) if slash >= 0 else reste

const ACTIONS: Array = ["downloadguard_check", "downloadguard_export", "downloadguard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"downloadguard_check": "_t_downloadguard_check", "downloadguard_export": "_t_downloadguard_export", "downloadguard_import": "_t_downloadguard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "downloadguardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	hotes.clear()
	journal.clear()
	taille_max_mo = TAILLE_DEFAUT_MO
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DownloadGuard v1-2")
	lignes.append("hotes listes : " + str(hotes.size()))
	lignes.append("taille max : " + str(taille_max_mo) + " Mo")
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	hotes["registry.ollama.ai"] = true
	var r1: Dictionary = _t_downloadguard_check({"url": "https://registry.ollama.ai/modele", "taille_mo": 500})
	if not bool(r1.get("ok", false)) or str(r1.get("decision", "")) != "autorise":
		echecs += 1
		notes.append("telechargement liste attendu autorise")
	var r2: Dictionary = _t_downloadguard_check({"url": "https://inconnu.example/x", "taille_mo": 1})
	if str(r2.get("decision", "autorise")) != "refuse":
		echecs += 1
		notes.append("hote non liste accepte")
	var r3: Dictionary = _t_downloadguard_check({"url": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("url vide acceptee")
	var rex: Dictionary = _t_downloadguard_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DownloadGuard = DownloadGuard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "hotes": hotes, "journal": journal, "taille_max_mo": taille_max_mo, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("hotes") and typeof(d["hotes"]) == TYPE_DICTIONARY:
		hotes = d["hotes"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("taille_max_mo") and typeof(d["taille_max_mo"]) == TYPE_INT:
		taille_max_mo = int(d["taille_max_mo"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_downloadguard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_downloadguard_import(args: Dictionary) -> Dictionary:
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

$DownloadGuardTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_hote_liste(): echecs += 1
	if not test_hote_non_liste(): echecs += 1
	if not test_taille_trop_grande(): echecs += 1
	if not test_extraction_hote(): echecs += 1
	if not test_url_vide(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DOWNLOADGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DOWNLOADGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_downloadguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DownloadGuard:
	return DownloadGuard.new("user://t_downloadguardkit/etat.json", Callable())

func test_hote_liste() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["registry.ollama.ai"] = true
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://registry.ollama.ai/x", "taille_mo": 10})
	if str(r.get("decision", "")) != "autorise":
		return false
	return true

func test_hote_non_liste() -> bool:
	var k: DownloadGuard = _k()
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://autre.example/x", "taille_mo": 1})
	if str(r.get("decision", "")) != "refuse":
		return false
	return true

func test_taille_trop_grande() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["registry.ollama.ai"] = true
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://registry.ollama.ai/x", "taille_mo": DownloadGuard.TAILLE_DEFAUT_MO + 1})
	if str(r.get("decision", "")) != "refuse":
		return false
	return true

func test_extraction_hote() -> bool:
	var k: DownloadGuard = _k()
	if k._hote_de("https://registry.ollama.ai/library/llama") != "registry.ollama.ai":
		return false
	return true

func test_url_vide() -> bool:
	var k: DownloadGuard = _k()
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_journal() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["a.b"] = true
	k.run({"action": "downloadguard_check", "url": "https://a.b/x", "taille_mo": 1})
	if k.journal.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_downloadguardkit/persist.json"
	var k1: DownloadGuard = DownloadGuard.new(chemin_etat, Callable())
	k1.hotes["a.b"] = true
	k1.run({"action": "downloadguard_check", "url": "https://a.b/x", "taille_mo": 1})
	var k2: DownloadGuard = DownloadGuard.new(chemin_etat, Callable())
	if not k2.hotes.has("a.b") or k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "downloadguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "downloadguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "downloadguard_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "downloadguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "downloadguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/net/download_guard.gd" $DownloadGuard
Write-FileUtf8 "tests/downloadguardkit_test.gd" $DownloadGuardTest

$AllScripts = @($DownloadGuard, $DownloadGuardTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DOWNLOADGUARDKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DOWNLOADGUARDKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[DOWNLOADGUARDKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[DOWNLOADGUARDKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[DOWNLOADGUARDKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[DOWNLOADGUARDKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DOWNLOADGUARDKIT] v1-2 termine : module + test + verification OK - 10 tests"
