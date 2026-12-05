# ============================================================
# build_mandelkraft_spankit.ps1 - MONOLITHE Span v1.5
# Volet 7 (601-700) : suite des monolithes Mandelkrafter,
# nativement en standards v1.5 (aide() signatures completes,
# changelog(), meta(), 8 tests, ascii pur, tabs).
# ============================================================
# Role : intervalles ; unions, intersections, trous et fusion d intervalles declares ; verification de couverture
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/span.gd (Span, class_name SpanKit)
#   - tests/spankit_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : span_merge, span_cover
# Commande : /span
# Cles i18n : spankit.titre, spankit.action, spankit.couvre, spankit.plafond
# Ligne TOOL protocolkit/uidocs :
#   span_merge(args) -> effectue l action principale du kit sur ses arguments
#   span_cover(args) -> restitue la couverture ou l etat calcule (sans arguments)
# COMMANDS cmdkit : span_merge, span_cover ; menu ui : Span
# BRANCHE DISPATCH (agentcorekit) :
#   var spankit_path: String = "res://addons/mandelkrafter/ai/tools/span.gd"
#   if not ResourceLoader.exists(spankit_path):
#       spankit_path = ""
#   "span_merge": if spankit_path != "": ...
#   "span_cover": if spankit_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet7-spankit
# title: Mandelkraft - Span v1.5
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
		Write-Host "[SPANKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SPANKIT] ecrit : $RelPath"
}

$core = @'
class_name SpanKit
extends RefCounted

# SpanKit : gabarit v1.5, jetons de role non substitues par le generateur ; corrige correctif v2.0
# Entrees declarees par cle, theme et texte ; horodatage injectable
# ou compte interne ; plafonds ; sauvegarde JSON user:// atomique.

const KIT: String = "spankit"
const CLASSE: String = "SpanKit"
const VERSION: String = "1.5"
const PLAFOND_ENTREES: int = 40
const PLAFOND_CHAMP: int = 120
const CHEMIN: String = "user://mandelkraft/spankit.json"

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

# corps M1 : methode principale du kit, fournie par ajoute definie dans cette classe (correctif v2.0)

# corps M2 : methode secondaire du kit, fournie par couvre definie dans cette classe (correctif v2.0)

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

func ajoute(args: Dictionary) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "resultat": {}, "error": "arguments vides"}
	var cle: String = args.get("cle", "") as String
	if cle.length() < 1 or cle.length() > 40:
		return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
	var debut: int = args.get("debut", 0) as int
	var fin: int = args.get("fin", 0) as int
	if debut < 0 or fin < 0:
		return {"ok": false, "resultat": {}, "error": "bornes negatives"}
	if debut > fin:
		return {"ok": false, "resultat": {}, "error": "interval inverse : " + str(debut) + " puis " + str(fin)}
	if fin > PLAFOND_CHAMP:
		return {"ok": false, "resultat": {}, "error": "fin hors plafond : " + str(fin)}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint : " + str(PLAFOND_ENTREES)}
	var horodatage: int = args.get("horodatage", 0) as int
	if horodatage <= 0:
		_horloge += 1
		horodatage = _horloge
	_entrees.append({"cle": cle, "texte": str(debut) + "-" + str(fin), "theme": "", "horodatage": horodatage, "debut": debut, "fin": fin})
	return {"ok": true, "resultat": {"cle": cle, "horodatage": horodatage, "total": _entrees.size()}, "error": ""}


