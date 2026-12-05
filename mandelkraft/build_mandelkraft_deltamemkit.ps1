# ============================================================
# build_mandelkraft_deltamemkit.ps1 - MONOLITHE DELTAMEM v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : deltas d'etat en memoire : au lieu de copier un etat
#        complet, stocker l'ecart par rapport a une base,
#        reconstruction plafonnee, validation de coherence,
#        rapport.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/delta_mem.gd        (DeltaMem, class_name DeltaMemKit)
#   - tests/deltamem_test.gd      (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : deltamem_pack, deltamem_unpack
# Commande : /deltamem
# Cles i18n : deltamem.titre, deltamem.pack_ok, deltamem.unpack_ok, deltamem.incoherent
# Ligne TOOL protocolkit/uidocs :
#   deltamem_pack(base, etat) -> delta de l'etat par rapport a la base
#   deltamem_unpack(base, delta) -> etat reconstruit
# COMMANDS cmdkit : deltamem_pack, deltamem_unpack ; menu ui : DeltaMem
# BRANCHE DISPATCH (agentcorekit) :
#   var deltamem_path: String = "res://addons/mandelkrafter/ai/core/delta_mem.gd"
#   if not ResourceLoader.exists(deltamem_path):
#       deltamem_path = ""
#   "deltamem_pack": if deltamem_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-deltamemkit
# title: Mandelkraft - DeltaMem v1.4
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
		Write-Host "[DELTAMEMKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DELTAMEMKIT] ecrit : $RelPath"
}

$core = @'
class_name DeltaMemKit
extends RefCounted

# DeltaMem : deltas d'etat plat en memoire (cles de premier niveau).
# pack(base, etat) produit : ajoutes, modifies (ancienne valeur),
# supprimes. unpack(base, delta) reconstruit l'etat, avec un
# plafond de taille et une validation de coherence.

const PLAFOND_CLES: int = 10000
const PLAFOND_VALEUR: int = 100000
const PLAFOND_DELTA: int = 50000

func _est_cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(cle) != null

func _est_etat_valide(etat: Dictionary) -> bool:
	if etat.size() > PLAFOND_CLES:
		return false
	for cle in etat.keys():
		if not _est_cle_valide(str(cle)):
			return false
		var valeur: Variant = etat.get(cle)
		if valeur is String:
			if (valeur as String).length() > PLAFOND_VALEUR:
				return false
		elif not (valeur is int) and not (valeur is float) and not (valeur is bool) and not (valeur is null):
			return false
	return true

func pack(base: Dictionary, etat: Dictionary) -> Dictionary:
	if not _est_etat_valide(base) or not _est_etat_valide(etat):
		return {"ok": false, "resultat": {}, "error": "etat hors bornes ou cle invalide"}
	var ajoutes: Dictionary = {}
	var modifies: Dictionary = {}
	var supprimes: Array = []
	for cle in etat.keys():
		if not base.has(cle):
			ajoutes[cle] = etat.get(cle)
		elif base.get(cle) != etat.get(cle):
			modifies[cle] = base.get(cle)
	for cle in base.keys():
		if not etat.has(cle):
			supprimes.append(cle)
	var taille: int = ajoutes.size() + modifies.size() + supprimes.size()
	if taille > PLAFOND_DELTA:
		return {"ok": false, "resultat": {}, "error": "delta trop grand"}
	var delta: Dictionary = {"ajoutes": ajoutes, "modifies": modifies, "supprimes": supprimes}
	var empreinte: int = _empreinte(etat)
	return {"ok": true, "resultat": {"delta": delta, "empreinte": empreinte, "changements": taille}, "error": ""}

func _empreinte(etat: Dictionary) -> int:
	var total: int = 0
	for cle in etat.keys():
		var h: int = str(cle).hash() + str(etat.get(cle)).hash()
		total = (total + h) % 2147483647
	return total

