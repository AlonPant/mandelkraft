extends RefCounted
## palette_extract : couleurs dominantes d une image (module paletkit).
## v1.0 : echantillonnage plafonne (4096 pixels max), quantification
## 4 bits par canal, tri par occurrence via methode nommee (pas de
## lambda). ascii pur, typage strict.

const MAX_ECHANTILLONS: int = 4096

func run(args: Dictionary) -> Dictionary:
	var chemin: String = str(args.get("path", ""))
	if chemin == "":
		return {"ok": false, "error": "argument path manquant"}
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier inexistant : " + chemin}
	var n: int = int(args.get("n", 6))
	if n < 1 or n > 32:
		return {"ok": false, "error": "n doit etre entre 1 et 32"}
	var img: Image = Image.load_from_file(chemin)
	if img == null:
		return {"ok": false, "error": "image illisible : " + chemin}
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w < 1 or h < 1:
		return {"ok": false, "error": "image vide"}
	var pas: int = int(sqrt(float(w * h) / float(MAX_ECHANTILLONS)))
	if pas < 1:
		pas = 1
	var compteur: Dictionary = {}
	var total: int = 0
	var y: int = 0
	while y < h:
		var x: int = 0
		while x < w:
			var c: Color = img.get_pixel(x, y)
			var cle: int = (int(c.r * 255.0) >> 4) * 256 + (int(c.g * 255.0) >> 4) * 16 + (int(c.b * 255.0) >> 4)
			compteur[cle] = int(compteur.get(cle, 0)) + 1
			total += 1
			x += pas
		y += pas
	var paires: Array = []
	for cle in compteur:
		paires.append([int(compteur[cle]), cle])
	paires.sort_custom(_tri_occurrence)
	var couleurs: PackedStringArray = PackedStringArray()
	for i in range(mini(n, paires.size())):
		var cle: int = int(paires[i][1])
		var part: float = float(paires[i][0]) / float(maxi(total, 1)) * 100.0
		var hex: String = "#%02x%02x%02x" % [(cle >> 8) * 17, ((cle >> 4) & 15) * 17, (cle & 15) * 17]
		couleurs.append(hex + " (" + str(snappedf(part, 0.1)) + "%)")
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(couleurs.size()) + " couleur(s) dominante(s) de " + chemin + " (" + str(total) + " echantillons)")
	for v in couleurs:
		lignes.append("  " + str(v))
	return {"ok": true, "couleurs": Array(couleurs), "resultat": "\n".join(lignes)}

## comparateur nomme (convention : pas de lambda).
func _tri_occurrence(a: Array, b: Array) -> bool:
	return int(a[0]) > int(b[0])

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_palette_test.png"
	DirAccess.remove_absolute(tmp)
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGB8)
	img.fill(Color(1.0, 0.0, 0.0))
	img.save_png(tmp)
	var r: Dictionary = run({"path": tmp, "n": 3})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("extract : echec")
	elif (r.get("couleurs", []) as Array).is_empty():
		echecs += 1
		notes.append("extract : aucune couleur")
	elif not str((r.get("couleurs", []) as Array)[0]).begins_with("#ff0000"):
		echecs += 1
		notes.append("extract : rouge attendu en premier")
	var e1: Dictionary = run({"path": "user://zk_absent.png"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("image absente acceptee")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
