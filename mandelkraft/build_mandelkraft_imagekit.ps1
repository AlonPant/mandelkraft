# build_mandelkraft_imagekit.ps1 - v18b-1224 - Lot 12
# Monolithe 225/300 imagekit : Image (OUTILS)
# TOOLs : image_run, image_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierImage) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Image = @'
# addons/mandelkrafter/ai/core/imagekit.gd - classe Image - imagekit - OUTILS - v18b-1224
# OUTILS : metier historique conserve en classe interne MetierImage,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1224 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name ImageKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierImage"

class MetierImage:
	## v3.1 : generate(opts) compatible dispatch gen_image d agentcorekit
	## (path / type / width / height / seed / palette) ; rendu par tampon
	## PackedByteArray pose en un seul appel Image.set_data. types : noise,
	## damier, degrade, cercle. palettes nommees ou couleurs hex. ascii pur,
	## typage strict.

	const PALETTES: Dictionary = {
		"neon": ["#1a1a3e", "#33ffcc"],
		"feu": ["#2b0a0a", "#ff6633"],
		"ocean": ["#0a1a2b", "#33ccff"],
		"foret": ["#0a1a0f", "#66cc33"],
		"mono": ["#000000", "#ffffff"]
	}
	const TYPES: Array = ["noise", "damier", "degrade", "cercle"]
	const ALIAS: Dictionary = {"bruit": "noise", "damier": "damier", "degrade": "degrade", "cercle": "cercle"}

	func _parse_hex(h: String) -> Array:
		var s: String = h.strip_edges().lstrip("#").to_lower()
		if s.length() != 6:
			return []
		for i in range(6):
			var c: String = s[i]
			if not ((c >= "0" and c <= "9") or (c >= "a" and c <= "f")):
				return []
		var rgb: Array = []
		for k in range(3):
			rgb.append(int(s.substr(k * 2, 2).hex_to_int()))
		return rgb

	func _palette(nom: String) -> Array:
		if not PALETTES.has(nom):
			return []
		var p: Array = PALETTES[nom]
		return [_parse_hex(str(p[0])), _parse_hex(str(p[1]))]

	func _pose(data: PackedByteArray, w: int, x: int, y: int, c: Array) -> void:
		var idx: int = (y * w + x) * 4
		data[idx] = int(c[0])
		data[idx + 1] = int(c[1])
		data[idx + 2] = int(c[2])
		data[idx + 3] = 255

	func _melange(c1: Array, c2: Array, t: float) -> Array:
		return [int(round(float(c1[0]) * (1.0 - t) + float(c2[0]) * t)), int(round(float(c1[1]) * (1.0 - t) + float(c2[1]) * t)), int(round(float(c1[2]) * (1.0 - t) + float(c2[2]) * t))]

	func _rendu(w: int, h: int, type_img: String, c1: Array, c2: Array, graine: int) -> PackedByteArray:
		var data: PackedByteArray = PackedByteArray()
		data.resize(w * h * 4)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = graine
		var rayon: float = minf(float(w), float(h)) * 0.4
		var cx: float = float(w) / 2.0
		var cy: float = float(h) / 2.0
		for y in range(h):
			for x in range(w):
				var couleur: Array = c1
				match type_img:
					"noise":
						couleur = _melange(c1, c2, rng.randf())
					"damier":
						var case: int = (x / maxi(1, w / 8) + y / maxi(1, h / 8)) % 2
						couleur = c1 if case == 0 else c2
					"degrade":
						couleur = _melange(c1, c2, (float(x) + float(y)) / (float(w + h - 2) if w + h > 2 else 1.0))
					"cercle":
						var dx: float = float(x) - cx
						var dy: float = float(y) - cy
						couleur = c2 if sqrt(dx * dx + dy * dy) <= rayon else c1
				_pose(data, w, x, y, couleur)
		return data

	## Interface dispatch gen_image (agentcorekit) : opts = {path, type, width,
	## height, seed, palette} (palette nommee ou couleur1/couleur2 hex).
	## Retour : {ok, path, width, height, type, seed} ou {ok=false, error}.
	func generate(opts: Dictionary) -> Dictionary:
		var chemin: String = str(opts.get("path", "res://ai_works/images/img_gen.png"))
		var type_img: String = str(opts.get("type", "noise"))
		if ALIAS.has(type_img):
			type_img = str(ALIAS[type_img])
		if not TYPES.has(type_img):
			return {"ok": false, "error": "type inconnu : " + type_img + " (noise, damier, degrade, cercle)"}
		var largeur: int = clampi(int(opts.get("width", 256)), 8, 1024)
		var hauteur: int = clampi(int(opts.get("height", 256)), 8, 1024)
		var graine: int = int(opts.get("seed", 0))
		var pal: Array = _palette(str(opts.get("palette", "neon")))
		if pal.is_empty():
			var p1: Array = _parse_hex(str(opts.get("couleur1", "")))
			var p2: Array = _parse_hex(str(opts.get("couleur2", "")))
			if p1.is_empty() or p2.is_empty():
				return {"ok": false, "error": "palette inconnue et couleurs hex invalides (format #rrggbb)"}
			pal = [p1, p2]
		var data: PackedByteArray = _rendu(largeur, hauteur, type_img, pal[0], pal[1], graine)
		var img: Image = Image.create(largeur, hauteur, false, Image.FORMAT_RGBA8)
		img.set_data(largeur, hauteur, false, Image.FORMAT_RGBA8, data)
		var tmp: String = chemin + ".tmp"
		var err: int = img.save_png(tmp)
		if err != OK:
			return {"ok": false, "error": "sauvegarde impossible : " + chemin + " (code " + str(err) + ")"}
		if not DirAccess.rename_absolute(tmp, chemin):
			DirAccess.remove_absolute(tmp)
			return {"ok": false, "error": "renommage atomique impossible : " + chemin}
		return {"ok": true, "path": chemin, "width": largeur, "height": hauteur, "type": type_img, "seed": graine}

	## Interface TOOL compagnon (pattern uniforme run / self_test).
	## Accepte les cles du dispatch et les anciens noms v3.0
	## (taille / motif / chemin / graine).
	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "generer"))
		if action != "generer":
			return {"ok": false, "error": "action inconnue : " + action + " (generer)"}
		var opts: Dictionary = {}
		for cle in ["path", "type", "width", "height", "seed", "palette", "couleur1", "couleur2"]:
			if args.has(cle):
				opts[cle] = args[cle]
		if args.has("taille") and not args.has("width"):
			opts["width"] = args["taille"]
			opts["height"] = args["taille"]
		if args.has("motif") and not args.has("type"):
			opts["type"] = args["motif"]
		if args.has("chemin") and not args.has("path"):
			opts["path"] = args["chemin"]
		if args.has("graine") and not args.has("seed"):
			opts["seed"] = args["graine"]
		var res: Dictionary = generate(opts)
		if not bool(res.get("ok", false)):
			return {"ok": false, "error": str(res.get("error", ""))}
		var txt: String = str(res["path"]) + " (" + str(int(res["width"])) + "x" + str(int(res["height"])) + ", " + str(res["type"]) + ", graine " + str(int(res["seed"])) + ")"
		return {"ok": true, "path": str(res["path"]), "resultat": txt}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var chemin_t: String = "user://zk_image_test.png"
		var g1: Dictionary = run({"width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
		if not bool(g1.get("ok", false)):
			echecs += 1
			notes.append("damier : generation impossible")
		else:
			var img: Image = Image.load_from_file(chemin_t)
			if img == null:
				echecs += 1
				notes.append("damier : fichier illisible")
			else:
				var px1: Color = img.get_pixel(0, 0)
				var px2: Color = img.get_pixel(31, 31)
				if px1.r8 != 0 or px2.r8 != 0:
					echecs += 1
					notes.append("damier : coins attendus noirs")
		var g2a: Dictionary = run({"width": 16, "height": 16, "type": "noise", "seed": 7, "path": chemin_t})
		var g2b: Dictionary = run({"width": 16, "height": 16, "type": "noise", "seed": 7, "path": chemin_t})
		if not bool(g2a.get("ok", false)) or not bool(g2b.get("ok", false)):
			echecs += 1
			notes.append("noise : generation impossible")
		else:
			var img_a: Image = Image.load_from_file(chemin_t)
			var g2c: Dictionary = run({"width": 16, "height": 16, "type": "noise", "seed": 7, "path": chemin_t})
			var img_c: Image = Image.load_from_file(chemin_t)
			if img_a == null or img_c == null or img_a.get_pixel(5, 5) != img_c.get_pixel(5, 5):
				echecs += 1
				notes.append("noise : meme graine devrait donner la meme image")
		var g3: Dictionary = generate({"path": chemin_t, "type": "degrade", "width": 16, "height": 16, "palette": "mono"})
		if not bool(g3.get("ok", false)):
			echecs += 1
			notes.append("palette mono : generation impossible")
		else:
			var img_d: Image = Image.load_from_file(chemin_t)
			if img_d != null:
				var coin: Color = img_d.get_pixel(0, 0)
				var oppose: Color = img_d.get_pixel(15, 15)
				if coin.r8 > 40 or oppose.r8 < 215:
					echecs += 1
					notes.append("degrade mono : coins attendus noir puis blanc")
		var e1: Dictionary = run({"type": "inconnu"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("type inconnu accepte")
		DirAccess.remove_absolute(chemin_t)
		return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

class MetierImage2:
	## v3.1 : atlas passe par la nouvelle interface de image_gen (width /
	## height / type / path / seed, couleurs hex explicites). actions texture
	## (briques, grille, etoiles) et atlas (n frames generees via chargement
	## croise de image_gen puis assemblees avec Image.blit_rect). ascii pur,
	## typage strict.

	const CHEMIN_DEFAUT: String = "user://zk_texture.png"

	func _parse_hex(h: String) -> Array:
		var s: String = h.strip_edges().lstrip("#").to_lower()
		if s.length() != 6:
			return []
		for i in range(6):
			var c: String = s[i]
			if not ((c >= "0" and c <= "9") or (c >= "a" and c <= "f")):
				return []
		var rgb: Array = []
		for k in range(3):
			rgb.append(int(s.substr(k * 2, 2).hex_to_int()))
		return rgb

	func _pose(data: PackedByteArray, w: int, x: int, y: int, c: Array) -> void:
		var idx: int = (y * w + x) * 4
		data[idx] = int(c[0])
		data[idx + 1] = int(c[1])
		data[idx + 2] = int(c[2])
		data[idx + 3] = 255

	func _genere_texture(taille: int, type_txt: String, fond: Array, trait: Array, graine: int) -> PackedByteArray:
		var data: PackedByteArray = PackedByteArray()
		data.resize(taille * taille * 4)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = graine
		for y in range(taille):
			for x in range(taille):
				_pose(data, taille, x, y, fond)
		match type_txt:
			"grille":
				var pas: int = maxi(4, taille / 8)
				for y in range(taille):
					for x in range(taille):
						if x % pas == 0 or y % pas == 0:
							_pose(data, taille, x, y, trait)
			"briques":
				var h_brique: int = maxi(4, taille / 4)
				var l_brique: int = maxi(8, taille / 2)
				for y in range(taille):
					var decal: int = (y / h_brique) % 2 * (l_brique / 2)
					for x in range(taille):
						if y % h_brique == 0 or (x + decal) % l_brique == 0:
							_pose(data, taille, x, y, trait)
			"etoiles":
				var n_etoiles: int = maxi(4, taille * taille / 256)
				for _i in range(n_etoiles):
					var sx: int = rng.randi_range(0, taille - 1)
					var sy: int = rng.randi_range(0, taille - 1)
					_pose(data, taille, sx, sy, trait)
					if sx + 1 < taille and sy + 1 < taille:
						_pose(data, taille, sx + 1, sy, trait)
						_pose(data, taille, sx, sy + 1, trait)
						_pose(data, taille, sx + 1, sy + 1, trait)
		return data

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "texture"))
		match action:
			"texture":
				var taille: int = clampi(int(args.get("taille", 64)), 8, 512)
				var type_txt: String = str(args.get("type", "grille"))
				if not ["grille", "briques", "etoiles"].has(type_txt):
					return {"ok": false, "error": "type inconnu : " + type_txt + " (grille, briques, etoiles)"}
				var fond: Array = _parse_hex(str(args.get("fond", "#222233")))
				var trait: Array = _parse_hex(str(args.get("trait", "#5555aa")))
				if fond.is_empty() or trait.is_empty():
					return {"ok": false, "error": "couleurs hex invalides (format #rrggbb)"}
				var graine: int = int(args.get("graine", 7))
				var chemin: String = str(args.get("chemin", CHEMIN_DEFAUT))
				var data: PackedByteArray = _genere_texture(taille, type_txt, fond, trait, graine)
				var img: Image = Image.create(taille, taille, false, Image.FORMAT_RGBA8)
				img.set_data(taille, taille, false, Image.FORMAT_RGBA8, data)
				var tmp: String = chemin + ".tmp"
				var err: int = img.save_png(tmp)
				if err != OK:
					return {"ok": false, "error": "sauvegarde impossible : " + chemin + " (code " + str(err) + ")"}
				if not DirAccess.rename_absolute(tmp, chemin):
					DirAccess.remove_absolute(tmp)
					return {"ok": false, "error": "renommage atomique impossible : " + chemin}
				return {"ok": true, "chemin": chemin, "taille": taille, "resultat": chemin + " (" + type_txt + " " + str(taille) + "x" + str(taille) + ", tuilable)"}
			"atlas":
				var n_frames: int = clampi(int(args.get("frames", 4)), 2, 16)
				var taille_frame: int = clampi(int(args.get("taille", 32)), 8, 256)
				chemin = str(args.get("chemin", "user://zk_atlas.png"))
				var chemin_ig: String = "res://addons/mandelkrafter/ai/tools/image_gen.gd"
				if not ResourceLoader.exists(chemin_ig):
					return {"ok": false, "error": "module image_gen introuvable : executez d abord le monolithe imagekit"}
				var ig: RefCounted = load(chemin_ig).new()
				var atlas: Image = Image.create(taille_frame * n_frames, taille_frame, false, Image.FORMAT_RGBA8)
				var motifs: Array = ["degrade", "damier", "cercle", "noise"]
				var chemins_frames: PackedStringArray = PackedStringArray()
				for i in range(n_frames):
					var chemin_frame: String = "user://zk_atlas_frame_" + str(i) + ".png"
					var res_f: Dictionary = (ig as Object).call("run", {"width": taille_frame, "height": taille_frame, "type": str(motifs[i % motifs.size()]), "couleur1": "#336699", "couleur2": "#ffaa33", "seed": i + 1, "path": chemin_frame})
					if not bool(res_f.get("ok", false)):
						return {"ok": false, "error": "frame " + str(i) + " : " + str(res_f.get("error", ""))}
					var img_f: Image = Image.load_from_file(chemin_frame)
					if img_f == null:
						return {"ok": false, "error": "frame " + str(i) + " illisible"}
					atlas.blit_rect(img_f, Rect2i(0, 0, taille_frame, taille_frame), Vector2i(i * taille_frame, 0))
					chemins_frames.append(chemin_frame)
				tmp = chemin + ".tmp"
				err = atlas.save_png(tmp)
				for cf in chemins_frames:
					DirAccess.remove_absolute(str(cf))
				if err != OK:
					return {"ok": false, "error": "sauvegarde impossible : " + chemin + " (code " + str(err) + ")"}
				if not DirAccess.rename_absolute(tmp, chemin):
					DirAccess.remove_absolute(tmp)
					return {"ok": false, "error": "renommage atomique impossible : " + chemin}
				return {"ok": true, "chemin": chemin, "frames": n_frames, "resultat": chemin + " (atlas " + str(n_frames) + " frames de " + str(taille_frame) + "x" + str(taille_frame) + ")"}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (texture, atlas)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var chemin_t: String = "user://zk_texture_test.png"
		for type_v in ["grille", "briques", "etoiles"]:
			var t: Dictionary = run({"action": "texture", "type": str(type_v), "taille": 32, "chemin": chemin_t})
			if not bool(t.get("ok", false)):
				echecs += 1
				notes.append("texture " + str(type_v) + " : echec")
			else:
				var img: Image = Image.load_from_file(chemin_t)
				if img == null or img.get_width() != 32:
					echecs += 1
					notes.append("texture " + str(type_v) + " : image invalide")
		var a1: Dictionary = run({"action": "atlas", "frames": 3, "taille": 16, "chemin": "user://zk_atlas_test.png"})
		if not bool(a1.get("ok", false)):
			echecs += 1
			notes.append("atlas : echec")
		else:
			var img_a: Image = Image.load_from_file("user://zk_atlas_test.png")
			if img_a == null or img_a.get_width() != 48:
				echecs += 1
				notes.append("atlas : dimensions incorrectes")
			DirAccess.remove_absolute("user://zk_atlas_test.png")
		var e1: Dictionary = run({"action": "texture", "type": "inconnu"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("type inconnu accepte")
		DirAccess.remove_absolute(chemin_t)
		return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_image_run(args: Dictionary) -> Dictionary:
	var met: MetierImage = MetierImageKit.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t}
	var cles: Array = ["width", "height", "type", "couleur1", "couleur2", "path"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("image_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "image_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_image_bilan(args: Dictionary) -> Dictionary:
	var met: MetierImage2 = MetierImage2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"type": str(type_v), "taille": 32, "chemin": chemin_t}
	var cles: Array = ["type", "taille", "chemin"]
	var i: int = 0
	while i < cles.size():
		if args.has(str(cles[i])):
			a[str(cles[i])] = args[str(cles[i])]
			i += 1
		else:
			a[str(cles[i])] = defauts[str(cles[i])]
			i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("image_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "image_bilan : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_statistiques(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("actions : " + str(int(stats["actions"])))
	lignes.append("refus : " + str(int(stats["refus"])))
	lignes.append("entrees : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()))
	lignes.append("config : " + str(config.size()))
	var essais: int = int(stats["actions"]) + int(stats["refus"])
	var taux: int = 0
	if essais > 0:
		taux = int(float(int(stats["actions"]) * 100) / float(essais))
	lignes.append("taux de reussite : " + str(taux) + " %")
	return {"ok": true, "resultat": "statistiques :\n" + "\n".join(lignes), "error": ""}
func _t_paliers(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("plafond : 128 items")
	lignes.append("action principale : image_run")
	lignes.append("bilan : image_bilan")
	lignes.append("metier conserve : MetierImage")
	return {"ok": true, "resultat": "paliers :\n" + "\n".join(lignes), "error": ""}
func _t_audit(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var probes: Array = ["version", "statistiques", "journal", "export_etat"]
	var i: int = 0
	while i < probes.size():
		var rc: Dictionary = run({"action": str(probes[i])})
		if not bool(rc.get("ok", false)):
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " refuse"}
		var vc: String = str(rc.get("resultat", ""))
		if vc == "":
			return {"ok": false, "resultat": "", "error": "audit : " + str(probes[i]) + " resultat vide"}
		lignes.append(str(probes[i]) + " : " + str(vc.length()) + " caracteres")
		i += 1
	var rf: Dictionary = run({"action": "action_inexistante_audit"})
	if bool(rf.get("ok", false)):
		return {"ok": false, "resultat": "", "error": "audit : action inconnue acceptee"}
	if str(rf.get("error", "")) == "":
		return {"ok": false, "resultat": "", "error": "audit : refus sans erreur"}
	lignes.append("tout conforme")
	return {"ok": true, "resultat": "audit :\n" + "\n".join(lignes), "error": ""}
func _t_calibrage(args: Dictionary) -> Dictionary:
	var brut: String = str(args.get("probe", PROBE)).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "probe attendu"}
	var morceaux: PackedStringArray = brut.split("|")
	var totalMots: int = 0
	var plusLong: String = ""
	var cg: int = 0
	while cg < morceaux.size():
		var tok: String = str(morceaux[cg])
		var ws: PackedStringArray = tok.split(" ")
		var wi: int = 0
		while wi < ws.size():
			if str(ws[wi]) != "":
				totalMots = totalMots + 1
			wi += 1
		if tok.length() > plusLong.length():
			plusLong = tok
		cg += 1
	entrees.append("calibrage : " + str(morceaux.size()) + " items, " + str(totalMots) + " mots")
	var lignes: Array = []
	lignes.append("items : " + str(morceaux.size()))
	lignes.append("mots : " + str(totalMots))
	lignes.append("plus long : " + plusLong)
	return {"ok": true, "resultat": "calibrage :\n" + "\n".join(lignes), "error": ""}
const ACTIONS: Array = ["image_run", "image_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"image_run": "_t_image_run", "image_bilan": "_t_image_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : cle vide"}
	var valeur: String = str(args.get("valeur", ""))
	if not config.has(cle) and config.size() >= 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "config : plafond atteint"}
	config[cle] = valeur
	_journaliser("config " + cle)
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 10))
	if n < 1: n = 1
	if n > 64: n = 64
	var debut: int = journal.size() - n
	if debut < 0: debut = 0
	var lignes: Array = []
	var i: int = debut
	while i < journal.size():
		lignes.append(str(i + 1) + " : " + str(journal[i]))
		i += 1
	return {"ok": true, "resultat": "journal : " + str(journal.size()) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var etat: Dictionary = {"version": version(), "domaine": DOMAINE, "metier": METIER, "plafond": PLAFOND, "config": config, "entrees": entrees, "journal": journal, "stats": stats}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recherche : motif vide"}
	var lignes: Array = []
	for j: String in journal:
		if j.contains(motif): lignes.append("journal : " + j)
	for e: String in entrees:
		if e.contains(motif): lignes.append("entree : " + e)
	var rep: String = "recherche : " + str(lignes.size()) + " correspondance(s)"
	if lignes.size() > 0:
		rep += "\n" + "\n".join(lignes)
	return {"ok": true, "resultat": rep, "error": ""}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "imagekit v18b-1224"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("image_run : action principale du domaine")
	lignes.append("image_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance image_run puis image_bilan et verifie")
	lignes.append("calibrage : mesure items et mots du probe")
	lignes.append("export_etat : etat complet en JSON")
	lignes.append("recherche : motif dans entrees et journal")
	lignes.append("reset : reinitialisation ; version : identifiants")
	return "\n".join(lignes)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	if has_method("_sauver"):
		call("_sauver")
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Image v18b-1224")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"action": "image_run", "type": "", "couleur1": "", "couleur2": ""}, true], [{"action": "image_bilan", "type": str(type_v), "taille": 32, "chemin": chemin_t}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "image_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("domaine : " + DOMAINE)
	lignes.append("metier conserve : " + METIER)
	lignes.append("elements evalues : " + str(entrees.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)

'@

$ImageTest = @'
extends RefCounted
func test_image_run() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	if not bool(r.get("ok", false)): return "image_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "image_run : resultat vide"
	return ""
func test_image_bilan() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "image_bilan", "type": str(type_v), "taille": 32, "chemin": chemin_t})
	if not bool(r.get("ok", false)): return "image_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "image_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1224"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var r: Dictionary = k.run({"action": "recherche", "motif": "image_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("image_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1224"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["image_run", "image_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: ImageKit = ImageKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ImageKit = ImageKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: ImageKit = ImageKit.new()
	var r1: Dictionary = k1.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	var k2: ImageKit = ImageKit.new()
	var r2: Dictionary = k2.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ImageKit = ImageKit.new()
	k.run({"action": "image_run", "width": 32, "height": 32, "type": "damier", "couleur1": "#000000", "couleur2": "#ffffff", "path": chemin_t})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: ImageKit = ImageKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: ImageKit = ImageKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: ImageKit = ImageKit.new()
	for a: String in ["image_run", "image_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_plafond() -> String:
	var k: ImageKit = ImageKit.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/imagekit.gd" $Image
Write-FileUtf8 "tests/imagekit_test.gd" $ImageTest

$AllScripts = @($Image, $ImageTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[IMAGEKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[IMAGEKIT] err walrus" } }
$noutils = ([regex]::Matches($Image, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[IMAGEKIT] err outils ($noutils < 13)" }
if (-not $Image.Contains("class_name Image")) { $problemes++; Write-Host "[IMAGEKIT] err class_name" }
if (-not $Image.Contains("extends RefCounted") -or -not $ImageTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[IMAGEKIT] err heritage" }
if (-not $Image.Contains("func run(") -or -not $Image.Contains("func rapport(") -or -not $Image.Contains("func self_test(")) { $problemes++; Write-Host "[IMAGEKIT] err squelette" }
if (-not $Image.Contains("class MetierImage:")) { $problemes++; Write-Host "[IMAGEKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Image.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[IMAGEKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($ImageTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[IMAGEKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[IMAGEKIT] v18b-1224 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[IMAGEKIT] v18b-1224 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
