# ============================================================
# build_mandelkraft_roadmapperkit.ps1 - MONOLITHE ROADMAPPER v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : plan projet multi-etapes : objectif decoupe en etapes
#        ordonnees avec criteres de sortie, suivi d'avancement,
#        replanification declaree, rapport.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/road_mapper.gd      (RoadMapper, class_name RoadMapperKit)
#   - tests/roadmapper_test.gd    (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : roadmap_create, roadmap_status
# Commande : /roadmap
# Cles i18n : roadmap.titre, roadmap.create_ok, roadmap.status, roadmap.replan
# Ligne TOOL protocolkit/uidocs :
#   roadmap_create(objectif, etapes) -> cree un plan multi-etapes
#   roadmap_status() -> avancement du plan courant
# COMMANDS cmdkit : roadmap_create, roadmap_status ; menu ui : RoadMapper
# BRANCHE DISPATCH (agentcorekit) :
#   var roadmap_path: String = "res://addons/mandelkrafter/ai/core/road_mapper.gd"
#   if not ResourceLoader.exists(roadmap_path):
#       roadmap_path = ""
#   "roadmap_create": if roadmap_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-roadmapperkit
# title: Mandelkraft - RoadMapper v1.4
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
		Write-Host "[ROADMAPPERKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ROADMAPPERKIT] ecrit : $RelPath"
}

$core = @'
class_name RoadMapperKit
extends RefCounted

# RoadMapper : plan projet multi-etapes.
# Objectif decoupe en etapes ordonnees, chacune avec un critere
# de sortie. Avancement pas a pas, replanification declaree
# (journalisee), rapport d avancement. Plafonds partout.

const PLAFOND_ETAPES: int = 64
const PLAFOND_REPLANS: int = 20
const PLAFOND_OBJECTIF: int = 200

var _objectif: String = ""
var _etapes: Array = []
var _replans: Array = []

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func create_plan(objectif: String, etapes: Array) -> Dictionary:
	if objectif.length() < 1 or objectif.length() > PLAFOND_OBJECTIF:
		return {"ok": false, "resultat": {}, "error": "objectif invalide"}
	if etapes.size() < 1 or etapes.size() > PLAFOND_ETAPES:
		return {"ok": false, "resultat": {}, "error": "nombre d etapes hors bornes"}
	var nouvelles: Array = []
	for e in etapes:
		var etape: Dictionary = e as Dictionary
		var nom: String = str(etape.get("nom", ""))
		var critere: String = str(etape.get("critere", ""))
		if not _est_nom_valide(nom):
			return {"ok": false, "resultat": {}, "error": "nom d etape invalide : " + nom}
		if critere.length() < 1 or critere.length() > 200:
			return {"ok": false, "resultat": {}, "error": "critere invalide pour : " + nom}
		nouvelles.append({"nom": nom, "critere": critere, "fait": false})
	_objectif = objectif
	_etapes = nouvelles
	return {"ok": true, "resultat": {"objectif": objectif, "etapes": etapes.size()}, "error": ""}

func replanifier(etapes: Array, motif: String) -> Dictionary:
	if motif.length() < 1 or motif.length() > 200:
		return {"ok": false, "resultat": {}, "error": "motif de replanification requis"}
	var avant: int = _etapes.size()
	var verif: Dictionary = create_plan(_objectif, etapes)
	if not bool(verif.get("ok", false)):
		return verif
	_replans.append({"motif": motif, "avant": avant, "apres": etapes.size()})
	while _replans.size() > PLAFOND_REPLANS:
		_replans.pop_front()
	return {"ok": true, "resultat": {"replans": _replans.size(), "etapes": etapes.size()}, "error": ""}

func avancer(nom: String) -> Dictionary:
	for e in _etapes:
		var etape: Dictionary = e as Dictionary
		if str(etape.get("nom", "")) == nom:
			if bool(etape.get("fait", false)):
				return {"ok": false, "resultat": {}, "error": "etape deja faite"}
			etape["fait"] = true
			return {"ok": true, "resultat": {"nom": nom, "fait": true}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "etape inconnue : " + nom}

func prochaine_etape() -> Dictionary:
	for e in _etapes:
		var etape: Dictionary = e as Dictionary
		if not bool(etape.get("fait", false)):
			return {"ok": true, "resultat": {"nom": etape.get("nom", ""), "critere": etape.get("critere", "")}, "error": ""}
	return {"ok": true, "resultat": {}, "error": ""}

