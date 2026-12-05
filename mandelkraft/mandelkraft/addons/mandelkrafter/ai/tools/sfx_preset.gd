extends RefCounted
## sfx_preset : presets de sons (module sfxkit).
## v1.0 : presets parametres (bip, explosion, pickup, laser, clic,
## alerte) delegates a sfx_gen. ascii pur, typage strict.

const PRESETS: Dictionary = {
	"bip": {"type": "bip", "duree_ms": 120, "freq": 880},
	"explosion": {"type": "explosion", "duree_ms": 600, "freq": 100},
	"pickup": {"type": "pickup", "duree_ms": 250, "freq": 523},
	"laser": {"type": "laser", "duree_ms": 400, "freq": 1200},
	"clic": {"type": "bip", "duree_ms": 30, "freq": 2000},
	"alerte": {"type": "laser", "duree_ms": 800, "freq": 300}
}

func run(args: Dictionary) -> Dictionary:
	var preset: String = str(args.get("preset", ""))
	if not PRESETS.has(preset):
		var noms: PackedStringArray = PackedStringArray()
		for cle in PRESETS:
			noms.append(str(cle))
		return {"ok": false, "error": "preset inconnu : " + preset + " (" + ", ".join(noms) + ")"}
	var params: Dictionary = PRESETS[preset]
	var sg_path: String = "res://addons/mandelkrafter/ai/tools/sfx_gen.gd"
	if not ResourceLoader.exists(sg_path):
		return {"ok": false, "error": "module sfx_gen absent (executez build_mandelkraft_sfxkit.ps1)"}
	var sg: RefCounted = load(sg_path).new()
	var dest: String = str(args.get("dest", "user://zk_sfx_" + preset + ".wav"))
	var r: Dictionary = sg.call("run", {"type": params.get("type", "bip"), "duree_ms": int(params.get("duree_ms", 200)), "freq": int(params.get("freq", 440)), "graine": int(args.get("graine", 42)), "dest": dest})
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": str(r.get("error", "generation impossible"))}
	return {"ok": true, "preset": preset, "dest": dest, "resultat": "preset " + preset + " : " + str(r.get("resultat", ""))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dest: String = "user://zk_sfx_preset_test.wav"
	DirAccess.remove_absolute(dest)
	var r: Dictionary = run({"preset": "explosion", "dest": dest})
	if not bool(r.get("ok", false)) or not FileAccess.file_exists(dest):
		echecs += 1
		notes.append("preset : echec")
	var e1: Dictionary = run({"preset": "inconnu"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("preset inconnu accepte")
	DirAccess.remove_absolute(dest)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
