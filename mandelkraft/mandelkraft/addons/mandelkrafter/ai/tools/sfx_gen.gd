extends RefCounted
## sfx_gen : generation de WAV proceduraux (module sfxkit).
## v1.0 : formes bip (sinus), explosion (bruit decroissant), pickup
## (frequence montante), laser (frequence descendante). WAV 16 bits
## mono 22050 Hz, graine deterministe, ecriture atomique. ascii pur.

const TAUX: int = 22050
const ENTETE: int = 44

func run(args: Dictionary) -> Dictionary:
	var type: String = str(args.get("type", "bip"))
	if not ["bip", "explosion", "pickup", "laser"].has(type):
		return {"ok": false, "error": "type inconnu : " + type + " (bip, explosion, pickup, laser)"}
	var duree_ms: int = clampi(int(args.get("duree_ms", 200)), 10, 5000)
	var freq: int = clampi(int(args.get("freq", 440)), 20, 8000)
	var dest: String = str(args.get("dest", "user://zk_sfx_" + type + ".wav"))
	var n: int = TAUX * duree_ms / 1000
	var donnees: PackedByteArray = PackedByteArray()
	donnees.resize(n * 2)
	_rng.seed = int(args.get("graine", 42))
	for i in range(n):
		var t: float = float(i) / float(TAUX)
		var progression: float = float(i) / float(maxi(n, 1))
		var val: float = 0.0
		match type:
			"bip":
				val = sin(TAU * float(freq) * t) * (1.0 - progression)
			"explosion":
				val = (_rng.randf() * 2.0 - 1.0) * exp(-4.0 * progression)
			"pickup":
				val = sin(TAU * float(freq) * (1.0 + 2.0 * progression) * t) * (1.0 - progression)
			"laser":
				val = sin(TAU * float(freq) * (1.0 - 0.8 * progression) * t) * (1.0 - progression)
		var s: int = int(clampf(val, -1.0, 1.0) * 32000.0)
		donnees.encode_s16(i * 2, s)
	if not _sauver_wav(donnees, dest):
		return {"ok": false, "error": "sauvegarde impossible : " + dest}
	var taille: int = ENTETE + donnees.size()
	return {"ok": true, "dest": dest, "octets": taille, "resultat": "WAV " + type + " ecrit : " + dest + " (" + str(duree_ms) + " ms, " + str(taille) + " octets, graine " + str(_rng.seed) + ")"}

	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

## ecriture atomique : tmp puis rename.
func _sauver_wav(pcm: PackedByteArray, dest: String) -> bool:
	var wav: PackedByteArray = PackedByteArray()
	_pousse_texte(wav, "RIFF")
	_pousse_u32(wav, 36 + pcm.size())
	_pousse_texte(wav, "WAVE")
	_pousse_texte(wav, "fmt ")
	_pousse_u32(wav, 16)
	_pousse_u16(wav, 1)
	_pousse_u16(wav, 1)
	_pousse_u32(wav, TAUX)
	_pousse_u32(wav, TAUX * 2)
	_pousse_u16(wav, 2)
	_pousse_u16(wav, 16)
	_pousse_texte(wav, "data")
	_pousse_u32(wav, pcm.size())
	wav.append_array(pcm)
	var parent: String = dest.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = dest + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(wav)
	f.close()
	if not DirAccess.rename_absolute(tmp, dest):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func _pousse_texte(wav: PackedByteArray, texte: String) -> void:
	for i in range(texte.length()):
		wav.append(texte.unicode_at(i) & 0xFF)

func _pousse_u32(wav: PackedByteArray, valeur: int) -> void:
	wav.append(valeur & 0xFF)
	wav.append((valeur >> 8) & 0xFF)
	wav.append((valeur >> 16) & 0xFF)
	wav.append((valeur >> 24) & 0xFF)

func _pousse_u16(wav: PackedByteArray, valeur: int) -> void:
	wav.append(valeur & 0xFF)
	wav.append((valeur >> 8) & 0xFF)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dest: String = "user://zk_sfx_test.wav"
	DirAccess.remove_absolute(dest)
	var r: Dictionary = run({"type": "bip", "duree_ms": 50, "dest": dest})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("gen : echec")
	elif not FileAccess.file_exists(dest):
		echecs += 1
		notes.append("gen : fichier absent")
	elif FileAccess.open(dest, FileAccess.READ).get_length() <= ENTETE:
		echecs += 1
		notes.append("gen : fichier vide")
	var e1: Dictionary = run({"type": "inconnu"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("type inconnu accepte")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
