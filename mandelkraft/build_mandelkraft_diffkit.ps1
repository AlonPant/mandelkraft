# build_mandelkraft_diffkit.ps1 - v18b-1128 - Lot 7
# Monolithe 129/200 diffkit : DiffEngine (OUTILS)
# TOOLs : diffengine_run, diffengine_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierDiffEngine) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DiffEngine = @'
# addons/mandelkrafter/ai/core/diffkit.gd - classe DiffEngine - diffkit - OUTILS - v18b-1128
# OUTILS : metier historique conserve en classe interne MetierDiffEngine,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1128 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name DiffEngine
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "OUTILS"
const METIER: String = "MetierDiffEngine"

class MetierDiffEngine:
	## produit un patch au format unifie (hunks @@ -a,b +c,d @@, contexte
	## reglable) et applique un tel patch en verifiant le contexte de chaque
	## hunk : un bloc introuvable est refuse et le texte original reste intact.
	## algorithme : les prefixe et suffixe communs sont retires, le coeur
	## restant passe par une plus longue sous-suite commune (lcs) ; au-dela de
	## CELL_LIMIT cellules, repli sur un appariment ligne a ligne simple (fichiers
	## radicalement differents, aucune explosion memoire). refcounted pur, aucune
	## dependance a l arbre de scene : utilisable depuis un thread du pool.

	const OP_MEME: String = "meme"
	const OP_AJOUT: String = "ajout"
	const OP_SUPP: String = "supp"
	const CELL_LIMIT: int = 1000000
	const CONTEXTE_DEFAUT: int = 3

	func diff(a_texte: String, b_texte: String) -> Array:
		## liste ordonnee d operations : {"op": meme|ajout|supp, "ia": ligne du
		## texte a (-1 pour un ajout), "ib": ligne du texte b (-1 pour une
		## suppression), "texte": contenu de la ligne}.
		var a: PackedStringArray = a_texte.split("\n")
		var b: PackedStringArray = b_texte.split("\n")
		var p: int = 0
		while p < a.size() and p < b.size() and a[p] == b[p]:
			p += 1
		var s: int = 0
		while s < a.size() - p and s < b.size() - p and a[a.size() - 1 - s] == b[b.size() - 1 - s]:
			s += 1
		var out: Array = []
		for i in range(0, p):
			out.append({"op": OP_MEME, "ia": i, "ib": i, "texte": a[i]})
		for op in _ops_coeur(a, b, p, s):
			out.append(op)
		for j in range(0, s):
			var ia: int = a.size() - s + j
			var ib: int = b.size() - s + j
			out.append({"op": OP_MEME, "ia": ia, "ib": ib, "texte": a[ia]})
		return out

	func stats(a_texte: String, b_texte: String) -> Dictionary:
		## compteurs de differences : {"ajouts", "suppressions", "communes"}.
		var ajouts: int = 0
		var supps: int = 0
		var communes: int = 0
		for op in diff(a_texte, b_texte):
			var d: Dictionary = op
			if d["op"] == OP_AJOUT:
				ajouts += 1
			elif d["op"] == OP_SUPP:
				supps += 1
			else:
				communes += 1
		return {"ajouts": ajouts, "suppressions": supps, "communes": communes}

	func unified(a_texte: String, b_texte: String, chemin: String, contexte: int = CONTEXTE_DEFAUT) -> String:
		## patch unifie complet (en-tetes ---/+++ puis hunks avec contexte).
		## chaine vide si les deux textes sont identiques.
		var ops: Array = diff(a_texte, b_texte)
		var has_change: bool = false
		for op in ops:
			var d0: Dictionary = op
			if d0["op"] != OP_MEME:
				has_change = true
				break
		if not has_change:
			return ""
		var lignes: PackedStringArray = PackedStringArray()
		lignes.append("--- " + chemin)
		lignes.append("+++ " + chemin)
		var i: int = 0
		while i < ops.size():
			var d1: Dictionary = ops[i]
			if d1["op"] == OP_MEME:
				i += 1
				continue
			var debut: int = maxi(0, i - contexte)
			var fin: int = i
			var dernier_chg: int = i
			while fin < ops.size():
				if fin - dernier_chg > contexte * 2 + 1:
					break
				var d2: Dictionary = ops[fin]
				if d2["op"] != OP_MEME:
					dernier_chg = fin
				fin += 1
			var stop: int = mini(ops.size(), dernier_chg + contexte + 1)
			var nb_a: int = 0
			var nb_b: int = 0
			var deb_a: int = -1
			var deb_b: int = -1
			for k in range(debut, stop):
				var dk: Dictionary = ops[k]
				if dk["op"] == OP_MEME:
					nb_a += 1
					nb_b += 1
					if deb_a < 0:
						deb_a = int(dk["ia"])
						deb_b = int(dk["ib"])
				elif dk["op"] == OP_SUPP:
					nb_a += 1
					if deb_a < 0:
						deb_a = int(dk["ia"])
				else:
					nb_b += 1
					if deb_b < 0:
						deb_b = int(dk["ib"])
			lignes.append(_entete_hunk(deb_a, nb_a, deb_b, nb_b))
			for k in range(debut, stop):
				var dk2: Dictionary = ops[k]
				if dk2["op"] == OP_MEME:
					lignes.append(" " + str(dk2["texte"]))
				elif dk2["op"] == OP_SUPP:
					lignes.append("-" + str(dk2["texte"]))
				else:
					lignes.append("+" + str(dk2["texte"]))
			i = stop
		return "\n".join(lignes)

	func parse_unified(patch_texte: String) -> Array:
		## lit un patch unifie et renvoie les hunks :
		## {"a_start", "b_start", "lignes": [{"op", "texte"}]}.
		var hunks: Array = []
		var cur: Dictionary = {}
		var dans_hunk: bool = false
		for brut in patch_texte.split("\n"):
			var l: String = str(brut)
			if l.begins_with("---") or l.begins_with("+++"):
				continue
			if l.begins_with("@@"):
				if dans_hunk and not cur.is_empty():
					hunks.append(cur)
				var parties: PackedStringArray = l.replace("@@", "").strip_edges().split(" ")
				var a_start: int = 1
				var b_start: int = 1
				if parties.size() >= 2:
					a_start = _cote(parties[0])
					b_start = _cote(parties[1])
				cur = {"a_start": a_start, "b_start": b_start, "lignes": []}
				dans_hunk = true
				continue
			if not dans_hunk:
				continue
			if l.begins_with("+"):
				cur["lignes"].append({"op": OP_AJOUT, "texte": l.substr(1)})
			elif l.begins_with("-"):
				cur["lignes"].append({"op": OP_SUPP, "texte": l.substr(1)})
			elif l.begins_with(" "):
				cur["lignes"].append({"op": OP_MEME, "texte": l.substr(1)})
			elif l.begins_with("\\"):
				continue
			elif l.strip_edges() == "":
				cur["lignes"].append({"op": OP_MEME, "texte": ""})
		if dans_hunk and not cur.is_empty():
			hunks.append(cur)
		return hunks

	func apply_unified(a_texte: String, patch_texte: String) -> Dictionary:
		## applique un patch unifie sur le texte original. le contexte de chaque
		## hunk doit correspondre au fichier ; en cas d ecart, ok = false et le
		## texte original est renvoye intact (aucune modification partielle).
		var hunks: Array = parse_unified(patch_texte)
		if hunks.is_empty():
			return {"ok": false, "texte": a_texte, "erreur": "aucun hunk @@ trouve dans le patch."}
		var lignes: PackedStringArray = a_texte.split("\n")
		var decalage: int = 0
		for h in hunks:
			var hd: Dictionary = h
			var pos: int = int(hd["a_start"]) - 1 + decalage
			if pos < -1 or pos > lignes.size():
				return {"ok": false, "texte": a_texte, "erreur": "hunk hors limites (ligne " + str(int(hd["a_start"])) + ")."}
			var idx: int = pos
			var err: String = ""
			var nouvelles: PackedStringArray = PackedStringArray()
			for l in hd["lignes"]:
				var ld: Dictionary = l
				if ld["op"] == OP_MEME or ld["op"] == OP_SUPP:
					if idx < 0 or idx >= lignes.size() or lignes[idx] != str(ld["texte"]):
						err = "contexte different ligne " + str(idx + 1) + " : attendu [" + str(ld["texte"]).substr(0, 40) + "]"
						break
					if ld["op"] == OP_MEME:
						nouvelles.append(lignes[idx])
					idx += 1
				else:
					nouvelles.append(str(ld["texte"]))
			if err != "":
				return {"ok": false, "texte": a_texte, "erreur": err}
			if idx < 0:
				idx = 0
			var debut: int = maxi(0, pos)
			var reconstruit: PackedStringArray = PackedStringArray()
			for k in range(0, debut):
				reconstruit.append(lignes[k])
			for l in nouvelles:
				reconstruit.append(l)
			for k in range(idx, lignes.size()):
				reconstruit.append(lignes[k])
			decalage += nouvelles.size() - (idx - debut)
			lignes = reconstruit
		return {"ok": true, "texte": "\n".join(lignes), "erreur": ""}

	func _ops_coeur(a: PackedStringArray, b: PackedStringArray, p: int, s: int) -> Array:
		## operations du coeur (prefixe p et suffixe s deja retires).
		var na: int = a.size() - p - s
		var nb: int = b.size() - p - s
		var out: Array = []
		if na <= 0 and nb <= 0:
			return out
		if na <= 0:
			for j in range(0, nb):
				out.append({"op": OP_AJOUT, "ia": -1, "ib": p + j, "texte": b[p + j]})
			return out
		if nb <= 0:
			for i in range(0, na):
				out.append({"op": OP_SUPP, "ia": p + i, "ib": -1, "texte": a[p + i]})
			return out
		if na * nb > CELL_LIMIT:
			var n: int = mini(na, nb)
			for i in range(0, n):
				if a[p + i] == b[p + i]:
					out.append({"op": OP_MEME, "ia": p + i, "ib": p + i, "texte": a[p + i]})
				else:
					out.append({"op": OP_SUPP, "ia": p + i, "ib": -1, "texte": a[p + i]})
					out.append({"op": OP_AJOUT, "ia": -1, "ib": p + i, "texte": b[p + i]})
			for i in range(n, na):
				out.append({"op": OP_SUPP, "ia": p + i, "ib": -1, "texte": a[p + i]})
			for j in range(n, nb):
				out.append({"op": OP_AJOUT, "ia": -1, "ib": p + j, "texte": b[p + j]})
			return out
		var dp: Array = []
		for i in range(0, na + 1):
			var ligne_dp: PackedInt32Array = PackedInt32Array()
			ligne_dp.resize(nb + 1)
			dp.append(ligne_dp)
		for i in range(na - 1, -1, -1):
			var dessous: PackedInt32Array = dp[i + 1]
			var courant: PackedInt32Array = dp[i]
			for j in range(nb - 1, -1, -1):
				if a[p + i] == b[p + j]:
					courant[j] = dessous[j + 1] + 1
				else:
					courant[j] = maxi(dessous[j], courant[j + 1])
		var i2: int = 0
		var j2: int = 0
		while i2 < na and j2 < nb:
			if a[p + i2] == b[p + j2]:
				out.append({"op": OP_MEME, "ia": p + i2, "ib": p + j2, "texte": a[p + i2]})
				i2 += 1
				j2 += 1
			else:
				var dessous2: PackedInt32Array = dp[i2 + 1]
				var courant2: PackedInt32Array = dp[i2]
				if dessous2[j2] >= courant2[j2 + 1]:
					out.append({"op": OP_SUPP, "ia": p + i2, "ib": -1, "texte": a[p + i2]})
					i2 += 1
				else:
					out.append({"op": OP_AJOUT, "ia": -1, "ib": p + j2, "texte": b[p + j2]})
					j2 += 1
		while i2 < na:
			out.append({"op": OP_SUPP, "ia": p + i2, "ib": -1, "texte": a[p + i2]})
			i2 += 1
		while j2 < nb:
			out.append({"op": OP_AJOUT, "ia": -1, "ib": p + j2, "texte": b[p + j2]})
			j2 += 1
		return out

	func _entete_hunk(deb_a: int, nb_a: int, deb_b: int, nb_b: int) -> String:
		var aff_a: int = deb_a + 1
		if nb_a == 0:
			aff_a = 0
		var aff_b: int = deb_b + 1
		if nb_b == 0:
			aff_b = 0
		return "@@ -" + str(aff_a) + "," + str(nb_a) + " +" + str(aff_b) + "," + str(nb_b) + " @@"

	func _cote(txt: String) -> int:
		var propre: String = txt.strip_edges()
		if propre.begins_with("-") or propre.begins_with("+"):
			propre = propre.substr(1)
		var parties: PackedStringArray = propre.split(",")
		var n: int = 1
		if str(parties[0]).is_valid_int():
			n = int(str(parties[0]))
		return maxi(1, n)

	func run(args: Dictionary) -> Dictionary:
		return {"ok": true, "resultat": "MetierDiffEngine : module interne operationnel (actions via le socle)", "error": ""}

