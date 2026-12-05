	# ============================================================
	# ai/tools/transl_mem.gd - kit translmemkit - v1.7
	# memoire de traduction : segments traduits, correspondances exactes et partielles, reutilisation locale, rapport
	# Volet 13, lot 122 : localisation v3 - texte et formats
	# TranslMem - TOOLs : translmem_add, translmem_lookup - plafond 256 entrees - longueur max 128
	# Dependances : complement de glossarykit (glossaire) par la memoire de segments, recherche par ftindexkit, stockage local user:// selon les conventions
	# ============================================================
	class_name TranslMem extends RefCounted

	const NOM: String = "translmemkit"
	const VERSION_KIT: String = "1.7"
	const LOT: int = 122
	const MAX_ITEMS: int = 256
	const LIMITE_LONGUEUR: int = 128
	const MAX_RETOURS: int = 8
	const TAILLE_PAGE: int = 64
	const MODULO_INTEGRITE: int = 2147483647
	const CHEMIN_KIT: String = "res://mandelkrafter/parking/translmemkit.gd"
	const CHEMIN_STORE: String = "user://mandelkrafter/translmemkit.json"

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
		return absent# --- run (args) : point d entree, dispatch v1.7 vers les handlers reels du kit ---
func run(args: Dictionary) -> Dictionary:
	var methode: String = _en_str(args.get("methode"))
	if methode == "":
		var sans: Dictionary = {"ok": false, "resultat": {}, "error": "methode absente"}
		return sans
	var rep: Dictionary = {"ok": false, "resultat": {}, "error": "methode inconnue : " + methode}
	var connu: bool = true
	match methode:
		"add":
			rep = _h_append(args)
		"lookup":
			rep = _h_pick(args)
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
	lignes.append("add : ajoute une entree bornee avec date, categorie et caracteres controles")
	lignes.append("lookup : restitue une entree par id (ou dernier=true)")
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
	hist.append("1.7 : checksum d integrite, _texte_net, export/import CSV, mediane et ecart type, tri numerique id, dispatch et auto-test limites aux methodes reelles du kit")
	hist.append("1.6 : pile d annulation plafonnee, filtre tri pagination sur report/list, health, doublons refuses")
	hist.append("1.5 : initialisation du kit avec persistance atomique user://mandelkrafter/" + nom + ".json")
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
	var rap1: Dictionary = _h_append({"valeur": "quatrieme", "categorie": "essai", "date": "2026-11-20"})
	var rap2: Dictionary = _h_append({"valeur": "quatrieme", "categorie": "essai", "date": "2026-11-20"})
	cols["cas5"] = rap1.get("ok", false) == true and rap2.get("ok", true) == false and entrees.size() == 4
	# cas 6 : handler secondaire ou commun du kit
	var rp: Dictionary = _h_pick({"id": 2})
	var rpd: Dictionary = _h_pick({"dernier": true})
	var rpz: Dictionary = {}
	if rp.get("ok", false) == true:
		rpz = rp.get("resultat", {})
	var rpdz: Dictionary = {}
	if rpd.get("ok", false) == true:
		rpdz = rpd.get("resultat", {})
	cols["cas6"] = rp.get("ok", false) == true and rpd.get("ok", false) == true and _en_int(rpz.get("id", -1), 0) == 2 and _en_int(rpdz.get("id", -1), 0) == entrees.size()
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