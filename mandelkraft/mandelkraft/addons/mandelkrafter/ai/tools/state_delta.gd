class_name StateDelta
extends RefCounted

## Compression d etat par delta. Un instantane est un dictionnaire a plat
## chaine -> flottant. delta(a, b) ne rend que les cles ajoutees,
## supprimees ou modifiees entre a et b ; appliquer(a, delta) reconstruit b.
## empreinte() rend une empreinte deterministe d un etat (ordre des cles
## trie). Aucun reseau, aucune allocation inutile.

const MAX_CLES: int = 8192

func instantane(etat: Dictionary) -> Dictionary:
	## normalise un etat : cles chaines, valeurs flottantes, plafond.
	var r: Dictionary = Dictionary()
	var cles: Array = etat.keys()
	cles.sort()
	var compte: int = 0
	for cle in cles:
		if compte >= MAX_CLES:
			break
		if typeof(cle) != TYPE_STRING:
			continue
		r[str(cle)] = float(etat[cle])
		compte += 1
	return r

func delta(a: Dictionary, b: Dictionary) -> Dictionary:
	## differences entre deux instantanes. rend un delta compact :
	## {posees: {cle: valeur}, retirees: [cle]}.
	var posees: Dictionary = Dictionary()
	var retirees: Array = Array()
	for cle in a.keys():
		if not b.has(cle):
			retirees.append(cle)
	for cle in b.keys():
		if not a.has(cle):
			posees[cle] = b[cle]
		elif absf(float(a[cle]) - float(b[cle])) > 0.0000001:
			posees[cle] = b[cle]
	return {"posees": posees, "retirees": retirees}

func appliquer(a: Dictionary, d: Dictionary) -> Dictionary:
	## applique un delta a un instantane (sans modifier a).
	var r: Dictionary = a.duplicate(true)
	var posees: Dictionary = d.get("posees", Dictionary())
	for cle in posees.keys():
		r[cle] = posees[cle]
	var retirees: Array = d.get("retirees", Array())
	for cle in retirees:
		r.erase(cle)
	return r

func empreinte(etat: Dictionary) -> String:
	## empreinte deterministe d un etat : cles et valeurs triees.
	var cles: Array = etat.keys()
	cles.sort()
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	for cle in cles:
		h.update(str(cle).to_utf8_buffer())
		h.update(str(float(etat[cle])).to_utf8_buffer())
	return h.finish().hex_encode()

func taille_delta(d: Dictionary) -> int:
	## nombre de changements transportes par un delta.
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	return posees.size() + retirees.size()

func appliquer_inverse(a: Dictionary, d: Dictionary) -> Dictionary:
	## defait un delta par rapport a son origine a : rend l etat d origine.
	## posees dont a ne dispose pas = effacees, retirees = restaurees depuis a.
	var r: Dictionary = appliquer(a, d)
	var posees: Dictionary = d.get("posees", Dictionary())
	for cle in posees.keys():
		if not a.has(cle):
			r.erase(cle)
	var retirees: Array = d.get("retirees", Array())
	for cle2 in retirees:
		if a.has(cle2):
			r[cle2] = a[cle2]
	return r
func rapport(a: Dictionary, b: Dictionary) -> String:
	var d: Dictionary = delta(a, b)
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	return "delta : " + str(posees.size()) + " posee(s), " + str(retirees.size()) + " retiree(s), total etats " + str(a.size()) + " -> " + str(b.size())