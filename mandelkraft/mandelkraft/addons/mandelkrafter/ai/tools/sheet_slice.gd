extends RefCounted
## sheet_slice : decoupe d une spritesheet en frames (module sheetkit).
## v1.0 : charge le PNG, decoupe selon la grille (marge, espacement),
## sauvegarde chaque frame en PNG (plafond 256, ecriture atomique
## tmp + rename). ascii pur, typage strict.

const PLAFOND: int = 256

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier inexistant : " + chemin}
	var fw: int = int(args.get("frame_w", 32))
	var fh: int = int(args.get("frame_h", 32))
	if fw < 1 or fh < 1:
		return {"ok": false, "error": "frame_w et frame_h doivent etre >= 1"}
	var marge: int = int(args.get("marge", 0))
	var espacement: int = int(args.get("espacement", 0))
	var dest: String = str(args.get("dest", ""))
	if dest == "":
		dest = chemin.get_base_dir().path_join("frames")
	var img: Image = Image.load_from_file(chemin)
	if img == null:
		return {"ok": false, "error": "image illisible : " + chemin}
	var w: int = img.get_width()
	var h: int = img.get_height()
	var colonnes: int = (w - 2 * marge + espacement) / (fw + espacement)
	var lignes: int = (h - 2 * marge + espacement) / (fh + espacement)
	if colonnes < 1 or lignes < 1:
		return {"ok": false, "error": "grille vide : image " + str(w) + "x" + str(h) + " trop petite pour des frames " + str(fw) + "x" + str(fh)}
	if colonnes * lignes > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " frames depasse (" + str(colonnes * lignes) + ")"}
	DirAccess.make_dir_recursive_absolute(dest)
	var ecrites: PackedStringArray = PackedStringArray()
	var numero: int = 0
	for ligne in range(lignes):
		for colonne in range(colonnes):
			if numero >= PLAFOND:
				break
			var x: int = marge + colonne * (fw + espacement)
			var y: int = marge + ligne * (fh + espacement)
			if x + fw > w or y + fh > h:
				numero += 1
				continue
			var frame: Image = Image.create(fw, fh, false, img.get_format())
			frame.blit_rect(img, Rect2i(x, y, fw, fh), Vector2i.ZERO)
			var cible: String = dest.path_join("frame_%03d.png" % numero)
			if not _sauver_png(frame, cible):
				return {"ok": false, "error": "sauvegarde impossible : " + cible}
			ecrites.append(cible)
			numero += 1
	var lignes_txt: PackedStringArray = PackedStringArray()
	lignes_txt.append(str(ecrites.size()) + " frame(s) ecrite(s) dans " + dest)
	for v in ecrites:
		lignes_txt.append("  " + str(v))
	return {"ok": true, "frames": Array(ecrites), "resultat": "\n".join(lignes_txt)}

## ecriture atomique : tmp puis rename.
func _sauver_png(frame: Image, cible: String) -> bool:
	var tmp: String = cible + ".tmp.png"
	var err: int = frame.save_png(tmp)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return false
	if not DirAccess.rename_absolute(tmp, cible):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_sheet_test"
	DirAccess.remove_absolute(tmp + "/sheet.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_000.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_001.png")
	DirAccess.remove_absolute(tmp + "/frames")
	DirAccess.remove_absolute(tmp)
	DirAccess.make_dir_recursive_absolute(tmp)
	var img: Image = Image.create(32, 16, false, Image.FORMAT_RGB8)
	img.fill(Color(1.0, 0.0, 0.0))
	img.save_png(tmp + "/sheet.png")
	var r: Dictionary = run({"path": tmp + "/sheet.png", "frame_w": 16, "frame_h": 16, "dest": tmp + "/frames"})
	if not bool(r.get("ok", false)) or (r.get("frames", []) as Array).size() != 2:
		echecs += 1
		notes.append("slice : 2 frames attendues")
	elif not FileAccess.file_exists(tmp + "/frames/frame_000.png"):
		echecs += 1
		notes.append("slice : frame_000.png absent")
	var e1: Dictionary = run({"path": "user://zk_absent.png", "frame_w": 16, "frame_h": 16})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("image absente acceptee")
	DirAccess.remove_absolute(tmp + "/sheet.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_000.png")
	DirAccess.remove_absolute(tmp + "/frames/frame_001.png")
	DirAccess.remove_absolute(tmp + "/frames")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
