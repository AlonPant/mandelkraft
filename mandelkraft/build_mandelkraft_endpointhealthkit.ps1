# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe endpointhealthkit
# Module cible : addons/mandelkrafter/ai/net/endpoint_health.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_endpointhealthkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 443/500 endpointhealthkit : EndpointHealth (RESEAU LOCAL V3)
# sante par endpoint : disponibilite, latence, taux d erreur, historique plafonne, statuts, complement de providerpoolkit (cooldown) par la sante long terme.
# TOOLs : endpointhealth_status, endpointhealth_report, endpointhealth_export, endpointhealth_import, aide, reset, version (7 TOOL(s))
# (v1-2) endpointhealth_export / endpointhealth_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : netdiagkit, failoverswitchkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "endpointhealth_report":
#       var eh_path: String = "res://addons/mandelkrafter/ai/net/endpoint_health.gd"
#       if not ResourceLoader.exists(eh_path):
#           return "ERROR: module endpointhealthkit absent (executez build_mandelkraft_endpointhealthkit.ps1)."
#       var eh_inst: RefCounted = load(eh_path).new()
#       var eh_res: Dictionary = eh_inst.call("run", args)
#       if not bool(eh_res.get("ok", false)):
#           return "ERROR: " + String(eh_res.get("error", ""))
#       return "OK: " + String(eh_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$EndpointHealth = @'
# addons/mandelkrafter/ai/net/endpoint_health.gd - classe EndpointHealth - Kit 443 endpointhealthkit - lot 45 - RESEAU LOCAL V3 - v1-2
# sante : sonde par endpoint (ok/ko, latence), statut long terme, historique plafonne.
class_name EndpointHealth
extends RefCounted

const MARQUEUR: String = "endpointhealthkit-v1-2"

const PLAFOND_HISTORIQUE: int = 128
const SEUIL_SAIN: float = 80.0

var chemin_fichier: String = "user://ia/endpointhealthkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var historique: Array = []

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

func _t_endpointhealth_status(args: Dictionary) -> Dictionary:
	## statut d un endpoint : taux de succes et latence moyenne sur l historique.
	var endpoint: String = str(args.get("endpoint", "")).strip_edges()
	if endpoint == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "endpoint manquant"}
	var succes: int = 0
	var total: int = 0
	var somme: int = 0
	for e: Dictionary in historique:
		if str(e.get("endpoint", "")) == endpoint:
			total += 1
			somme += int(e.get("latence", 0))
			if bool(e.get("ok", false)):
				succes += 1
	if total == 0:
		return {"ok": true, "resultat": endpoint + " : aucune donnee", "error": "", "sain": false}
	var taux: float = float(succes) / float(total) * 100.0
	var moy: float = float(somme) / float(total)
	var sain: bool = taux >= SEUIL_SAIN
	var texte: String = endpoint + " : " + str(succes) + "/" + str(total) + " ok (" + str(snappedf(taux, 0.1)) + "%), latence moyenne " + str(snappedf(moy, 0.1)) + " ms, sante : " + ("sain" if sain else "degrade")
	return {"ok": true, "resultat": texte, "error": "", "sain": sain, "taux": taux}

func sonder(endpoint: String, ok: bool, latence: int) -> void:
	## API d instrumentation : enregistre une sonde.
	if endpoint == "":
		return
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"endpoint": endpoint, "ok": ok, "latence": latence, "horodatage": _horodatage()})
	_sauver()

func _t_endpointhealth_report(args: Dictionary) -> Dictionary:
	## rapport : statut de chaque endpoint connu.
	var endpoints: Dictionary = {}
	for e: Dictionary in historique:
		endpoints[str(e.get("endpoint", ""))] = true
	if endpoints.is_empty():
		return {"ok": true, "resultat": "aucun endpoint sonde", "error": ""}
	var lignes: Array = []
	var cles: Array = endpoints.keys()
	cles.sort()
	for c: String in cles:
		var s: Dictionary = _t_endpointhealth_status({"endpoint": c})
		lignes.append(str(s.get("resultat", "")))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["endpointhealth_status", "endpointhealth_report", "endpointhealth_export", "endpointhealth_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"endpointhealth_status": "_t_endpointhealth_status", "endpointhealth_report": "_t_endpointhealth_report", "endpointhealth_export": "_t_endpointhealth_export", "endpointhealth_import": "_t_endpointhealth_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "endpointhealthkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("EndpointHealth v1-2")
	lignes.append("historique : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	sonder("http://localhost:11434", true, 20)
	sonder("http://localhost:11434", true, 30)
	var r1: Dictionary = _t_endpointhealth_status({"endpoint": "http://localhost:11434"})
	if not bool(r1.get("ok", false)) or not bool(r1.get("sain", false)):
		echecs += 1
		notes.append("endpoint sain attendu")
	var r2: Dictionary = _t_endpointhealth_status({"endpoint": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("endpoint vide accepte")
	var r3: Dictionary = _t_endpointhealth_status({"endpoint": "autre"})
	if bool(r3.get("sain", true)):
		echecs += 1
		notes.append("endpoint inconnu sain")
	var rex: Dictionary = _t_endpointhealth_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: EndpointHealth = EndpointHealth.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_endpointhealth_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_endpointhealth_import(args: Dictionary) -> Dictionary:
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

$EndpointHealthTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sain(): echecs += 1
	if not test_degrade(): echecs += 1
	if not test_aucune_donnee(): echecs += 1
	if not test_endpoint_manquant(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_rapport_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[ENDPOINTHEALTHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[ENDPOINTHEALTHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_endpointhealthkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> EndpointHealth:
	return EndpointHealth.new("user://t_endpointhealthkit/etat.json", Callable())

func test_sain() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("ep", true, 10)
	k.sonder("ep", true, 20)
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "ep"})
	if not bool(r.get("sain", false)):
		return false
	return true

func test_degrade() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("ep", false, 10)
	k.sonder("ep", false, 20)
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "ep"})
	if bool(r.get("sain", true)):
		return false
	return true

func test_aucune_donnee() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "inconnu"})
	if not str(r.get("resultat", "")).contains("aucune donnee"):
		return false
	return true

func test_endpoint_manquant() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("a", true, 5)
	k.sonder("b", true, 5)
	var r: Dictionary = k.run({"action": "endpointhealth_report"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("a :") or not texte.contains("b :"):
		return false
	return true

func test_rapport_vide() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_report"})
	if not str(r.get("resultat", "")).contains("aucun endpoint sonde"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_endpointhealthkit/persist.json"
	var k1: EndpointHealth = EndpointHealth.new(chemin_etat, Callable())
	k1.sonder("ep", true, 15)
	var k2: EndpointHealth = EndpointHealth.new(chemin_etat, Callable())
	if k2.historique.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "endpointhealth_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "endpointhealth_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "endpointhealth_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "endpointhealth_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "endpointhealth_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/net/endpoint_health.gd" $EndpointHealth
Write-FileUtf8 "tests/endpointhealthkit_test.gd" $EndpointHealthTest

$AllScripts = @($EndpointHealth, $EndpointHealthTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ENDPOINTHEALTHKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[ENDPOINTHEALTHKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[ENDPOINTHEALTHKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[ENDPOINTHEALTHKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[ENDPOINTHEALTHKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[ENDPOINTHEALTHKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ENDPOINTHEALTHKIT] v1-2 termine : module + test + verification OK - 10 tests"
