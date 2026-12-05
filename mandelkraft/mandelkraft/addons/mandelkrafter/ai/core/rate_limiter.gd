class_name RateLimiter
extends RefCounted
## RateLimiter : quotas par categorie a fenetre glissante. configure() fixe
## les plafonds minute et heure d une categorie ; allow() consomme un ticket
## et refuse au-dela (fenetre glissante 60 s / 3600 s) ; usage() compte sans
## consommer ; reset, reset_all, categories triees, report. une categorie
## non configuree est REFUSEE (cloisonnement strict). horloge injectable
## (msec) pour tests deterministes. aucun reseau, aucun arbre de scene.
## ascii pur, typage strict.

const MAX_CATEGORIES: int = 32
const MAX_EVENEMENTS: int = 512

var _horloge: Callable = Callable()
var _limites: Dictionary = {}
var _history: Dictionary = {}

func set_horloge(h: Callable) -> void:
	_horloge = h

func _msec() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return Time.get_ticks_msec()

func configure(categorie: String, max_minute: int, max_heure: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var nom: String = categorie.strip_edges()
	if nom == "" or nom.length() > 32:
		out["error"] = "categorie invalide (1 a 32 caracteres)"
		return out
	if not _limites.has(nom) and _limites.size() >= MAX_CATEGORIES:
		out["error"] = "plafond de categories atteint (" + str(MAX_CATEGORIES) + ")"
		return out
	_limites[nom] = {"minute": clampi(max_minute, 1, 10000), "heure": clampi(max_heure, 1, 100000)}
	if not _history.has(nom):
		_history[nom] = []
	out["ok"] = true
	return out

func allow(categorie: String) -> Dictionary:
	var minute: int = 0
	var out: Dictionary = {"ok": false, "error": "", "minute": 0, "heure": 0}
	if not _limites.has(categorie):
		out["error"] = "categorie non configuree : " + categorie
		return out
	var maintenant: int = _msec()
	var h: Array = (_history[categorie] as Array).duplicate()
	var gardes: Array = []
	var seuil_h: int = maintenant - 3600000
	for e in h:
		if int(e) >= seuil_h:
			gardes.append(int(e))
	_history[categorie] = gardes
	var seuil_m: int = maintenant - 60000
	for e in gardes:
		if int(e) >= seuil_m:
			minute += 1
	var heure: int = gardes.size()
	var lim: Dictionary = _limites[categorie] as Dictionary
	out["minute"] = minute
	out["heure"] = heure
	if minute >= int(lim.get("minute", 1)):
		out["error"] = "quota minute atteint pour " + categorie
		return out
	if heure >= int(lim.get("heure", 1)):
		out["error"] = "quota heure atteint pour " + categorie
		return out
	gardes.append(maintenant)
	_history[categorie] = gardes
	out["ok"] = true
	out["minute"] = minute + 1
	out["heure"] = heure + 1
	return out

func usage(categorie: String) -> Dictionary:
	var minute: int = 0
	var heure: int = 0
	var out: Dictionary = {"ok": false, "error": "", "minute": 0, "heure": 0, "max_minute": 0, "max_heure": 0}
	if not _limites.has(categorie):
		out["error"] = "categorie non configuree : " + categorie
		return out
	var maintenant: int = _msec()
	var seuil_m: int = maintenant - 60000
	var seuil_h: int = maintenant - 3600000
	for e in (_history[categorie] as Array):
		if int(e) >= seuil_h:
			heure += 1
			if int(e) >= seuil_m:
				minute += 1
	var lim: Dictionary = _limites[categorie] as Dictionary
	out["ok"] = true
	out["minute"] = minute
	out["heure"] = heure
	out["max_minute"] = int(lim.get("minute", 0))
	out["max_heure"] = int(lim.get("heure", 0))
	return out

func reset(categorie: String) -> void:
	if _history.has(categorie):
		_history[categorie] = []

func reset_all() -> void:
	for k in _history:
		_history[k] = []

func categories() -> Array:
	var out: Array = _limites.keys()
	out.sort()
	return out

func report() -> String:
	if _limites.is_empty():
		return "quotas : aucune categorie configuree."
	var lignes: Array = []
	for c in categories():
		var u: Dictionary = usage(str(c))
		lignes.append(str(c) + " : " + str(int(u.get("minute", 0))) + "/" + str(int(u.get("max_minute", 0))) + " par minute, " + str(int(u.get("heure", 0))) + "/" + str(int(u.get("max_heure", 0))) + " par heure")
	return "quotas : " + " ; ".join(lignes)
