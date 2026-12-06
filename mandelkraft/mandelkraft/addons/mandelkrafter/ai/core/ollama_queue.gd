class_name OllamaQueue
extends RefCounted

## File de requetes du modele local a capacite fixe. Les slots (prompt,
## modele, etat, priorite) sont pre-alloues une seule fois : pousser ecrit
## dans un slot libre, suivant consomme la plus ancienne requete de la
## priorite la plus haute et la passe en cours, terminer/echec liberent le
## slot. Producteur unique / consommateur unique, aucun verrou : la classe
## est appelee sur le fil principal, aucun acces concurrent.

const CAPACITE: int = 64
const ETAT_LIBRE: int = 0
const ETAT_FILE: int = 1
const ETAT_COURS: int = 2

var prompts: PackedStringArray = PackedStringArray()
var modeles: PackedStringArray = PackedStringArray()
var etats: PackedInt64Array = PackedInt64Array()
var priorites: PackedInt64Array = PackedInt64Array()
var traites: int = 0
var echecs: int = 0

func _init(capacite: int = CAPACITE) -> void:
	var n: int = capacite
	if n < 4:
		n = 4
	if n > 1024:
		n = 1024
	prompts.resize(n)
	modeles.resize(n)
	etats.resize(n)
	priorites.resize(n)
	for i: int in range(n):
		etats[i] = ETAT_LIBRE
		priorites[i] = 1

func pousser(prompt: String, modele: String, priorite: int) -> Dictionary:
	## inscrit une requete dans le premier slot libre. priorite 0 = haute,
	## 1 = normale, 2 = basse. refus si la file est saturee.
	var p: String = prompt.strip_edges()
	if p == "":
		return {"ok": false, "erreur": "prompt vide", "id": -1}
	var pr: int = clampi(priorite, 0, 2)
	var n: int = etats.size()
	for i: int in range(n):
		if etats[i] == ETAT_LIBRE:
			prompts[i] = p
			modeles[i] = modele.strip_edges()
			etats[i] = ETAT_FILE
			priorites[i] = pr
			return {"ok": true, "erreur": "", "id": i}
	return {"ok": false, "erreur": "file saturee", "id": -1}

func suivant() -> Dictionary:
	## consomme la plus ancienne requete de la plus haute priorite et la
	## passe en cours. {ok, id, prompt, modele} ou {ok: false}.
	var meilleur: int = -1
	var n: int = etats.size()
	for i: int in range(n):
		if etats[i] != ETAT_FILE:
			continue
		if meilleur < 0:
			meilleur = i
			continue
		if priorites[i] < priorites[meilleur]:
			meilleur = i
	if meilleur < 0:
		return {"ok": false, "erreur": "file vide", "id": -1, "prompt": "", "modele": ""}
	etats[meilleur] = ETAT_COURS
	return {"ok": true, "erreur": "", "id": meilleur, "prompt": prompts[meilleur], "modele": modeles[meilleur]}

func terminer(id: int) -> bool:
	## libere le slot apres succes.
	if id < 0 or id >= etats.size():
		return false
	if etats[id] != ETAT_COURS:
		return false
	etats[id] = ETAT_LIBRE
	prompts[id] = ""
	traites += 1
	return true

func echec(id: int) -> bool:
	## libere le slot apres echec (compteur d echecs).
	if id < 0 or id >= etats.size():
		return false
	if etats[id] != ETAT_COURS:
		return false
	etats[id] = ETAT_LIBRE
	prompts[id] = ""
	echecs += 1
	return true

func en_file() -> int:
	var n: int = 0
	for i: int in range(etats.size()):
		if etats[i] == ETAT_FILE:
			n += 1
	return n

func en_cours() -> int:
	var n: int = 0
	for i: int in range(etats.size()):
		if etats[i] == ETAT_COURS:
			n += 1
	return n

func vider() -> void:
	for i: int in range(etats.size()):
		etats[i] = ETAT_LIBRE
		prompts[i] = ""
	traites = 0
	echecs = 0

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	var d: Dictionary = {"marqueur": "v6-50"}
	d["prompts"] = Array(prompts)
	d["modeles"] = Array(modeles)
	d["etats"] = Array(etats)
	d["priorites"] = Array(priorites)
	d["traites"] = traites
	d["echecs"] = echecs
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var p: Variant = d.get("prompts", null)
	var m: Variant = d.get("modeles", null)
	if typeof(p) != TYPE_ARRAY and typeof(p) != TYPE_PACKED_STRING_ARRAY:
		return false
	if typeof(m) != TYPE_ARRAY and typeof(m) != TYPE_PACKED_STRING_ARRAY:
		return false
	var ints: Array = ["etats", "priorites"]
	for k: String in ints:
		var v: Variant = d.get(k, null)
		if typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_PACKED_INT64_ARRAY:
			return false
	if typeof(d.get("traites", null)) != TYPE_INT:
		return false
	if typeof(d.get("echecs", null)) != TYPE_INT:
		return false
	prompts = _conv_str(p)
	modeles = _conv_str(m)
	etats = _conv_i64(d.get("etats"))
	priorites = _conv_i64(d.get("priorites"))
	traites = int(d.get("traites"))
	echecs = int(d.get("echecs"))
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
	return "file locale : " + str(en_file()) + " en attente, " + str(en_cours()) + " en cours, " + str(traites) + " traite(s), " + str(echecs) + " echec(s)"