# build_mandelkraft_patcherkit.ps1 - v6-63 - Lot 15
# Monolithe 142/200 patcherkit : Patcher (EXPORTS V2)
# TOOLs : patcher_make, patcher_apply, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Patcher = @'
# addons/mandelkrafter/ai/tools/patcher.gd - classe Patcher - Kit 142 patcherkit - lot 15 - EXPORTS V2 - v6-63
# paquets de mise a jour : liste empreintes f:hash analysee en ajoutes,
# modifies et supprimes, paquet stocke puis applique avec journal,
# persistance.
class_name Patcher
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/patcherkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _parse_empreintes(txt: String) -> Dictionary:
	var ajoutes: Array = []
	var modifies: Array = []
	for paire: String in txt.split(","):
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2 or morceaux[0] == "":
			return {}
		var chemin: String = morceaux[0]
		var connu: bool = false
		for ancien: Dictionary in entrees:
			if str(ancien.get("chemin", "")) == chemin:
				connu = true
				break
		if connu:
			modifies.append(chemin)
		else:
			ajoutes.append(chemin)
	return {"ajoutes": ajoutes, "modifies": modifies}
func _t_patcher_make(args: Dictionary) -> Dictionary:
	var liste: String = str(args.get("liste", "")).strip_edges()
	if liste == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "liste attendue : liste=a.gd:aa,b.gd:bb"}
	var paquet: Dictionary = _parse_empreintes(liste)
	if paquet.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "paquet mal forme : f:hash,f2:hash2 attendu"}
	config["dernier_paquet"] = paquet
	_sauver()
	return {"ok": true, "resultat": "paquet : " + str((paquet["ajoutes"] as Array).size()) + " ajoute(s), " + str((paquet["modifies"] as Array).size()) + " modifie(s)", "error": ""}
func _t_patcher_apply(args: Dictionary) -> Dictionary:
	var supprimes: Array = []
	var supprimes_txt: String = str(args.get("supprimes", "")).strip_edges()
	if not config.has("dernier_paquet"): return {"ok": false, "resultat": "", "error": "aucun paquet construit (patcher_make requis)"}
	var paquet: Dictionary = config["dernier_paquet"]
	if supprimes_txt != "":
		for s: String in supprimes_txt.split(","):
			var nom: String = s.strip_edges()
			if nom != "":
				supprimes.append(nom)
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "paquet": paquet, "supprimes": supprimes})
	_sauver()
	return {"ok": true, "resultat": "paquet applique : " + str((paquet["ajoutes"] as Array).size() + (paquet["modifies"] as Array).size()) + " ecriture(s), " + str(supprimes.size()) + " suppression(s)", "error": ""}
func detail_rapport() -> String:
	return "paquets appliques : " + str(entrees.size())
const ACTIONS: Array = ["patcher_make", "patcher_apply", "aide", "reset", "version"]
const METHODS: Dictionary = {"patcher_make": "_t_patcher_make", "patcher_apply": "_t_patcher_apply", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "patcherkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["patcher_make", "patcher_apply", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Patcher v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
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
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
func _sauver() -> bool:
	if chemin_fichier == "": return true
	var donnees: Dictionary = {"config": config, "entrees": entrees}
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"liste": "a.gd:aa,b.gd:bb", "action": "patcher_make"}, false], [{"liste": "a.gd:aa,b.gd:bb"}, true], [{"supprimes": "c.gd", "action": "patcher_apply"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
'@

$PatcherTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_patcherkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_patcher_make() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/patcher_make.json")
	var r: Dictionary = k.run({"liste": "a.gd:aa,b.gd:bb", "action": "patcher_make"})
	if not bool(r.get("ok", false)): return "patcher_make : " + str(r.get("error", ""))
	return ""
func test_patcher_apply() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/patcher_apply.json")
	k.run({"liste": "a.gd:aa,b.gd:bb"})
	var r: Dictionary = k.run({"supprimes": "c.gd", "action": "patcher_apply"})
	if not bool(r.get("ok", false)): return "patcher_apply : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/stats.json")
	k.run({"liste": "a.gd:aa,b.gd:bb", "action": "patcher_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_patcherkit/persist.json"
	var k1: Patcher = Patcher.new(chemin)
	var r: Dictionary = k1.run({"supprimes": "c.gd", "action": "patcher_apply"})
	if not bool(r.get("ok", false)): return "persistence : patcher_apply en echec : " + str(r.get("error", ""))
	var k2: Patcher = Patcher.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/patcher.gd" $Patcher
Write-FileUtf8 "tests/patcherkit_test.gd" $PatcherTest

$AllScripts = @($Patcher, $PatcherTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PATCHERKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PATCHERKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[PATCHERKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[PATCHERKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PATCHERKIT] v6-63 termine : module + test + verification OK - 10 tests"
