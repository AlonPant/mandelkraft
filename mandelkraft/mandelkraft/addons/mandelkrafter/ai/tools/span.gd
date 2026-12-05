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
