extends RefCounted
## sheet_plan : grille de frames d une spritesheet (module sheetkit).
## v1.0 : calcule les regions (x, y, w, h) de chaque frame a partir de
## la taille de frame, du nombre de colonnes/lignes, des marges et de
## l espacement. Pur calcul, plafond 1024 frames. ascii pur.

const PLAFOND: int = 1024

func run(args: Dictionary) -> Dictionary:
	var fw: int = int(args.get("frame_w", 32))
	var fh: int = int(args.get("frame_h", 32))
	var colonnes: int = int(args.get("colonnes", 4))
	var lignes: int = int(args.get("lignes", 1))
	var marge: int = int(args.get("marge", 0))
	var espacement: int = int(args.get("espacement", 0))
	if fw < 1 or fh < 1:
		return {"ok": false, "error": "frame_w et frame_h doivent etre >= 1"}
	if colonnes < 1 or lignes < 1:
		return {"ok": false, "error": "colonnes et lignes doivent etre >= 1"}
	if colonnes * lignes > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " frames depasse"}
	var regions: Array = []
	for ligne in range(lignes):
		for colonne in range(colonnes):
			var x: int = marge + colonne * (fw + espacement)
			var y: int = marge + ligne * (fh + espacement)
			regions.append({"frame": ligne * colonnes + colonne, "x": x, "y": y, "w": fw, "h": fh})
	var taille_l: int = 2 * marge + colonnes * fw + (colonnes - 1) * espacement
	var taille_h: int = 2 * marge + lignes * fh + (lignes - 1) * espacement
	var lignes_txt: PackedStringArray = PackedStringArray()
	lignes_txt.append(str(regions.size()) + " frame(s), plan " + str(taille_l) + "x" + str(taille_h) + " px")
	for r in regions:
		var region: Dictionary = r
		lignes_txt.append("  frame " + str(region.get("frame", 0)) + " : Rect2i(" + str(region.get("x", 0)) + ", " + str(region.get("y", 0)) + ", " + str(region.get("w", 0)) + ", " + str(region.get("h", 0)) + ")")
	return {"ok": true, "regions": regions, "plan": {"largeur": taille_l, "hauteur": taille_h}, "resultat": "\n".join(lignes_txt)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"frame_w": 16, "frame_h": 16, "colonnes": 3, "lignes": 2, "marge": 2, "espacement": 1})
	if not bool(r.get("ok", false)) or (r.get("regions", []) as Array).size() != 6:
		echecs += 1
		notes.append("plan : 6 frames attendues")
	else:
		var regions: Array = r.get("regions", [])
		var premiere: Dictionary = regions[0]
		if int(premiere.get("x", -1)) != 2 or int(premiere.get("y", -1)) != 2:
			echecs += 1
			notes.append("plan : premiere region incorrecte")
		var deuxieme: Dictionary = regions[1]
		if int(deuxieme.get("x", -1)) != 2 + 16 + 1:
			echecs += 1
			notes.append("plan : espacement non applique")
	var plan: Dictionary = r.get("plan", {})
	if int(plan.get("largeur", 0)) != 2 * 2 + 3 * 16 + 2 * 1:
		echecs += 1
		notes.append("plan : largeur totale incorrecte")
	var e1: Dictionary = run({"frame_w": 0, "colonnes": 1, "lignes": 1})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("frame_w=0 accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
