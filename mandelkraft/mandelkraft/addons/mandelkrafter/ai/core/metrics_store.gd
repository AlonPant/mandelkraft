class_name MetricsStore
extends RefCounted
## MetricsStore : compteurs d activite par evenement + historique horodate.
## record(evenement, quantite 1-1000), counter(evenement), events triee,
## top(n) par compte decroissant, recent(n) historique plafonne 256, reset,
## report. persistance automatique user://ia/metrics.json atomique (tmp puis
## rename), fichier corrompu = store vide. evenement [a-z0-9_] 32 caracteres,
## plafond 64 evenements. horloge injectable. distinct de telemkit
## (telemetrie systeme). aucun reseau, aucun arbre de scene : testable
## headless. ascii pur, typage strict.

const MAX_EVENEMENTS: int = 64
const MAX_HISTORIQUE: int = 256
const CHEMIN: String = "user://ia/metrics.json"

var _horloge: Callable = Callable()
var _compteurs: Dictionary = {}
var _historique: Array = []

func set_horloge(h: Callable) -> void:
	_horloge = h

func _t() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func record(evenement: String, quantite: int = 1) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var nom: String = evenement.strip_edges()
	if nom == "" or nom.length() > 32:
		out["error"] = "evenement invalide (1 a 32 caracteres)"
		return out
	for j: int in range(nom.length()):
		var c: int = nom.unicode_at(j)
		if not ((c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c == 95):
			out["error"] = "evenement limite a [a-z0-9_]"
			return out
	if not _compteurs.has(nom) and _compteurs.size() >= MAX_EVENEMENTS:
		out["error"] = "plafond d evenements atteint (" + str(MAX_EVENEMENTS) + ")"
		return out
	var q: int = clampi(quantite, 1, 1000)
	_compteurs[nom] = int(_compteurs.get(nom, 0)) + q
	_historique.append({"evenement": nom, "quantite": q, "quand": _t()})
	if _historique.size() > MAX_HISTORIQUE:
		_historique.pop_at(0)
	_save()
	out["ok"] = true
	return out

func counter(evenement: String) -> int:
	return int(_compteurs.get(evenement, 0))

func events() -> Array:
	var out: Array = _compteurs.keys()
	out.sort()
	return out

func top(n: int) -> Array:
	var out: Array = []
	for k in _compteurs:
		out.append({"evenement": str(k), "compte": int(_compteurs[k])})
	out.sort_custom(Callable(self, "_tri_compte"))
	if n >= 0 and n < out.size():
		out = out.slice(0, n)
	return out

func _tri_compte(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("compte", 0)) > int(b.get("compte", 0))

func recent(n: int) -> Array:
	var out: Array = _historique.duplicate(true)
	out.reverse()
	if n >= 0 and n < out.size():
		out = out.slice(0, n)
	return out

func reset() -> void:
	_compteurs = {}
	_historique = []
	_save()

func _save() -> void:
	DirAccess.make_dir_recursive_absolute("user://ia")
	var tmp: String = CHEMIN + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"compteurs": _compteurs, "historique": _historique}))
	f.close()
	DirAccess.remove_absolute(CHEMIN)
	DirAccess.rename_absolute(tmp, CHEMIN)

func reload() -> void:
	_compteurs = {}
	_historique = []
	if not FileAccess.file_exists(CHEMIN):
		return
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		_compteurs = (donnees as Dictionary).get("compteurs", {}) as Dictionary
		_historique = (donnees as Dictionary).get("historique", []) as Array

func report() -> String:
	var lignes: Array = []
	for e in top(10):
		var ed: Dictionary = e as Dictionary
		lignes.append(str(ed.get("evenement", "")) + " : " + str(int(ed.get("compte", 0))))
	if lignes.is_empty():
		return "metriques : aucun evenement."
	return "metriques : " + " ; ".join(lignes)
