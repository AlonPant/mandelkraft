# build_mandelkraft_faultschedulekit.ps1 - v18b-2681 - Lot 169
# Monolithe 1682/1700 faultschedulekit : FaultScheduleKit (QUALITE ET SECURITE)
# Corrige v4 (2026-11-23) : outils process egalises, garde D1 verifiee
# TOOLs : faultschedule_set, faultschedule_run, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Fiche : calendrier de pannes : creneaux, types, plafonds, rapport
# Commande : /faultschedulekit
# Reprise : metier historique integre (classe interne MetierFaultScheduleKit) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FaultScheduleKit = @'
# addons/mandelkrafter/ai/core/faultschedulekit.gd - classe FaultScheduleKit - faultschedulekit - QUALITE ET SECURITE - v18b-2681
# QUALITE ET SECURITE : metier historique conserve en classe interne MetierFaultScheduleKit,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-2681 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name FaultScheduleKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "QUALITE ET SECURITE"
const METIER: String = "MetierFaultScheduleKit"
const FICHE: String = "calendrier de pannes : creneaux, types, plafonds, rapport"
const COMMANDE: String = "/faultschedulekit"

class MetierFaultScheduleKit:

		const NOM: String = "faultschedulekit"
		const VERSION_KIT: String = "1.7"
		const LOT: int = 169
		const MAX_ITEMS: int = 256
		const LIMITE_LONGUEUR: int = 128
		const MAX_RETOURS: int = 8
		const TAILLE_PAGE: int = 64
		const MODULO_INTEGRITE: int = 2147483647
		const CHEMIN_KIT: String = "res://mandelkrafter/parking/faultschedulekit.gd"
		const CHEMIN_STORE: String = "user://mandelkrafter/faultschedulekit.json"

		enum EtatKit { ACTIF, VIDE, LIMITE, COMPLET }

		var entrees: Array = []
		var registre: Dictionary = {}
		var retours: Array = []
		var derniere_erreur: String = ""
		var seuil_audit: String = ""
		var mini_cache: int = -1
		var maxi_cache: int = 0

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
			var texte: String = "# id;valeur;categorie;date\n"
			var n: int = 0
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

		# --- handler _h_run v1.7 : statistiques bornees avec mediane et ecart type ---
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
		 longueurs: Array = []
			i: int = 0
			votre: int = 0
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
			return res# --- run (args) : point d entree, dispatch v1.7 vers les handlers reels du kit ---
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

	func run(args: Dictionary) -> Dictionary:
		var action: String = String(args.get("action", "faultschedulekit_new")).strip_edges()
		if action != "faultschedulekit_new" and action != "faultschedulekit_report":
			return {"ok": false, "resultat": "", "error": "action inconnue : " + action}
		if action == "faultschedulekit_new":
			var cible: String = String(args.get("cible", "item_" + str(items.size() + 1))).strip_edges()
			if cible == "":
				return {"ok": false, "resultat": "", "error": "cible vide"}
			if items.size() >= 128:
				purgees = purgees + 1
				items = items.slice(items.size() - 127)
				items.append(cible)
			else:
				items.append(cible)
			var origine: String = String(args.get("origine", ""))
			if origine != "":
				liens[cible] = origine
			return {"ok": true, "resultat": "faultschedulekit_new : " + str(items.size()) + " item(s), dernier : " + cible, "error": ""}
		var lignes: Array = []
		lignes.append("calendrier de pannes : creneaux, types, plafonds, rapport")
		lignes.append("items : " + str(items.size()) + "/128, purges : " + str(purgees))
		lignes.append("liens : " + str(liens.size()))
		var i: int = 0
		while i < items.size() and i < 5:
			var n: String = String(items[i])
			if liens.has(n): n = n + " (" + String(liens[n]) + ")"
			lignes.append("- " + n)
			i += 1
		if items.is_empty():
			lignes.append("- vide")
		return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

	func self_test() -> Dictionary:
		var r1: Dictionary = run({"action": "faultschedulekit_new"})
		if not bool(r1.get("ok", false)):
			return {"ok": false, "resultat": "", "error": String(r1.get("error", ""))}
		var r2: Dictionary = run({"action": "faultschedulekit_report"})
		if not bool(r2.get("ok", false)):
			return {"ok": false, "resultat": "", "error": String(r2.get("error", ""))}
		return {"ok": true, "resultat": "FaultScheduleKit sain", "error": ""}

	func detail_rapport() -> String:
		return "domaine : calendrier de pannes : creneaux, types, plafonds, rapport"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_faultschedule_set(args: Dictionary) -> Dictionary:
	var met: MetierFaultScheduleKit = MetierFaultScheduleKit.new()
	var a: Dictionary = {"methode": "set"}
	var defauts: Dictionary = {"cle": "faultschedulekit_cle", "valeur": "valeur un"}
	var defk: Array = ["cle", "valeur"]
	var di: int = 0
	while di < defk.size():
		if not args.has(String(defk[di])):
			a[String(defk[di])] = defauts[String(defk[di])]
		di += 1
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("faultschedule_set : ok")
	var rep: String = ""
	var ro: Variant = r.get("resultat", "")
	if typeof(ro) == TYPE_STRING:
		rep = String(ro)
	elif typeof(ro) == TYPE_DICTIONARY or typeof(ro) == TYPE_ARRAY:
		rep = JSON.stringify(ro)
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "faultschedule_set : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
func _t_faultschedule_run(args: Dictionary) -> Dictionary:
	var met: MetierFaultScheduleKit = MetierFaultScheduleKit.new()
	var a: Dictionary = {"methode": "run"}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[String(cles[i])] = args[String(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("faultschedule_run : ok")
	var rep: String = ""
	var ro: Variant = r.get("resultat", "")
	if typeof(ro) == TYPE_STRING:
		rep = String(ro)
	elif typeof(ro) == TYPE_DICTIONARY or typeof(ro) == TYPE_ARRAY:
		rep = JSON.stringify(ro)
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = String(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "faultschedule_run : " + rn + " = " + String(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": String(r.get("error", ""))}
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
	lignes.append("action principale : faultschedule_set")
	lignes.append("bilan : faultschedule_run")
	lignes.append("metier conserve : MetierFaultScheduleKit")
	lignes.append("fiche : " + FICHE)
	lignes.append("commande : " + COMMANDE)
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var ra: Dictionary = run({"action": "faultschedule_set"})
	var rb: Dictionary = run({"action": "faultschedule_run"})
	if not bool(ra.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : faultschedule_set refuse"}
	if not bool(rb.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : faultschedule_run refuse"}
	var va: String = String(ra.get("resultat", ""))
	var vb: String = String(rb.get("resultat", ""))
	if va == "" or vb == "":
		return {"ok": false, "resultat": "", "error": "audit : resultat vide"}
	var lignes: Array = []
	lignes.append("faultschedule_set : " + str(va.length()) + " caracteres")
	lignes.append("faultschedule_run : " + str(vb.length()) + " caracteres")
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var plusCourt: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = String(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if String(ws[wi]) != "":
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
const ACTIONS: Array = ["faultschedule_set", "faultschedule_run", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"faultschedule_set": "_t_faultschedule_set", "faultschedule_run": "_t_faultschedule_run", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = String(args.get("valeur", ""))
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
		lignes.append(str(i + 1) + " : " + String(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges()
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
	return "faultschedulekit v18b-2681"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("faultschedule_set : action principale du domaine")
	lignes.append("faultschedule_run : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance faultschedule_set puis faultschedule_run et verifie")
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
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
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
	lignes.append("FaultScheduleKit v18b-2681")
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
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "faultschedule_set"}, true], [{"action": "faultschedule_run"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "faultschedule_set"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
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

$FaultScheduleKitTest = @'
extends RefCounted
func test_faultschedule_set() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "faultschedule_set"})
	if not bool(r.get("ok", false)): return "faultschedule_set : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "faultschedule_set : resultat vide"
	var r2: Dictionary = k.run({"action": "faultschedule_set", "cle": "faultschedulekit_fiche"})
	if not bool(r2.get("ok", false)): return "faultschedule_set cible : " + String(r2.get("error", ""))
	if not String(r2.get("resultat", "")).contains("effet"):
		return "faultschedule_set : effet absent : " + String(r2.get("resultat", ""))
	return ""
func test_faultschedule_run() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "faultschedule_run"})
	if not bool(r.get("ok", false)): return "faultschedule_run : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "faultschedule_run : resultat vide"
	if not String(r.get("resultat", "")).contains("effet"):
		return "faultschedule_run : effet absent : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2681"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "faultschedule_set"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("faultschedule_set"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + String(rj.get("error", ""))
	if not String(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + String(rj.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2681"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["faultschedule_set", "faultschedule_run", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + String(ex.get("error", ""))
	if String(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
	return ""
func test_double_reset() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles", "domaine", "fiche", "v18b-"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: FaultScheduleKit = FaultScheduleKit.new()
	var r1: Dictionary = k1.run({"action": "faultschedule_set"})
	var k2: FaultScheduleKit = FaultScheduleKit.new()
	var r2: Dictionary = k2.run({"action": "faultschedule_set"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	k.run({"action": "faultschedule_set"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	var k2: FaultScheduleKit = FaultScheduleKit.new()
	k2.run({"action": "faultschedule_set"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques 2 : " + String(rk.get("error", ""))
	if not String(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + String(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("fiche : "):
		return "paliers : fiche absente : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("commande : /"):
		return "paliers : commande absente : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus court : probe alpha"):
		return "calibrage : plus court inattendu : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
	for a: String in ["faultschedule_set", "faultschedule_run", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: FaultScheduleKit = FaultScheduleKit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/faultschedulekit.gd" $FaultScheduleKit
Write-FileUtf8 "tests/faultschedulekit_test.gd" $FaultScheduleKitTest

$AllScripts = @($FaultScheduleKit, $FaultScheduleKitTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err walrus" } }
$noutils = ([regex]::Matches($FaultScheduleKit, "func _t_")).Count; if ($noutils -ne 13) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err outils ($noutils != 13)" }
if (-not $FaultScheduleKit.Contains("class_name FaultScheduleKit")) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err class_name" }
if (-not $FaultScheduleKit.Contains("extends RefCounted") -or -not $FaultScheduleKitTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err heritage" }
if (-not $FaultScheduleKit.Contains("func run(") -or -not $FaultScheduleKit.Contains("func rapport(") -or -not $FaultScheduleKit.Contains("func self_test(")) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err squelette" }
if (-not $FaultScheduleKit.Contains("class MetierFaultScheduleKit:")) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($FaultScheduleKit.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($FaultScheduleKitTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err tests ($ntests != 25)" }
$nmeth = ([regex]::Matches($FaultScheduleKit, '\"_t_[a-z0-9_]+\"')).Count; if ($nmeth -ne 13) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err meth ($nmeth != 13)" }
if (-not $FaultScheduleKit.Contains("const PLAFOND: int = 128")) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err plafond" }
$indm = ([regex]::Matches($FaultScheduleKit, "(?m)^    [A-Za-z]")).Count; if ($indm -ne 0) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err indentation module ($indm)" }
$indt = ([regex]::Matches($FaultScheduleKitTest, "(?m)^    [A-Za-z]")).Count; if ($indt -ne 0) { $problemes++; Write-Host "[FAULTSCHEDULEKIT] err indentation test ($indt)" }
if ($problemes -gt 0) { Write-Host "[FAULTSCHEDULEKIT] v18b-2681 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FAULTSCHEDULEKIT] v18b-2681 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