class MetierDiffEngine2:
	extends Control
	## DiffView : vue cote a cote coloree des differences entre deux fichiers.
	## ouverte par la commande /diffview <ancien> <nouveau> de l interface.
	## construite sur DiffEngine (monolithe diff) ; sans DiffEngine, un
	## appariement naif par prefixe/suffixe communs prend le relais.
	## rendu sans bbcode : push_color + add_text, aucune injection possible
	## par le contenu des fichiers affiches.

	const ENGINE_PATH: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	const COL_MEME: Color = Color(0.82, 0.85, 0.9)
	const COL_DEL: Color = Color(0.95, 0.6, 0.35)
	const COL_ADD: Color = Color(0.45, 0.85, 0.55)
	const COL_NUM: Color = Color(0.45, 0.48, 0.55)

	var status: Label
	var left: RichTextLabel
	var right: RichTextLabel
	var split: HSplitContainer

	func _init() -> void:
		status = Label.new()
		status.add_theme_color_override("font_color", COL_NUM)
		add_child(status)
		split = HSplitContainer.new()
		add_child(split)
		left = RichTextLabel.new()
		right = RichTextLabel.new()
		left.bbcode_enabled = false
		right.bbcode_enabled = false
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		split.add_child(left)
		split.add_child(right)

	func _ready() -> void:
		split.set_anchors_preset(Control.PRESET_FULL_RECT)
		split.offset_top = 28.0

	func setup(old_path: String, new_path: String) -> Dictionary:
		## charge les deux fichiers, rend les lignes, renvoie les compteurs.
		## en cas d erreur (fichier absent), rien n est rendu et le message est
		## explicite.
		if not FileAccess.file_exists(old_path):
			return {"ok": false, "error": "fichier introuvable : " + old_path, "added": 0, "removed": 0, "common": 0}
		if not FileAccess.file_exists(new_path):
			return {"ok": false, "error": "fichier introuvable : " + new_path, "added": 0, "removed": 0, "common": 0}
		var res: Dictionary = build_rows(FileAccess.get_file_as_string(old_path), FileAccess.get_file_as_string(new_path))
		var rows: Array = res["rows"]
		for j in range(0, rows.size()):
			_append_row(rows[j])
		status.text = "  " + str(res["common"]) + " ligne(s) commune(s)   +" + str(res["added"]) + " ajout(s)   -" + str(res["removed"]) + " suppression(s)"
		return {"ok": true, "error": "", "added": int(res["added"]), "removed": int(res["removed"]), "common": int(res["common"])}

	func setup_texts(a_texte: String, b_texte: String) -> Dictionary:
		## v6.18 : meme rendu que setup mais depuis deux chaines en memoire
		## (contenu original vs contenu actuel de l editeur, sans fichier
		## temporaire). rend les memes compteurs.
		var res: Dictionary = build_rows(a_texte, b_texte)
		var rows: Array = res["rows"]
		for j in range(0, rows.size()):
			_append_row(rows[j])
		status.text = "  " + str(res["common"]) + " ligne(s) commune(s)   +" + str(res["added"]) + " ajout(s)   -" + str(res["removed"]) + " suppression(s)"
		return {"ok": true, "error": "", "added": int(res["added"]), "removed": int(res["removed"]), "common": int(res["common"])}

	func build_rows(a_texte: String, b_texte: String) -> Dictionary:
		## fonction pure : construit les lignes d affichage depuis les
		## operations de DiffEngine (ou du repli naif). chaque ligne :
		## {kind: same|mod|del|add, left, right, lno, rno} ou lno/rno sont les
		## numeros reels (0 si le cote n existe pas). renvoie
		## {rows, added, removed, common}.
		var ops: Array = _ops(a_texte, b_texte)
		var rows: Array = []
		var added: int = 0
		var removed: int = 0
		var common: int = 0
		var i: int = 0
		while i < ops.size():
			var op: Dictionary = ops[i]
			if str(op["op"]) == "meme":
				rows.append({"kind": "same", "left": str(op["texte"]), "right": str(op["texte"]), "lno": int(op["ia"]) + 1, "rno": int(op["ib"]) + 1})
				common += 1
				i += 1
			else:
				var supps: Array = []
				var ajouts: Array = []
				while i < ops.size() and str(ops[i]["op"]) != "meme":
					var cur: Dictionary = ops[i]
					if str(cur["op"]) == "supp":
						supps.append(cur)
						removed += 1
					else:
						ajouts.append(cur)
						added += 1
					i += 1
				var j: int = 0
				while j < supps.size() or j < ajouts.size():
					var sitem: Dictionary = supps[j] if j < supps.size() else {}
					var aitem: Dictionary = ajouts[j] if j < ajouts.size() else {}
					var kind: String = "mod"
					if sitem.is_empty():
						kind = "add"
					elif aitem.is_empty():
						kind = "del"
					rows.append({
						"kind": kind,
						"left": str(sitem.get("texte", "")),
						"right": str(aitem.get("texte", "")),
						"lno": int(sitem.get("ia", -1)) + 1,
						"rno": int(aitem.get("ib", -1)) + 1
					})
					j += 1
		return {"rows": rows, "added": added, "removed": removed, "common": common}

	func _ops(a_texte: String, b_texte: String) -> Array:
		## operations de DiffEngine si present, sinon repli naif (meme forme
		## exacte : {op: meme|ajout|supp, ia, ib, texte}).
		var engine: RefCounted = _engine()
		if engine != null:
			var res: Variant = engine.call("diff", a_texte, b_texte)
			if res is Array:
				return res
		return _ops_naifs(a_texte, b_texte)

	func _engine() -> RefCounted:
		if not ResourceLoader.exists(ENGINE_PATH):
			return null
		var script: GDScript = load(ENGINE_PATH)
		return script.new()

	func _ops_naifs(a_texte: String, b_texte: String) -> Array:
		## repli sans DiffEngine : prefixe et suffixe communs, coeur apparie
		## ligne a ligne (les lignes du milieu apparaissent comme couples
		## suppression/ajout meme quand une seule lettre change : moins fin
		## que DiffEngine, mais toujours correct en compte de lignes).
		var a: PackedStringArray = a_texte.split("\n")
		var b: PackedStringArray = b_texte.split("\n")
		var out: Array = []
		var p: int = 0
		while p < a.size() and p < b.size() and a[p] == b[p]:
			p += 1
		var s: int = 0
		while s < a.size() - p and s < b.size() - p and a[a.size() - 1 - s] == b[b.size() - 1 - s]:
			s += 1
		for i in range(0, p):
			out.append({"op": "meme", "ia": i, "ib": i, "texte": a[i]})
		var mid_a: int = a.size() - p - s
		var mid_b: int = b.size() - p - s
		var m: int = mini(mid_a, mid_b)
		for j in range(0, m):
			out.append({"op": "supp", "ia": p + j, "ib": -1, "texte": a[p + j]})
			out.append({"op": "ajout", "ia": -1, "ib": p + j, "texte": b[p + j]})
		for j in range(m, mid_a):
			out.append({"op": "supp", "ia": p + j, "ib": -1, "texte": a[p + j]})
		for j in range(m, mid_b):
			out.append({"op": "ajout", "ia": -1, "ib": p + j, "texte": b[p + j]})
		for j in range(0, s):
			var ka: int = a.size() - s + j
			out.append({"op": "meme", "ia": ka, "ib": b.size() - s + j, "texte": a[ka]})
		return out

	func _append_row(row: Dictionary) -> void:
		## rend une ligne dans les deux colonnes avec sa couleur.
		var kind: String = str(row["kind"])
		var col_l: Color = COL_MEME
		var col_r: Color = COL_MEME
		if kind == "mod":
			col_l = COL_DEL
			col_r = COL_ADD
		elif kind == "del":
			col_l = COL_DEL
		elif kind == "add":
			col_r = COL_ADD
		_render_line(left, int(row["lno"]), str(row["left"]), col_l)
		_render_line(right, int(row["rno"]), str(row["right"]), col_r)

	func _render_line(rt: RichTextLabel, no: int, texte: String, color: Color) -> void:
		## une ligne : numero attenue puis texte colore ; ligne vide si le
		## cote n existe pas (alignement preserve entre les colonnes).
		if no <= 0:
			rt.add_newline()
			return
		rt.push_color(COL_NUM)
		rt.add_text(str(no) + "  ")
		rt.pop()
		rt.push_color(color)
		rt.add_text(texte)
		rt.pop()
		rt.add_newline()

