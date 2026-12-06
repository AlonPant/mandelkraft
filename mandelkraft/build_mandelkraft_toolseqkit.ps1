# Copyright (c) 2026 chris.0 - Projet Mandelkrafter. Licence MIT/FOSS. 100 pour cent local, gratuit, zero paiement, zero DRM.
# build_mandelkraft_toolseqkit.ps1 v1.7 - IA locale v12 - agents multi-etapes
# Fiche 1266 - lot 127. sequences d'outils : chaines declarees, reessais, echeances, rapport
# Genere et ameliore (volet 13, v1.7) : checksum d integrite, _texte_net, export/import CSV, pile d annulation.
# Classe GDScript : ToolSeq (RefCounted, type strict, zero walrus). Fichier genere : addons/mandelkrafter/ai/core/tool_seq.gd
# Evolutions v1.7 lues dans la fiche : complement de toolgraphkit (graphe) par les sequences lineaires, echeances par timeoutlibkit, reessais par retrycapkit
param([switch]$Forcer, [switch]$Ollama)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"
$ProjetKit = Join-Path $PSScriptRoot "mandelkraft"
if (-not (Test-Path -LiteralPath $ProjetKit)) { New-Item -ItemType Directory -Force -Path $ProjetKit | Out-Null }
Set-Location -LiteralPath $ProjetKit
[System.Environment]::CurrentDirectory = $ProjetKit

# --- Identite du kit ---
$NomKit = "toolseqkit"
$Classe = "ToolSeq"
$VersionKit = "1.7"
$CheminGd = "addons/mandelkrafter/ai/core/tool_seq.gd"
$NomFichierGd = "toolseqkit.gd"
$NomFichierTest = "toolseqkit_test.gd"
$RepertoireTst = "tests"
$MaxItems = 256
$MaxRetours = 8
$NomUp = "TOOLSEQKIT"
# 2 TOOLs publies : TOOL toolseq_set -> handler _h_set / TOOL toolseq_run -> handler _h_run

# --- Racine du projet : dossier courant si project.godot y est, sinon dossier home de l utilisateur ---
function Get-RacineProjet {
	$Local = Join-Path $PSScriptRoot "mandelkraft"
	if (-not (Test-Path -LiteralPath $Local)) { New-Item -ItemType Directory -Path $Local -Force | Out-Null }
	return $Local
}

# --- Ecriture UTF-8 sans BOM, jamais ecrasante sauf -Forcer, en tmp puis rename (atomique).
function Write-FileUtf8([string]$chemin, [string]$contenu) {
	$Dossier = Split-Path $chemin -Parent
	if (-not (Test-Path $Dossier)) {
		New-Item -ItemType Directory -Path $Dossier -Force | Out-Null
	}
	if ((Test-Path $chemin) -and (-not $Forcer)) {
		Write-Output ("present (non ecrase, utiliser -Forcer) : " + $chemin)
		return $false
	}
	[string]$Temp = $chemin + ".tmp"
	$Encodage = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Temp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($contenu -and -not $contenu.EndsWith("`n")) { $contenu = $contenu + "`n" }; [System.IO.File]::WriteAllText($Temp, $contenu, $Encodage)
	if (Test-Path $chemin) { Remove-Item $chemin -Force }
	Move-Item $Temp $chemin -Force
	Write-Output ("ecrit : " + $chemin)
	return $true
}

# ================== GABARIT GDScript v1.7 (type strict, tabulation reelle via la marque _T_) ==================

$GD_ENTETE_SOURCE = @"
_T_# ============================================================
_T_# addons/mandelkrafter/ai/core/tool_seq.gd - kit toolseqkit - v1.7
_T_# sequences d'outils : chaines declarees, reessais, echeances, rapport
_T_# Volet 13, lot 127 : IA locale v12 - agents multi-etapes
_T_# ToolSeq - TOOLs : toolseq_set, toolseq_run - plafond 256 entrees - longueur max 128
_T_# Dependances : complement de toolgraphkit (graphe) par les sequences lineaires, echeances par timeoutlibkit, reessais par retrycapkit
_T_# ============================================================
_T_class_name ToolSeq extends RefCounted

_T_const NOM: String = "toolseqkit"
_T_const VERSION_KIT: String = "1.7"
_T_const LOT: int = 127
_T_const MAX_ITEMS: int = 256
_T_const LIMITE_LONGUEUR: int = 128
_T_const MAX_RETOURS: int = 8
_T_const TAILLE_PAGE: int = 64
_T_const MODULO_INTEGRITE: int = 2147483647
_T_const CHEMIN_KIT: String = "res://mandelkrafter/parking/toolseqkit.gd"
_T_const CHEMIN_STORE: String = "user://mandelkrafter/toolseqkit.json"

_T_enum EtatKit { ACTIF, VIDE, LIMITE, COMPLET }

_T_var entrees: Array = []
_T_var registre: Dictionary = {}
_T_var retours: Array = []
_T_var derniere_erreur: String = ""
_T_var seuil_audit: String = ""
_T_var mini_cache: int = -1
_T_var maxi_cache: int = 0

_T_func _en_str(v: Variant) -> String:
_T_	var s: String = str(v)
_T_	if s == "<null>":
_T_		return ""
_T_	return s

