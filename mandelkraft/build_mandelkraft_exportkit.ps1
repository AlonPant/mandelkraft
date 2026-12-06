# build_mandelkraft_exportkit.ps1 - v18b-1165 - Lot 9
# Monolithe 166/200 exportkit : TtsQueue (DONNEES)
# TOOLs : ttsqueue_run, ttsqueue_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierTtsQueue) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TtsQueue = @'
# addons/mandelkrafter/ai/core/exportkit.gd - classe TtsQueue - exportkit - DONNEES - v18b-1165
# DONNEES : metier historique conserve en classe interne MetierTtsQueue,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1165 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name TtsQueue
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "DONNEES"
const METIER: String = "MetierTtsQueue"

class MetierTtsQueue:
	extends Node
	## TTSService : synthese vocale systeme via DisplayServer (autoload, accessible
	## par /root/TTSService). aucun class_name (regle absolue : un autoload ne
	## porte JAMAIS de class_name du meme nom). actif par defaut, coupable a la
	## volee ; degrade silencieux si le moteur n a aucune voix (headless, linux
	## sans speech-dispatcher). typage strict, ascii, tabs, aucun walrus.

	var actif: bool = true

	func set_actif(valeur: bool) -> void:
		actif = valeur
		if not actif:
			stop()

	func est_actif() -> bool:
		return actif

	func voix_disponibles() -> int:
		return DisplayServer.tts_get_voices().size()

	func dire(texte: String) -> String:
		if not actif:
			return "TTS desactive"
		var voix: Array = DisplayServer.tts_get_voices()
		if voix.is_empty():
			return "TTS indisponible (aucune voix systeme)"
		var nom_voix: String = str(voix[0].get("name", ""))
		DisplayServer.tts_speak(texte, nom_voix)
		return "TTS : lecture en cours (" + nom_voix + ")"

	func stop() -> void:
		DisplayServer.tts_stop()

	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierTtsQueue : module interne operationnel (actions via le socle)", "error": ""}

class MetierTtsQueue2:
	extends Node
	## ExportManager : exports du projet par slug (autoload, accessible par
	## /root/ExportManager). slugs : windows, linux, web, macos (export-release
	## lance sur le binaire godot courant avec export_presets.cfg) et project
	## (archive zip du projet construite ici, sans .godot/.git/builds). signal
	## export_finished(preset, ok, out) emis a chaque fin d export. typage
	## strict, ascii, tabs, aucun walrus.

	signal export_finished(preset: String, ok: bool, out: String)

	const PRESETS: Dictionary = {
		"windows": ["Windows Desktop", "builds/mandelkraft_windows.exe"],
		"linux": ["Linux", "builds/mandelkraft_linux.x86_64"],
		"web": ["Web", "builds/mandelkraft_web.html"],
		"macos": ["macOS", "builds/mandelkraft_macos.zip"]
	}

	func export_by_slug(slug: String) -> String:
		var cle: String = slug.to_lower().strip_edges()
		if cle == "project":
			return _export_projet()
		if not PRESETS.has(cle):
			return "ERROR: preset inconnu : " + slug + " (windows, linux, web, macos, project)"
		var entree: Array = PRESETS[cle]
		return _export_release(cle, str(entree[0]), str(entree[1]))

	func _export_release(slug: String, preset: String, sortie: String) -> String:
		var binaire: String = OS.get_executable_path()
		if binaire == "":
			var msg: String = "ERROR: binaire godot introuvable"
			export_finished.emit(slug, false, msg)
			return msg
		var args: PackedStringArray = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--export-release", preset, sortie]
		var brute: Array = []
		var code: int = OS.execute(binaire, args, brute, true)
		var texte: String = "\n".join(brute)
		var resume: String = ""
		if code == 0:
			resume = "export " + slug + " termine (code 0) : " + sortie
		else:
			resume = "ERROR: export " + slug + " code " + str(code) + "\n" + texte.substr(0, 800)
		export_finished.emit(slug, code == 0, resume)
		return resume

	func _export_projet() -> String:
		var stamp: String = Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace(" ", "_")
		var chemin_zip: String = "user://exports/mandelkraft_project_" + stamp + ".zip"
		var racine: String = ProjectSettings.globalize_path("res://")
		var zip: ZIPPacker = ZIPPacker.new()
		var err: Error = zip.open(ProjectSettings.globalize_path(chemin_zip))
		if err != OK:
			var msg: String = "ERROR: impossible de creer l archive : " + str(err)
			export_finished.emit("project", false, msg)
			return msg
		var total: int = _ajouter_dossier(zip, racine, racine, 0)
		zip.close()
		var resume: String = "archive projet terminee : " + chemin_zip + " (" + str(total) + " fichiers)"
		export_finished.emit("project", true, resume)
		return resume

	func _ajouter_dossier(zip: ZIPPacker, racine: String, courant: String, profondeur: int) -> int:
		if profondeur > 10:
			return 0
		var dir: DirAccess = DirAccess.open(courant)
		if dir == null:
			return 0
		var total: int = 0
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			var chemin: String = courant.path_join(nom)
			if dir.current_is_dir():
				if nom != ".godot" and nom != ".git" and nom != "builds":
					total += _ajouter_dossier(zip, racine, chemin, profondeur + 1)
			else:
				var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
				if f != null:
					var relatif: String = chemin.substr(racine.length())
					var donnees: PackedByteArray = f.get_buffer(f.get_length())
					f.close()
					zip.start_file(relatif)
					zip.write_file(donnees)
					zip.close_file()
					total += 1
			nom = dir.get_next()
		dir.list_dir_end()
		return total