func unpack(base: Dictionary, delta: Dictionary, plafond_cles: int = PLAFOND_CLES) -> Dictionary:
	if plafond_cles < 1 or plafond_cles > PLAFOND_CLES:
		return {"ok": false, "resultat": {}, "error": "plafond hors bornes"}
	if not _est_etat_valide(base):
		return {"ok": false, "resultat": {}, "error": "base invalide"}
	if not delta.has("ajoutes") or not delta.has("modifies") or not delta.has("supprimes"):
		return {"ok": false, "resultat": {}, "error": "delta mal forme"}
	var ajoutes: Dictionary = delta.get("ajoutes", {}) as Dictionary
	var modifies: Dictionary = delta.get("modifies", {}) as Dictionary
	var supprimes: Array = delta.get("supprimes", []) as Array
	var etat: Dictionary = {}
	for cle in base.keys():
		etat[cle] = base.get(cle)
	for cle in supprimes:
		if not base.has(cle):
			return {"ok": false, "resultat": {}, "error": "suppression d une cle absente de la base"}
		etat.erase(cle)
	for cle in modifies.keys():
		if not base.has(cle):
			return {"ok": false, "resultat": {}, "error": "modification d une cle absente de la base"}
		etat[cle] = modifies.get(cle)
	for cle in ajoutes.keys():
		if base.has(cle):
			return {"ok": false, "resultat": {}, "error": "ajout d une cle deja presente"}
		etat[cle] = ajoutes.get(cle)
	if etat.size() > plafond_cles:
		return {"ok": false, "resultat": {}, "error": "plafond de cles depasse a la reconstruction"}
	if not _est_etat_valide(etat):
		return {"ok": false, "resultat": {}, "error": "etat reconstruit invalide"}
	return {"ok": true, "resultat": {"etat": etat, "empreinte": _empreinte(etat)}, "error": ""}

