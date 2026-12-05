class_name RollbackStore
extends RefCounted
## RollbackStore : garde-fou d ecriture de l agent. snapshot(chemin,
## contenu) memorise l etat d un fichier AVANT modification (plafond
## 8 instantanes par fichier, 64 fichiers, empreinte sha256, horloge
## injectable). note_failure(chemin, empreinte) transmet l echec au pont
## ProofLoop (injectable) ; rollback_needed(chemin, empreinte) renvoie
## vrai quand la boucle de preuve signale 3 essais identiques en echec
## ET qu un instantane existe : restaurer au lieu de re-essayer.
## restore(chemin) renvoie le contenu de l instantane le plus recent
## SANS ecrire (l appelant ecrit) et le consomme. ascii pur,
## typage strict, testable headless.

const MAX_PAR_FICHIER: int = 8
const MAX_FICHIERS: int = 64

var proof: RefCounted = null
var horloge: Callable = Callable()

var _piles: Dictionary = {}

func _now() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

func _empreinte(texte: String) -> String:
	var h: HashingContext = HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(texte.to_utf8_buffer())
	return h.finish().hex_encode()

func snapshot(chemin: String, contenu: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if chemin.strip_edges() == "":
		out["error"] = "chemin obligatoire"
		return out
	if not _piles.has(chemin) and _piles.size() >= MAX_FICHIERS:
		out["error"] = "plafond de fichiers suivis atteint (" + str(MAX_FICHIERS) + ")"
		return out
	if not _piles.has(chemin):
		_piles[chemin] = []
	var pile: Array = _piles[chemin] as Array
	if pile.size() >= MAX_PAR_FICHIER:
		pile.pop_at(0)
	pile.append({"contenu": contenu, "horodatage": _now(), "empreinte": _empreinte(contenu)})
	out["ok"] = true
	out["profondeur"] = pile.size()
	return out

func note_failure(chemin: String, empreinte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "rollback_conseille": false}
	if chemin.strip_edges() == "" or empreinte.strip_edges() == "":
		out["error"] = "chemin et empreinte obligatoires"
		return out
	out["ok"] = true
	if proof == null:
		return out
	if proof.has_method("record_attempt"):
		proof.call("record_attempt", empreinte, "echec")
	if proof.has_method("should_try_alternative") and bool(proof.call("should_try_alternative", empreinte)):
		out["rollback_conseille"] = true
	return out

func rollback_needed(chemin: String, empreinte: String) -> bool:
	if proof == null:
		return false
	if not proof.has_method("should_try_alternative"):
		return false
	if not bool(proof.call("should_try_alternative", empreinte)):
		return false
	if not _piles.has(chemin):
		return false
	var pile: Array = _piles[chemin] as Array
	return not pile.is_empty()

func restore(chemin: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "contenu": "", "horodatage": 0}
	if not _piles.has(chemin):
		out["error"] = "aucun instantane pour ce chemin : " + chemin
		return out
	var pile: Array = _piles[chemin] as Array
	if pile.is_empty():
		out["error"] = "pile vide pour ce chemin : " + chemin
		return out
	var dernier: Dictionary = pile.pop_back() as Dictionary
	out["ok"] = true
	out["contenu"] = str(dernier.get("contenu", ""))
	out["horodatage"] = int(dernier.get("horodatage", 0))
	out["empreinte"] = str(dernier.get("empreinte", ""))
	if pile.is_empty():
		_piles.erase(chemin)
	return out

func snapshots(chemin: String) -> Array:
	if not _piles.has(chemin):
		return []
	var out: Array = []
	var pile: Array = _piles[chemin] as Array
	for s in pile:
		var sd: Dictionary = s as Dictionary
		out.append({"horodatage": int(sd.get("horodatage", 0)), "empreinte": str(sd.get("empreinte", ""))})
	return out

func fichiers() -> Array:
	var out: Array = _piles.keys()
	out.sort()
	return out

func count() -> int:
	var n: int = 0
	for k in _piles:
		var pile: Array = _piles[k] as Array
		n += pile.size()
	return n

func clear(chemin: String) -> bool:
	if not _piles.has(chemin):
		return false
	_piles.erase(chemin)
	return true

func clear_all() -> void:
	_piles = {}

func report() -> String:
	if _piles.is_empty():
		return "rollback : aucun instantane."
	var lignes: Array = []
	var ks: Array = _piles.keys()
	ks.sort()
	for k in ks:
		var pile: Array = _piles[k] as Array
		lignes.append(str(k) + " (" + str(pile.size()) + " instantane(s))")
	var pont: String = "inactif"
	if proof != null:
		pont = "actif"
	return "rollback (" + str(count()) + " instantanes, pont proofloop " + pont + ") : " + ", ".join(lignes)