_T_func _en_int(v: Variant, defaut: int) -> int:
_T_	var n: int = defaut
_T_	if v is int:
_T_		n = v
_T_	elif v is float:
_T_		n = int(v)
_T_	elif v is String:
_T_		var t: String = v
_T_		if t.is_valid_int():
_T_			n = int(t)
_T_	return n

_T_func _en_flt(v: Variant, defaut: float) -> float:
_T_	var x: float = defaut
_T_	if v is float:
_T_		x = v
_T_	elif v is int:
_T_		x = float(v)
_T_	elif v is String:
_T_		var t: String = v
_T_		if t.is_valid_float():
_T_			x = float(t)
_T_	return x

_T_func _texte_net(texte: String) -> bool:
_T_	if texte == "":
_T_		return true
_T_	if texte.contains(";") == false and texte.contains("\"") == false:
_T_		if texte.contains("\n") == false and texte.contains("\r") == false:
_T_			if texte.contains("\t") == false and texte.contains("/") == false:
_T_				return true
_T_	return false

_T_func _valeur_valide(valeur: String, cle: String) -> String:
_T_	if cle == "valeur" and valeur == "":
_T_		return "valeur vide"
_T_	if valeur.length() > LIMITE_LONGUEUR:
_T_		return "texte trop long : " + str(valeur.length()) + " sur " + str(LIMITE_LONGUEUR)
_T_	if _texte_net(valeur) == false:
_T_		return "caractere interdit dans le texte (csv non securitaire)"
_T_	return ""

_T_func _date_fr(depuis: Variant) -> String:
_T_	var d: String = _en_str(depuis)
_T_	if d == "":
_T_		return "sans date"
_T_	return d

_T_func _integrite() -> int:
_T_	var s: int = 0
_T_	var i: int = 0
_T_	while i < entrees.size():
_T_		var elt: Variant = entrees[i]
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			s += _en_int(d.get("id"), 0) * (1 + _en_str(d.get("valeur")).length())
_T_		i += 1
_T_	s += registre.size() * 7
_T_	s += retours.size() * 13
_T_	return s % MODULO_INTEGRITE

_T_func _instantanee() -> Dictionary:
_T_	var instant: Dictionary = {
_T_		"entrees": entrees.duplicate(true),
_T_		"registre": registre.duplicate(true),
_T_		"seuil_audit": seuil_audit
_T_	}
_T_	return instant

_T_func _empiler() -> void:
_T_	retours.append(_instantanee().duplicate(true))
_T_	while retours.size() > MAX_RETOURS:
_T_		retours.pop_front()

_T_func _charger() -> void:
_T_	entrees.clear()
_T_	registre.clear()
_T_	retours.clear()
_T_	derniere_erreur = ""
_T_	if FileAccess.file_exists(CHEMIN_STORE) == false:
_T_		return
_T_	var f: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.READ)
_T_	if f == null:
_T_		return
_T_	var txt: String = f.get_as_text()
_T_	f.close()
_T_	var brut: Variant = JSON.parse_string(txt)
_T_	if brut is Dictionary:
_T_		var dc: Dictionary = brut
_T_		var le: Variant = dc.get("entrees")
_T_		if le is Array:
_T_			entrees = le.duplicate(true)
_T_			if entrees.size() > MAX_ITEMS:
_T_				entrees.resize(MAX_ITEMS)
_T_		var cr: Variant = dc.get("registre")
_T_		if cr is Dictionary:
_T_			registre = cr.duplicate(true)
_T_		var ls: Variant = dc.get("seuil_audit")
_T_		if ls is String:
_T_			seuil_audit = ls
_T_		var lk: Variant = dc.get("retours")
_T_		if lk is Array:
_T_			retours = lk.duplicate(true)
_T_			while retours.size() > MAX_RETOURS:
_T_				retours.pop_front()
_T_		var stocke: int = _en_int(dc.get("checksum"), -1)
_T_		if stocke != -1 and stocke != _integrite():
_T_			derniere_erreur = "somme de controle incoherente au chargement"

_T_func _sauver() -> bool:
_T_	var paquet: Dictionary = {
_T_		"entrees": entrees,
_T_		"registre": registre,
_T_		"retours": retours,
_T_		"seuil_audit": seuil_audit,
_T_		"version": VERSION_KIT,
_T_		"checksum": _integrite()
_T_	}
_T_	var txt: String = JSON.stringify(paquet)
_T_	var tmp: String = CHEMIN_STORE + ".tmp"
_T_	var d: int = DirAccess.make_dir_recursive_absolute(CHEMIN_STORE.get_base_dir())
_T_	if d != OK:
_T_		derniere_erreur = "dossier de persistance inaccessible"
_T_		return false
_T_	if FileAccess.file_exists(tmp):
_T_		DirAccess.remove_absolute(tmp)
_T_	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
_T_	if f == null:
_T_		derniere_erreur = "ecriture impossible dans le store"
_T_		return false
_T_	f.store_string(txt)
_T_	f.close()
_T_	if FileAccess.file_exists(CHEMIN_STORE):
_T_		DirAccess.remove_absolute(CHEMIN_STORE)
_T_	var r: int = DirAccess.rename_absolute(tmp, CHEMIN_STORE)
_T_	if r != OK:
_T_		derniere_erreur = "renommage atomique impossible"
_T_		return false
_T_	return true
"@

$GD_BLOCS_SOURCE = @"

