# ============================================================
# build_mandelkraft_schemacheckkit.ps1 - MONOLITHE SCHEMACHECK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : verification de donnees contre un schema declare : types
#        attendus (texte, nombre, booleen), champs obligatoires et
#        optionnels, liste des ecarts trouvee, plafond d ecarts
#        rapportes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/schema_check.gd    (SchemaCheck, class_name SchemacheckKit)
#   - tests/schema_check_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : schemacheck_verifie, schemacheck_ecarts
# Commande : /schemacheck
# Cles i18n : schemacheck.titre, schemacheck.valide, schemacheck.ecart, schemacheck.type
# Ligne TOOL protocolkit/uidocs :
#   schemacheck_verifie(objet) -> verdict (valide, ecarts)
#   schemacheck_ecarts() -> derniers ecarts trouves
# COMMANDS cmdkit : schemacheck_verifie, schemacheck_ecarts ; menu ui : SchemaCheck
# BRANCHE DISPATCH (agentcorekit) :
#   var schemacheck_path: String = "res://addons/mandelkrafter/ai/core/schema_check.gd"
#   if not ResourceLoader.exists(schemacheck_path):
#       schemacheck_path = ""
#   "schemacheck_verifie": if schemacheck_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-schemacheckkit
# title: Mandelkraft - SchemaCheck v1.4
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
		Write-Host "[SCHEMACHECKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SCHEMACHECKKIT] ecrit : $RelPath"
}

$core = @'
class_name SchemacheckKit
extends RefCounted

# SchemaCheck : verification d un objet contre un schema declare.
# Schema = dictionnaire champ -> {"type": "texte"|"nombre"|"booleen",
# "obligatoire": bool}. Liste des ecarts (manquant, type faux,
# surplus), plafond d ecarts rapportes.

const ECARTS_MAX: int = 20

var _schema: Dictionary = {}
var _derniers_ecarts: Array = []

func _init(schema: Dictionary = {}) -> void:
	_schema = schema

func _type_ok(valeur, type_attendu: String) -> bool:
	if type_attendu == "texte":
		return valeur is String
	if type_attendu == "nombre":
		return valeur is int or valeur is float
	if type_attendu == "booleen":
		return valeur is bool
	return false

func verifie(objet: Dictionary) -> Dictionary:
	_derniers_ecarts = []
	for champ in _schema.keys():
		var definition: Dictionary = _schema[champ] as Dictionary
		var obligatoire: bool = bool(definition.get("obligatoire", false))
		var type_attendu: String = str(definition.get("type", "texte"))
		if not objet.has(champ):
			if obligatoire:
				_derniers_ecarts.append({"champ": str(champ), "ecart": "manquant"})
			continue
		if not _type_ok(objet[champ], type_attendu):
			_derniers_ecarts.append({"champ": str(champ), "ecart": "type attendu : " + type_attendu})
	for champ in objet.keys():
		if not _schema.has(champ):
			_derniers_ecarts.append({"champ": str(champ), "ecart": "champ surplus"})
	while _derniers_ecarts.size() > ECARTS_MAX:
		_derniers_ecarts.pop_front()
	return {"ok": true, "resultat": {"valide": _derniers_ecarts.is_empty(), "ecarts": _derniers_ecarts.size()}, "error": ""}

func ecarts() -> Dictionary:
	return {"ok": true, "resultat": {"ecarts": _derniers_ecarts}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verifie(objet: Dictionary) -> Dictionary", "ecarts() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "schemacheckkit", "version": "1.3", "classe": "SchemacheckKit", "fichiers": ["addons/mandelkrafter/ai/core/schema_check.gd", "tests/schema_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var schema: Dictionary = {
		"nom": {"type": "texte", "obligatoire": true},
		"age": {"type": "nombre", "obligatoire": false},
		"actif": {"type": "booleen", "obligatoire": true}
	}
	var k: SchemacheckKit = SchemacheckKit.new(schema)
	var v1: Dictionary = k.verifie({"nom": "alice", "actif": true})
	resultats.append({"nom": "valide", "ok": bool(v1.get("resultat", {}).get("valide", false))})
	var v2: Dictionary = k.verifie({"actif": true})
	var e2: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "champ_manquant", "ok": not bool(v2.get("resultat", {}).get("valide", true)) and e2.size() == 1 and str((e2[0] as Dictionary).get("champ", "")) == "nom"})
	var v3: Dictionary = k.verifie({"nom": "alice", "actif": true, "age": "trente"})
	var e3: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "type_faux", "ok": e3.size() == 1 and (e3[0] as Dictionary).get("ecart", "").find("nombre") >= 0})
	var v4: Dictionary = k.verifie({"nom": "alice", "actif": true, "xyz": 1})
	var e4: Array = k.ecarts().get("resultat", {}).get("ecarts", []) as Array
	resultats.append({"nom": "champ_surplus", "ok": e4.size() == 1 and str((e4[0] as Dictionary).get("ecart", "")) == "champ surplus"})
	var v5: Dictionary = k.verifie({"nom": "alice", "actif": true, "age": 30})
	resultats.append({"nom": "optionnel", "ok": bool(v5.get("resultat", {}).get("valide", false))})
	var schema_min: Dictionary = {"a": {"type": "texte", "obligatoire": true}}
	var p: SchemacheckKit = SchemacheckKit.new(schema_min)
	var gros: Dictionary = {}
	for i in range(25):
		gros["champ" + str(i)] = 1
	p.verifie(gros)
	resultats.append({"nom": "ecarts_plafonnes", "ok": int(p.ecarts().get("resultat", {}).get("ecarts", []).size()) == 20})
	var vide: SchemacheckKit = SchemacheckKit.new()
	var v6: Dictionary = vide.verifie({"nimporte": 1})
	resultats.append({"nom": "schema_vide", "ok": not bool(v6.get("resultat", {}).get("valide", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour SchemaCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var schema: Dictionary = {
		"nom": {"type": "texte", "obligatoire": true},
		"actif": {"type": "booleen", "obligatoire": true}
	}
	return load("res://addons/mandelkrafter/ai/core/schema_check.gd").new(schema)

func _verifier_valide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "alice", "actif": true})
	return bool(v.get("resultat", {}).get("valide", false))

func _verifier_champ_manquant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"actif": true})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_type_faux() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": 12, "actif": true})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_champ_surplus() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "a", "actif": true, "xyz": 1})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_optionnel() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "a", "actif": true})
	return bool(v.get("resultat", {}).get("valide", false))

func _verifier_ecarts_plafonnes() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/schema_check.gd").new({"a": {"type": "texte", "obligatoire": true}})
	var gros: Dictionary = {}
	for i in range(25):
		gros["champ" + str(i)] = 1
	r.verifie(gros)
	var e: Array = r.ecarts().get("resultat", {}).get("ecarts", []) as Array
	return e.size() == 20

func _verifier_schema_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/schema_check.gd").new()
	var v: Dictionary = r.verifie({"nimporte": 1})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["valide", _verifier_valide],
		["champ_manquant", _verifier_champ_manquant],
		["type_faux", _verifier_type_faux],
		["champ_surplus", _verifier_champ_surplus],
		["optionnel", _verifier_optionnel],
		["ecarts_plafonnes", _verifier_ecarts_plafonnes],
		["schema_vide", _verifier_schema_vide],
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
	print("schemacheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/schema_check.gd" $core
Write-FileUtf8 "tests/schema_check_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/schema_check.gd", "tests/schema_check_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SCHEMACHECKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SCHEMACHECKKIT] termine."
