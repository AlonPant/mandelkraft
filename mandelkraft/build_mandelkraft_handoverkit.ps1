# ============================================================
# build_mandelkraft_handoverkit.ps1 - MONOLITHE HANDOVER v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : passation : dossier de reprise entre deux agents ou
#        deux sessions (etat, decisions, restes a faire,
#        pieges rencontres), format declare, verification de
#        completude, export texte, historique plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/handover.gd       (Handover, class_name HandOverKit)
#   - tests/handover_test.gd     (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : handover_write, handover_read
# Commande : /handover
# Cles i18n : handover.titre, handover.write_ok, handover.complet, handover.manques
# Ligne TOOL protocolkit/uidocs :
#   handover_write(etat, decisions, restes, pieges) -> ecrit un dossier de passation
#   handover_read() -> relit la derniere passation avec verif de completude
# COMMANDS cmdkit : handover_write, handover_read ; menu ui : Handover
# BRANCHE DISPATCH (agentcorekit) :
#   var handover_path: String = "res://addons/mandelkrafter/ai/tools/handover.gd"
#   if not ResourceLoader.exists(handover_path):
#       handover_path = ""
#   "handover_write": if handover_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-handoverkit
# title: Mandelkraft - Handover v1.4
# type: code
# language: powershell

param([switch]$Forcer)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

function Write-FileUtf8 {
	param([string]$RelPath, [string]$Content)
	$FullPath = Join-Path $TargetDir $RelPath
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path $Parent)) {
		New-Item -ItemType Directory -Path $Parent -Force | Out-Null
	}
	if ((Test-Path $FullPath) -and (-not $Forcer)) {
		Write-Host "[HANDOVERKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[HANDOVERKIT] ecrit : $RelPath"
}

$core = @'
class_name HandOverKit
extends RefCounted

# Handover : passation entre deux agents ou deux sessions.
# Un dossier de reprise porte quatre sections declarees (etat,
# decisions, restes a faire, pieges rencontres), un horodatage,
# une verification de completude et un export texte plafonne.
# Historique plafonne, horloge injectable.

const PLAFOND_SECTIONS: int = 32
const PLAFOND_HISTORIQUE: int = 10
const SECTIONS: Array = ["etat", "decisions", "restes", "pieges"]

var _horloge: Object
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _section_valide(items: Array) -> bool:
	if items.size() > PLAFOND_SECTIONS:
		return false
	for e in items:
		if not (e is String):
			return false
		var texte: String = e as String
		if texte.length() < 1 or texte.length() > 200:
			return false
	return true

func write(etat: Array, decisions: Array, restes: Array, pieges: Array) -> Dictionary:
	if not _section_valide(etat) or not _section_valide(decisions) or not _section_valide(restes) or not _section_valide(pieges):
		return {"ok": false, "resultat": {}, "error": "section invalide"}
	var dossier: Dictionary = {"etat": etat, "decisions": decisions, "restes": restes, "pieges": pieges, "horodatage": str(_maintenant())}
	_historique.append(dossier)
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"horodatage": dossier["horodatage"], "sections": SECTIONS.size()}, "error": ""}

func read() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune passation"}
	var dossier: Dictionary = _historique[_historique.size() - 1] as Dictionary
	var manques: Array = []
	for s in SECTIONS:
		var liste: Array = dossier.get(s, []) as Array
		if liste.is_empty():
			manques.append(s)
	return {"ok": true, "resultat": {"dossier": dossier, "manques": manques, "complet": manques.is_empty()}, "error": ""}