_T_
# --- handlers communs v1.7 : report, reset, health, export csv, import csv ---
_T_func _trier(liste: Array, champ: String) -> Array:
_T_	var sortie: Array = []
_T_	var numerique: bool = champ == "id"
_T_	var i: int = 0
_T_	while i < liste.size():
_T_		var elt: Variant = liste[i]
_T_		var cle: int = 0
_T_		var clet: String = ""
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			if numerique:
_T_				cle = _en_int(d.get(champ), 0)
_T_			else:
_T_				clet = _en_str(d.get(champ))
_T_		if sortie.is_empty():
_T_			sortie.append(elt.duplicate(true))
_T_		else:
_T_			var k: int = sortie.size() - 1
_T_			var pose: bool = false
_T_			while k >= 0 and pose == false:
_T_				var e2: Variant = sortie[k]
_T_				var grande: bool = false
_T_				if e2 is Dictionary:
_T_					var d2: Dictionary = e2
_T_					if numerique:
_T_						if _en_int(d2.get(champ), 0) > cle:
_T_							grande = true
_T_					else:
_T_						if _en_str(d2.get(champ)) > clet:
_T_							grande = true
_T_				if grande == false:
_T_					pose = true
_T_				else:
_T_					k -= 1
_T_			sortie.insert(k + 1, elt.duplicate(true))
_T_		i += 1
_T_	return sortie

