extends RefCounted
## palette_export : export d une palette extraite (module paletkit).
## v1.0 : formats gd (const PackedColorArray), txt (lignes hex),
## gradient (snippet Gradient). Reutilise palette_extract. ascii pur.

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	var format: String = str(args.get("format", "txt"))
	if not ["gd", "txt", "gradient"].has(format):
		return {"ok": false, "error": "format inconnu : " + format + " (gd, txt, gradient)"}
	var pe_path: String = "res://addons/mandelkrafter/ai/tools/palette_extract.gd"
	if not ResourceLoader.exists(pe_path):
		return {"ok": false, "error": "module palette_extract absent (executez build_mandelkraft_paletkit.ps1)"}
	var pe: RefCounted = load(pe_path).new()
	var ex: Dictionary = pe.call("run", {"path": chemin, "n": int(args.get("n", 6))})
	if not bool(ex.get("ok", false)):
		return {"ok": false, "error": str(ex.get("error", "extraction impossible"))}
	var hexs: PackedStringArray = PackedStringArray()
	for v in ex.get("couleurs", []) as Array:
		hexs.append(str(v).split(" ")[0])
	var nom: String = str(args.get("nom", "PALETTE"))
	var lignes: PackedStringArray = PackedStringArray()
	match format:
		"txt":
			for v in hexs:
				lignes.append(str(v))
		"gd":
			var couleurs_gd: PackedStringArray = PackedStringArray()
			for v in hexs:
				couleurs_gd.append("Color(\"" + str(v) + "\")")
			lignes.append("const " + nom.to_upper() + ": PackedColorArray = PackedColorArray([" + ", ".join(couleurs_gd) + "])")
		"gradient":
			lignes.append("var g := Gradient.new()")
			var n: int = hexs.size()
			for i in range(n):
				var offset: float = 0.0 if n == 1 else float(i) / float(n - 1)
				lignes.append("g.add_point(" + str(snappedf(offset, 0.001)) + ", Color(\"" + str(hexs[i]) + "\"))")
	var resultat: String = "\n".join(lignes)
	return {"ok": true, "format": format, "couleurs": Array(hexs), "resultat": resultat}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_palette_export_test.png"
	DirAccess.remove_absolute(tmp)
	var img: Image = Image.create(8, 8, false, Image.FORMAT_RGB8)
	img.fill(Color(0.0, 0.0, 1.0))
	img.save_png(tmp)
	for format in ["txt", "gd", "gradient"]:
		var r: Dictionary = run({"path": tmp, "format": format, "n": 2})
		if not bool(r.get("ok", false)) or str(r.get("resultat", "")) == "":
			echecs += 1
			notes.append("export " + format + " : echec")
	var e1: Dictionary = run({"path": tmp, "format": "csv"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("format inconnu accepte")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