func couvre() -> Dictionary:
	var interv: Array = []
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		interv.append({"debut": en.get("debut", 0), "fin": en.get("fin", 0)})
	var trie: Array = []
	for x in interv:
		trie.append(x)
	var i: int = 0
	while i < trie.size():
		var j: int = 0
		while j + 1 < trie.size():
			var a: Dictionary = trie[j] as Dictionary
			var b: Dictionary = trie[j + 1] as Dictionary
			if int(a.get("debut", 0)) > int(b.get("debut", 0)):
				trie[j] = b
				trie[j + 1] = a
			j += 1
		i += 1
	var fusion: Array = []
	var courant_d: int = -1
	var courant_f: int = -1
	var trous: int = 0
	for x in trie:
		var it: Dictionary = x as Dictionary
		var d: int = int(it.get("debut", 0))
		var f: int = int(it.get("fin", 0))
		if courant_f < 0:
			courant_d = d
			courant_f = f
		elif d <= courant_f + 1:
			if f > courant_f:
				courant_f = f
		else:
			trous += d - courant_f - 1
			fusion.append(str(courant_d) + "-" + str(courant_f))
			courant_d = d
			courant_f = f
	if courant_f >= 0:
		fusion.append(str(courant_d) + "-" + str(courant_f))
	var couvert: int = 0
	if courant_f >= 0:
		couvert = courant_f - courant_d + 1
	return {"ok": true, "resultat": {"fusion": fusion, "trous": trous, "couvert": couvert}, "error": ""}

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
	return ajoute({"cle": "essai", "debut": 3, "fin": 5})

func _lance_vides() -> Dictionary:
	return ajoute({})

func _plafond() -> bool:
	var k: SpanKit = SpanKit.new()
	var i: int = 0
	while i < PLAFOND_ENTREES:
		var args: Dictionary = {"cle": "e" + str(i), "debut": i, "fin": i + 1}
		if not bool(k.ajoute(args).get("ok", true)):
			return false
		i += 1
	var trop: Dictionary = {"cle": "debordement", "debut": 0, "fin": PLAFOND_CHAMP + 1}
	return not bool(k.ajoute(trop).get("ok", true))

func _retour_ok() -> bool:
	var v1: Dictionary = ajoute({"cle": "essai", "debut": 3, "fin": 5})
	var v2: Dictionary = couvre()
	return bool(v1.get("ok", false)) and bool(v2.get("ok", false)) and int((v2.get("resultat", {}) as Dictionary).get("couvert", 0)) >= 1

func _horodatage_ok() -> bool:
	var marque: Dictionary = ajoute({"cle": "marine", "debut": 0, "fin": 2, "horodatage": 7})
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
	var methodes: Array = ["ajoute(args: Dictionary) -> Dictionary", "couvre() -> Dictionary", "lister() -> Dictionary", "compte() -> Dictionary", "charge() -> Dictionary", "sauve() -> Dictionary", "sante() -> Dictionary", "audit() -> Dictionary", "explique() -> Array", "aide() -> Array", "changelog() -> Array", "meta() -> Dictionary", "self_test() -> Dictionary"]
	return methodes

func changelog() -> Array:
	var journal: Array = ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures completes.", "v1.5 : methodes sante(), audit() et explique() ajoutees."]
	return journal

func explique() -> Array:
	var lignes: Array = []
	lignes.append("kit spankit (classe SpanKit, version " + VERSION + ") : intervalles.")
	lignes.append("unions, intersections, trous et fusion d intervalles declares ; verification de couverture")
	lignes.append("ajoute via span_merge : effectue l action principale du kit sur ses arguments")
	lignes.append("restitue la couverture ou l etat calcule (sans arguments)")
	lignes.append("commande /span ; fichiers : addons/mandelkrafter/ai/tools/span.gd et tests/spankit_test.gd")
	return lignes

func meta() -> Dictionary:
	return {"kit": KIT, "version": VERSION, "classe": CLASSE, "fichiers": ["addons/mandelkrafter/ai/tools/span.gd", "tests/spankit_test.gd"], "methodes": aide(), "changelog": changelog()}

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

# Harnais headless pour Span (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/span.gd").new()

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
	print("spankit_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/span.gd" $core
Write-FileUtf8 "tests/spankit_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/span.gd", "tests/spankit_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SPANKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SPANKIT] termine."