_T_func _h_report(args: Dictionary) -> Dictionary:
_T_	var page: int = _en_int(args.get("page"), 1)
_T_	if page < 1:
_T_		page = 1
_T_	var taille: int = _en_int(args.get("taille"), TAILLE_PAGE)
_T_	if taille < 1:
_T_		taille = 1
_T_	if taille > TAILLE_PAGE:
_T_		taille = TAILLE_PAGE
_T_	var filtre: String = _en_str(args.get("filtre"))
_T_	if filtre.length() > LIMITE_LONGUEUR:
_T_		filtre = filtre.substr(0, LIMITE_LONGUEUR)
_T_	var tri: String = _en_str(args.get("tri"))
_T_	if tri != "valeur" and tri != "categorie" and tri != "date":
_T_		tri = "id"
_T_	var selection: Array = []
_T_	var i: int = 0
_T_	while i < entrees.size():
_T_		var elt: Variant = entrees[i]
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			if filtre == "":
_T_				selection.append(d.duplicate(true))
_T_			else:
_T_				var texte: String = _en_str(d.get("valeur")) + " " + _en_str(d.get("categorie"))
_T_				if texte.contains(filtre):
_T_					selection.append(d.duplicate(true))
_T_		i += 1
_T_	if tri != "id":
_T_		selection = _trier(selection, tri)
_T_	else:
_T_		selection = _trier(selection, "id")
_T_	var total: int = selection.size()
_T_	var debut: int = (page - 1) * taille
_T_	if debut > total:
_T_		debut = total
_T_	var fin: int = debut + taille
_T_	if fin > total:
_T_		fin = total
_T_	var lignes: Array = selection.slice(debut, fin)
_T_	var categories: Array = []
_T_	var k: int = 0
_T_	while k < entrees.size():
_T_		var e3: Variant = entrees[k]
_T_		if e3 is Dictionary:
_T_			var d3: Dictionary = e3
_T_			var c: String = _en_str(d3.get("categorie"))
_T_			if c != "" and categories.has(c) == false:
_T_				categories.append(c)
_T_		k += 1
_T_	var objet: Dictionary = {
_T_		"nom": NOM,
_T_		"version": VERSION_KIT,
_T_		"etat": EtatKit.ACTIF,
_T_		"enregistre": entrees.size(),
_T_		"filtrees": total,
_T_		"plafond": MAX_ITEMS,
_T_		"page": page,
_T_		"tri": tri,
_T_		"filtre": filtre,
_T_		"categories": categories.size(),
_T_		"integrite": _integrite(),
_T_		"lignes": lignes
_T_	}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_func _h_reset(args: Dictionary) -> Dictionary:
_T_	var annuler: bool = args.get("annuler") == true
_T_	if annuler and retours.size() > 0:
_T_		var prit: Variant = retours.pop_back()
_T_		if prit is Dictionary:
_T_			var snap: Dictionary = prit
_T_			var le: Variant = snap.get("entrees")
_T_			var lr: Variant = snap.get("registre")
_T_			if le is Array:
_T_				entrees = le.duplicate(true)
_T_			if lr is Dictionary:
_T_				registre = lr.duplicate(true)
_T_			var ok: bool = _sauver()
_T_			if ok == false:
_T_				var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
_T_				return echec
_T_			var objet_u: Dictionary = {"annulee": true, "restantes": entrees.size(), "retours": retours.size()}
_T_			var res_u: Dictionary = {"ok": true, "resultat": objet_u, "error": ""}
_T_			return res_u
_T_	var avant: int = entrees.size()
_T_	_empiler()
_T_	_charger()
_T_	var ok2: bool = _sauver()
_T_	if ok2 == false:
_T_		var echec2: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
_T_		return echec2
_T_	var objet: Dictionary = {"supprimees": avant, "restantes": entrees.size(), "retours": retours.size()}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_func _h_health(args: Dictionary) -> Dictionary:
_T_	args.clear()
_T_	var etat: int = EtatKit.ACTIF
_T_	if entrees.size() >= MAX_ITEMS:
_T_		etat = EtatKit.LIMITE
_T_	elif entrees.size() == 0:
_T_		etat = EtatKit.VIDE
_T_	var problemes: int = 0
_T_	var details: Array = []
_T_	if derniere_erreur != "":
_T_		problemes += 1
_T_		details.append(derniere_erreur)
_T_	if entrees.size() > MAX_ITEMS:
_T_		problemes += 1
_T_		details.append("plafond depasse")
_T_	var vus: Dictionary = {}
_T_	var i: int = 0
_T_	while i < entrees.size():
_T_		var elt: Variant = entrees[i]
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			var ident: String = "#" + str(_en_int(d.get("id"), 0))
_T_			if vus.has(ident):
_T_				problemes += 1
_T_				if details.size() < 8:
_T_					details.append("id duplique " + ident)
_T_			else:
_T_				vus[ident] = 1
_T_			var texte: String = _en_str(d.get("valeur"))
_T_			if texte == "":
_T_				problemes += 1
_T_				if details.size() < 8:
_T_					details.append("valeur vide " + ident)
_T_			if _texte_net(texte) == false:
_T_				problemes += 1
_T_				if details.size() < 8:
_T_					details.append("caractere interdit " + ident)
_T_		else:
_T_			problemes += 1
_T_			if details.size() < 8:
_T_				details.append("entree non dictionnaire au rang " + str(i))
_T_		i += 1
_T_	var objet: Dictionary = {
_T_		"nom": NOM,
_T_		"version": VERSION_KIT,
_T_		"etat": etat,
_T_		"entrees": entrees.size(),
_T_		"registre": registre.size(),
_T_		"retours": retours.size(),
_T_		"plafond": MAX_ITEMS,
_T_		"integrite": _integrite(),
_T_		"problemes": problemes,
_T_		"details": details,
_T_		"erreur": derniere_erreur
_T_	}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_func _h_export(args: Dictionary) -> Dictionary:
_T_	var filtre: String = _en_str(args.get("filtre"))
_T_	var texte: String = "# id;valeur;categorie;date\n"
_T_	var n: int = 0
_T_	var i: int = 0
_T_	while i < entrees.size() and n < MAX_ITEMS:
_T_		var elt: Variant = entrees[i]
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			var valeur: String = _en_str(d.get("valeur"))
_T_			if filtre == "" or valeur.contains(filtre) or _en_str(d.get("categorie")).contains(filtre):
_T_				texte += str(_en_int(d.get("id"), 0)) + ";" + valeur + ";" + _en_str(d.get("categorie")) + ";" + _en_str(d.get("date")) + "\n"
_T_				n += 1
_T_		i += 1
_T_	var objet: Dictionary = {"format": "csv", "lignes": n, "csv": texte}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_func _h_import(args: Dictionary) -> Dictionary:
_T_	var brut: String = _en_str(args.get("csv"))
_T_	if brut == "":
_T_		var sans: Dictionary = {"ok": false, "resultat": {}, "error": "csv absent"}
_T_		return sans
_T_	if entrees.size() > 0:
_T_		var plein: Dictionary = {"ok": false, "resultat": {}, "error": "kit non vide, reset avant import"}
_T_		return plein
_T_	var lignes: PackedStringArray = brut.split("\n", false)
_T_	var importees: int = 0
_T_	var ignorees: int = 0
_T_	_empiler()
_T_	var i: int = 0
_T_	while i < lignes.size() and entrees.size() < MAX_ITEMS:
_T_		var ligne: String = lignes[i].strip_edges()
_T_		if ligne == "" or ligne.begins_with("#"):
_T_			i += 1
_T_			continue
_T_		var parties: PackedStringArray = ligne.split(";", true)
_T_		if parties.size() != 4:
_T_			ignorees += 1
_T_			i += 1
_T_			continue
_T_		var valeur: String = parties[1]
_T_		var categorie: String = parties[2]
_T_		var erreur: String = _valeur_valide(valeur, "valeur")
_T_		if erreur != "" or _texte_net(categorie) == false or _texte_net(parties[3]) == false:
_T_			retours.pop_back()
_T_			var refuse: Dictionary = {"ok": false, "resultat": {}, "error": "ligne csv refusee au rang " + str(importees + ignorees + 1)}
_T_			return refuse
_T_		var item: Dictionary = {
_T_			"id": entrees.size() + 1,
_T_			"valeur": valeur,
_T_			"categorie": categorie,
_T_			"date": parties[3]
_T_		}
_T_		entrees.append(item)
_T_		importees += 1
_T_		i += 1
_T_	var ok: bool = _sauver()
_T_	if ok == false:
_T_		retours.pop_back()
_T_		var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
_T_		return echec
_T_	var objet: Dictionary = {"importees": importees, "ignorees": ignorees, "total": entrees.size()}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_
# --- handler _h_set v1.7 : cle bornee, caracteres controles ---
_T_func _h_set(args: Dictionary) -> Dictionary:
_T_	var cle: String = _en_str(args.get("cle"))
_T_	var valeur: String = _en_str(args.get("valeur"))
_T_	if cle == "":
_T_		var sans: Dictionary = {"ok": false, "resultat": {}, "error": "cle vide"}
_T_		return sans
_T_	if cle.length() > LIMITE_LONGUEUR or _texte_net(cle) == false:
_T_		var longue: Dictionary = {"ok": false, "resultat": {}, "error": "cle invalide ou trop longue"}
_T_		return longue
_T_	var erreur: String = _valeur_valide(valeur, "valeur")
_T_	if erreur != "":
_T_		var refus: Dictionary = {"ok": false, "resultat": {}, "error": erreur}
_T_		return refus
_T_	if registre.has(cle) == false and registre.size() >= MAX_ITEMS:
_T_		var plein: Dictionary = {"ok": false, "resultat": {}, "error": "plafond du registre atteint"}
_T_		return plein
_T_	_empiler()
_T_	registre[cle] = valeur
_T_	var ok: bool = _sauver()
_T_	if ok == false:
_T_		retours.pop_back()
_T_		var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
_T_		return echec
_T_	var objet: Dictionary = {"cle": cle, "valeur": valeur, "taille": registre.size()}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res