func verifier_coherence(base: Dictionary, etat: Dictionary, delta: Dictionary) -> Dictionary:
	var recon: Dictionary = unpack(base, delta)
	if not bool(recon.get("ok", false)):
		return {"ok": false, "resultat": {}, "error": str(recon.get("error", "reconstruction impossible"))}
	var etat_recon: Dictionary = (recon.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	if etat_recon.size() != etat.size():
		return {"ok": false, "resultat": {}, "error": "taille differente apres reconstruction"}
	for cle in etat.keys():
		if etat_recon.get(cle) != etat.get(cle):
			return {"ok": false, "resultat": {}, "error": "valeur differente pour : " + str(cle)}
	return {"ok": true, "resultat": {"coherent": true}, "error": ""}

func rapport(delta: Dictionary) -> Dictionary:
	var ajoutes: Dictionary = delta.get("ajoutes", {}) as Dictionary
	var modifies: Dictionary = delta.get("modifies", {}) as Dictionary
	var supprimes: Array = delta.get("supprimes", []) as Array
	return {"ok": true, "resultat": {"ajoutes": ajoutes.size(), "modifies": modifies.size(), "supprimes": supprimes.size(), "total": ajoutes.size() + modifies.size() + supprimes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["pack(base: Dictionary, etat: Dictionary) -> Dictionary", "unpack(base: Dictionary, delta: Dictionary, plafond_cles: int = PLAFOND_CLES) -> Dictionary", "verifier_coherence(base: Dictionary, etat: Dictionary, delta: Dictionary) -> Dictionary", "rapport(delta: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "deltamemkit", "version": "1.3", "classe": "DeltaMemKit", "fichiers": ["addons/mandelkrafter/ai/core/delta_mem.gd", "tests/deltamem_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var d: DeltaMemKit = DeltaMemKit.new()
	var base: Dictionary = {"a": 1, "b": "deux", "c": true}
	var etat: Dictionary = {"a": 1, "b": "DEUX", "d": 4.5}
	var p: Dictionary = d.pack(base, etat)
	resultats.append({"nom": "pack_ok", "ok": bool(p.get("ok", false))})
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	resultats.append({"nom": "pack_contenu", "ok": (delta.get("supprimes", []) as Array).has("c") and (delta.get("ajoutes", {}) as Dictionary).has("d") and (delta.get("modifies", {}) as Dictionary).has("b")})
	var u: Dictionary = d.unpack(base, delta)
	var etat_recon: Dictionary = (u.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	resultats.append({"nom": "unpack_roundtrip", "ok": etat_recon.get("b", "") == "DEUX" and etat_recon.get("d", 0.0) == 4.5 and not etat_recon.has("c")})
	var c: Dictionary = d.verifier_coherence(base, etat, delta)
	resultats.append({"nom": "coherence_ok", "ok": bool(c.get("ok", false))})
	var etat_faux: Dictionary = {"a": 9, "b": "DEUX", "d": 4.5}
	var c2: Dictionary = d.verifier_coherence(base, etat_faux, delta)
	resultats.append({"nom": "coherence_ko", "ok": not bool(c2.get("ok", true))})
	var r: Dictionary = d.rapport(delta)
	var r_res: Dictionary = r.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rapport_total", "ok": int(r_res.get("total", 0)) == 3})
	var delta_faux: Dictionary = {"ajoutes": {"c": 1}, "modifies": {}, "supprimes": []}
	var u2: Dictionary = d.unpack(base, delta_faux)
	resultats.append({"nom": "ajout_existant_refuse", "ok": not bool(u2.get("ok", true))})
	var etat_invalide: Dictionary = {"cle interdite": 1}
	var p2: Dictionary = d.pack(base, etat_invalide)
	resultats.append({"nom": "cle_invalide_refusee", "ok": not bool(p2.get("ok", true))})
	var tout_ok: bool = true
	for r2 in resultats:
		if not bool((r2 as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour DeltaMem (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/delta_mem.gd").new()

func _verifier_pack() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1}, {"a": 2, "b": 3})
	return bool(p.get("ok", false))

func _verifier_roundtrip() -> bool:
	var d: Object = _fabriquer()
	var base: Dictionary = {"a": 1, "b": 2}
	var etat: Dictionary = {"a": 1, "b": 3, "c": 4}
	var p: Dictionary = d.pack(base, etat)
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var u: Dictionary = d.unpack(base, delta)
	var recon: Dictionary = (u.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	return recon.get("b", 0) == 3 and recon.get("c", 0) == 4

func _verifier_suppression() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1, "b": 2}, {"a": 1})
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var u: Dictionary = d.unpack({"a": 1, "b": 2}, delta)
	var recon: Dictionary = (u.get("resultat", {}) as Dictionary).get("etat", {}) as Dictionary
	return not recon.has("b")

func _verifier_coherence() -> bool:
	var d: Object = _fabriquer()
	var base: Dictionary = {"a": 1}
	var etat: Dictionary = {"a": 2}
	var p: Dictionary = d.pack(base, etat)
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var c: Dictionary = d.verifier_coherence(base, etat, delta)
	return bool(c.get("ok", false))

func _verifier_delta_mal_forme() -> bool:
	var d: Object = _fabriquer()
	var u: Dictionary = d.unpack({"a": 1}, {"rien": true})
	return not bool(u.get("ok", true))

func _verifier_cle_invalide() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({}, {"a b": 1})
	return not bool(p.get("ok", true))

func _verifier_rapport() -> bool:
	var d: Object = _fabriquer()
	var p: Dictionary = d.pack({"a": 1, "b": 2}, {"a": 1, "b": 3, "c": 4})
	var delta: Dictionary = (p.get("resultat", {}) as Dictionary).get("delta", {}) as Dictionary
	var r: Dictionary = d.rapport(delta)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 2 and int(res.get("modifies", 0)) == 1

func _verifier_self_test() -> bool:
	var d: Object = _fabriquer()
	var st: Dictionary = d.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["pack", _verifier_pack],
		["roundtrip", _verifier_roundtrip],
		["suppression", _verifier_suppression],
		["coherence", _verifier_coherence],
		["delta_mal_forme", _verifier_delta_mal_forme],
		["cle_invalide", _verifier_cle_invalide],
		["rapport", _verifier_rapport],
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
	print("deltamem_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/delta_mem.gd" $core
Write-FileUtf8 "tests/deltamem_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/delta_mem.gd", "tests/deltamem_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DELTAMEMKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DELTAMEMKIT] termine."
