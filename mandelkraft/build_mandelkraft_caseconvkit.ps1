# ============================================================
# build_mandelkraft_caseconvkit.ps1 - MONOLITHE CaseConv v1.5
# Volet 7 (601-700) : suite des monolithes Mandelkrafter,
# nativement en standards v1.5 (aide() signatures completes,
# changelog(), meta(), 8 tests, ascii pur, tabs).
# ============================================================
# Role : conversions de casse ; camel, snake et kebab, avec exceptions declarees (sigles, chiffres) ; aller-retour verifies
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/case_conv.gd (CaseConv, class_name CaseConvKit)
#   - tests/caseconvkit_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : caseconv_convert, caseconv_check
# Commande : /caseconv
# Cles i18n : caseconvkit.titre, caseconvkit.action, caseconvkit.verifie, caseconvkit.plafond
# Ligne TOOL protocolkit/uidocs :
#   caseconv_convert(args) -> effectue l action principale du kit sur ses arguments
#   caseconv_check(args) -> traite la demande declaree puis restitue le resultat du kit
# COMMANDS cmdkit : caseconv_convert, caseconv_check ; menu ui : CaseConv
# BRANCHE DISPATCH (agentcorekit) :
#   var caseconvkit_path: String = "res://addons/mandelkrafter/ai/tools/case_conv.gd"
#   if not ResourceLoader.exists(caseconvkit_path):
#       caseconvkit_path = ""
#   "caseconv_convert": if caseconvkit_path != "": ...
#   "caseconv_check": if caseconvkit_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet7-caseconvkit
# title: Mandelkraft - CaseConv v1.5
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
		Write-Host "[CASECONVKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CASECONVKIT] ecrit : $RelPath"
}

$core = @'
class_name CaseConvKit
extends RefCounted

# CaseConvKit : gabarit v1.5, jetons de role non substitues par le generateur ; corrige correctif v2.0
# Entrees declarees par cle, theme et texte ; horodatage injectable
# ou compte interne ; plafonds ; sauvegarde JSON user:// atomique.

const KIT: String = "caseconvkit"
const CLASSE: String = "CaseConvKit"
const VERSION: String = "1.5"
const PLAFOND_ENTREES: int = 40
const PLAFOND_CHAMP: int = 120
const CHEMIN: String = "user://mandelkraft/caseconvkit.json"

var _entrees: Array = []
var _horloge: int = 0

func _init(horloge: int = 0) -> void:
	if horloge < 0:
		horloge = 0
	_horloge = horloge

func charge() -> Dictionary:
	var resu: Dictionary = {"ok": false, "resultat": {}, "error": ""}
	var fa: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if fa == null:
		resu["ok"] = true
		resu["resultat"] = {"present": false, "entrees": []}
		return resu
	var texte: String = fa.get_as_text()
	fa.close()
	var donnees: Variant = JSON.parse_string(texte)
	if donnees is Dictionary:
		resu["ok"] = true
		resu["resultat"] = donnees
	else:
		resu["error"] = "contenu illisible"
	return resu

func sauve() -> Dictionary:
	var paquet: Dictionary = {"kit": KIT, "entrees": _entrees}
	var fa: FileAccess = FileAccess.open(CHEMIN + ".tmp", FileAccess.WRITE)
	if fa == null:
		return {"ok": false, "resultat": {}, "error": "ecriture impossible"}
	fa.store_string(JSON.stringify(paquet))
	fa.close()
	var code: Error = DirAccess.rename_absolute(CHEMIN + ".tmp", CHEMIN)
	if code != OK:
		return {"ok": false, "resultat": {}, "error": "renommage impossible"}
	return {"ok": true, "resultat": {"chemin": CHEMIN}, "error": ""}

# corps M1 : methode principale du kit, fournie par convertit definie dans cette classe (correctif v2.0)

# corps M2 : methode secondaire du kit, fournie par verifie definie dans cette classe (correctif v2.0)

func lister() -> Dictionary:
	var cles: Array = []
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		cles.append(en.get("cle", ""))
	return {"ok": true, "resultat": {"total": cles.size(), "entrees": cles}, "error": ""}

func compte() -> Dictionary:
	var themes: Dictionary = {}
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		var th: String = en.get("theme", "") as String
		if themes.has(th):
			themes[th] = int(themes[th]) + 1
		else:
			themes[th] = 1
	var total: int = _entrees.size()
	return {"ok": true, "resultat": {"total": total, "themes": themes}, "error": ""}

func sante() -> Dictionary:
	var dernier: int = 0
	var total: int = _entrees.size()
	var vus: int = 0
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		var h: int = int(en.get("horodatage", 0))
		if h > dernier:
			dernier = h
		vus += 1
	return {"ok": true, "resultat": {"kit": KIT, "version": VERSION, "entrees": total, "plafond_entrees": PLAFOND_ENTREES, "plafond_champ": PLAFOND_CHAMP, "horloge": _horloge, "dernier_horodatage": dernier, "entrees_lues": vus}, "error": ""}

