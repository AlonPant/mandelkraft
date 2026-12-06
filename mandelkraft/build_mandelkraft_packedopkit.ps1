# Monolithe 157/200 packedopkit (PERF V2)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$PackedOp = @'
class_name PackedOp
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_packedop_ops(args: Dictionary) -> Dictionary:
	var op: String = str(args.get("op", "")).strip_edges().to_lower()
	var valeurs: Array = []
	var valeurs_txt: String = str(args.get("valeurs", "")).strip_edges()
	if op == "" or valeurs_txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : op=rotation|partition|fusion;valeurs=1,2,3,4"}
	for v: String in valeurs_txt.split(","):
		valeurs.append(int(v.strip_edges()))
	var resultat: Array = []
	if op == "rotation":
		if valeurs.size() > 0:
			var moitie: int = int(valeurs.size() / 2.0)
			var i: int = moitie
			while i < valeurs.size():
				resultat.append(valeurs[i])
				i += 1
			i = 0
			while i < moitie:
				resultat.append(valeurs[i])
				i += 1
	elif op == "partition":
		var pairs: Array = []
		var impairs: Array = []
		for v: int in valeurs:
			if v % 2 == 0:
				pairs.append(v)
			else:
				impairs.append(v)
		resultat = pairs
		resultat.append(-1)
		for v: int in impairs:
			resultat.append(v)
	elif op == "fusion":
		var moitie: int = int(valeurs.size() / 2.0)
		var a: Array = valeurs.slice(0, moitie)
		var b: Array = valeurs.slice(moitie)
		a.sort()
		b.sort()
		var ia: int = 0
		var ib: int = 0
		while ia < a.size() and ib < b.size():
			if int(a[ia]) <= int(b[ib]):
				resultat.append(a[ia])
				ia += 1
			else:
				resultat.append(b[ib])
				ib += 1
		while ia < a.size():
			resultat.append(a[ia])
			ia += 1
		while ib < b.size():
			resultat.append(b[ib])
			ib += 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "op attendue : rotation, partition ou fusion"}
	var txt: Array = []
	for v: int in resultat:
		txt.append(str(v))
	return {"ok": true, "resultat": op + " -> " + ", ".join(txt), "error": ""}
func detail_rapport() -> String:
	return "operations denses : rotation, partition, fusion (pur calcul)"
const ACTIONS: Array = ["packedop_ops", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"packedop_ops": "_t_packedop_ops", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "packedopkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["packedop_ops", "aide", "reset"])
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
	lignes.append("PackedOp v6-65")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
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
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$PackedOpTest = @'
extends RefCounted
func test_packedop_ops() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"})
	if not bool(r.get("ok", false)): return "packedop_ops : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: PackedOp = PackedOp.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: PackedOp = PackedOp.new()
	var t: String = k.rapport()
	if t.strip_edges() == "": return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: PackedOp = PackedOp.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: PackedOp = PackedOp.new()
	k.run({"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: PackedOp = PackedOp.new()
	var r1: Dictionary = k1.run({"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"})
	var k2: PackedOp = PackedOp.new()
	var r2: Dictionary = k2.run({"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/packed_op.gd" $PackedOp
Write-FileUtf8 "tests/packedopkit_test.gd" $PackedOpTest
$AllScripts = @($PackedOp, $PackedOpTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[PACKEDOPKIT] v6-65 termine : verification OK - 10 tests"