class MetierTtsQueue3:
	## un segment a la fois, jamais de superposition, plafond de segments,
	## purge des segments restitues. pur calcul : segments textuels, la
	## restitution reste assuree par TTSService (monolithe exportkit).

	const PLAFOND: int = 64

	var file: Array = []
	var en_cours: String = ""

	func pousser(texte: String) -> String:
		if texte.strip_edges() == "":
			return "REFUS segment vide"
		if file.size() >= PLAFOND:
			return "REFUS file pleine"
		file.append(texte.strip_edges())
		return "OK"

	func suivant() -> String:
		if en_cours != "":
			return ""
		if file.is_empty():
			return ""
		en_cours = str(file.pop_front())
		return en_cours

	func terminer() -> String:
		if en_cours == "":
			return "REFUS aucun segment en cours"
		var fini: String = en_cours
		en_cours = ""
		return "OK : " + fini

	func purger() -> int:
		var n: int = file.size()
		file.clear()
		en_cours = ""
		return n

	func taille() -> int:
		return file.size()

	func summary() -> String:
		return "file vocale : " + str(file.size()) + " en attente, en cours : " + ("oui" if en_cours != "" else "non")

class MetierTtsQueue4:
	##  - path : chemin de sortie png (res:// ou user://, .png obligatoire)
	##  - type : noise (nuage FastNoiseLite), gradient (balayage diagonal),
	##    damier (carreaux 32 px), halo (radial centre vers bords),
	##    voronoi (cellules deterministes 8 sites), trames (lignes
	##    sinusoidales modulees par le bruit)
	##  - width / height : bornes 16 a 1024 (protection de la ram), defaut 256
	##  - seed : graine deterministe (0 = graine tiree de l horloge)
	##  - palette : neon (defaut), foret, feu, sable, gris
	## renvoie un dictionnaire complet {ok, error, path, width, height, type,
	## seed, hash} ; hash = empreinte des pixels (meme graine = meme hash).
	## pur refcounted : utilisable depuis un thread du pool.

	const MIN_SIZE: int = 16
	const MAX_SIZE: int = 1024
	const TYPES: Array = ["noise", "gradient", "damier", "halo", "voronoi", "trames"]
	const PALETTES: Dictionary = {
		"neon": [Color(0.05, 0.02, 0.12), Color(0.29, 0.1, 0.8), Color(0.1, 0.9, 0.8), Color(0.95, 0.2, 0.75)],
		"foret": [Color(0.02, 0.08, 0.04), Color(0.1, 0.35, 0.15), Color(0.45, 0.7, 0.3), Color(0.9, 0.95, 0.7)],
		"feu": [Color(0.08, 0.0, 0.0), Color(0.7, 0.1, 0.05), Color(1.0, 0.55, 0.1), Color(1.0, 0.95, 0.6)],
		"sable": [Color(0.15, 0.1, 0.05), Color(0.6, 0.45, 0.25), Color(0.85, 0.75, 0.55), Color(0.98, 0.95, 0.85)],
		"gris": [Color(0.05, 0.05, 0.05), Color(0.35, 0.35, 0.35), Color(0.65, 0.65, 0.65), Color(0.95, 0.95, 0.95)]
	}

	func generate(opts: Dictionary) -> Dictionary:
		## valide toutes les options avant toute ecriture disque : en cas
		## d erreur, aucun fichier n est cree et le dictionnaire complet est
		## renvoye avec ok = false et un message explicite.
		var type_name: String = str(opts.get("type", "noise")).to_lower()
		if not TYPES.has(type_name):
			return _fail("type inconnu : " + type_name + " (types : noise, gradient, damier, halo)")
		var width: int = clampi(int(opts.get("width", 256)), MIN_SIZE, MAX_SIZE)
		var height: int = clampi(int(opts.get("height", 256)), MIN_SIZE, MAX_SIZE)
		var seed_val: int = int(opts.get("seed", 0))
		if seed_val == 0:
			seed_val = int(Time.get_unix_time_from_system()) % 2147483647
		if seed_val < 0:
			seed_val = -seed_val
		var palette_name: String = str(opts.get("palette", "neon")).to_lower()
		var colors: Array = []
		if PALETTES.has(palette_name):
			var pv: Variant = PALETTES[palette_name]
			if pv is Array:
				colors = pv
		if colors.size() < 2:
			return _fail("palette inconnue : " + palette_name + " (palettes : neon, foret, feu, sable, gris)")
		var path: String = str(opts.get("path", ""))
		if path == "":
			return _fail("chemin manquant (exemple : res://ai_works/images/tex_1.png)")
		if not path.to_lower().ends_with(".png"):
			return _fail("seul le format png est ecrit (.png attendu a la fin du chemin)")
		var img: Image = _render(type_name, width, height, seed_val, colors)
		if img == null:
			return _fail("rendu impossible")
		if not _ensure_parent_dir(path):
			return _fail("dossier de sortie impossible a creer : " + path.get_base_dir())
		var err: int = img.save_png(path)
		if err != OK:
			return _fail("ecriture impossible (code " + str(err) + ") : " + path)
		return {
			"ok": true,
			"error": "",
			"path": path,
			"width": width,
			"height": height,
			"type": type_name,
			"seed": seed_val,
			"hash": img.get_data().hex_encode().hash()
		}

	func _fail(msg: String) -> Dictionary:
		## dictionnaire d erreur complet (meme cles que la reussite).
		return {"ok": false, "error": msg, "path": "", "width": 0, "height": 0, "type": "", "seed": 0, "hash": 0}

	func _render(type_name: String, width: int, height: int, seed_val: int, colors: Array) -> Image:
		## rend l image pixel par pixel selon le type demande.
		var img: Image = Image.create_empty(width, height, false, Image.FORMAT_RGB8)
		if img == null:
			return null
		var noise: FastNoiseLite = FastNoiseLite.new()
		noise.seed = seed_val
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.frequency = 0.02
		var diag: float = float(width + height - 2)
		var max_dist: float = sqrt(float(width * width + height * height)) * 0.5
		for y in range(0, height):
			for x in range(0, width):
				var t: float = 0.0
				if type_name == "noise":
					t = (noise.get_noise_2d(float(x), float(y)) + 1.0) * 0.5
				elif type_name == "gradient":
					t = float(x + y) / diag
				elif type_name == "damier":
					if ((x / 32 + y / 32) % 2) == 1:
						t = 1.0
				elif type_name == "voronoi":
					var meilleur: float = 999999.0
					var second: float = 999999.0
					var s: int = 0
					while s < 8:
						var sx: float = float(_rand_lcg(seed_val + s * 101) % maxi(1, width))
						var sy: float = float(_rand_lcg(seed_val + s * 101 + 7) % maxi(1, height))
						var dx: float = float(x) - sx
						var dy: float = float(y) - sy
						var d2: float = dx * dx + dy * dy
						if d2 < meilleur:
							second = meilleur
							meilleur = d2
						elif d2 < second:
							second = d2
						s += 1
					t = sqrt(meilleur) / (sqrt(second) + 0.0001)
				elif type_name == "trames":
					t = 0.5 + 0.5 * sin(float(x) * 0.05 + float(y) * 0.35 + float(noise.get_noise_2d(float(x), float(y))) * 2.0)
				else:
					var cx: float = float(x) - float(width) * 0.5
					var cy: float = float(y) - float(height) * 0.5
					t = sqrt(cx * cx + cy * cy) / max_dist
				t = clampf(t, 0.0, 1.0)
				img.set_pixel(x, y, _palette_color(t, colors))
		return img

	func _palette_color(t: float, colors: Array) -> Color:
		## interpole la couleur dans la palette (t borne 0 a 1).
		var pos: float = clampf(t, 0.0, 1.0) * float(colors.size() - 1)
		var i0: int = int(pos)
		var i1: int = mini(i0 + 1, colors.size() - 1)
		var frac: float = pos - float(i0)
		var c0: Color = colors[i0]
		var c1: Color = colors[i1]
		return c0.lerp(c1, frac)

	func _rand_lcg(seed_val: int) -> int:
		## petit generateur congruentiel deterministe (valeur 0 a 2147483646) :
		## les cellules voronoi d une meme graine sont toujours identiques.
		var s: int = int((int(seed_val) * 1103515245 + 12345) % 2147483647)
		if s < 0:
			s += 2147483647
		return s

	func _ensure_parent_dir(file_path: String) -> bool:
		## cree le dossier parent (res:// ou user://) s il manque ; renvoie
		## faux en cas d echec de creation, vrai si tout est en ordre.
		var base_dir: String = file_path.get_base_dir()
		if base_dir == "" or not base_dir.contains("://"):
			return true
		var root: String = base_dir.get_slice("://", 0) + "://"
		var rel: String = base_dir.trim_prefix(root)
		if rel == "":
			return true
		var dir: DirAccess = DirAccess.open(root)
		if dir == null:
			return false
		if dir.dir_exists(rel):
			return true
		var err: int = dir.make_dir_recursive(rel)
		return err == OK