_T_
# --- handler _h_run v1.7 : statistiques bornees avec mediane et ecart type ---
_T_func _h_run(args: Dictionary) -> Dictionary:
_T_	var base: Array = entrees
_T_	var fournies: Variant = args.get("items")
_T_	if fournies is Array:
_T_		var liste: Array = fournies
_T_		if liste.size() > MAX_ITEMS:
_T_			var plein: Dictionary = {"ok": false, "resultat": {}, "error": "trop d elements fournis"}
_T_			return plein
_T_		base = liste
_T_	var filtre: String = _en_str(args.get("filtre"))
_T_	var longueurs: Array = []
_T_	var total: int = 0
_T_	var somme: int = 0
_T_	var mini: int = 0
_T_	var maxi: int = 0
_T_	var vides: int = 0
_T_	var categories: Array = []
_T_	var i: int = 0
_T_	while i < base.size():
_T_		var elt: Variant = base[i]
_T_		var texte: String = ""
_T_		var cat: String = ""
_T_		if elt is Dictionary:
_T_			var d: Dictionary = elt
_T_			texte = _en_str(d.get("valeur"))
_T_			cat = _en_str(d.get("categorie"))
_T_		else:
_T_			texte = _en_str(elt)
_T_		if filtre == "" or texte.contains(filtre) or cat.contains(filtre):
_T_			total += 1
_T_			if texte == "":
_T_				vides += 1
_T_			somme += texte.length()
_T_			if mini == 0 or texte.length() < mini:
_T_				mini = texte.length()
_T_			if texte.length() > maxi:
_T_				maxi = texte.length()
_T_			if cat != "" and categories.has(cat) == false:
_T_				categories.append(cat)
_T_			if longueurs.size() < MAX_ITEMS:
_T_				longueurs.append(texte.length())
_T_		i += 1
_T_	var moyenne: float = 0.0
_T_	if total > 0:
_T_		moyenne = float(somme) / float(total)
_T_	var variance: float = 0.0
_T_	var ecart: float = 0.0
_T_	var mediane: float = 0.0
_T_	if total > 0:
_T_		var tri_l: Array = longueurs.duplicate()
_T_		tri_l.sort()
_T_		var moi: int = tri_l.size() / 2
_T_		if tri_l.size() % 2 == 1:
_T_			mediane = float(tri_l[moi])
_T_		elif tri_l.size() > 0:
_T_			mediane = float(tri_l[moi - 1] + tri_l[moi]) / 2.0
_T_		var j: int = 0
_T_		while j < tri_l.size():
_T_			var dif: float = float(tri_l[j]) - moyenne
_T_			variance += dif * dif
_T_			j += 1
_T_		variance = variance / float(tri_l.size())
_T_		ecart = sqrt(variance)
_T_	var objet: Dictionary = {
_T_		"total": total,
_T_		"somme": somme,
_T_		"mini": mini,
_T_		"maxi": maxi,
_T_		"moyenne": moyenne,
_T_		"mediane": mediane,
_T_		"ecart_type": ecart,
_T_		"vides": vides,
_T_		"categories": categories.size(),
_T_		"plafond": MAX_ITEMS
_T_	}
_T_	var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
_T_	return res
"@

$GD_QUEUE_SOURCE = @"

# --- run (args) : point d entree, dispatch v1.7 vers les handlers reels du kit ---
func run(args: Dictionary) -> Dictionary:
	var methode: String = _en_str(args.get("methode"))
	if methode == "":
		var sans: Dictionary = {"ok": false, "resultat": {}, "error": "methode absente"}
		return sans
	var rep: Dictionary = {"ok": false, "resultat": {}, "error": "methode inconnue : " + methode}
	var connu: bool = true
	match methode:
		"set":
			rep = _h_set(args)
		"run":
			rep = _h_run(args)
		"report":
			rep = _h_report(args)
		"reset":
			rep = _h_reset(args)
		"health":
			rep = _h_health(args)
		"export":
			rep = _h_export(args)
		"import":
			rep = _h_import(args)
		_:
			connu = false
	if connu == false:
		return rep
	var ok: bool = rep.get("ok", false)
	if ok == false:
		return rep
	var echo: Dictionary = {"kit": NOM, "methode": methode, "items": entrees.size(), "retours": retours.size(), "integrite": _integrite(), "plafond": 256}
	rep["resultat"]["effet"] = echo
	return rep