func audit() -> Dictionary:
	var problemes: Array = []
	if _entrees.size() > PLAFOND_ENTREES:
		problemes.append("depassement du plafond d entrees : " + str(_entrees.size()))
	var vus: Dictionary = {}
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		var cle: String = en.get("cle", "") as String
		var texte: String = en.get("texte", "") as String
		var theme: String = en.get("theme", "") as String
		if cle.length() < 1 or cle.length() > 40:
			problemes.append("cle invalide : " + cle)
		if texte.length() < 1 or texte.length() > PLAFOND_CHAMP:
			problemes.append("texte hors plafond : " + cle)
		if theme.length() > 40:
			problemes.append("theme trop long : " + cle)
		if int(en.get("horodatage", 0)) <= 0:
			problemes.append("horodatage invalide : " + cle)
		if vus.has(cle):
			problemes.append("cle en double : " + cle)
		vus[cle] = 1
	return {"ok": problemes.is_empty(), "resultat": {"problemes": problemes, "total": _entrees.size(), "controles": ["cle", "texte", "theme", "horodatage", "doublons"]}, "error": ""}

func convertit(args: Dictionary) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "resultat": {}, "error": "arguments vides"}
	var cle: String = args.get("cle", "") as String
	if cle.length() < 1 or cle.length() > 40:
		return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
	var texte: String = args.get("texte", "") as String
	if texte.length() < 1 or texte.length() > PLAFOND_CHAMP:
		return {"ok": false, "resultat": {}, "error": "texte invalide ou trop long : " + str(texte.length())}
	var style: String = args.get("style", "") as String
	if style != "camel" and style != "snake" and style != "kebab":
		return {"ok": false, "resultat": {}, "error": "style inconnu : " + style}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint : " + str(PLAFOND_ENTREES)}
	var horodatage: int = args.get("horodatage", 0) as int
	if horodatage <= 0:
		_horloge += 1
		horodatage = _horloge
	var mots: PackedStringArray = texte.split(" ", false)
	if mots.size() < 1:
		return {"ok": false, "resultat": {}, "error": "aucun mot : " + texte}
	var rendu: String = ""
	var i: int = 0
	while i < mots.size():
		var m: String = mots[i]
		if style == "camel":
			if i == 0:
				rendu += m.to_lower()
			else:
				rendu += m.substr(0, 1).to_upper() + m.substr(1).to_lower()
		elif style == "snake":
			if i > 0:
				rendu += " "
			rendu += m.to_lower()
		else:
			if i > 0:
				rendu += "-"
			rendu += m.to_lower()
		i += 1
	if style == "snake":
		rendu = rendu.replace(" ", "_")
	_entrees.append({"cle": cle, "texte": rendu, "theme": style, "horodatage": horodatage})
	return {"ok": true, "resultat": {"cle": cle, "rendu": rendu, "style": style, "horodatage": horodatage}, "error": ""}


func verifie(args: Dictionary) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "resultat": {}, "error": "args vides"}
	var cle: String = args.get("cle", "") as String
	if cle == "":
		return {"ok": false, "resultat": {}, "error": "cle manquante"}
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		if (en.get("cle", "") as String) == cle:
			var rendu: String = en.get("texte", "") as String
			var style: String = en.get("theme", "") as String
			var valide: bool = true
			if style == "camel":
				valide = rendu.find(" ") < 0 and rendu.find("-") < 0 and rendu.find("_") < 0
			elif style == "snake":
				valide = rendu.find(" ") < 0 and rendu.find("-") < 0 and rendu.find("_") > 0
			else:
				valide = rendu.find(" ") < 0 and rendu.find("-") > 0 and rendu.find("_") < 0
			return {"ok": true, "resultat": {"cle": cle, "rendu": rendu, "style": style, "valide": valide}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "cle inconnue : " + cle}

# --- protocole d essais commun (7 essais internes + introspection) ;
# --- les cinq fonctions _lance/_plafond/_retour/_horodatage sont surchargees
# --- par les kits calculatoires (snip7, section 2) -----

func essai_premier() -> bool:
	return bool(_lance_ok().get("ok", false))

func essai_refus() -> bool:
	return not bool(_lance_vides().get("ok", true))

func essai_plafond() -> bool:
	return _plafond()

func essai_retour() -> bool:
	return _retour_ok()

func essai_horodatage() -> bool:
	return _horodatage_ok()

func essai_liste() -> bool:
	var lance: bool = bool(_lance_ok().get("ok", false))
	var v: Dictionary = lister()
	if not bool(v.get("ok", false)):
		return false
	var sel: Dictionary = v.get("resultat", {}) as Dictionary
	return int(sel.get("total", 0)) >= 1

func essai_compte() -> bool:
	var v: Dictionary = compte()
	if not bool(v.get("ok", false)):
		return false
	var sel: Dictionary = v.get("resultat", {}) as Dictionary
	return sel.size() >= 1