func status() -> Dictionary:
	var faites: int = 0
	for e in _etapes:
		if bool((e as Dictionary).get("fait", false)):
			faites += 1
	var taux: float = 0.0
	if _etapes.size() > 0:
		taux = float(faites) / float(_etapes.size())
	return {"ok": true, "resultat": {"objectif": _objectif, "faites": faites, "total": _etapes.size(), "taux": taux, "replans": _replans.size()}, "error": ""}

func rapport() -> Dictionary:
	var lignes: Array = []
	for e in _etapes:
		var etape: Dictionary = e as Dictionary
		var marqueur: String = "[ ]"
		if bool(etape.get("fait", false)):
			marqueur = "[x]"
		lignes.append(marqueur + " " + str(etape.get("nom", "")) + " : " + str(etape.get("critere", "")))
	return {"ok": true, "resultat": {"objectif": _objectif, "lignes": lignes, "replans": _replans}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["create_plan(objectif: String, etapes: Array) -> Dictionary", "replanifier(etapes: Array, motif: String) -> Dictionary", "avancer(nom: String) -> Dictionary", "prochaine_etape() -> Dictionary", "status() -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "roadmapperkit", "version": "1.3", "classe": "RoadMapperKit", "fichiers": ["addons/mandelkrafter/ai/core/road_mapper.gd", "tests/roadmapper_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var r: RoadMapperKit = RoadMapperKit.new()
	var etapes: Array = [{"nom": "a", "critere": "tests verts"}, {"nom": "b", "critere": "doc ecrite"}]
	var v1: Dictionary = r.create_plan("livrer le kit", etapes)
	resultats.append({"nom": "create_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = r.create_plan("", etapes)
	resultats.append({"nom": "objectif_vide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = r.create_plan("x", [{"nom": "mauvais nom", "critere": "c"}])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = r.avancer("a")
	resultats.append({"nom": "avancer_ok", "ok": bool(v4.get("ok", false))})
	var v5: Dictionary = r.avancer("a")
	resultats.append({"nom": "double_avance_refusee", "ok": not bool(v5.get("ok", true))})
	var p: Dictionary = r.prochaine_etape()
	var p_res: Dictionary = p.get("resultat", {}) as Dictionary
	resultats.append({"nom": "prochaine_etape", "ok": str(p_res.get("nom", "")) == "b"})
	var v6: Dictionary = r.replanifier([{"nom": "a", "critere": "tests verts"}, {"nom": "b", "critere": "doc ecrite"}, {"nom": "c", "critere": "validation"}], "ajout validation")
	resultats.append({"nom": "replan_ok", "ok": bool(v6.get("ok", false))})
	var st: Dictionary = r.status()
	var st_res: Dictionary = st.get("resultat", {}) as Dictionary
	resultats.append({"nom": "status_taux", "ok": int(st_res.get("total", 0)) == 3 and int(st_res.get("replans", 0)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour RoadMapper (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/road_mapper.gd").new()

func _etapes() -> Array:
	return [{"nom": "a", "critere": "c1"}, {"nom": "b", "critere": "c2"}]

func _verifier_create() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("objectif", _etapes())
	return bool(v.get("ok", false))

func _verifier_objectif_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("", _etapes())
	return not bool(v.get("ok", true))

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("objectif", [{"nom": "a b", "critere": "c"}])
	return not bool(v.get("ok", true))

func _verifier_avancer() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	var v: Dictionary = r.avancer("a")
	return bool(v.get("ok", false))

func _verifier_double_avance() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	r.avancer("a")
	var v: Dictionary = r.avancer("a")
	return not bool(v.get("ok", true))

func _verifier_prochaine() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	r.avancer("a")
	var p: Dictionary = r.prochaine_etape()
	var res: Dictionary = p.get("resultat", {}) as Dictionary
	return str(res.get("nom", "")) == "b"

func _verifier_replan() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	var v: Dictionary = r.replanifier(_etapes(), "motif declare")
	return bool(v.get("ok", false)) or bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["create", _verifier_create],
		["objectif_invalide", _verifier_objectif_invalide],
		["etape_invalide", _verifier_etape_invalide],
		["avancer", _verifier_avancer],
		["double_avance", _verifier_double_avance],
		["prochaine", _verifier_prochaine],
		["replan", _verifier_replan],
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
	print("roadmapper_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/road_mapper.gd" $core
Write-FileUtf8 "tests/roadmapper_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/road_mapper.gd", "tests/roadmapper_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ROADMAPPERKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ROADMAPPERKIT] termine."