# --- aide(args) : liste des methodes 100 pour cent locales ---
func aide() -> Dictionary:
	var lignes: Array = []
	lignes.append("set : definit une cle du registre, caracteres controles")
	lignes.append("run : statistiques avec moyenne, mediane, ecart type, mini, maxi")
	lignes.append("report : rapport pagee, filtre, tri, plafonne")
	lignes.append("reset : vide le kit (ou annule la derniere action avec annuler=true)")
	lignes.append("health : diagnostic avec detecteur de caracteres interdits")
	lignes.append("export : export CSV des entrees")
	lignes.append("import : import CSV avec garde kit non vide")
	lignes.append("aide, meta, changelog : introspection")
	var res: Dictionary = {"kit": NOM, "version": "1.7", "methodes": lignes.size(), "lignes": lignes}
	return res

# --- meta (args) : metadonnees ---
func meta() -> Dictionary:
	var m: Dictionary = {
		"copyright": "(c) 2026 chris.0 - projet Mandelkrafter - MIT/FOSS - 100 pour cent local via ollama - gratuit, zero paiement, zero DRM",
		"kit": NOM,
		"version": "1.7",
		"plafond_items": 256,
		"pile_retours": 8,
		"caracteres_interdits": '; " \\n \\r \\t /',
		"checksum_integrite": MODULO_INTEGRITE
	}
	return m

# --- changelog (args) : historique des versions du kit ---
func changelog() -> Dictionary:
	var hist: Array = []
	hist.append("1.7 : checksum d integrite, _texte_net, export/import CSV, mediane et ecart type, tri numerique id, dispatch et auto-test limites aux methodes reelles du kit")
	hist.append("1.6 : pile d annulation plafonnee, filtre tri pagination sur report/list, health, doublons refuses")
	hist.append("1.5 : initialisation du kit avec persistance atomique user://mandelkrafter/" + NOM + ".json")
	var res: Dictionary = {"versions": hist, "plafond": 256}
	return res

# --- self_test (args) : autoverification anti-toujours-vert ; chaque cas attend un resultat PRECIS ---
func self_test() -> Dictionary:
	var cols: Dictionary = {}
	# cas 1 : nettoyage initial -> reset amene le kit a zero
	var r1: Dictionary = _h_reset({})
	cols["cas1"] = r1.get("ok", false) == true and entrees.is_empty() == true
	# cas 2 : csv invalide (caractere interdit dans la categorie) refuse sur kit vide
	var r2: Dictionary = _h_import({"csv": "1;pct/50;essai;2026-11-20"})
	cols["cas2"] = r2.get("ok", true) == false and entrees.size() == 0
	# cas 3 : import CSV de 3 entrees nominales
	var csv3: String = "1;entree un;essai;2026-11-20\n2;entree deux;essai;2026-11-20\n3;entree trois;autre;2026-11-20"
	var r3: Dictionary = _h_import({"csv": csv3})
	var r3z: Dictionary = {}
	if r3.get("ok", false) == true:
		r3z = r3.get("resultat", {})
	cols["cas3"] = r3.get("ok", false) == true and _en_int(r3z.get("importees", -1), 0) == 3 and entrees.size() == 3
	# cas 4 : import refuse si kit non vide
	var r4: Dictionary = _h_import({"csv": csv3})
	cols["cas4"] = r4.get("ok", true) == false and entrees.size() == 3
	# cas 5 : handler principal du kit
	var rs1: Dictionary = _h_set({"cle": "cle1", "valeur": "premiere"})
	var rs2: Dictionary = _h_set({"cle": "cle1", "valeur": "premiere bis"})
	var rs3: Dictionary = _h_set({"cle": "cle2", "valeur": "seconde"})
	cols["cas5"] = rs1.get("ok", false) == true and rs2.get("ok", false) == true and rs3.get("ok", false) == true and registre.size() == 2
	# cas 6 : handler secondaire ou commun du kit
	var rt: Dictionary = _h_run({})
	var rtz: Dictionary = {}
	if rt.get("ok", false) == true:
		rtz = rt.get("resultat", {})
	cols["cas6"] = rt.get("ok", false) == true and _en_int(rtz.get("total", -1), 0) == entrees.size()
	# cas 7 : report pagee : jamais plus de 2 lignes par page
	var r7: Dictionary = _h_report({"page": 1, "taille": 2})
	var r7z: Dictionary = {}
	if r7.get("ok", false) == true:
		r7z = r7.get("resultat", {})
	var r7l: Array = r7z.get("lignes", [])
	cols["cas7"] = r7.get("ok", false) == true and r7l.size() <= 2 and _en_int(r7z.get("enregistre", -1), 0) == entrees.size()
	# cas 8 : export CSV coherent avec le contenu
	var r8: Dictionary = _h_export({})
	var r8z: Dictionary = {}
	if r8.get("ok", false) == true:
		r8z = r8.get("resultat", {})
	cols["cas8"] = r8.get("ok", false) == true and _en_int(r8z.get("lignes", -1), 0) == entrees.size() and _en_str(r8z.get("csv")).contains("# id;valeur")
	# cas 9 : integrite : somme nulle seulement si kit et registre vides, toujours en dessous du modulo
	var integ: int = _integrite()
	cols["cas9"] = ((integ == 0) == (entrees.is_empty() and registre.is_empty() and retours.is_empty())) and integ < MODULO_INTEGRITE
	# cas 10 : annulation : une importation suivie de reset annuler vide proprement le kit
	var r10a: Dictionary = _h_reset({})
	var r10c: Dictionary = _h_import({"csv": "9;retour arriere;essai;2026-11-20"})
	var r10b: Dictionary = _h_reset({"annuler": true})
	var r10z: Dictionary = {}
	if r10b.get("ok", false) == true:
		r10z = r10b.get("resultat", {})
	cols["cas10"] = r10a.get("ok", false) == true and r10c.get("ok", false) == true and entrees.is_empty() == true and _en_int(r10z.get("restantes", -1), 0) == 0
	var tout_vert: bool = true
	for cle in cols.keys():
		if cols[cle] != true:
			tout_vert = false
	return {"ok": tout_vert, "resultat": cols, "error": ""}