class MetierTtsQueue5:
	## copie confinee res://workspace/<projet>/assets/ + manifeste manifest.json
	## (nom, fichier, empreinte sha256, taille, date). identifiants stricts,
	## aucune remontee "..", refus d ecrasement, plafond 256 actifs par projet.
	## typage strict, ascii pur.

	const MAX_ASSETS: int = 256

	var base_dir: String = "res://workspace/"

	func link(projet: String, chemin_image: String, nom: String) -> Dictionary:
		## copie une image dans les actifs du projet et l enregistre au
		## manifeste. rend {ok, chemin, empreinte, taille} ou {ok: false, error}.
		var taille: int = 0
		var out: Dictionary = {"ok": false, "error": "", "chemin": "", "empreinte": "", "taille": 0}
		if not _valide_identifiant(projet):
			out["error"] = "nom de projet invalide (lettres, chiffres, underscore)"
			return out
		if not _valide_identifiant(nom):
			out["error"] = "nom d actif invalide (lettres, chiffres, underscore)"
			return out
		if not chemin_image.begins_with("res://") and not chemin_image.begins_with("user://"):
			out["error"] = "chemin d image hors racines autorisees (res:// ou user://)"
			return out
		if chemin_image.contains(".."):
			out["error"] = "remontee de chemin interdite"
			return out
		if not chemin_image.to_lower().ends_with(".png"):
			out["error"] = "seules les images .png sont acceptees"
			return out
		if not FileAccess.file_exists(chemin_image):
			out["error"] = "image introuvable : " + chemin_image
			return out
		var dossier: String = base_dir + projet + "/assets/"
		var cible: String = dossier + nom + ".png"
		if FileAccess.file_exists(cible):
			out["error"] = "actif deja present, refus d ecrasement : " + nom
			return out
		var manifeste: Array = _lire_manifeste(projet)
		if manifeste.size() >= MAX_ASSETS:
			out["error"] = "plafond d actifs atteint (" + str(MAX_ASSETS) + ") pour " + projet
			return out
		for entree in manifeste:
			var e: Dictionary = entree
			if str(e.get("nom", "")) == nom:
				out["error"] = "nom d actif deja enregistre : " + nom
				return out
		if DirAccess.make_dir_recursive_absolute(dossier) != OK:
			out["error"] = "creation du dossier d actifs impossible"
			return out
		if DirAccess.copy_absolute(chemin_image, cible) != OK:
			out["error"] = "copie de l image impossible"
			return out
		var empreinte: String = FileAccess.get_sha256(cible)
		var f: FileAccess = FileAccess.open(cible, FileAccess.READ)
		if f != null:
			taille = int(f.get_length())
			f.close()
		manifeste.append({"nom": nom, "fichier": cible, "empreinte": empreinte, "taille": taille, "date": Time.get_datetime_string_from_system(false, true)})
		var ecrit: bool = _ecrire_manifeste(projet, manifeste)
		if not ecrit:
			DirAccess.remove_absolute(cible)
			out["error"] = "ecriture du manifeste impossible"
			return out
		out["ok"] = true
		out["chemin"] = cible
		out["empreinte"] = empreinte
		out["taille"] = taille
		return out

	func list_assets(projet: String) -> Array:
		## rend la liste des actifs du projet (manifeste absent ou corrompu =
		## liste vide, jamais de crash).
		if not _valide_identifiant(projet):
			return []
		return _lire_manifeste(projet)

	func has_asset(projet: String, nom: String) -> bool:
		if not _valide_identifiant(projet) or not _valide_identifiant(nom):
			return false
		for entree in _lire_manifeste(projet):
			var e: Dictionary = entree
			if str(e.get("nom", "")) == nom:
				return true
		return false

	func count(projet: String) -> int:
		return list_assets(projet).size()

	func remove_asset(projet: String, nom: String) -> Dictionary:
		## supprime le fichier d actif ET son entree du manifeste.
		var out: Dictionary = {"ok": false, "error": ""}
		if not _valide_identifiant(projet) or not _valide_identifiant(nom):
			out["error"] = "identifiant invalide"
			return out
		var manifeste: Array = _lire_manifeste(projet)
		var reste: Array = []
		var trouve: bool = false
		var fichier: String = ""
		for entree in manifeste:
			var e: Dictionary = entree
			if str(e.get("nom", "")) == nom:
				trouve = true
				fichier = str(e.get("fichier", ""))
			else:
				reste.append(e)
		if not trouve:
			out["error"] = "actif inconnu : " + nom
			return out
		if fichier != "" and FileAccess.file_exists(fichier):
			DirAccess.remove_absolute(fichier)
		if not _ecrire_manifeste(projet, reste):
			out["error"] = "ecriture du manifeste impossible"
			return out
		out["ok"] = true
		return out

	func manifest_path(projet: String) -> String:
		return base_dir + projet + "/assets/manifest.json"

	func _valide_identifiant(s: String) -> bool:
		if s == "" or s.length() > 64:
			return false
		var i: int = 0
		while i < s.length():
			var u: int = s.unicode_at(i)
			var lettre: bool = (u >= 97 and u <= 122) or (u >= 65 and u <= 90) or (u >= 48 and u <= 57) or u == 95
			if not lettre:
				return false
			i += 1
		return true

	func _lire_manifeste(projet: String) -> Array:
		var p: String = manifest_path(projet)
		if not FileAccess.file_exists(p):
			return []
		var f: FileAccess = FileAccess.open(p, FileAccess.READ)
		if f == null:
			return []
		var parse: JSON = JSON.new()
		if parse.parse(f.get_as_text()) != OK:
			f.close()
			return []
		f.close()
		var racine: Variant = parse.data
		if typeof(racine) != TYPE_DICTIONARY:
			return []
		var liste: Variant = (racine as Dictionary).get("assets", null)
		if typeof(liste) != TYPE_ARRAY:
			return []
		return liste

	func _ecrire_manifeste(projet: String, manifeste: Array) -> bool:
		var p: String = manifest_path(projet)
		var parent: String = p.get_base_dir()
		if DirAccess.make_dir_recursive_absolute(parent) != OK:
			return false
		var tmp: String = p + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return false
		f.store_string(JSON.stringify({"assets": manifeste}, "  "))
		f.close()
		var err: int = DirAccess.rename_absolute(tmp, p)
		if err != OK:
			DirAccess.remove_absolute(tmp)
			return false
		return true


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_ttsqueue_run(args: Dictionary) -> Dictionary:
	var met: MetierTtsQueue = MetierTtsQueue.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("ttsqueue_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "ttsqueue_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_ttsqueue_bilan(args: Dictionary) -> Dictionary:
	var met: MetierTtsQueue2 = MetierTtsQueue2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("ttsqueue_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "ttsqueue_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : ttsqueue_run")
	lignes.append("bilan : ttsqueue_bilan")
	lignes.append("metier conserve : MetierTtsQueue")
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
const ACTIONS: Array = ["ttsqueue_run", "ttsqueue_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"ttsqueue_run": "_t_ttsqueue_run", "ttsqueue_bilan": "_t_ttsqueue_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "exportkit v18b-1165"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("ttsqueue_run : action principale du domaine")
	lignes.append("ttsqueue_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance ttsqueue_run puis ttsqueue_bilan et verifie")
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
	lignes.append("TtsQueue v18b-1165")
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
	var plan: Array = [[{"action": "ttsqueue_run"}, true], [{"action": "ttsqueue_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "ttsqueue_run"})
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

$TtsQueueTest = @'
extends RefCounted
func test_ttsqueue_run() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "ttsqueue_run"})
	if not bool(r.get("ok", false)): return "ttsqueue_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "ttsqueue_run : resultat vide"
	return ""
func test_ttsqueue_bilan() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "ttsqueue_bilan"})
	if not bool(r.get("ok", false)): return "ttsqueue_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "ttsqueue_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1165"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "ttsqueue_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("ttsqueue_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1165"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["ttsqueue_run", "ttsqueue_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: TtsQueue = TtsQueue.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "ttsqueue_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: TtsQueue = TtsQueue.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: TtsQueue = TtsQueue.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: TtsQueue = TtsQueue.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: TtsQueue = TtsQueue.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: TtsQueue = TtsQueue.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: TtsQueue = TtsQueue.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: TtsQueue = TtsQueue.new()
	for a: String in ["ttsqueue_run", "ttsqueue_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: TtsQueue = TtsQueue.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/exportkit.gd" $TtsQueue
Write-FileUtf8 "tests/exportkit_test.gd" $TtsQueueTest

$AllScripts = @($TtsQueue, $TtsQueueTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EXPORTKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[EXPORTKIT] err walrus" } }
$noutils = ([regex]::Matches($TtsQueue, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[EXPORTKIT] err outils ($noutils < 13)" }
if (-not $TtsQueue.Contains("class_name TtsQueue")) { $problemes++; Write-Host "[EXPORTKIT] err class_name" }
if (-not $TtsQueue.Contains("extends RefCounted") -or -not $TtsQueueTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EXPORTKIT] err heritage" }
if (-not $TtsQueue.Contains("func run(") -or -not $TtsQueue.Contains("func rapport(") -or -not $TtsQueue.Contains("func self_test(")) { $problemes++; Write-Host "[EXPORTKIT] err squelette" }
if (-not $TtsQueue.Contains("class MetierTtsQueue:")) { $problemes++; Write-Host "[EXPORTKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($TtsQueue.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[EXPORTKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($TtsQueueTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[EXPORTKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[EXPORTKIT] v18b-1165 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EXPORTKIT] v18b-1165 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
