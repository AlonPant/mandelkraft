# ============================================================
# build_mandelkraft_redactkit.ps1 - MONOLITHE REDACT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : anonymisation d un texte avant envoi : les motifs
#        sensibles (email, cle d api, jeton porteur) sont
#        remplaces par des jetons numerotes ; la table de
#        correspondance permet la restauration, plafond de jetons.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/redact.gd    (Redact, class_name RedactKit)
#   - tests/redact_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : redact_redige, redact_restaure
# Commande : /redact
# Cles i18n : redact.titre, redact.masque, redact.restaure, redact.plafond
# Ligne TOOL protocolkit/uidocs :
#   redact_redige(texte) -> texte anonymise + nombre de masques
#   redact_restaure(texte) -> texte restitue depuis les jetons
# COMMANDS cmdkit : redact_redige, redact_restaure ; menu ui : Redact
# BRANCHE DISPATCH (agentcorekit) :
#   var redact_path: String = "res://addons/mandelkrafter/ai/core/redact.gd"
#   if not ResourceLoader.exists(redact_path):
#       redact_path = ""
#   "redact_redige": if redact_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-redactkit
# title: Mandelkraft - Redact v1.4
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
		Write-Host "[REDACTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[REDACTKIT] ecrit : $RelPath"
}

$core = @'
class_name RedactKit
extends RefCounted

# Redact : anonymisation d un texte. Les motifs sensibles sont
# remplaces par des jetons << JETON_n >> ; la table de
# correspondance permet la restauration. Plafond de jetons
# distincts par instance.

const PLAFOND_JETONS: int = 50
const MOTIFS: Array = ["[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+", "sk-[A-Za-z0-9]{8,}", "AKIA[A-Z0-9]{12,}", "Bearer [A-Za-z0-9._-]{8,}"]

var _correspondances: Dictionary = {}
var _compteur: int = 0

func _init() -> void:
	pass

func redige(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sortie: String = texte
	var total: int = 0
	for m in MOTIFS:
		var regex: RegEx = RegEx.new()
		regex.compile(str(m))
		var trouves: Array = regex.search_all(sortie)
		var i: int = trouves.size() - 1
		while i >= 0:
			var trouve: RegExMatch = trouves[i] as RegExMatch
			var valeur: String = trouve.get_string()
			var jeton: String = str(_correspondances.get(valeur, ""))
			if jeton.length() < 1:
				if _correspondances.size() >= PLAFOND_JETONS:
					break
				_compteur += 1
				jeton = "<<JETON_" + str(_compteur) + ">>"
				_correspondances[valeur] = jeton
			sortie = sortie.substr(0, trouve.get_start()) + jeton + sortie.substr(trouve.get_start() + valeur.length())
			total += 1
			i -= 1
	return {"ok": true, "resultat": {"texte": sortie, "masques": total, "jetons": _correspondances.size()}, "error": ""}

func restaure(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sortie: String = texte
	for valeur in _correspondances.keys():
		var jeton: String = str(_correspondances[valeur])
		sortie = sortie.replace(jeton, str(valeur))
	return {"ok": true, "resultat": {"texte": sortie}, "error": ""}

func reinitialise() -> void:
	_correspondances.clear()
	_compteur = 0

func aide() -> Array:
	var methodes: Array = ["redige(texte: String) -> Dictionary", "restaure(texte: String) -> Dictionary", "reinitialise() -> void", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "redactkit", "version": "1.3", "classe": "RedactKit", "fichiers": ["addons/mandelkrafter/ai/core/redact.gd", "tests/redact_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var r: RedactKit = RedactKit.new()
	var v1: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t1: String = v1.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "email_masque", "ok": t1.find("@") < 0 and t1.find("<<JETON_") >= 0})
	var v2: Dictionary = r.redige("cle sk-abcdef12345678 fin")
	var t2: String = v2.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "cle_masquee", "ok": t2.find("sk-") < 0})
	var v3: Dictionary = r.restaure(t1)
	var t3: String = v3.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "restaure", "ok": t3.find("jules@exemple.com") >= 0})
	var v4: Dictionary = r.redige("rien a signaler")
	var r4: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "aucun_motif", "ok": (r4.get("texte", "x") as String) == "rien a signaler" and int(r4.get("masques", 1)) == 0})
	var v5: Dictionary = r.redige("a x@y.com b z@w.com")
	resultats.append({"nom": "jetons_distincts", "ok": int(v5.get("resultat", {}).get("jetons", 0)) == 4})
	resultats.append({"nom": "texte_vide", "ok": not bool(r.redige("").get("ok", true))})
	var p: RedactKit = RedactKit.new()
	var gros: String = ""
	for i in range(60):
		gros += " u" + str(i) + "@mail.com"
	var vp: Dictionary = p.redige(gros)
	resultats.append({"nom": "plafond", "ok": int(vp.get("resultat", {}).get("jetons", 99)) == 50})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Redact (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/redact.gd").new()

func _verifier_email_masque() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t: String = v.get("resultat", {}).get("texte", "@") as String
	return t.find("@") < 0 and t.find("<<JETON_") >= 0

func _verifier_cle_masquee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("cle sk-abcdef12345678 fin")
	var t: String = v.get("resultat", {}).get("texte", "sk-") as String
	return t.find("sk-") < 0

func _verifier_restaure() -> bool:
	var r: Object = _fabriquer()
	var v1: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t1: String = v1.get("resultat", {}).get("texte", "") as String
	var v2: Dictionary = r.restaure(t1)
	var t2: String = v2.get("resultat", {}).get("texte", "") as String
	return t2.find("jules@exemple.com") >= 0

func _verifier_aucun_motif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("rien a signaler")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("texte", "x") as String) == "rien a signaler" and int(res.get("masques", 1)) == 0

func _verifier_jetons_distincts() -> bool:
	var r: Object = _fabriquer()
	r.redige("ecrire a jules@exemple.com")
	r.redige("cle sk-abcdef12345678")
	var v: Dictionary = r.redige("a x@y.com b z@w.com")
	return int(v.get("resultat", {}).get("jetons", 0)) == 4

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	return not bool(r.redige("").get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(60):
		gros += " u" + str(i) + "@mail.com"
	var v: Dictionary = r.redige(gros)
	return int(v.get("resultat", {}).get("jetons", 99)) == 50

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["email_masque", _verifier_email_masque],
		["cle_masquee", _verifier_cle_masquee],
		["restaure", _verifier_restaure],
		["aucun_motif", _verifier_aucun_motif],
		["jetons_distincts", _verifier_jetons_distincts],
		["texte_vide", _verifier_texte_vide],
		["plafond", _verifier_plafond],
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
	print("redact_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/redact.gd" $core
Write-FileUtf8 "tests/redact_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/redact.gd", "tests/redact_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[REDACTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[REDACTKIT] termine."