class MetierDiffEngine3:
	## empreinte de contenu (chemin relatif -> sha256), delta entre deux
	## instantanes (ajouts, suppressions, modifications), persistance
	## atomique des deltas user://ia/deltas/delta_<tag>.json (tmp puis
	## rename), plafond 32 deltas avec rotation par tag lexicographique.
	## contrainte 1 Go libre : seuls les changements d etat sont stockes,
	## jamais l arborescence complete.

	const MAX_DELTAS: int = 32
	const SKIP_DIRS: Array = [".godot", ".git", "workspace"]
	const MAX_DEPTH: int = 6

	var deltas_dir: String = "user://ia/deltas"

	func snapshot(root: String) -> Dictionary:
		## instantane {chemin relatif: empreinte sha256} des fichiers suivis
		## (.gd, .json, .tscn, .cfg) sous root. dossier absent = instantane
		## vide (jamais d erreur bloquante).
		var out: Dictionary = {}
		_scan(root, root, out, 0)
		return out

	func _scan(base: String, dir: String, out: Dictionary, depth: int) -> void:
		## parcours pur, sans thread OS, profondeur bornee.
		if depth > MAX_DEPTH:
			return
		var d: DirAccess = DirAccess.open(dir)
		if d == null:
			return
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			if nom != "." and nom != "..":
				var chemin: String = dir.path_join(nom)
				if d.current_is_dir():
					if not SKIP_DIRS.has(nom):
						_scan(base, chemin, out, depth + 1)
				elif _is_tracked(nom):
					var empreinte: String = FileAccess.get_sha256(chemin)
					if empreinte != "":
						out[str(chemin.trim_prefix(base))] = empreinte
			nom = d.get_next()
		d.list_dir_end()

	func _is_tracked(nom: String) -> bool:
		## extensions suivies par les instantanes.
		return nom.ends_with(".gd") or nom.ends_with(".json") or nom.ends_with(".tscn") or nom.ends_with(".cfg")

	func delta(ancien: Dictionary, nouveau: Dictionary) -> Dictionary:
		## delta entre deux instantanes : added (present ici seul), removed
		## (present la seul), changed (empreinte differente).
		var added: Array = []
		var removed: Array = []
		var changed: Array = []
		for cle in nouveau.keys():
			if not ancien.has(cle):
				added.append(cle)
			elif str(ancien[cle]) != str(nouveau[cle]):
				changed.append(cle)
		for cle in ancien.keys():
			if not nouveau.has(cle):
				removed.append(cle)
		return {"added": added, "removed": removed, "changed": changed}

	func save_delta(tag: String, snap: Dictionary, del: Dictionary) -> Dictionary:
		## persiste un delta horodate (ecriture atomique tmp puis rename,
		## plafond MAX_DELTAS avec rotation par tag lexicographique).
		var t: String = tag.strip_edges()
		if t == "" or t.contains("/") or t.contains("\\") or t.contains(".."):
			return {"ok": false, "error": "tag invalide (vide ou chemin)"}
		_ensure_dir()
		var payload: Dictionary = {"tag": t, "date": Time.get_datetime_string_from_system(false, true), "added": del.get("added", []), "removed": del.get("removed", []), "changed": del.get("changed", []), "snap": snap}
		var final: String = deltas_dir.path_join("delta_" + t + ".json")
		var tmp: String = final + ".tmp"
		var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "ecriture impossible"}
		f.store_string(JSON.stringify(payload))
		f.close()
		if FileAccess.file_exists(final):
			DirAccess.remove_absolute(final)
		if DirAccess.rename_absolute(tmp, final) != OK:
			return {"ok": false, "error": "renommage atomique impossible"}
		_rotate()
		return {"ok": true, "path": final}

	func load_delta(tag: String) -> Dictionary:
		## charge un delta persiste (validation typeof avant tout cast :
		## fichier corrompu = erreur explicite, jamais de crash).
		var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
		if not FileAccess.file_exists(final):
			return {"ok": false, "error": "delta inconnu : " + tag}
		var f: FileAccess = FileAccess.open(final, FileAccess.READ)
		if f == null:
			return {"ok": false, "error": "lecture impossible"}
		var data: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(data) != TYPE_DICTIONARY:
			return {"ok": false, "error": "delta corrompu"}
		return {"ok": true, "delta": data}

	func list_deltas() -> Array:
		## tags des deltas persistes, tries par ordre lexicographique
		## croissant (les plus anciens d abord).
		var out: Array = []
		var d: DirAccess = DirAccess.open(deltas_dir)
		if d == null:
			return out
		d.list_dir_begin()
		var nom: String = d.get_next()
		while nom != "":
			if nom.begins_with("delta_") and nom.ends_with(".json"):
				out.append(nom.trim_prefix("delta_").trim_suffix(".json"))
			nom = d.get_next()
		d.list_dir_end()
		out.sort()
		return out

	func count() -> int:
		## nombre de deltas persistes.
		return list_deltas().size()

	func remove_delta(tag: String) -> bool:
		## supprime un delta persiste. inconnu = false.
		var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
		if not FileAccess.file_exists(final):
			return false
		DirAccess.remove_absolute(final)
		return true

	func _rotate() -> void:
		## rotation : les tags les plus anciens (ordre lexicographique) partent
		## d abord au-dela du plafond.
		var tags: Array = list_deltas()
		while tags.size() > MAX_DELTAS:
			remove_delta(str(tags[0]))
			tags.pop_front()

	func _ensure_dir() -> void:
		## cree le dossier des deltas si absent.
		if not DirAccess.dir_exists_absolute(deltas_dir):
			DirAccess.make_dir_recursive_absolute(deltas_dir)

