class_name MessageRing
extends RefCounted

## File circulaire d evenements sans allocation. Les emplacements sont
## pre-alloues une seule fois (canal entier + charge utile chaine). La
## publication ecrase le plus ancien quand la file sature. La consommation
## est FIFO. Mono-fil par conception : AUCUN Mutex, AUCUN thread. Complement
## d AgentEventBus pour les flux a tres haute frequence du fil principal.

const CAPACITE: int = 256

var canal: PackedInt64Array = PackedInt64Array()
var charge: PackedStringArray = PackedStringArray()
var tete: int = 0
var queue: int = 0
var taille: int = 0
var ecrasements: int = 0

func _init(capacite: int = CAPACITE) -> void:
	var nc: int = clampi(capacite, 4, 65536)
	canal.resize(nc)
	charge.resize(nc)

func publier(c: int, payload: String) -> bool:
	## publie un evenement. ecrase le plus ancien si la file sature.
	if c < 0:
		return false
	if taille == canal.size():
		queue = (queue + 1) % canal.size()
		taille -= 1
		ecrasements += 1
	canal[tete] = c
	charge[tete] = payload
	tete = (tete + 1) % canal.size()
	taille += 1
	return true

func consommer() -> Dictionary:
	## consomme l evenement le plus ancien. file vide = refus explicite.
	if taille == 0:
		return {"ok": false, "erreur": "file vide"}
	var c: int = int(canal[queue])
	var p: String = charge[queue]
	queue = (queue + 1) % canal.size()
	taille -= 1
	return {"ok": true, "erreur": "", "canal": c, "charge": p}

func vider() -> void:
	tete = 0
	queue = 0
	taille = 0

func nb_ecrasements() -> int:
	return ecrasements

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["canal"] = Array(canal)
	d["charge"] = Array(charge)
	d["tete"] = tete
	d["queue"] = queue
	d["taille"] = taille
	d["ecrasements"] = ecrasements
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var c: Variant = d.get("canal", null)
	if typeof(c) != TYPE_ARRAY and typeof(c) != TYPE_PACKED_INT64_ARRAY:
		return false
	var ch: Variant = d.get("charge", null)
	if typeof(ch) != TYPE_ARRAY and typeof(ch) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["tete", "queue", "taille", "ecrasements"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	canal = _conv_i64(c)
	charge = _conv_str(ch)
	tete = int(d.get("tete"))
	queue = int(d.get("queue"))
	taille = int(d.get("taille"))
	ecrasements = int(d.get("ecrasements"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = str(a[i])
	return r
func rapport() -> String:
	return "file circulaire : " + str(taille) + " / " + str(canal.size()) + " evenement(s), " + str(ecrasements) + " ecrasement(s)"