func export_texte() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune passation"}
	var dossier: Dictionary = _historique[_historique.size() - 1] as Dictionary
	var lignes: Array = []
	for s in SECTIONS:
		lignes.append("[" + (s as String) + "]")
		var liste: Array = dossier.get(s, []) as Array
		for e in liste:
			lignes.append("- " + (e as String))
	return {"ok": true, "resultat": {"lignes": lignes, "total": lignes.size()}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["write(etat: Array, decisions: Array, restes: Array, pieges: Array) -> Dictionary", "read() -> Dictionary", "export_texte() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "handoverkit", "version": "1.3", "classe": "HandOverKit", "fichiers": ["addons/mandelkrafter/ai/tools/handover.gd", "tests/handover_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var h: HandOverKit = HandOverKit.new(horloge_factice)
	var v0: Dictionary = h.read()
	resultats.append({"nom": "read_vide_refuse", "ok": not bool(v0.get("ok", true))})
	var v1: Dictionary = h.write(["module x termine"], ["choix sqlite"], ["portage y"], ["piege z"])
	resultats.append({"nom": "write_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = h.write(["a"], [], ["c"], ["d"])
	var v2_res: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "read_derniere", "ok": bool(v2.get("ok", false)) and v2_res.has("horodatage")})
	var v3: Dictionary = h.read()
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	var manques: Array = v3_res.get("manques", []) as Array
	resultats.append({"nom": "manques_detectes", "ok": bool(v3_res.get("complet", true)) == false and manques.size() == 1})
	var v4: Dictionary = h.write(["etat"], ["decision"], ["reste"], ["piege"])
	var v5: Dictionary = h.read()
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "complet_ok", "ok": bool(v5_res.get("complet", false)) and bool(v4.get("ok", false))})
	var v6: Dictionary = h.export_texte()
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "export_ok", "ok": int(v6_res.get("total", 0)) >= 8})
	var v7: Dictionary = h.write(["x" + "y"], ["a"], ["b"], ["c"])
	resultats.append({"nom": "historique_une_entree", "ok": int(h.historique().get("resultat", {}).get("entrees", 0)) == 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class _FabriqueHorloge:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
'@

$test = @'

extends SceneTree

# Harnais headless pour Handover (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/handover.gd").new(HorlogeFactice.new(1.0))

func _verifier_read_vide() -> bool:
	var h: Object = _fabriquer()
	var v: Dictionary = h.read()
	return not bool(v.get("ok", true))

func _verifier_write() -> bool:
	var h: Object = _fabriquer()
	var v: Dictionary = h.write(["etat"], ["decision"], ["reste"], ["piege"])
	return bool(v.get("ok", false))

func _verifier_write_invalide() -> bool:
	var h: Object = _fabriquer()
	var trop: Array = []
	for i in range(33):
		trop.append("item")
	var v: Dictionary = h.write(trop, [], [], [])
	return not bool(v.get("ok", true))

func _verifier_read_derniere() -> bool:
	var h: Object = _fabriquer()
	h.write(["e1"], ["d1"], ["r1"], ["p1"])
	h.write(["e2"], ["d2"], ["r2"], ["p2"])
	var v: Dictionary = h.read()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var dossier: Dictionary = res.get("dossier", {}) as Dictionary
	var etat: Array = dossier.get("etat", []) as Array
	return etat.size() == 1 and (etat[0] as String) == "e2"

func _verifier_manques() -> bool:
	var h: Object = _fabriquer()
	h.write(["etat"], [], ["reste"], [])
	var v: Dictionary = h.read()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var manques: Array = res.get("manques", []) as Array
	return bool(res.get("complet", true)) == false and manques.size() == 2

func _verifier_export() -> bool:
	var h: Object = _fabriquer()
	h.write(["etat"], ["decision"], ["reste"], ["piege"])
	var v: Dictionary = h.export_texte()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 8

func _verifier_historique() -> bool:
	var h: Object = _fabriquer()
	h.write(["e"], ["d"], ["r"], ["p"])
	h.write(["e"], ["d"], ["r"], ["p"])
	var v: Dictionary = h.historique()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 2

func _verifier_self_test() -> bool:
	var h: Object = _fabriquer()
	var st: Dictionary = h.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["read_vide", _verifier_read_vide],
		["write", _verifier_write],
		["write_invalide", _verifier_write_invalide],
		["read_derniere", _verifier_read_derniere],
		["manques", _verifier_manques],
		["export", _verifier_export],
		["historique", _verifier_historique],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("handover_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/handover.gd" $core
Write-FileUtf8 "tests/handover_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/handover.gd", "tests/handover_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[HANDOVERKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[HANDOVERKIT] termine."