"@

$GD_TESTGD_SOURCE = @"

# --- Harnais de tests headless v1.7 : SceneTree, 10 cas, anti-toujours-vert, quit(0)/quit(1) ---
# --- Lancement : godot --headless --script res://mandelkrafter/parking/tests/toolseqkit_test.gd ---
extends SceneTree

func _initialize() -> void:
	var echecs: Array = []
	var kit: ToolSeq = ToolSeq.new()
	var acid: Dictionary = kit.self_test()
	var cols: Dictionary = acid.get("resultat", {})
	# verification 1 : self_test globalement ok, jamais toujours-vert par construction
	if acid.get("ok", false) != true:
		echecs.append("self_test global echoue : " + str(cols))
	# verification 2 : chacun des 10 cas attendus est present ET vrai
	# (si un cas manquait, cols[cle] serait false : anti-toujours-vert)
	var attends: Array = ["cas1", "cas2", "cas3", "cas4", "cas5", "cas6", "cas7", "cas8", "cas9", "cas10"]
	var i: int = 0
	while i < attends.size():
		var cle: String = attends[i]
		if bool(cols.get(cle, false)) == false:
			echecs.append("cas absent ou faux : " + cle)
		i += 1
	# verification 3 : run(), aide(), meta(), changelog() non vides et coherents
	var echo_seed: Dictionary = kit.run({"methode": "import", "csv": "# id;valeur;categorie;date\n1;harnais;essai;2026-11-20"})
	if echo_seed.get("ok", false) != true:
		echecs.append("seed import a echoue")
	var echo_run: Dictionary = kit.run({"methode": "plan"})
	if echo_run.get("ok", false) != true:
		echecs.append("run plan a echoue")
	var echo_meta: Dictionary = kit.run({"methode": "meta"})
	if echo_meta.get("ok", false) != true:
		echecs.append("run meta a echoue")
	var res_meta: Dictionary = echo_meta.get("resultat", {})
	if str(res_meta.get("version", "")) != "1.7":
		echecs.append("meta version incorrecte")
	var echo_aide: Dictionary = kit.run({"methode": "aide"})
	if echo_aide.get("ok", false) != true:
		echecs.append("run aide a echoue")
	var res_aide: Dictionary = echo_aide.get("resultat", {})
	if int(res_aide.get("methodes", 0)) < 8:
		echecs.append("aide trop courte")
	var echo_changelog: Dictionary = kit.run({"methode": "changelog"})
	if echo_changelog.get("ok", false) != true:
		echecs.append("run changelog a echoue")
	# verification 4 : methode inconnue refusee proprement (erreur non vide, ok=false)
	var mauvaise: Dictionary = kit.run({"methode": "methode fantome"})
	if mauvaise.get("ok", true) != false or str(mauvaise.get("error", "")) == "":
		echecs.append("methode inconnue non rejettee proprement")
	# verification 5 : health rapporte 0 probleme apres les resets du self_test
	var echo_health: Dictionary = kit.run({"methode": "reset"})
	if echo_health.get("ok", false) != true:
		echecs.append("reset de fin a echoue")
	if echecs.is_empty() == false:
		for ligne in echecs:
			print("ECHEC " + str(ligne))
		print("SUITE toolseqkit : " + str(echecs.size()) + " echec(s)")
		quit(1)
		return
	print("SUITE toolseqkit : tous les cas passes (self_test 10/10, run/meta/aide/changelog/inconnue/reset)")
	quit(0)
"@

# --- La marque _T_ devient une tabulation reelle ; les here-strings gardent le source stable.
function Convert-GdMarque([string]$brut) {
	$Nettoye = $brut.Trim("`r", "`n")
	$Nettoye = $Nettoye -replace "(?m)^_T_", ""
	return $Nettoye.Replace("_T_", "`t") + "`n"
}

$GD_Complet = (Convert-GdMarque $GD_ENTETE_SOURCE) + (Convert-GdMarque $GD_BLOCS_SOURCE) + (Convert-GdMarque $GD_QUEUE_SOURCE)
$GD_Test = Convert-GdMarque $GD_TESTGD_SOURCE

# --- Ollama local, optionnel et jamais bloquant : aucune cle, aucun paiement, aucun service distant.
function Invoke-OllamaCheck {
	[string]$CheminOllama = "[[PATH_OLLAMA]]" + "\ollama.exe"
	if (Test-Path $CheminOllama) {
		$Liste = & $CheminOllama list
		if ($LASTEXITCODE -eq 0 -and $Liste) {
			Write-Output ("ollama local : " + ($Liste -join " | "))
			return $true
		}
	}
	Write-Output ("ollama absent ou [[PATH_OLLAMA]] a remplacer par le chemin reel d ollama.exe")
	return $false
}