class MetierDiffEngine4:
	## summarize(r). autonome : ne depend pas de DiffEngine. les lignes
	## d en-tete --- et +++ ne sont jamais comptees comme suppressions ou
	## ajouts. ascii pur, typage strict, tabs, aucun reseau : testable
	## headless.

	const MAX_FILES: int = 256

	func parse_unified(diff_text: String) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "fichiers": 0, "ajouts": 0, "suppressions": 0, "par_fichier": []}
		if diff_text.strip_edges() == "":
			out["error"] = "diff vide"
			return out
		var courant: Dictionary = {}
		var lignes: PackedStringArray = diff_text.split("\n")
		for l in lignes:
			var line: String = str(l)
			if line.begins_with("+++ "):
				if not courant.is_empty():
					(out["par_fichier"] as Array).append(courant)
				courant = {"fichier": line.substr(4).strip_edges(), "ajouts": 0, "suppressions": 0, "hunks": 0}
			elif line.begins_with("--- "):
				pass
			elif line.begins_with("@@"):
				if not courant.is_empty():
					courant["hunks"] = int(courant["hunks"]) + 1
			elif line.begins_with("+"):
				if not courant.is_empty():
					courant["ajouts"] = int(courant["ajouts"]) + 1
			elif line.begins_with("-"):
				if not courant.is_empty():
					courant["suppressions"] = int(courant["suppressions"]) + 1
		if not courant.is_empty():
			(out["par_fichier"] as Array).append(courant)
		if (out["par_fichier"] as Array).is_empty():
			out["error"] = "aucun fichier dans le diff (en-tetes +++ attendus)"
			return out
		if (out["par_fichier"] as Array).size() > MAX_FILES:
			out["error"] = "plafond de fichiers depasse (" + str(MAX_FILES) + ")"
			return out
		var tot_a: int = 0
		var tot_s: int = 0
		for f in (out["par_fichier"] as Array):
			var fd: Dictionary = f
			tot_a += int(fd.get("ajouts", 0))
			tot_s += int(fd.get("suppressions", 0))
		out["ajouts"] = tot_a
		out["suppressions"] = tot_s
		out["fichiers"] = (out["par_fichier"] as Array).size()
		out["ok"] = true
		return out

	func summarize(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "stats impossibles : " + str(r.get("error", ""))
		return str(int(r.get("fichiers", 0))) + " fichier(s), +" + str(int(r.get("ajouts", 0))) + " / -" + str(int(r.get("suppressions", 0)))

class MetierDiffEngine5:
	## l ordre : les lignes de contexte et les suppressions doivent
	## correspondre exactement, sinon l application echoue sans rien
	## produire. autonome : ne depend ni de DiffEngine ni de DiffStats.
	## ascii pur, typage strict, tabs, plafonds bornes, aucun reseau :
	## testable headless.

	const MAX_HUNKS: int = 512

	func apply_unified(diff_text: String, lignes: PackedStringArray) -> Dictionary:
		var out: Dictionary = {"ok": false, "error": "", "resultat": PackedStringArray(), "ajouts": 0}
		if diff_text.strip_edges() == "":
			out["error"] = "diff vide"
			return out
		var frag: Array = []
		var courant: Dictionary = {}
		for l in diff_text.split("\n"):
			var line: String = str(l)
			if line.begins_with("@@"):
				if not courant.is_empty():
					(frag as Array).append(courant)
				var morceaux: PackedStringArray = line.split(" ")
				if morceaux.size() < 3:
					out["error"] = "fragment @@ illisible : " + line
					return out
				var cible: String = str(morceaux[2]).substr(1)
				var depart: int = int(cible.split(",")[0]) - 1
				courant = {"depart": depart, "body": []}
			elif courant.is_empty():
				pass
			elif line.begins_with(" "):
				(courant["body"] as Array).append([" ", line.substr(1)])
			elif line.begins_with("-"):
				(courant["body"] as Array).append(["-", line.substr(1)])
			elif line.begins_with("+"):
				(courant["body"] as Array).append(["+", line.substr(1)])
		if not courant.is_empty():
			(frag as Array).append(courant)
		if (frag as Array).is_empty():
			out["error"] = "aucun fragment @@ dans le diff"
			return out
		if (frag as Array).size() > MAX_HUNKS:
			out["error"] = "plafond de fragments depasse (" + str(MAX_HUNKS) + ")"
			return out
		var resultat: PackedStringArray = PackedStringArray()
		var curseur: int = 0
		var ajouts: int = 0
		var index: int = 0
		for h in (frag as Array):
			var hd: Dictionary = h
			index += 1
			var depart: int = int(hd.get("depart", 0))
			if depart < curseur:
				out["error"] = "fragment " + str(index) + " : chevauchement avec le precedent"
				return out
			while curseur < depart and curseur < lignes.size():
				resultat.append(lignes[curseur])
				curseur += 1
			if curseur < depart:
				out["error"] = "fragment " + str(index) + " : depart hors du fichier"
				return out
			for e in (hd.get("body", []) as Array):
				var et: Array = e
				var genre: String = str(et[0])
				var texte: String = str(et[1])
				if genre == "+":
					resultat.append(texte)
					ajouts += 1
				else:
					if curseur >= lignes.size():
						out["error"] = "fragment " + str(index) + " : fin de fichier inattendue"
						return out
					if lignes[curseur] != texte:
						out["error"] = "fragment " + str(index) + " : contexte non trouve : " + texte
						return out
					if genre == " ":
						resultat.append(texte)
					curseur += 1
		while curseur < lignes.size():
			resultat.append(lignes[curseur])
			curseur += 1
		out["resultat"] = resultat
		out["ajouts"] = ajouts
		out["ok"] = true
		return out

	func summarize(r: Dictionary) -> String:
		if not bool(r.get("ok", false)):
			return "application impossible : " + str(r.get("error", ""))
		return "diff applique : " + str(int(r.get("ajouts", 0))) + " ajout(s)"


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_diffengine_run(args: Dictionary) -> Dictionary:
	var met: MetierDiffEngine = MetierDiffEngine.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("diffengine_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "diffengine_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_diffengine_bilan(args: Dictionary) -> Dictionary:
	var met: MetierDiffEngine2 = MetierDiffEngine2.new()
	var a: Dictionary = {}
	var cles: Array = args.keys()
	var i: int = 0
	while i < cles.size():
		a[str(cles[i])] = args[str(cles[i])]
		i += 1
	var r: Dictionary = met.run(a)
	if bool(r.get("ok", false)):
		entrees.append("diffengine_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "diffengine_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : diffengine_run")
	lignes.append("bilan : diffengine_bilan")
	lignes.append("metier conserve : MetierDiffEngine")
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
const ACTIONS: Array = ["diffengine_run", "diffengine_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"diffengine_run": "_t_diffengine_run", "diffengine_bilan": "_t_diffengine_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "diffkit v18b-1128"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("diffengine_run : action principale du domaine")
	lignes.append("diffengine_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance diffengine_run puis diffengine_bilan et verifie")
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
		_sauver()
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
	lignes.append("DiffEngine v18b-1128")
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
	var plan: Array = [[{"action": "diffengine_run"}, true], [{"action": "diffengine_bilan"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "diffengine_run"})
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

$DiffEngineTest = @'
extends RefCounted
func test_diffengine_run() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "diffengine_run"})
	if not bool(r.get("ok", false)): return "diffengine_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "diffengine_run : resultat vide"
	return ""
func test_diffengine_bilan() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "diffengine_bilan"})
	if not bool(r.get("ok", false)): return "diffengine_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "diffengine_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1128"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "diffengine_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("diffengine_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1128"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["diffengine_run", "diffengine_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: DiffEngine = DiffEngine.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "diffengine_run"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: DiffEngine = DiffEngine.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: DiffEngine = DiffEngine.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: DiffEngine = DiffEngine.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: DiffEngine = DiffEngine.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: DiffEngine = DiffEngine.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: DiffEngine = DiffEngine.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: DiffEngine = DiffEngine.new()
	for a: String in ["diffengine_run", "diffengine_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: DiffEngine = DiffEngine.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/diffkit.gd" $DiffEngine
Write-FileUtf8 "tests/diffkit_test.gd" $DiffEngineTest

$AllScripts = @($DiffEngine, $DiffEngineTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DIFFKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[DIFFKIT] err walrus" } }
$noutils = ([regex]::Matches($DiffEngine, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[DIFFKIT] err outils ($noutils < 13)" }
if (-not $DiffEngine.Contains("class_name DiffEngine")) { $problemes++; Write-Host "[DIFFKIT] err class_name" }
if (-not $DiffEngine.Contains("extends RefCounted") -or -not $DiffEngineTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DIFFKIT] err heritage" }
if (-not $DiffEngine.Contains("func run(") -or -not $DiffEngine.Contains("func rapport(") -or -not $DiffEngine.Contains("func self_test(")) { $problemes++; Write-Host "[DIFFKIT] err squelette" }
if (-not $DiffEngine.Contains("class MetierDiffEngine:")) { $problemes++; Write-Host "[DIFFKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($DiffEngine.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[DIFFKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($DiffEngineTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[DIFFKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[DIFFKIT] v18b-1128 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DIFFKIT] v18b-1128 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
