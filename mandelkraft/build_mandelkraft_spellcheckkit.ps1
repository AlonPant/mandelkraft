# Monolithe 164/200 spellcheckkit (INTERFACE)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$SpellCheckUi = @'
class_name SpellCheckUi
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var dico: Array = ["preferences", "fichier", "edition", "outils", "aide", "agent", "memoire", "console", "export", "recherche"]
func _levenshtein(a: String, b: String) -> int:
	var precedent: Array = []
	var j: int = 0
	while j <= b.length():
		precedent.append(j)
		j += 1
	var i: int = 1
	while i <= a.length():
		var courant: Array = [i]
		j = 1
		while j <= b.length():
			var cout: int = 1
			if a[i - 1] == b[j - 1]:
				cout = 0
			courant.append(mini(mini(int(courant[j - 1]) + 1, int(precedent[j]) + 1), int(precedent[j - 1]) + cout))
			j += 1
		precedent = courant
		i += 1
	return int(precedent[b.length()])
func _t_spellui_check(args: Dictionary) -> Dictionary:
	var texte: String = str(args.get("texte", "")).strip_edges().to_lower()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte attendu : texte=<mot ou phrase>"}
	var mots: PackedStringArray = texte.split(" ")
	var suggestions: Array = []
	for mot: String in mots:
		if mot.length() < 3:
			continue
		if dico.has(mot):
			continue
		var meilleure: String = ""
		var meilleure_d: int = 3
		for candidat: String in dico:
			var d: int = _levenshtein(mot, candidat)
			if d < meilleure_d:
				meilleure_d = d
				meilleure = candidat
		if meilleure == "":
			suggestions.append(mot + " : inconnu")
		else:
			suggestions.append(mot + " -> " + meilleure + " (distance " + str(meilleure_d) + ")")
	if suggestions.is_empty(): return {"ok": true, "resultat": "orthographe conforme", "error": ""}
	return {"ok": true, "resultat": "\n".join(suggestions), "error": ""}
func detail_rapport() -> String:
	return "dictionnaire d interface : " + str(dico.size()) + " mots"
const ACTIONS: Array = ["spellui_check", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"spellui_check": "_t_spellui_check", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "spellcheckkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["spellui_check", "aide", "reset"])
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
	lignes.append("SpellCheckUi v6-65")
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
	var plan: Array = [[{"texte": "prference", "action": "spellui_check"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$SpellCheckUiTest = @'
extends RefCounted
func test_spellui_check() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"texte": "prference", "action": "spellui_check"})
	if not bool(r.get("ok", false)): return "spellui_check : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: SpellCheckUi = SpellCheckUi.new()
	k.run({"texte": "prference", "action": "spellui_check"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: SpellCheckUi = SpellCheckUi.new()
	var r1: Dictionary = k1.run({"texte": "prference", "action": "spellui_check"})
	var k2: SpellCheckUi = SpellCheckUi.new()
	var r2: Dictionary = k2.run({"texte": "prference", "action": "spellui_check"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/spell_check_ui.gd" $SpellCheckUi
Write-FileUtf8 "tests/spellcheckkit_test.gd" $SpellCheckUiTest
$AllScripts = @($SpellCheckUi, $SpellCheckUiTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[SPELLCHECKKIT] v6-65 termine : verification OK - 10 tests"
