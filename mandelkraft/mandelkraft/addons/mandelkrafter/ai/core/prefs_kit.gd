class_name PrefsKit
extends RefCounted
## PrefsKit : preferences persistantes de l IDE + estimations de duree.
##  - fichier user://ia/preferences.cfg (ConfigFile, section
##    [preferences]) : taille_police (10-28), tts_active (bool),
##    mode_perf (eco | equilibre | performance), tours_defaut (10-15250),
##    theme (sombre | clair | contraste, nouveaute v6.22).
##    les valeurs sont validees et bornees a chaque lecture / ecriture ;
##    un fichier absent ou corrompu retombe sur les valeurs par defaut
##    (aucun blocage du developpement).
##  - record_turn(duree_s) : memorise la duree d une tache (les 10
##    dernieres mesures seulement).
##  - estimate() : {min, max, moyenne, echantillons} en secondes pour la
##    barre d etat de l interface.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

var cfg_path: String = "user://ia/preferences.cfg"
var _durations: PackedFloat64Array = PackedFloat64Array()

const MAX_SAMPLES: int = 10
const DEFAULTS: Dictionary = {"taille_police": 14, "tts_active": false, "mode_perf": "equilibre", "tours_defaut": 60, "theme": "sombre"}

func load_prefs() -> Dictionary:
	var out: Dictionary = {}
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(cfg_path) != OK:
		for k in DEFAULTS:
			out[str(k)] = DEFAULTS[k]
		return out
	for k in DEFAULTS:
		var key: String = str(k)
		out[key] = cfg.get_value("preferences", key, DEFAULTS[key])
	return _validated(out)

func save_prefs(prefs: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var v: Dictionary = _validated(prefs)
	var cfg: ConfigFile = ConfigFile.new()
	for k in v:
		cfg.set_value("preferences", str(k), v[k])
	var err: int = cfg.save(cfg_path)
	if err != OK:
		out["error"] = "sauvegarde des preferences impossible (" + str(err) + ")"
		return out
	out["ok"] = true
	return out

func _validated(prefs: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k in DEFAULTS:
		var key: String = str(k)
		var val: Variant = prefs.get(key, DEFAULTS[key])
		if key == "taille_police":
			out[key] = clampi(int(val), 10, 28)
		elif key == "tours_defaut":
			out[key] = clampi(int(val), 10, 15250)
		elif key == "tts_active":
			out[key] = bool(val)
		elif key == "mode_perf":
			var m: String = str(val).to_lower()
			if m != "eco" and m != "equilibre" and m != "performance":
				m = "equilibre"
			out[key] = m
		elif key == "theme":
			var th: String = str(val).to_lower()
			if th != "sombre" and th != "clair" and th != "contraste":
				th = "sombre"
			out[key] = th
	return out

func record_turn(duree_s: float) -> void:
	_durations.append(maxf(0.0, duree_s))
	while _durations.size() > MAX_SAMPLES:
		_durations.remove_at(0)

func estimate() -> Dictionary:
	var out: Dictionary = {"min": 0.0, "max": 0.0, "moyenne": 0.0, "echantillons": _durations.size()}
	if _durations.is_empty():
		return out
	var mn: float = _durations[0]
	var mx: float = _durations[0]
	var total: float = 0.0
	for d in _durations:
		var dv: float = float(d)
		if dv < mn:
			mn = dv
		if dv > mx:
			mx = dv
		total += dv
	out["min"] = mn
	out["max"] = mx
	out["moyenne"] = total / float(_durations.size())
	return out