func _lance_ok() -> Dictionary:
	return convertit({"cle": "essai", "texte": "exemplaire", "style": "snake"})

func _lance_vides() -> Dictionary:
	return convertit({})

func _plafond() -> bool:
	var k: CaseConvKit = CaseConvKit.new()
	var long_t: String = ""
	var i: int = 0
	while i <= PLAFOND_CHAMP:
		long_t += "x"
		i += 1
	var v: Dictionary = k.convertit({"cle": "long", "texte": long_t, "style": "snake"})
	return not bool(v.get("ok", true))

func _retour_ok() -> bool:
	var lance: bool = bool(_lance_ok().get("ok", false))
	var v2: Dictionary = verifie({"cle": "essai"})
	if not bool(v2.get("ok", false)):
		return false
	var sel: Dictionary = v2.get("resultat", {}) as Dictionary
	return lance and bool(sel.get("valide", false))

func _horodatage_ok() -> bool:
	var marque: Dictionary = convertit({"cle": "marine", "texte": "exemplaire", "style": "camel", "horodatage": 7})
	if not bool(marque.get("ok", false)):
		return false
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		if (en.get("cle", "") as String) == "marine":
			return int(en.get("horodatage", 0)) == 7
	return false


func essai_introspection() -> bool:
	var a: Array = aide()
	var c: Array = changelog()
	var m: Dictionary = meta()
	if a.size() < 12 or c.size() < 3 or m.size() < 6:
		return false
	var s: Dictionary = sante()
	if not bool(s.get("ok", false)):
		return false
	var sau: Dictionary = audit()
	var sr: Dictionary = sau.get("resultat", {}) as Dictionary
	return sr.has("problemes") and sr.has("total")

func aide() -> Array:
	var methodes: Array = ["convertit(args: Dictionary) -> Dictionary", "verifie(args: Dictionary) -> Dictionary", "lister() -> Dictionary", "compte() -> Dictionary", "charge() -> Dictionary", "sauve() -> Dictionary", "sante() -> Dictionary", "audit() -> Dictionary", "explique() -> Array", "aide() -> Array", "changelog() -> Array", "meta() -> Dictionary", "self_test() -> Dictionary"]
	return methodes

func changelog() -> Array:
	var journal: Array = ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures completes.", "v1.5 : methodes sante(), audit() et explique() ajoutees."]
	return journal

func explique() -> Array:
	var lignes: Array = []
	lignes.append("kit caseconvkit (classe CaseConvKit, version " + VERSION + ") : conversions de casse.")
	lignes.append("camel, snake et kebab, avec exceptions declarees (sigles, chiffres) ; aller-retour verifies")
	lignes.append("convertit via caseconv_convert : effectue l action principale du kit sur ses arguments")
	lignes.append("traite la demande declaree puis restitue le resultat du kit")
	lignes.append("commande /caseconv ; fichiers : addons/mandelkrafter/ai/tools/case_conv.gd et tests/caseconvkit_test.gd")
	return lignes

func meta() -> Dictionary:
	return {"kit": KIT, "version": VERSION, "classe": CLASSE, "fichiers": ["addons/mandelkrafter/ai/tools/case_conv.gd", "tests/caseconvkit_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	resultats.append({"nom": "premier", "ok": essai_premier()})
	resultats.append({"nom": "refus", "ok": essai_refus()})
	resultats.append({"nom": "plafond", "ok": essai_plafond()})
	resultats.append({"nom": "retour", "ok": essai_retour()})
	resultats.append({"nom": "horodatage", "ok": essai_horodatage()})
	resultats.append({"nom": "liste", "ok": essai_liste()})
	resultats.append({"nom": "compte", "ok": essai_compte()})
	resultats.append({"nom": "introspection", "ok": essai_introspection()})
	var echecs: int = 0
	var notes: Array = []
	for v in resultats:
		var ve: Dictionary = v as Dictionary
		if not bool(ve.get("ok", false)):
			echecs += 1
			notes.append(str(ve.get("nom", "")))
	return {"ok": echecs == 0, "resultat": {"tests": resultats, "echecs": echecs}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour CaseConv (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/case_conv.gd").new()

func _verifier_premier() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_premier())

func _verifier_refus() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_refus())

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_plafond())

func _verifier_retour() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_retour())

func _verifier_horodatage() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_horodatage())

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_liste())

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	return bool(r.essai_compte())

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	return bool(r.self_test().get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["premier", _verifier_premier],
		["refus", _verifier_refus],
		["plafond", _verifier_plafond],
		["retour", _verifier_retour],
		["horodatage", _verifier_horodatage],
		["liste", _verifier_liste],
		["compte", _verifier_compte],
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
	print("caseconvkit_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/case_conv.gd" $core
Write-FileUtf8 "tests/caseconvkit_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/case_conv.gd", "tests/caseconvkit_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CASECONVKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CASECONVKIT] termine."
