class_name WorkStealer
extends RefCounted

## Ordonnanceur a vol de travail, DETERMINISTE et sans thread. Les taches
## vivent dans des tableaux compacts pre-alloues ; chaque travailleur
## virtuel possede une file bornee. vol() transfere une tache du travailleur
## le plus charge vers le plus vide (egalite : plus petit index gagne).
## Le pool de threads reel (AgentThreadPool, HeavyRunner) reste le moteur
## d execution : ce module planifie et equilibre AVANT delegation.

const MAX_TRAVAILLEURS: int = 16
const MAX_TACHES: int = 512

var nb: int = 4
var etiquettes: PackedStringArray = PackedStringArray()
var vivant: PackedInt64Array = PackedInt64Array()
var files: Array = Array()
var consommes: PackedInt64Array = PackedInt64Array()

func _init(n: int = 4) -> void:
	nb = clampi(n, 1, MAX_TRAVAILLEURS)
	etiquettes.resize(MAX_TACHES)
	vivant.resize(MAX_TACHES)
	consommes.resize(nb)
	for i: int in range(nb):
		files.append(Array())

func soumettre(travailleur: int, label: String) -> Dictionary:
	## depose une tache dans la file d un travailleur.
	var e: String = label.strip_edges()
	if travailleur < 0 or travailleur >= nb:
		return {"ok": false, "erreur": "travailleur inconnu : " + str(travailleur)}
	if e == "":
		return {"ok": false, "erreur": "etiquette vide"}
	if files[travailleur].size() >= 64:
		return {"ok": false, "erreur": "file du travailleur saturee"}
	var slot: int = -1
	for i: int in range(vivant.size()):
		if vivant[i] == 0:
			slot = i
			break
	if slot < 0:
		return {"ok": false, "erreur": "capacite saturee"}
	etiquettes[slot] = e
	vivant[slot] = 1
	files[travailleur].append(slot)
	return {"ok": true, "erreur": "", "id": slot}

func consommer(travailleur: int) -> Dictionary:
	## rend la prochaine tache du travailleur (FIFO) et la libere.
	if travailleur < 0 or travailleur >= nb:
		return {"ok": false, "erreur": "travailleur inconnu"}
	if files[travailleur].is_empty():
		return {"ok": false, "erreur": "file vide"}
	var slot: int = int(files[travailleur].pop_at(0))
	vivant[slot] = 0
	consommes[travailleur] += 1
	var libere: int = slot
	return {"ok": true, "erreur": "", "id": libere, "label": etiquettes[slot]}

func voler() -> Dictionary:
	## transfere une tache du travailleur le plus charge vers le plus vide.
	## rend le deplacement effectue, ou un refus explicite.
	var plein: int = -1
	var vide: int = -1
	var t_plein: int = -1
	var t_vide: int = MAX_TACHES + 1
	for i: int in range(nb):
		var t: int = files[i].size()
		if t > t_plein:
			t_plein = t
			plein = i
		if t < t_vide:
			t_vide = t
			vide = i
	if plein < 0 or vide < 0 or plein == vide:
		return {"ok": false, "erreur": "aucun vol possible"}
	if t_plein <= t_vide + 1:
		return {"ok": false, "erreur": "charges deja equilibrees"}
	var slot: int = int(files[plein].pop_back())
	files[vide].append(slot)
	return {"ok": true, "erreur": "", "de": plein, "vers": vide, "id": slot}

func charges() -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	for i: int in range(nb):
		r.append(files[i].size())
	return r

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## files est un tableau de files : chaque file devient un tableau de chaines.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["nb"] = nb
	d["etiquettes"] = Array(etiquettes)
	d["vivant"] = Array(vivant)
	var fl: Array = Array()
	for i: int in range(files.size()):
		fl.append(Array(files[i]))
	d["files"] = fl
	d["consommes"] = Array(consommes)
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	if typeof(d.get("nb", null)) != TYPE_INT:
		return false
	var et: Variant = d.get("etiquettes", null)
	if typeof(et) != TYPE_ARRAY and typeof(et) != TYPE_PACKED_STRING_ARRAY:
		return false
	var vv: Variant = d.get("vivant", null)
	if typeof(vv) != TYPE_ARRAY and typeof(vv) != TYPE_PACKED_INT64_ARRAY:
		return false
	var fl: Variant = d.get("files", null)
	if typeof(fl) != TYPE_ARRAY:
		return false
	var cs: Variant = d.get("consommes", null)
	if typeof(cs) != TYPE_ARRAY and typeof(cs) != TYPE_PACKED_INT64_ARRAY:
		return false
	nb = int(d.get("nb"))
	etiquettes = _conv_str(et)
	vivant = _conv_i64(vv)
	var fnew: Array = Array()
	for i2: int in range(fl.size()):
		if typeof(fl[i2]) != TYPE_ARRAY and typeof(fl[i2]) != TYPE_PACKED_STRING_ARRAY:
			return false
		var ps: PackedStringArray = _conv_str(fl[i2])
		var fa: Array = Array()
		for j: int in range(ps.size()):
			fa.append(ps[j])
		fnew.append(fa)
	files = fnew
	consommes = _conv_i64(cs)
	return true

func _conv_str(a: Variant) -> PackedStringArray:
	var r: PackedStringArray = PackedStringArray()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = str(a[i])
	return r

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	var s: String = "vol de travail : " + str(nb) + " travailleur(s), charges "
	for i: int in range(nb):
		s += str(files[i].size())
		if i < nb - 1:
			s += "/"
	return s