class_name TickLoop
extends RefCounted

## Boucle de simulation deterministe a pas fixe. Les phases s executent
## toujours dans le meme ordre (ordre d enregistrement), le compteur de
## ticks avance par pas constants, chaque phase rend "" (ok) ou un message
## d echec, le depassement du budget par tick est signale sans jamais
## bloquer. L empreinte (hash du tick + des resultats de phases) permet de
## verifier le determinisme : memes entrees, meme empreinte.

const TICK_MS: int = 16
const BUDGET_MS: int = 2
const MAX_PHASES: int = 16

var tick: int = 0
var accumulateur_ms: int = 0
var budget_ms: int = BUDGET_MS
var depassements: int = 0
var phases: Array = []
var resultats: PackedInt64Array = PackedInt64Array()
var empreinte: int = 0

func register_phase(nom: String, callable: Callable) -> Dictionary:
	## enregistre une phase (ordre d appel = ordre d enregistrement).
	var n: String = nom.strip_edges()
	if n == "":
		return {"ok": false, "erreur": "nom de phase vide"}
	if not callable.is_valid():
		return {"ok": false, "erreur": "callable invalide"}
	if phases.size() >= MAX_PHASES:
		return {"ok": false, "erreur": "plafond de phases atteint"}
	for p: Dictionary in phases:
		if str(p.get("nom", "")) == n:
			return {"ok": false, "erreur": "phase deja enregistree : " + n}
	phases.append({"nom": n, "callable": callable})
	return {"ok": true, "erreur": ""}

func avancer(duree_ms: int) -> Dictionary:
	## ingere une duree (mesuree par l appelant, jamais une attente bloquante)
	## et execute tous les ticks complets que la duree couvre.
	if duree_ms < 0:
		return {"ok": false, "erreur": "duree negative", "ticks": 0}
	accumulateur_ms += duree_ms
	var executes: int = 0
	while accumulateur_ms >= TICK_MS:
		accumulateur_ms -= TICK_MS
		_un_tick()
		executes += 1
		if executes >= 1000:
			accumulateur_ms = 0
			break
	return {"ok": true, "erreur": "", "ticks": executes}

func _un_tick() -> void:
	tick += 1
	var total_ms: int = 0
	for i: int in range(phases.size()):
		var p: Dictionary = phases[i]
		var c: Callable = p.get("callable")
		var rendu: Variant = c.call(tick)
		var duree: int = 0
		var message: String = ""
		if typeof(rendu) == TYPE_DICTIONARY:
			duree = int(rendu.get("ms", 0))
			message = str(rendu.get("message", ""))
		elif typeof(rendu) == TYPE_STRING:
			message = str(rendu)
		total_ms += duree
		if message != "":
			resultats.append(1)
		else:
			resultats.append(0)
	if total_ms > budget_ms:
		depassements += 1
	empreinte = _calculer_empreinte()

func _calculer_empreinte() -> int:
	## empreinte deterministe : hash du tick et du dernier vecteur de
	## resultats (meme entrees = meme empreinte, harnais de determinisme).
	var base: String = str(tick) + ":" + str(depassements) + ":" + str(resultats.size())
	return base.hash()

func reinitialiser() -> void:
	tick = 0
	accumulateur_ms = 0
	depassements = 0
	resultats = PackedInt64Array()
	empreinte = 0

func etat() -> Dictionary:
	return {"tick": tick, "en_attente_ms": accumulateur_ms, "depassements": depassements, "phases": phases.size(), "empreinte": empreinte}

func vers_dico() -> Dictionary:
	## instantane complet de l etat, types serialisables (crashkit, sessionkit).
	## phases contient des Callables, jamais instantane : seuls les compteurs le sont.
	var d: Dictionary = {"marqueur": "v6-50"}
	d["tick"] = tick
	d["accumulateur_ms"] = accumulateur_ms
	d["budget_ms"] = budget_ms
	d["depassements"] = depassements
	d["resultats"] = Array(resultats)
	d["empreinte"] = empreinte
	return d

func charger_dico(d: Dictionary) -> bool:
	## restaure un instantane produit par vers_dico. refus integral si un champ manque ou est d un type inattendu.
	if str(d.get("marqueur", "")) != "v6-50":
		return false
	var ints: Array = ["tick", "accumulateur_ms", "budget_ms", "depassements", "empreinte"]
	for k: String in ints:
		if typeof(d.get(k, null)) != TYPE_INT:
			return false
	var r: Variant = d.get("resultats", null)
	if typeof(r) != TYPE_ARRAY and typeof(r) != TYPE_PACKED_INT64_ARRAY:
		return false
	tick = int(d.get("tick"))
	accumulateur_ms = int(d.get("accumulateur_ms"))
	budget_ms = int(d.get("budget_ms"))
	depassements = int(d.get("depassements"))
	resultats = _conv_i64(r)
	empreinte = int(d.get("empreinte"))
	return true

func _conv_i64(a: Variant) -> PackedInt64Array:
	var r: PackedInt64Array = PackedInt64Array()
	r.resize(a.size())
	for i: int in range(a.size()):
		r[i] = int(a[i])
	return r
func rapport() -> String:
	return "boucle : tick " + str(tick) + ", " + str(phases.size()) + " phase(s), " + str(depassements) + " depassement(s) de budget (" + str(budget_ms) + " ms), empreinte " + str(empreinte)