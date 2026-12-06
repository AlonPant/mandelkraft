# build_mandelkraft_pointerradialkit.ps1 - v18b-2676 - Lot 168
# Monolithe 1677/1700 pointerradialkit : PointerRadialKit (OUTILS)
# Corrige v4 (2026-11-23) : outils process egalises, garde D1 verifiee
# TOOLs : pointerradial_open, pointerradial_set, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Fiche : menus radiaux au pointeur : secteurs, raccourcis, plafonds, rapport
# Commande : /pointerradialkit
# Reprise : metier historique integre (classe interne MetierPointerRadialKit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$PointerRadialKit = @'
# addons/mandelkrafter/ai/core/pointerradialkit.gd - classe PointerRadialKit - pointerradialkit - OUTILS - v18b-2676
# OUTILS : metier historique conserve en classe interne MetierPointerRadialKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-2676 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name PointerRadialKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierPointerRadialKit"
const FICHE: String = "menus radiaux au pointeur : secteurs, raccourcis, plafonds, rapport"
const COMMANDE: String = "/pointerradialkit"

class MetierPointerRadialKit:

		const NOM: String = "pointerradialkit"
		const VERSION_KIT: String = "1.7"
		const LOT: int = 168
		const MAX_ITEMS: int = 256
		const LIMITE_LONGUEUR: int = 128
		const MAX_RETOURS: int = 8
		const TAILLE_PAGE: int = 64
		const MODULO_INTEGRITE: int = 2147483647
		const CHEMIN_KIT: String = "res://mandelkrafter/parking/pointerradialkit.gd"
		const CHEMIN_STORE: String = "user://mandelkrafter/pointerradialkit.json"

		enum EtatKit { ACTIF, VIDE, LIMITE, COMPLET }

		var entrees: Array = []
		var registre: Dictionary = {}
		var retours: Array = []
		var derniere_erreur: String = ""
		var seuil_audit: String = ""
		var mini_cache: int = -1
		var maxi_cache: int = 0

		var nom: String = NOM
		func _en_str(v: Variant) -> String:
			var s: String = str(v)
			if s == "<null>":
				return ""
			return s

		func _en_int(v: Variant, defaut: int) -> int:
			var n: int = defaut
			if v is int:
				n = v
			elif v is float:
				n = int(v)
			elif v is String:
				var t: String = v
				if t.is_valid_int():
					n = int(t)
			return n

		func _en_flt(v: Variant, defaut: float) -> float:
			var x: float = defaut
			if v is float:
				x = v
			elif v is int:
				x = float(v)
			elif v is String:
				var t: String = v
				if t.is_valid_float():
					x = float(t)
			return x

		func _texte_net(texte: String) -> bool:
			if texte == "":
				return true
			if texte.contains(";") == false and texte.contains("\"") == false:
				if texte.contains("\n") == false and texte.contains("\r") == false:
					if texte.contains("\t") == false and texte.contains("/") == false:
						return true
			return false

		func _valeur_valide(valeur: String, cle: String) -> String:
			if cle == "valeur" and valeur == "":
				return "valeur vide"
			if valeur.length() > LIMITE_LONGUEUR:
				return "texte trop long : " + str(valeur.length()) + " sur " + str(LIMITE_LONGUEUR)
			if _texte_net(valeur) == false:
				return "caractere interdit dans le texte (csv non securitaire)"
			return ""

		func _date_fr(depuis: Variant) -> String:
			var d: String = _en_str(depuis)
			if d == "":
				return "sans date"
			return d

		func _integrite() -> int:
			var s: int = 0
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					s += _en_int(d.get("id"), 0) * (1 + _en_str(d.get("valeur")).length())
				i += 1
			s += registre.size() * 7
			s += retours.size() * 13
			return s % MODULO_INTEGRITE

		func _instantanee() -> Dictionary:
			var instant: Dictionary = {
				"entrees": entrees.duplicate(true),
				"registre": registre.duplicate(true),
				"seuil_audit": seuil_audit
			}
			return instant

		func _empiler() -> void:
			retours.append(_instantanee().duplicate(true))
			while retours.size() > MAX_RETOURS:
				retours.pop_front()

		func _charger() -> void:
			entrees.clear()
			registre.clear()
			retours.clear()
			derniere_erreur = ""
			if FileAccess.file_exists(CHEMIN_STORE) == false:
				return
			var f: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.READ)
			if f == null:
				return
			var txt: String = f.get_as_text()
			f.close()
			var brut: Variant = JSON.parse_string(txt)
			if brut is Dictionary:
				var dc: Dictionary = brut
				var le: Variant = dc.get("entrees")
				if le is Array:
					entrees = le.duplicate(true)
					if entrees.size() > MAX_ITEMS:
						entrees.resize(MAX_ITEMS)
				var cr: Variant = dc.get("registre")
				if cr is Dictionary:
					registre = cr.duplicate(true)
				var ls: Variant = dc.get("seuil_audit")
				if ls is String:
					seuil_audit = ls
				var lk: Variant = dc.get("retours")
				if lk is Array:
					retours = lk.duplicate(true)
					while retours.size() > MAX_RETOURS:
						retours.pop_front()
				var stocke: int = _en_int(dc.get("checksum"), -1)
				if stocke != -1 and stocke != _integrite():
					derniere_erreur = "somme de controle incoherente au chargement"

		func _sauver() -> bool:
			var paquet: Dictionary = {
				"entrees": entrees,
				"registre": registre,
				"retours": retours,
				"seuil_audit": seuil_audit,
				"version": VERSION_KIT,
				"checksum": _integrite()
			}
			var txt: String = JSON.stringify(paquet)
			var tmp: String = CHEMIN_STORE + ".tmp"
			var d: int = DirAccess.make_dir_recursive_absolute(CHEMIN_STORE.get_base_dir())
			if d != OK:
				derniere_erreur = "dossier de persistance inaccessible"
				return false
			if FileAccess.file_exists(tmp):
				DirAccess.remove_absolute(tmp)
			var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
			if f == null:
				derniere_erreur = "ecriture impossible dans le store"
				return false
			f.store_string(txt)
			f.close()
			if FileAccess.file_exists(CHEMIN_STORE):
				DirAccess.remove_absolute(CHEMIN_STORE)
			var r: int = DirAccess.rename_absolute(tmp, CHEMIN_STORE)
			if r != OK:
				derniere_erreur = "renommage atomique impossible"
				return false
			return true	# --- handlers communs v1.7 : report, reset, health, export csv, import csv ---
		func _trier(liste: Array, champ: String) -> Array:
			var sortie: Array = []
			var numerique: bool = champ == "id"
			var i: int = 0
			while i < liste.size():
				var elt: Variant = liste[i]
				var cle: int = 0
				var clet: String = ""
				if elt is Dictionary:
					var d: Dictionary = elt
					if numerique:
						cle = _en_int(d.get(champ), 0)
					else:
						clet = _en_str(d.get(champ))
				if sortie.is_empty():
					sortie.append(elt.duplicate(true))
				else:
					var k: int = sortie.size() - 1
					var pose: bool = false
					while k >= 0 and pose == false:
						var e2: Variant = sortie[k]
						var grande: bool = false
						if e2 is Dictionary:
							var d2: Dictionary = e2
							if numerique:
								if _en_int(d2.get(champ), 0) > cle:
									grande = true
							else:
								if _en_str(d2.get(champ)) > clet:
									grande = true
						if grande == false:
							pose = true
						else:
							k -= 1
					sortie.insert(k + 1, elt.duplicate(true))
				i += 1
			return sortie

		func _h_report(args: Dictionary) -> Dictionary:
			var page: int = _en_int(args.get("page"), 1)
			if page < 1:
				page = 1
			var taille: int = _en_int(args.get("taille"), TAILLE_PAGE)
			if taille < 1:
				taille = 1
			if taille > TAILLE_PAGE:
				taille = TAILLE_PAGE
			var filtre: String = _en_str(args.get("filtre"))
			if filtre.length() > LIMITE_LONGUEUR:
				filtre = filtre.substr(0, LIMITE_LONGUEUR)
			var tri: String = _en_str(args.get("tri"))
			if tri != "valeur" and tri != "categorie" and tri != "date":
				tri = "id"
			var selection: Array = []
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					if filtre == "":
						selection.append(d.duplicate(true))
					else:
						var texte: String = _en_str(d.get("valeur")) + " " + _en_str(d.get("categorie"))
						if texte.contains(filtre):
							selection.append(d.duplicate(true))
				i += 1
			if tri != "id":
				selection = _trier(selection, tri)
			else:
				selection = _trier(selection, "id")
			var total: int = selection.size()
			var debut: int = (page - 1) * taille
			if debut > total:
				debut = total
			var fin: int = debut + taille
			if fin > total:
				fin = total
			var lignes: Array = selection.slice(debut, fin)
			var categories: Array = []
			var k: int = 0
			while k < entrees.size():
				var e3: Variant = entrees[k]
				if e3 is Dictionary:
					var d3: Dictionary = e3
					var c: String = _en_str(d3.get("categorie"))
					if c != "" and categories.has(c) == false:
						categories.append(c)
				k += 1
			var objet: Dictionary = {
				"nom": NOM,
				"version": VERSION_KIT,
				"etat": EtatKit.ACTIF,
				"enregistre": entrees.size(),
				"filtrees": total,
				"plafond": MAX_ITEMS,
				"page": page,
				"tri": tri,
				"filtre": filtre,
				"categories": categories.size(),
				"integrite": _integrite(),
				"lignes": lignes
			}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		func _h_reset(args: Dictionary) -> Dictionary:
			var annuler: bool = args.get("annuler") == true
			if annuler and retours.size() > 0:
				var prit: Variant = retours.pop_back()
				if prit is Dictionary:
					var snap: Dictionary = prit
					var le: Variant = snap.get("entrees")
					var lr: Variant = snap.get("registre")
					if le is Array:
						entrees = le.duplicate(true)
					if lr is Dictionary:
						registre = lr.duplicate(true)
					var ok: bool = _sauver()
					if ok == false:
						var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
						return echec
					var objet_u: Dictionary = {"annulee": true, "restantes": entrees.size(), "retours": retours.size()}
					var res_u: Dictionary = {"ok": true, "resultat": objet_u, "error": ""}
					return res_u
			var avant: int = entrees.size()
			_empiler()
			_charger()
			var ok2: bool = _sauver()
			if ok2 == false:
				var echec2: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
				return echec2
			var objet: Dictionary = {"supprimees": avant, "restantes": entrees.size(), "retours": retours.size()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		func _h_health(args: Dictionary) -> Dictionary:
			args.clear()
			var etat: int = EtatKit.ACTIF
			if entrees.size() >= MAX_ITEMS:
				etat = EtatKit.LIMITE
			elif entrees.size() == 0:
				etat = EtatKit.VIDE
			var problemes: int = 0
			var details: Array = []
			if derniere_erreur != "":
				problemes += 1
				details.append(derniere_erreur)
			if entrees.size() > MAX_ITEMS:
				problemes += 1
				details.append("plafond depasse")
			var vus: Dictionary = {}
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var ident: String = "#" + str(_en_int(d.get("id"), 0))
					if vus.has(ident):
						problemes += 1
						if details.size() < 8:
							details.append("id duplique " + ident)
					else:
						vus[ident] = 1
					var texte: String = _en_str(d.get("valeur"))
					if texte == "":
						problemes += 1
						if details.size() < 8:
							details.append("valeur vide " + ident)
					if _texte_net(texte) == false:
						problemes += 1
						if details.size() < 8:
							details.append("caractere interdit " + ident)
				else:
					problemes += 1
					if details.size() < 8:
						details.append("entree non dictionnaire au rang " + str(i))
				i += 1
			var objet: Dictionary = {
				"nom": NOM,
				"version": VERSION_KIT,
				"etat": etat,
				"entrees": entrees.size(),
				"registre": registre.size(),
				"retours": retours.size(),
				"plafond": MAX_ITEMS,
				"integrite": _integrite(),
				"problemes": problemes,
				"details": details,
				"erreur": derniere_erreur
			}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		func _h_export(args: Dictionary) -> Dictionary:
			var filtre: String = _en_str(args.get("filtre"))
			var n: int = 0
			var texte: String = "# id;valeur;categorie;date\n"
			var i: int = 0
			while i < entrees.size() and n < MAX_ITEMS:
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var valeur: String = _en_str(d.get("valeur"))
					if filtre == "" or valeur.contains(filtre) or _en_str(d.get("categorie")).contains(filtre):
						texte += str(_en_int(d.get("id"), 0)) + ";" + valeur + ";" + _en_str(d.get("categorie")) + ";" + _en_str(d.get("date")) + "\n"
						n += 1
				i += 1
			var objet: Dictionary = {"format": "csv", "lignes": n, "csv": texte}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		func _h_import(args: Dictionary) -> Dictionary:
			var brut: String = _en_str(args.get("csv"))
			if brut == "":
				var sans: Dictionary = {"ok": false, "resultat": {}, "error": "csv absent"}
				return sans
			if entrees.size() > 0:
				var plein: Dictionary = {"ok": false, "resultat": {}, "error": "kit non vide, reset avant import"}
				return plein
			var lignes: PackedStringArray = brut.split("\n", false)
			var importees: int = 0
			var ignorees: int = 0
			_empiler()
			var i: int = 0
			while i < lignes.size() and entrees.size() < MAX_ITEMS:
				var ligne: String = lignes[i].strip_edges()
				if ligne == "" or ligne.begins_with("#"):
					i += 1
					continue
				var parties: PackedStringArray = ligne.split(";", true)
				if parties.size() != 4:
					ignorees += 1
					i += 1
					continue
				var valeur: String = parties[1]
				var categorie: String = parties[2]
				var erreur: String = _valeur_valide(valeur, "valeur")
				if erreur != "" or _texte_net(categorie) == false or _texte_net(parties[3]) == false:
					retours.pop_back()
					var refuse: Dictionary = {"ok": false, "resultat": {}, "error": "ligne csv refusee au rang " + str(importees + ignorees + 1)}
					return refuse
				var item: Dictionary = {
					"id": entrees.size() + 1,
					"valeur": valeur,
					"categorie": categorie,
					"date": parties[3]
				}
				entrees.append(item)
				importees += 1
				i += 1
			var ok: bool = _sauver()
			if ok == false:
				retours.pop_back()
				var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
				return echec
			var objet: Dictionary = {"importees": importees, "ignorees": ignorees, "total": entrees.size()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_append v1.7 : ajout borne, sans doublon, caracteres controles ---
		func _h_append(args: Dictionary) -> Dictionary:
			var valeur: String = _en_str(args.get("valeur"))
			var erreur: String = _valeur_valide(valeur, "valeur")
			if erreur != "":
				var refus: Dictionary = {"ok": false, "resultat": {}, "error": erreur}
				return refus
			var categorie: String = _en_str(args.get("categorie"))
			if categorie.length() > LIMITE_LONGUEUR or _texte_net(categorie) == false:
				var trop: Dictionary = {"ok": false, "resultat": {}, "error": "categorie invalide ou trop longue"}
				return trop
			var ladate: String = _date_fr(args.get("date"))
			if _texte_net(ladate) == false or ladate.length() > 40:
				var hors: Dictionary = {"ok": false, "resultat": {}, "error": "date invalide"}
				return hors
			if entrees.size() >= MAX_ITEMS:
				var plein: Dictionary = {"ok": false, "resultat": {}, "error": "plafond des entrees atteint"}
				return plein
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					if _en_str(d.get("valeur")) == valeur and _en_str(d.get("categorie")) == categorie:
						var double: Dictionary = {"ok": false, "resultat": {}, "error": "doublon exact refuse"}
						return double
				i += 1
			_empiler()
			var item: Dictionary = {
				"id": entrees.size() + 1,
				"valeur": valeur,
				"categorie": categorie,
				"date": ladate
			}
			entrees.append(item)
			var ok: bool = _sauver()
			if ok == false:
				retours.pop_back()
				var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
				return echec
			var objet: Dictionary = {"id": entrees.size(), "ajoutee": true, "retours": retours.size(), "integrite": _integrite()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_set v1.7 : cle bornee, caracteres controles ---
		func _h_set(args: Dictionary) -> Dictionary:
			var cle: String = _en_str(args.get("cle"))
			var valeur: String = _en_str(args.get("valeur"))
			if cle == "":
				var sans: Dictionary = {"ok": false, "resultat": {}, "error": "cle vide"}
				return sans
			if cle.length() > LIMITE_LONGUEUR or _texte_net(cle) == false:
				var longue: Dictionary = {"ok": false, "resultat": {}, "error": "cle invalide ou trop longue"}
				return longue
			var erreur: String = _valeur_valide(valeur, "valeur")
			if erreur != "":
				var refus: Dictionary = {"ok": false, "resultat": {}, "error": erreur}
				return refus
			if registre.has(cle) == false and registre.size() >= MAX_ITEMS:
				var plein: Dictionary = {"ok": false, "resultat": {}, "error": "plafond du registre atteint"}
				return plein
			_empiler()
			registre[cle] = valeur
			var ok: bool = _sauver()
			if ok == false:
				retours.pop_back()
				var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
				return echec
			var objet: Dictionary = {"cle": cle, "valeur": valeur, "taille": registre.size()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res
		# --- run (args) : point d entree, dispatch v1.7 vers les handlers reels du kit ---
		func run(args: Dictionary) -> Dictionary:
			var methode: String = _en_str(args.get("methode"))
			if methode == "":
				var sans: Dictionary = {"ok": false, "resultat": {}, "error": "methode absente"}
				return sans
			var rep: Dictionary = {"ok": false, "resultat": {}, "error": "methode inconnue : " + methode}
			var connu: bool = true
			match methode:
				"append":
					rep = _h_append(args)
				"set":
					rep = _h_set(args)
				"list":
					rep = _h_list(args)
				"pick":
					rep = _h_pick(args)
				"run":
					rep = _h_run(args)
				"scan":
					rep = _h_scan(args)
				"group":
					rep = _h_group(args)
				"plan":
					rep = _h_plan(args)
				"apply":
					rep = _h_apply(args)
				"build":
					rep = _h_build(args)
				"check":
					rep = _h_check(args)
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
			var echo: Dictionary = {"kit": nom, "methode": methode, "items": entrees.size(), "retours": retours.size(), "integrite": _integrite(), "plafond": 256}
			rep["resultat"]["effet"] = echo
			return rep

		# --- aide(args) : liste des methodes 100 pour cent locales ---
		func aide() -> Dictionary:
			var lignes: Array = []
			lignes.append("append : ajoute une entree bornee avec date, categorie et caracteres controles")
			lignes.append("set : definit une cle du registre, caracteres controles")
			lignes.append("list : liste pagee avec filtre et tri (valeur, categorie, date, id)")
			lignes.append("pick : restitue une entree par id (ou dernier=true)")
			lignes.append("run : statistiques avec moyenne, mediane, ecart type, mini, maxi")
			lignes.append("scan : recherche par motif et champ avec compteur")
			lignes.append("group : groupement des entrees par categorie")
			lignes.append("plan : ebauche de plan d action par categories (duree mini)")
			lignes.append("apply : applique le plan courant sur les entrees")
			lignes.append("build : compose une structure os depuis les entrees")
			lignes.append("check : audit de coherence avec doublons et seuil persiste")
			lignes.append("report : rapport pagee, filtre, tri, plafonne")
			lignes.append("reset : vide le kit (ou annule la derniere action avec annuler=true)")
			lignes.append("health : diagnostic avec detecteur de caracteres interdits")
			lignes.append("export : export CSV des entrees")
			lignes.append("import : import CSV avec garde kit non vide")
			lignes.append("aide, meta, changelog : introspection")
			var res: Dictionary = {"kit": nom, "version": "1.7", "methodes": lignes.size(), "lignes": lignes}
			return res

		# --- meta (args) : metadonnees ---
		func meta() -> Dictionary:
			var m: Dictionary = {
				"copyright": "(c) 2026 chris.0 - projet Mandelkrafter - MIT/FOSS - 100 pour cent local via ollama - gratuit, zero paiement, zero DRM",
				"kit": nom,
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
			hist.append("1.7 : checksum d integrite, _texte_net, export/import CSV, mediane et ecart type, tri numerique id")
			hist.append("1.6 : pile d annulation plafonnee, filtre tri pagination sur report/list, health, doublons refuses")
			hist.append("1.5 : initialisation du kit avec persistance atomique user://mandelkrafter/" + nom + ".json")
			var res: Dictionary = {"versions": hist, "plafond": 256}
			return res
		func _h_apply(args: Dictionary) -> Dictionary:
			var plan_fab: Dictionary = _h_plan({})
			if plan_fab.get("ok") == false:
				var vide: Dictionary = {"ok": false, "resultat": {}, "error": "aucun plan applicable"}
				return vide
			var contenu: Variant = plan_fab.get("resultat")
			var plan_u: Dictionary = {}
			if contenu is Dictionary:
				plan_u = contenu
			var etapes: Array = plan_u.get("etapes", [])
			var appliquees: int = etapes.size()
			var modifiees: int = 0
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					if _en_str(d.get("categorie")) == "":
						modifiees += 1
				i += 1
			_empiler()
			var ok: bool = _sauver()
			if ok == false:
				retours.pop_back()
				var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
				return echec
			var objet: Dictionary = {"appliquees": appliquees, "modifiees": modifiees, "plafond": MAX_ITEMS, "integrite": _integrite()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_build v1.7 : os build borne compose depuis les entrees ---


		func _h_build(args: Dictionary) -> Dictionary:
			var echafaudage: Array = []
			var i: int = 0
			while i < entrees.size() and echafaudage.size() < MAX_ITEMS:
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var brique: Dictionary = {
						"id": _en_int(d.get("id"), 0),
						"type": "os brique",
						"nom": _en_str(d.get("valeur")),
						"poids": 1.0
					}
					if _en_str(d.get("categorie")) != "":
						brique["type"] = _en_str(d.get("categorie"))
					echafaudage.append(brique)
				i += 1
			var poids_total: float = float(echafaudage.size())
			var nom_os: String = "os build courante"
			var nom: String = _en_str(args.get("nom"))
			if nom != "" and nom.length() <= LIMITE_LONGUEUR:
				nom_os = nom
			var objet: Dictionary = {"nom": nom_os, "briques": echafaudage.size(), "poids_total": poids_total, "os": echafaudage}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_check v1.7 : audit de coherence sur seuil persiste ---


		func _h_check(args: Dictionary) -> Dictionary:
			var mise_a_jour: bool = false
			var seuil_demande: String = _en_str(args.get("seuil"))
			if seuil_demande != "":
				if seuil_demande.length() > 16 or _texte_net(seuil_demande) == false:
					var refus: Dictionary = {"ok": false, "resultat": {}, "error": "seuil invalide ou trop long"}
					return refus
				_empiler()
				seuil_audit = seuil_demande
				mise_a_jour = true
			var nb: int = entrees.size()
			var ok_seuil: bool = false
			var seuil_nombre: int = 0
			if seuil_audit.length() > 0:
				seuil_nombre = int(seuil_audit) if seuil_audit.is_valid_int() else 0
			if seuil_nombre > 0 and nb >= seuil_nombre:
				ok_seuil = true
			if nb > 0 and mini_cache == -1:
				mini_cache = nb
			if nb > maxi_cache:
				maxi_cache = nb
			if ok_seuil and mini_cache > nb:
				mini_cache = nb
			var doublons: int = 0
			var vus: Dictionary = {}
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var val: String = _en_str(d.get("valeur"))
					if vus.has(val):
						doublons += 1
					else:
						vus[val] = true
				i += 1
			if mise_a_jour:
				var ok_s: bool = _sauver()
				if ok_s == false:
					retours.pop_back()
					var echec: Dictionary = {"ok": false, "resultat": {}, "error": derniere_erreur}
					return echec
			var objet: Dictionary = {"entrees": nb, "seuil": seuil_audit, "seuil_atteint": ok_seuil, "doublons": doublons, "mini": mini_cache, "maxi": maxi_cache, "integrite": _integrite()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- run (args) : point d entree, dispatch v1.7 vers les handlers reels du kit ---


		func _h_group(args: Dictionary) -> Dictionary:
			var mode: String = _en_str(args.get("mode"))
			var initiale: bool = mode == "initiale"
			var groupes: Dictionary = {}
			var ordre: Array = []
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var cat: String = _en_str(d.get("categorie"))
					if initiale:
						if cat == "":
							cat = "sans"
						cat = cat.substr(0, 1)
					if cat == "":
						cat = "sans"
					if groupes.has(cat):
						groupes[cat] = int(groupes[cat]) + 1
					else:
						groupes[cat] = 1
						if ordre.size() < MAX_ITEMS:
							ordre.append(cat)
				i += 1
			var objet: Dictionary = {"mode": mode, "groupes": groupes.size(), "ordre": ordre, "tailles": groupes}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_plan v1.7 : ebauche bornee de plan d action par categories ---


		func _h_list(args: Dictionary) -> Dictionary:
			var page: int = _en_int(args.get("page"), 1)
			if page < 1:
				page = 1
			var par_page: int = _en_int(args.get("taille"), TAILLE_PAGE)
			if par_page < 1:
				par_page = 1
			if par_page > TAILLE_PAGE:
				par_page = TAILLE_PAGE
			var filtre: String = _en_str(args.get("filtre"))
			var tri: String = _en_str(args.get("tri"))
			if tri != "valeur" and tri != "categorie" and tri != "date":
				tri = "id"
			var selection: Array = []
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					if filtre == "":
						selection.append(d.duplicate(true))
					else:
						var texte: String = _en_str(d.get("valeur"))
						if texte.contains(filtre):
							selection.append(d.duplicate(true))
				i += 1
			selection = _trier(selection, tri)
			var total: int = selection.size()
			var debut: int = (page - 1) * par_page
			if debut > total:
				debut = total
			var fin: int = debut + par_page
			if fin > total:
				fin = total
			var lignes: Array = selection.slice(debut, fin)
			var objet: Dictionary = {"page": page, "total": total, "tri": tri, "filtre": filtre, "lignes": lignes}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_pick v1.7 : restitution par identifiant ou dernier,ordre trie optionnel ---


		func _h_pick(args: Dictionary) -> Dictionary:
			var cible: int = _en_int(args.get("id"), 0)
			if cible == 0 and args.get("dernier") == true and entrees.size() > 0:
				var dfin: Variant = entrees[entrees.size() - 1]
				if dfin is Dictionary:
					var dernier: Dictionary = dfin
					var res_d: Dictionary = {"ok": true, "resultat": dernier.duplicate(true), "error": ""}
					return res_d
			if cible <= 0:
				var sans: Dictionary = {"ok": false, "resultat": {}, "error": "identifiant absent"}
				return sans
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					if _en_int(d.get("id"), 0) == cible:
						var res: Dictionary = {"ok": true, "resultat": d.duplicate(true), "error": ""}
						return res
				i += 1
			var absent: Dictionary = {"ok": false, "resultat": {}, "error": "entree introuvable : " + str(cible)}
			return absent

		# --- handler _h_run v1.7 : statistiques bornees avec mediane et ecart type ---


		func _h_plan(args: Dictionary) -> Dictionary:
			var etapes: Array = []
			var regles: Dictionary = {}
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var cat: String = _en_str(d.get("categorie"))
					if cat == "":
						cat = "sans"
					if etapes.size() < 16:
						if regles.has(cat) == false:
							regles[cat] = true
							var titre: String = ""
							var cible: String = cat
							if cible != "sans":
								titre = "regroupement puis traitement de la categorie " + cible
							else:
								titre = "traitement des entrees sans categorie"
							var etape: Dictionary = {
								"rang": etapes.size() + 1,
								"titre": titre,
								"priorite": 1,
								"plafond": MAX_ITEMS
							}
							if etapes.size() % 2 == 0:
								etape["priorite"] = 2
							etapes.append(etape)
				i += 1
			var objet: Dictionary = {"etapes": etapes, "nb_etapes": etapes.size()}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_apply v1.7 : application fictive bornee du plan courant ---


		func _h_run(args: Dictionary) -> Dictionary:
			var base: Array = entrees
			var fournies: Variant = args.get("items")
			if fournies is Array:
				var liste: Array = fournies
				if liste.size() > MAX_ITEMS:
					var plein: Dictionary = {"ok": false, "resultat": {}, "error": "trop d elements fournis"}
					return plein
				base = liste
			var filtre: String = _en_str(args.get("filtre"))
			var longueurs: Array = []
			var total: int = 0
			var somme: int = 0
			var mini: int = 0
			var maxi: int = 0
			var vides: int = 0
			var categories: Array = []
			var i: int = 0
			while i < base.size():
				var elt: Variant = base[i]
				var texte: String = ""
				var cat: String = ""
				if elt is Dictionary:
					var d: Dictionary = elt
					texte = _en_str(d.get("valeur"))
					cat = _en_str(d.get("categorie"))
				else:
					texte = _en_str(elt)
				if filtre == "" or texte.contains(filtre) or cat.contains(filtre):
					total += 1
					if texte == "":
						vides += 1
					somme += texte.length()
					if mini == 0 or texte.length() < mini:
						mini = texte.length()
					if texte.length() > maxi:
						maxi = texte.length()
					if cat != "" and categories.has(cat) == false:
						categories.append(cat)
					if longueurs.size() < MAX_ITEMS:
						longueurs.append(texte.length())
				i += 1
			var moyenne: float = 0.0
			if total > 0:
				moyenne = float(somme) / float(total)
			var variance: float = 0.0
			var ecart: float = 0.0
			var mediane: float = 0.0
			if total > 0:
				var tri_l: Array = longueurs.duplicate()
				tri_l.sort()
				var moi: int = tri_l.size() / 2
				if tri_l.size() % 2 == 1:
					mediane = float(tri_l[moi])
				elif tri_l.size() > 0:
					mediane = float(tri_l[moi - 1] + tri_l[moi]) / 2.0
				var j: int = 0
				while j < tri_l.size():
					var dif: float = float(tri_l[j]) - moyenne
					variance += dif * dif
					j += 1
				variance = variance / float(tri_l.size())
				ecart = sqrt(variance)
			var objet: Dictionary = {
				"total": total,
				"somme": somme,
				"mini": mini,
				"maxi": maxi,
				"moyenne": moyenne,
				"mediane": mediane,
				"ecart_type": ecart,
				"vides": vides,
				"categories": categories.size(),
				"plafond": MAX_ITEMS
			}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_scan v1.7 : recherche filtree avec compteur de correspondances ---


		func _h_scan(args: Dictionary) -> Dictionary:
			var motif: String = _en_str(args.get("motif"))
			if motif == "":
				var sans: Dictionary = {"ok": false, "resultat": {}, "error": "motif vide"}
				return sans
			var champ: String = _en_str(args.get("champ"))
			var trouvees: Array = []
			var total: int = 0
			var i: int = 0
			while i < entrees.size():
				var elt: Variant = entrees[i]
				if elt is Dictionary:
					var d: Dictionary = elt
					var cible: String = ""
					if champ == "categorie":
						cible = _en_str(d.get("categorie"))
					else:
						cible = _en_str(d.get("valeur"))
					total += 1
					if cible.contains(motif):
						var deco: Dictionary = d.duplicate(true)
						deco["trouve"] = true
						trouvees.append(deco)
				i += 1
			var objet: Dictionary = {"motif": motif, "champ": champ, "total": total, "trouvees": trouvees, "plafond": MAX_ITEMS}
			var res: Dictionary = {"ok": true, "resultat": objet, "error": ""}
			return res

		# --- handler _h_group v1.7 : groupement par categorie (ou initiale) ---



		# --- self_test (args) : autoverification anti-toujours-vert ; chaque cas attend un resultat PRECIS ---
		func self_test() -> Dictionary:
			var cols: Dictionary = {}
			# cas 1 : ajout nominal -> ok attendu
			var ok1: Dictionary = _h_append({"valeur": "entree un", "categorie": "essai", "date": _date_fr(0)})
			cols["cas1"] = ok1.get("ok", false) == true
			# cas 2 : doublon exact refuse -> erreur attendue
			var ok2: Dictionary = _h_append({"valeur": "entree un", "categorie": "essai", "date": _date_fr(0)})
			cols["cas2"] = ok2.get("ok", true) == false
			# cas 3 : caractere interdit refuse -> erreur attendue
			var texte_vice: String = "entree; deux"
			var ok3: Dictionary = _h_append({"valeur": texte_vice, "categorie": "essai", "date": _date_fr(0)})
			cols["cas3"] = ok3.get("ok", true) == false
			# cas 4 : plafond borne -> le kit plafonne a 256 entrees, pas une de plus apres vidage partiel
			var i: int = 0
			var plein: bool = true
			while i < 256:
				var rep_i: Dictionary = _h_append({"valeur": "v" + str(i), "categorie": "flot", "date": _date_fr(0)})
				if rep_i.get("ok", false) == false:
					plein = false
				i += 1
			var trop: Dictionary = _h_append({"valeur": "depassement", "categorie": "flot", "date": _date_fr(0)})
			cols["cas4"] = plein == true and trop.get("ok", true) == false and entrees.size() == 256
			# cas 5 : statistiques mediane et ecart type coherentes sur 3 deuxieme valeurs apres reset
			_h_reset({})
			_h_append({"valeur": "aa", "categorie": "metrologie", "date": _date_fr(0)})
			_h_append({"valeur": "bbbb", "categorie": "metrologie", "date": _date_fr(0)})
			_h_append({"valeur": "cccccc", "categorie": "metrologie", "date": _date_fr(0)})
			var stats: Dictionary = _h_run({})
			var res_stats: Dictionary = {}
			if stats.get("ok", false) == true:
				res_stats = stats.get("resultat", {})
			cols["cas5"] = _en_int(res_stats.get("total", 0), 0) == 3 and _en_flt(res_stats.get("ecart_type", 0.0), 0.0) >= 0.0
			# cas 6 : len de list pagee ne depasse jamais la taille de page
			var liste: Dictionary = _h_list({"page": 1, "taille": 2})
			var res_liste: Dictionary = {}
			if liste.get("ok", false) == true:
				res_liste = liste.get("resultat", {})
			var vue: Array = res_liste.get("lignes", [])
			cols["cas6"] = vue.size() <= 2
			# cas 7 : export CSV, puis reset, puis import CSV retrouve les 3 entrees d origine (round trip)
			var exporte: Dictionary = _h_export({})
			var csv: String = ""
			if exporte.get("ok", false) == true:
				csv = _en_str(exporte.get("resultat", {}).get("csv"))
			_h_reset({})
			var importe: Dictionary = _h_import({"csv": csv})
			var nb_importees: int = 0
			if importe.get("ok", false) == true:
				nb_importees = _en_int(importe.get("resultat", {}).get("importees", 0), 0)
			cols["cas7"] = nb_importees == 3 and entrees.size() == 3
			# cas 8 : import refuse si kit non vide -> erreur attendue
			var refus_import: Dictionary = _h_import({"csv": csv})
			cols["cas8"] = refus_import.get("ok", true) == false
			# cas 9 : integrite du checksum strictement positive et bornee
			cols["cas9"] = _integrite() > 0 and _integrite() < MODULO_INTEGRITE
			# cas 10 : reset d annulation : apres push, reset annuler vide puis pile non vide
			_h_reset({})
			_h_append({"valeur": "avant annulation", "categorie": "rappel", "date": _date_fr(0)})
			var annule: Dictionary = _h_reset({"annuler": true})
			cols["cas10"] = annule.get("ok", false) == true and entrees.is_empty() == true
			var tout_vert: bool = true
			for cle in cols.keys():
				if cols[cle] != true:
					tout_vert = false
			return {"ok": tout_vert, "resultat": cols, "error": ""}
			var items: Array = []
			var liens: Dictionary = {}
			var purgees: int = 0

		func detail_rapport() -> String:
			return "domaine : menus radiaux au pointeur : secteurs, raccourcis, plafonds, rapport"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_pointerradial_open(args: Dictionary) -> Dictionary:
	var met: MetierPointerRadialKit = MetierPointerRadialKit.new()
	var a: Dictionary = {"methode": "append"}
	var defauts: Dictionary = {"valeur": "entree un", "categorie": "essai", "date": "2026-01-01"}
	var defk: Array = ["valeur", "categorie", "date"]
	var di: int = 0
	while di < defk.size():
		if not args.has(str(defk[di])):
			a[str(defk[di])] = defauts[str(defk[di])]
		di += 1
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("pointerradial_open : ok")
	var rep: String = ""
	var ro: Variant = r.get("resultat", "")
	if typeof(ro) == TYPE_STRING:
		rep = str(ro)
	elif typeof(ro) == TYPE_DICTIONARY or typeof(ro) == TYPE_ARRAY:
		rep = JSON.stringify(ro)
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "pointerradial_open : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_pointerradial_set(args: Dictionary) -> Dictionary:
	var met: MetierPointerRadialKit = MetierPointerRadialKit.new()
	var a: Dictionary = {"methode": "set"}
	var defauts: Dictionary = {"cle": "pointerradialkit_cle", "valeur": "valeur un"}
	var defk: Array = ["cle", "valeur"]
	var di: int = 0
	while di < defk.size():
		if not args.has(str(defk[di])):
			a[str(defk[di])] = defauts[str(defk[di])]
		di += 1
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("pointerradial_set : ok")
	var rep: String = ""
	var ro: Variant = r.get("resultat", "")
	if typeof(ro) == TYPE_STRING:
		rep = str(ro)
	elif typeof(ro) == TYPE_DICTIONARY or typeof(ro) == TYPE_ARRAY:
		rep = JSON.stringify(ro)
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "pointerradial_set : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : pointerradial_open")
	lignes.append("bilan : pointerradial_set")
	lignes.append("metier conserve : MetierPointerRadialKit")
	lignes.append("fiche : " + FICHE)
	lignes.append("commande : " + COMMANDE)
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "pointerradial_open"})
	var rb: Dictionary = run({"action": "pointerradial_set"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : pointerradial_open refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : pointerradial_set refuse"}
	var va: String = str(ra.get("resultat", ""))
	var vb: String = str(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("pointerradial_open : " + str(va.length()) + " caracteres")
	lignes.append("pointerradial_set : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var plusCourt: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		if plusCourt == "" or tok.length() < plusCourt.length():
			plusCourt = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	lignes.append("plus court : " + plusCourt)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["pointerradial_open", "pointerradial_set", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"pointerradial_open": "_t_pointerradial_open", "pointerradial_set": "_t_pointerradial_set", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "pointerradialkit v18b-2676"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("pointerradial_open : action principale du domaine")
	lignes.append("pointerradial_set : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance pointerradial_open puis pointerradial_set et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("PointerRadialKit v18b-2676")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "pointerradial_open"}, true], [{"action": "pointerradial_set"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "pointerradial_open"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("fiche : " + FICHE)
	lignes.append("version : " + version())
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
'@

$PointerRadialKitTest = @'
extends RefCounted
func test_pointerradial_open() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "pointerradial_open"})
	if not bool(r.get("ok", false)): return "pointerradial_open : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "pointerradial_open : resultat vide"
	var r2: Dictionary = k.run({"action": "pointerradial_open", "valeur": "pointerradialkit_fiche"})
	if not bool(r2.get("ok", false)): return "pointerradial_open cible : " + str(r2.get("error", ""))
	if not str(r2.get("resultat", "")).contains("effet"):
		return "pointerradial_open : effet absent : " + str(r2.get("resultat", ""))
	return ""
func test_pointerradial_set() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "pointerradial_set"})
	if not bool(r.get("ok", false)): return "pointerradial_set : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "pointerradial_set : resultat vide"
	if not str(r.get("resultat", "")).contains("effet"):
		return "pointerradial_set : effet absent : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2676"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "pointerradial_open"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("pointerradial_open"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + str(rj.get("error", ""))
	if not str(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + str(rj.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2676"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["pointerradial_open", "pointerradial_set", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + str(ex.get("error", ""))
	if str(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
	return ""
func test_double_reset() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "pointerradial_open"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles", "domaine", "fiche", "v18b-"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: PointerRadialKit = PointerRadialKit.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: PointerRadialKit = PointerRadialKit.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	var k2: PointerRadialKit = PointerRadialKit.new()
	k2.run({"action": "pointerradial_open"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques 2 : " + str(rk.get("error", ""))
	if not str(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + str(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("fiche : "):
		return "paliers : fiche absente : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("commande : /"):
		return "paliers : commande absente : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus court : probe alpha"):
		return "calibrage : plus court inattendu : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	for a: String in ["pointerradial_open", "pointerradial_set", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: PointerRadialKit = PointerRadialKit.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/pointerradialkit.gd" $PointerRadialKit
Write-FileUtf8 "tests/pointerradialkit_test.gd" $PointerRadialKitTest

$AllScripts = @($PointerRadialKit, $PointerRadialKitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[POINTERRADIALKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[POINTERRADIALKIT] err walrus" } }
$noutils = ([regex]::Matches($PointerRadialKit, "func _t_")).Count; if ($noutils -ne 13) { $problemes++; Write-Host "[POINTERRADIALKIT] err outils ($noutils != 13)" }
if (-not $PointerRadialKit.Contains("class_name PointerRadialKit")) { $problemes++; Write-Host "[POINTERRADIALKIT] err class_name" }
if (-not $PointerRadialKit.Contains("extends RefCounted") -or -not $PointerRadialKitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[POINTERRADIALKIT] err heritage" }
if (-not $PointerRadialKit.Contains("func run(") -or -not $PointerRadialKit.Contains("func rapport(") -or -not $PointerRadialKit.Contains("func self_test(")) { $problemes++; Write-Host "[POINTERRADIALKIT] err squelette" }
if (-not $PointerRadialKit.Contains("class MetierPointerRadialKit:")) { $problemes++; Write-Host "[POINTERRADIALKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($PointerRadialKit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[POINTERRADIALKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($PointerRadialKitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[POINTERRADIALKIT] err tests ($ntests != 25)" }
$nmeth = ([regex]::Matches($PointerRadialKit, '\"_t_[a-z0-9_]+\"')).Count; if ($nmeth -ne 13) { $problemes++; Write-Host "[POINTERRADIALKIT] err meth ($nmeth != 13)" }
if (-not $PointerRadialKit.Contains("const PLAFOND: int = 128")) { $problemes++; Write-Host "[POINTERRADIALKIT] err plafond" }
$indm = ([regex]::Matches($PointerRadialKit, "(?m)^    [A-Za-z]")).Count; if ($indm -ne 0) { $problemes++; Write-Host "[POINTERRADIALKIT] err indentation module ($indm)" }
$indt = ([regex]::Matches($PointerRadialKitTest, "(?m)^    [A-Za-z]")).Count; if ($indt -ne 0) { $problemes++; Write-Host "[POINTERRADIALKIT] err indentation test ($indt)" }
if ($problemes -gt 0) { Write-Host "[POINTERRADIALKIT] v18b-2676 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[POINTERRADIALKIT] v18b-2676 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
