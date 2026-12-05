class_name TelemTelemetry
extends RefCounted

## telemetrie de l IDE : tampons circulaires pre-alloues par metrique
## (fenetre 256 echantillons, ecriture O(1), aucune allocation par
## enregistrement), compteurs entiers, moyennes par fenetre glissante,
## instantane et vidage JSON atomique. instance partagee par static
## shared() : l interface et les TOOLs voient les MEMES compteurs.
## PIEGE EVITE : les PackedFloat64Array passent par valeur en Godot 4,
## chaque tampon modifie est reecrit dans le dictionnaire.
## typage strict, ascii.

const MAX_METRIQUES: int = 16
const MAX_COMPTEURS: int = 16
const FENETRE: int = 256
const TMP_SUFFIX: String = ".tmp"

static var _shared_inst: TelemTelemetry = null

static func shared() -> TelemTelemetry:
	## instance unique partagee (motif heavy_runner) : metriques standard
	## fps et ram_mo declarees a la creation.
	if _shared_inst == null:
		_shared_inst = TelemTelemetry.new()
		_shared_inst.declare("fps")
		_shared_inst.declare("ram_mo")
	return _shared_inst

var _buffers: Dictionary = {}
var _cursors: Dictionary = {}
var _counts: Dictionary = {}
var _counters: Dictionary = {}

func declare(nom: String) -> bool:
	## declare une metrique (tampon circulaire pre-alloue, rempli de zeros).
	var n: String = nom.strip_edges()
	if n == "":
		return false
	if _buffers.has(n):
		return true
	if _buffers.size() >= MAX_METRIQUES:
		return false
	var buf: PackedFloat64Array = PackedFloat64Array()
	buf.resize(FENETRE)
	_buffers[n] = buf
	_cursors[n] = 0
	_counts[n] = 0
	return true

func record(nom: String, valeur: float) -> bool:
	## enregistre un echantillon (ecriture O(1), bouclage automatique).
	if not _buffers.has(nom):
		return false
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	buf[cur] = valeur
	_buffers[nom] = buf
	_cursors[nom] = (cur + 1) % FENETRE
	_counts[nom] = int(_counts[nom]) + 1
	return true

func counter(nom: String, delta: int = 1) -> int:
	## incremente un compteur entier (cree a la premiere utilisation).
	var n: String = nom.strip_edges()
	if n == "":
		return -1
	if not _counters.has(n):
		if _counters.size() >= MAX_COMPTEURS:
			return -1
		_counters[n] = 0
	_counters[n] = int(_counters[n]) + delta
	return int(_counters[n])

func counter_value(nom: String) -> int:
	return int(_counters.get(nom, 0))

func count(nom: String) -> int:
	return int(_counts.get(nom, 0))

func last(nom: String) -> float:
	if not _buffers.has(nom) or int(_counts[nom]) == 0:
		return 0.0
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	return buf[(cur - 1 + FENETRE) % FENETRE]

func mean(nom: String, fenetre: int = FENETRE) -> float:
	if not _buffers.has(nom):
		return 0.0
	var total: int = int(_counts[nom])
	if total == 0:
		return 0.0
	var n: int = mini(mini(fenetre, total), FENETRE)
	var buf: PackedFloat64Array = _buffers[nom]
	var cur: int = int(_cursors[nom])
	var somme: float = 0.0
	var i: int = 0
	while i < n:
		somme += buf[(cur - 1 - i + 2 * FENETRE) % FENETRE]
		i += 1
	return somme / float(n)

func snapshot() -> Dictionary:
	## instantane complet : {nom: {moyenne, dernier, echantillons, compteur}}.
	var out: Dictionary = {}
	for cle in _buffers.keys():
		var nom: String = str(cle)
		out[nom] = {"moyenne": mean(nom), "dernier": last(nom), "echantillons": count(nom)}
	for cle2 in _counters.keys():
		var nom2: String = str(cle2)
		if out.has(nom2):
			(out[nom2] as Dictionary)["compteur"] = int(_counters[cle2])
		else:
			out[nom2] = {"compteur": int(_counters[cle2])}
	return out

func report() -> String:
	## instantane lisible (interface et TOOL).
	var snap: Dictionary = snapshot()
	var lignes: PackedStringArray = PackedStringArray()
	for cle in snap.keys():
		var nom: String = str(cle)
		var e: Dictionary = snap[cle]
		if (e as Dictionary).has("compteur"):
			lignes.append(nom + " : compteur " + str(int((e as Dictionary)["compteur"])))
		else:
			lignes.append(nom + " : dernier " + String.num(float((e as Dictionary).get("dernier", 0.0)), 1) + ", moyenne " + String.num(float((e as Dictionary).get("moyenne", 0.0)), 1) + ", " + str(int((e as Dictionary).get("echantillons", 0))) + " echantillon(s)")
	if lignes.size() == 0:
		return "telemetrie vide (aucune metrique enregistree)"
	return "\n".join(lignes)

func dump(path: String) -> Dictionary:
	## vidage JSON atomique (tmp puis rename), confinement user://.
	var out: Dictionary = {"ok": false, "error": "", "path": "", "metriques": 0}
	var p: String = path.strip_edges()
	if p == "" or not p.begins_with("user://"):
		out["error"] = "chemin refuse : user:// seul"
		return out
	var f: FileAccess = FileAccess.open(p + TMP_SUFFIX, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + p
		return out
	f.store_string(JSON.stringify(snapshot()))
	f.close()
	DirAccess.remove_absolute(p)
	var err: int = DirAccess.rename_absolute(p + TMP_SUFFIX, p)
	if err != OK:
		out["error"] = "renommage impossible : " + p
		return out
	out["ok"] = true
	out["path"] = p
	out["metriques"] = snapshot().size()
	return out

func reset(nom: String) -> bool:
	## remet a zero une metrique (tampon, curseur et compteur d echantillons).
	if not _buffers.has(nom):
		return false
	var buf: PackedFloat64Array = _buffers[nom]
	var i: int = 0
	while i < FENETRE:
		buf[i] = 0.0
		i += 1
	_buffers[nom] = buf
	_cursors[nom] = 0
	_counts[nom] = 0
	return true

func metrics() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for cle in _buffers.keys():
		out.append(str(cle))
	return out
