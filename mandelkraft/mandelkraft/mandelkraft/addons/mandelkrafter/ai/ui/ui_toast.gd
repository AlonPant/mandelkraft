class_name UiToast
extends RefCounted
## UiToast : messages transitoires de l interface. push(texte,
## duree_s, maintenant_s) ajoute un message horodate par son instant
## d expiration ; actifs(now) renvoie les messages non expires
## (texte, reste_s) et purge les autres ; au-dela de PLAFOND, le
## plus ancien est evince. durees bornees (DUREE_MIN, DUREE_MAX).
## horodatage passe en parametre : testable headless. ascii pur,
## typage strict, tabs, aucun reseau.

const PLAFOND: int = 5
const DUREE_MIN: float = 1.0
const DUREE_MAX: float = 30.0

var _messages: Array = []

func push(texte: String, duree_s: float, maintenant_s: float) -> void:
	if texte.strip_edges() == "":
		return
	var d: float = clampf(duree_s, DUREE_MIN, DUREE_MAX)
	(_messages as Array).append({"texte": texte, "expire": maintenant_s + d})
	while (_messages as Array).size() > PLAFOND:
		(_messages as Array).pop_at(0)

func actifs(maintenant_s: float) -> Array:
	var out: Array = []
	var vivants: Array = []
	for m in (_messages as Array):
		var md: Dictionary = m
		var expire: float = float(md.get("expire", 0.0))
		if expire > maintenant_s:
			(vivants as Array).append(md)
			(out as Array).append({"texte": str(md.get("texte", "")), "reste_s": expire - maintenant_s})
	_messages = vivants
	return out

func vide() -> bool:
	return (_messages as Array).is_empty()
