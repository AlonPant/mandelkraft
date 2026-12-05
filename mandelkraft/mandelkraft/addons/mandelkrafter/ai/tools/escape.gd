class_name EscapeKit
extends RefCounted

# EscapeKit : gabarit v1.5, jetons de role non substitues par le generateur ; corrige correctif v2.0
# Entrees declarees par cle, theme et texte ; horodatage injectable
# ou compte interne ; plafonds ; sauvegarde JSON user:// atomique.

const KIT: String = "escapekit"
const CLASSE: String = "EscapeKit"
const VERSION: String = "1.5"
const PLAFOND_ENTREES: int = 40
const PLAFOND_CHAMP: int = 120
const CHEMIN: String = "user://mandelkraft/escapekit.json"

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

# corps M1 : methode principale du kit, fournie par echappe definie dans cette classe (correctif v2.0)

# corps M2 : methode secondaire du kit, fournie par desechappe definie dans cette classe (correctif v2.0)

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

const FORMATS: Array = ["json", "regex", "glob", "shell"]

func echappe(args: Dictionary) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "resultat": {}, "error": "arguments vides"}
	var cle: String = args.get("cle", "") as String
	if cle.length() < 1 or cle.length() > 40:
		return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
	var texte: String = args.get("texte", "") as String
	if texte.length() < 1 or texte.length() > PLAFOND_CHAMP:
		return {"ok": false, "resultat": {}, "error": "texte invalide ou trop long : " + str(texte.length())}
	var format: String = args.get("format", "") as String
	if not FORMATS.has(format):
		return {"ok": false, "resultat": {}, "error": "format inconnu : " + format}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint : " + str(PLAFOND_ENTREES)}
	var horodatage: int = args.get("horodatage", 0) as int
	if horodatage <= 0:
		_horloge += 1
		horodatage = _horloge
	_entrees.append({"cle": cle, "texte": echappe_texte(texte, format), "theme": format, "horodatage": horodatage})
	return {"ok": true, "resultat": {"cle": cle, "format": format, "horodatage": horodatage}, "error": ""}


func desechappe(args: Dictionary) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "resultat": {}, "error": "args vides"}
	var cle: String = args.get("cle", "") as String
	if cle == "":
		return {"ok": false, "resultat": {}, "error": "cle manquante"}
	for e in _entrees:
		var en: Dictionary = e as Dictionary
		if (en.get("cle", "") as String) == cle:
			var stocke: String = en.get("texte", "") as String
			var clair: String = desechappe_texte(stocke, en.get("theme", "") as String)
			return {"ok": true, "resultat": {"cle": cle, "texte": clair}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "cle inconnue : " + cle}

func echappe_texte(texte: String, format: String) -> String:
	var sorti: String = ""
	var i: int = 0
	while i < texte.length():
		var c: String = texte[i]
		var echap: bool = false
		if format == "regex" and (c == "." or c == "*" or c == "+" or c == "?" or c == "(" or c == ")" or c == "[" or c == "]" or c == "\\"):
			echap = true
		if format == "glob" and (c == "*" or c == "?" or c == "["):
			echap = true
		if format == "shell" and (c == " " or c == "'" or c == '"' or c == "$"):
			echap = true
		if format == "json" and (c == '"' or c == "\\"):
			echap = true
		if echap:
			sorti += "\\"
		sorti += c
		i += 1
	if format == "shell":
		sorti = "'" + sorti + "'"
	return sorti

func desechappe_texte(stocke: String, format: String) -> String:
	var s: String = stocke
	if format == "shell" and s.length() >= 2 and s.substr(0, 1) == "'" and s.substr(s.length() - 1, 1) == "'":
		s = s.substr(1, s.length() - 2)
	var sorti: String = ""
	var i: int = 0
	while i < s.length():
		var c: String = s[i]
		if c == "\\" and i + 1 < s.length():
			i += 1
			sorti += s[i]
		else:
			sorti += c
		i += 1
	return sorti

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
	return echappe({"cle": "essai", "texte": "exemplaire", "format": "shell"})

func _lance_vides() -> Dictionary:
	return echappe({})

func _plafond() -> bool:
	var k: EscapeKit = EscapeKit.new()
	var long_t: String = ""
	var i: int = 0
	while i <= PLAFOND_CHAMP:
		long_t += "x"
		i += 1
	var v: Dictionary = k.echappe({"cle": "long", "texte": long_t, "format": "shell"})
	return not bool(v.get("ok", true))

func _retour_ok() -> bool:
	var lance: bool = bool(_lance_ok().get("ok", false))
	var v2: Dictionary = desechappe({"cle": "essai"})
	if not bool(v2.get("ok", false)):
		return false
	var sel: Dictionary = v2.get("resultat", {}) as Dictionary
	return lance and (sel.get("texte", "") as String) == "exemplaire"

func _horodatage_ok() -> bool:
	var marque: Dictionary = echappe({"cle": "marine", "texte": "exemplaire", "format": "json", "horodatage": 7})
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
	var methodes: Array = ["echappe(args: Dictionary) -> Dictionary", "desechappe(args: Dictionary) -> Dictionary", "lister() -> Dictionary", "compte() -> Dictionary", "charge() -> Dictionary", "sauve() -> Dictionary", "sante() -> Dictionary", "audit() -> Dictionary", "explique() -> Array", "aide() -> Array", "changelog() -> Array", "meta() -> Dictionary", "self_test() -> Dictionary"]
	return methodes

func changelog() -> Array:
	var journal: Array = ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures completes.", "v1.5 : methodes sante(), audit() et explique() ajoutees."]
	return journal

func explique() -> Array:
	var lignes: Array = []
	lignes.append("kit escapekit (classe EscapeKit, version " + VERSION + ") : echappements.")
	lignes.append("echappement et desechappement declares par format (JSON, regex, glob, shell)")
	lignes.append("echappe via escape_encode : effectue l action principale du kit sur ses arguments")
	lignes.append("traite la demande declaree puis restitue le resultat du kit")
	lignes.append("commande /escape ; fichiers : addons/mandelkrafter/ai/tools/escape.gd et tests/escapekit_test.gd")
	return lignes

func meta() -> Dictionary:
	return {"kit": KIT, "version": VERSION, "classe": CLASSE, "fichiers": ["addons/mandelkrafter/ai/tools/escape.gd", "tests/escapekit_test.gd"], "methodes": aide(), "changelog": changelog()}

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
