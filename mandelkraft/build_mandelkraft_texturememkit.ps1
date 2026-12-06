# build_mandelkraft_texturememkit.ps1 - v6-63 - Lot 11
# Monolithe 105/200 texturememkit : TextureMem (MEMOIRE V2 - VRAM)
# TOOLs : texturemem_status, texturemem_purge, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TextureMem = @'
# addons/mandelkrafter/ai/core/texture_mem.gd - classe TextureMem - Kit 105 texturememkit - lot 11 - MEMOIRE V2 - VRAM - v6-63
# budget de memoire video des textures (GTX 960 2 Go) : inventaire
# declare, purge des textures inactives au-dela d un seuil d age, gains
# estimes avec facteur de compression BC1-BC3, journal plafonne.
class_name TextureMem
extends RefCounted
const PLAFOND: int = 128
const FACTEUR_BC: float = 4.0
var chemin_fichier: String = "user://ia/texturememkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var textures: Dictionary = {}
func declarer_texture(nom: String, mo: float, age_s: float) -> void:
	textures[nom] = {"mo": mo, "age_s": age_s}
func _t_texturemem_purge(args: Dictionary) -> Dictionary:
	var inactif: float = float(args.get("inactif_s", 60.0))
	var gains: float = 0.0
	var evictees: Array = []
	for cle: String in textures.keys():
		var t: Dictionary = textures[cle]
		if float(t["age_s"]) >= inactif:
			gains += float(t["mo"])
			evictees.append(cle)
	for cle: String in evictees:
		textures.erase(cle)
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "evictees": evictees.size(), "gains_mo": gains / FACTEUR_BC})
	_sauver()
	return {"ok": true, "resultat": str(evictees.size()) + " texture(s) evictee(s), gains estimes " + str(gains / FACTEUR_BC) + " Mo", "error": ""}
func detail_rapport() -> String:
	var total: float = 0.0
	for cle: String in textures.keys():
		total += float(textures[cle]["mo"])
	return "textures : " + str(textures.size()) + " - " + str(total) + " Mo bruts"
func _t_texturemem_status(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": rapport(), "error": ""}
const ACTIONS: Array = ["texturemem_status", "texturemem_purge", "aide", "reset", "version"]
const METHODS: Dictionary = {"texturemem_status": "_t_texturemem_status", "texturemem_purge": "_t_texturemem_purge", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "texturememkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["texturemem_status", "texturemem_purge", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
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
func rapport() -> String:
	var lignes: Array = []
	lignes.append("TextureMem v6-63")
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
	var plan: Array = [[{"action": "texturemem_status"}, false], [{"inactif_s": "60", "action": "texturemem_purge"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""

'@

$TextureMemTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_texturememkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_texturemem_status() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/texturemem_status.json")
	var r: Dictionary = k.run({"action": "texturemem_status"})
	if not bool(r.get("ok", false)): return "texturemem_status : " + str(r.get("error", ""))
	return ""
func test_texturemem_purge() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/texturemem_purge.json")
	var r: Dictionary = k.run({"inactif_s": "60", "action": "texturemem_purge"})
	if not bool(r.get("ok", false)): return "texturemem_purge : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/stats.json")
	k.run({"action": "texturemem_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_texturememkit/persist.json"
	var k1: TextureMem = TextureMem.new(chemin)
	var r: Dictionary = k1.run({"inactif_s": "60", "action": "texturemem_purge"})
	if not bool(r.get("ok", false)): return "persistence : texturemem_purge en echec : " + str(r.get("error", ""))
	var k2: TextureMem = TextureMem.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/texture_mem.gd" $TextureMem
Write-FileUtf8 "tests/texturememkit_test.gd" $TextureMemTest

$AllScripts = @($TextureMem, $TextureMemTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TEXTUREMEMKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TEXTUREMEMKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[TEXTUREMEMKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[TEXTUREMEMKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TEXTUREMEMKIT] v6-63 termine : module + test + verification OK - 10 tests"
