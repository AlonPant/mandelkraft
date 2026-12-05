class_name NotificationCenter
extends RefCounted
## NotificationCenter : centre de notifications de l IDE. notify(titre,
## detail, priorite, categorie) avec priorite info / avertissement /
## erreur, categorie [a-z0-9_] 32 caracteres, file plafonnee 128
## (pop_front), dedoublonnage de la notification non lue identique
## consecutive, identifiants auto-increments, marquage lu / non lu,
## filtres par categorie et priorite, recherche insensible a la casse,
## compteurs par priorite, horloge injectable. ascii pur, typage strict,
## testable headless.

const MAX_NOTIFS: int = 128
const DETAIL_MAX: int = 200
const NOM_MAX: int = 32
const PRIORITES: Array = ["info", "avertissement", "erreur"]

var horloge: Callable = Callable()

var _notifs: Array = []
var _suivant: int = 1

func _now() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

func _nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > NOM_MAX:
		return false
	for i: int in range(nom.length()):
		var c: int = nom.unicode_at(i)
		var est_chiffre: bool = c >= 48 and c <= 57
		var est_min: bool = c >= 97 and c <= 122
		var est_bas: bool = c == 95
		if not (est_chiffre or est_min or est_bas):
			return false
	return true

func notify(titre: String, detail: String, priorite: String = "info", categorie: String = "general") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "id": 0, "doublon": false}
	if titre.strip_edges() == "":
		out["error"] = "titre obligatoire"
		return out
	if not PRIORITES.has(priorite):
		out["error"] = "priorite invalide (info, avertissement, erreur) : " + priorite
		return out
	if not _nom_valide(categorie):
		out["error"] = "categorie invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
		return out
	var d: String = detail.substr(0, DETAIL_MAX)
	if not _notifs.is_empty():
		var derniere: Dictionary = _notifs[_notifs.size() - 1] as Dictionary
		if not bool(derniere.get("lue", true)) and str(derniere.get("titre", "")) == titre.strip_edges() and str(derniere.get("detail", "")) == d and str(derniere.get("categorie", "")) == categorie:
			derniere["horodatage"] = _now()
			derniere["priorite"] = priorite
			out["ok"] = true
			out["id"] = int(derniere.get("id", 0))
			out["doublon"] = true
			return out
	if _notifs.size() >= MAX_NOTIFS:
		_notifs.pop_at(0)
	var n: Dictionary = {
		"id": _suivant,
		"titre": titre.strip_edges(),
		"detail": d,
		"priorite": priorite,
		"categorie": categorie,
		"lue": false,
		"horodatage": _now()
	}
	_suivant += 1
	_notifs.append(n)
	out["ok"] = true
	out["id"] = int(n["id"])
	return out

func non_lues() -> int:
	var n: int = 0
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if not bool(d.get("lue", true)):
			n += 1
	return n

func mark_read(id: int) -> bool:
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if int(d.get("id", 0)) == id:
			d["lue"] = true
			return true
	return false

func mark_all_read() -> int:
	var n: int = 0
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		if not bool(d.get("lue", true)):
			d["lue"] = true
			n += 1
	return n

func remove(id: int) -> bool:
	for i: int in range(_notifs.size()):
		var d: Dictionary = _notifs[i] as Dictionary
		if int(d.get("id", 0)) == id:
			_notifs.remove_at(i)
			return true
	return false

func list(categorie: String = "", priorite: String = "", lues_seules: bool = false) -> Array:
	## notifications du plus recent au plus ancien, filtres optionnels.
	var out: Array = []
	var i: int = _notifs.size()
	while i > 0:
		i -= 1
		var d: Dictionary = (_notifs[i] as Dictionary).duplicate()
		if categorie != "" and str(d.get("categorie", "")) != categorie:
			continue
		if priorite != "" and str(d.get("priorite", "")) != priorite:
			continue
		if lues_seules and not bool(d.get("lue", false)):
			continue
		out.append(d)
	return out

func search(mot: String) -> Array:
	var m: String = mot.strip_edges().to_lower()
	var out: Array = []
	if m == "":
		return out
	var i: int = _notifs.size()
	while i > 0:
		i -= 1
		var d: Dictionary = (_notifs[i] as Dictionary).duplicate()
		var texte: String = (str(d.get("titre", "")) + " " + str(d.get("detail", ""))).to_lower()
		if texte.contains(m):
			out.append(d)
	return out

func categories() -> Array:
	var vu: Dictionary = {}
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		vu[str(d.get("categorie", ""))] = true
	var out: Array = vu.keys()
	out.sort()
	return out

func compteurs() -> Dictionary:
	var out: Dictionary = {"info": 0, "avertissement": 0, "erreur": 0}
	for x in _notifs:
		var d: Dictionary = x as Dictionary
		var p: String = str(d.get("priorite", "info"))
		if out.has(p):
			out[p] = int(out[p]) + 1
	return out

func clear() -> void:
	_notifs = []

func count() -> int:
	return _notifs.size()

func report() -> String:
	var c: Dictionary = compteurs()
	return "notifications : " + str(_notifs.size()) + " (" + str(non_lues()) + " non lue(s)) ; info " + str(int(c.get("info", 0))) + ", avertissement " + str(int(c.get("avertissement", 0))) + ", erreur " + str(int(c.get("erreur", 0))) + " ; categories : " + ", ".join(categories())