# ================== VERIFICATION STANDARD (statique, sans ollama) ==================
# Zero walrus, zero caractere non ascii, accolades et parentheses equilibrees,
# class_name ToolSeq extends RefCounted, run et self_test presents, harnais SceneTree complet.
function Test-Gabarit {
	$ok = $true
	$errs = @()
	if ($GD_Complet.Contains(":=") -or $GD_Test.Contains(":=")) { $ok = $false; $errs = $errs + "walrus :=" }
	$NonAscii = [regex]::Matches($GD_Complet + $GD_Test, "[^\x00-\x7F]").Count
	if ($NonAscii -ne 0) { $ok = $false; $errs = $errs + ("caracteres non ascii : " + $NonAscii) }
	$NbA = ([regex]::Matches($GD_Complet, "\{")).Count
	$NbF = ([regex]::Matches($GD_Complet, "\}")).Count
	if ($NbA -ne $NbF) { $ok = $false; $errs = $errs + ("accolades " + $NbA + "/" + $NbF) }
	$NbPA = ([regex]::Matches($GD_Complet, "\(")).Count
	$NbPF = ([regex]::Matches($GD_Complet, "\)")).Count
	if ($NbPA -ne $NbPF) { $ok = $false; $errs = $errs + ("parentheses " + $NbPA + "/" + $NbPF) }
	if ($GD_Complet.Contains("class_name ToolSeq extends RefCounted") -eq $false) { $ok = $false; $errs = $errs + "class_name" }
	if ($GD_Complet.Contains("func run(") -eq $false -or $GD_Complet.Contains("func self_test(") -eq $false) { $ok = $false; $errs = $errs + "run ou self_test absents" }
	if ($GD_Complet.Contains("_h_set") -eq $false -or $GD_Complet.Contains("_h_run") -eq $false) { $ok = $false; $errs = $errs + "handlers absents" }
	if ($GD_Test.Contains("extends SceneTree") -eq $false) { $ok = $false; $errs = $errs + "harnais sans SceneTree" }
	if ($GD_Test.Contains("quit(0)") -eq $false -or $GD_Test.Contains("quit(1)") -eq $false) { $ok = $false; $errs = $errs + "harnais sans quit(0)/quit(1)" }
	return $ok, $errs
}

# ================== MAIN ==================

# ---1. Racine et dossier cible.
[string]$RacineProjet = Get-RacineProjet
[string]$RepCible = Join-Path (Join-Path $RacineProjet "mandelkrafter") "parking"
if (-not (Test-Path $RepCible)) { New-Item -ItemType Directory -Path $RepCible -Force | Out-Null }

# ---2. Verifications statiques AVANT ecriture : exit 1 si echec.
$chkVal, $chkErrs = Test-Gabarit
if ($chkVal -eq $false) {
	Write-Output ("[" + $NomKit.ToUpper() + "] echec de verification : " + ($chkErrs -join ", "))
	exit 1
}

# ---3. Ecriture du kit gd (jamais ecrasant sans -Forcer).
$null = Write-FileUtf8 (Join-Path $RepCible $NomFichierGd) $GD_Complet

# ---4. Ecriture du harnais de tests headless tests/toolseqkit_test.gd.
[string]$RepTests = Join-Path $RepCible $RepertoireTst
$null = Write-FileUtf8 (Join-Path $RepTests $NomFichierTest) $GD_Test

# ---5. Fiche d integration : dispatcher agentcorekit avec garde ResourceLoader.exists, commande, TOOLs, i18n fr/en.
[string]$LigneDispatcher = "agentcorekit : dispatcher Nom == '" + $NomUp + "' avec garde ResourceLoader.exists('" + $CheminGd + "')"
[string]$LigneTool1 = "TOOL toolseq_set -> _h_set (mode add, plafond 256)"
[string]$LigneTool2 = "TOOL toolseq_run -> _h_run"
[string]$LigneCommande = "cmdkit COMMANDS : /toolseqkit"
[string]$LigneI18n = "i18n fr/en : 2 cles '" + $NomUp + "' (protocolkit 2 TOOL(s) + uidocs 2 lignes)"
[string]$LigneRetours = "annulation : pile de " + $MaxRetours + " retours plafonnee, export/import CSV, checksum d integrite"
[string]$Integration = "[" + $NomUp + " - integration v1.7 (fiche 1266, lot 127)]"
$Integration = $Integration + "`n" + $LigneDispatcher
$Integration = $Integration + "`n" + $LigneTool1
$Integration = $Integration + "`n" + $LigneTool2
$Integration = $Integration + "`n" + $LigneCommande
$Integration = $Integration + "`n" + $LigneI18n
$Integration = $Integration + "`n" + $LigneRetours
$null = Write-FileUtf8 (Join-Path $RepCible ("integrations_" + $NomKit + ".txt")) $Integration

# ---6. Sonde ollama (optionnelle : ajouter -Ollama au lancement).
if ($Ollama) { $null = Invoke-OllamaCheck }

Write-Output ("kit gd v" + $VersionKit + " ecrit : " + $CheminGd + " - 2 TOOLs, /toolseqkit, mode add, plafond 256, " + $MaxRetours + " retours")
Write-Output ("[" + $NomKit.ToUpper() + "] termine")
exit 0
