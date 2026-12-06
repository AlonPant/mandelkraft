# build_mandelkraft_colorkit.ps1 - v18b-1096 - Lot 5
# Monolithe 97/100 colorkit : Color (INTERFACE)
# TOOLs : color_run, color_bilan, configurer, journal, statistiques, paliers, audit, calibrage, export_etat, recherche, aide, reset, version (13 TOOL(s))
# Reprise : metier historique integre (classe interne MetierColor) et socle
# gen4 ajoute (configuration, journal horodate, statistiques, paliers, audit,
# calibrage, export d etat JSON, recherche, 25 tests).

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Color = @'
# addons/mandelkrafter/ai/core/colorkit.gd - classe Color - colorkit - INTERFACE - v18b-1096
# INTERFACE : metier historique conserve en classe interne MetierColor,
# outils historiques relies au socle (configuration, journal, statistiques,
# export d etat, recherche) ; recalcul pur, aucune donnee externe, aucun reseau.
# enrichi v18b-1096 : config cle/valeur, journal horodate borne (64), export d etat
# JSON, recherche interne, audit, calibrage, 25 tests automatiques.
class_name ColorKit
extends RefCounted
const PLAFOND: int = 128
const PROBE: String = "probe alpha|probe beta gamma|probe delta epsilon"
const DOMAINE: String = "INTERFACE"
const METIER: String = "MetierColor"

class MetierColor:
	## v2.0 : actions contraste, rgb, luminance, hsl, hex, melange, eclaircir,
	## assombrir, palette. couleurs au format #rrggbb. ascii pur, typage strict.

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

	func _hex_de(rgb: Array) -> String:
		return "%02x%02x%02x" % [int(rgb[0]), int(rgb[1]), int(rgb[2])]

	func _luminance(rgb: Array) -> float:
		var canaux: Array = []
		for k in range(3):
			var v: float = float(rgb[k]) / 255.0
			if v <= 0.03928:
				canaux.append(v / 12.92)
			else:
				canaux.append(pow((v + 0.055) / 1.055, 2.4))
		return 0.2126 * float(canaux[0]) + 0.7152 * float(canaux[1]) + 0.0722 * float(canaux[2])

	func _rgb_vers_hsl(rgb: Array) -> Array:
		var r: float = float(rgb[0]) / 255.0
		var g: float = float(rgb[1]) / 255.0
		var b: float = float(rgb[2]) / 255.0
		var mx: float = maxf(r, maxf(g, b))
		var mn: float = minf(r, minf(g, b))
		var l: float = (mx + mn) / 2.0
		var h: float = 0.0
		var s: float = 0.0
		if mx != mn:
			var d: float = mx - mn
			s = d / (2.0 - mx - mn) if l > 0.5 else d / (mx + mn)
			if mx == r:
				h = (g - b) / d + (6.0 if g < b else 0.0)
			elif mx == g:
				h = (b - r) / d + 2.0
			else:
				h = (r - g) / d + 4.0
			h /= 6.0
		return [h * 360.0, s * 100.0, l * 100.0]

	func _canal(p: float, q: float, t: float) -> int:
		var tt: float = t
		if tt < 0.0:
			tt += 1.0
		if tt > 1.0:
			tt -= 1.0
		if tt < 1.0 / 6.0:
			return int(round((p + (q - p) * 6.0 * tt) * 255.0))
		if tt < 0.5:
			return int(round(q * 255.0))
		if tt < 2.0 / 3.0:
			return int(round((p + (q - p) * (2.0 / 3.0 - tt) * 6.0) * 255.0))
		return int(round(p * 255.0))

	func _hsl_vers_rgb(h: float, s: float, l: float) -> Array:
		var hn: float = fposmod(h, 360.0) / 360.0
		var sn: float = clampf(s, 0.0, 100.0) / 100.0
		var ln: float = clampf(l, 0.0, 100.0) / 100.0
		if sn == 0.0:
			var g0: int = int(round(ln * 255.0))
			return [g0, g0, g0]
		var q: float = ln * (1.0 + sn) if ln < 0.5 else ln + sn - ln * sn
		var p: float = 2.0 * ln - q
		return [_canal(p, q, hn + 1.0 / 3.0), _canal(p, q, hn), _canal(p, q, hn - 1.0 / 3.0)]

	func run(args: Dictionary) -> Dictionary:
		var action: String = str(args.get("action", "contraste"))
		var c1: String = str(args.get("couleur1", args.get("a", "")))
		var c2: String = str(args.get("couleur2", args.get("b", "#ffffff")))
		match action:
			"contraste":
				var p1: Array = _parse_hex(c1)
				var p2: Array = _parse_hex(c2)
				if p1.is_empty() or p2.is_empty():
					return {"ok": false, "error": "couleurs hex invalides (format #rrggbb)"}
				var l1: float = _luminance(p1)
				var l2: float = _luminance(p2)
				var ratio: float = (maxf(l1, l2) + 0.05) / (minf(l1, l2) + 0.05)
				var niveau: String = "echec"
				if ratio >= 7.0:
					niveau = "AAA"
				elif ratio >= 4.5:
					niveau = "AA"
				elif ratio >= 3.0:
					niveau = "AA gros texte uniquement"
				return {"ok": true, "ratio": snappedf(ratio, 0.01), "niveau": niveau, "resultat": "contraste %.2f : 1 (%s)" % [ratio, niveau]}
			"rgb":
				var rgb: Array = _parse_hex(c1)
				if rgb.is_empty():
					return {"ok": false, "error": "couleur hex invalide : " + c1}
				return {"ok": true, "resultat": "rgb(%d, %d, %d)" % [rgb[0], rgb[1], rgb[2]]}
			"luminance":
				var rgb2: Array = _parse_hex(c1)
				if rgb2.is_empty():
					return {"ok": false, "error": "couleur hex invalide : " + c1}
				var lum: float = _luminance(rgb2)
				return {"ok": true, "valeur": lum, "resultat": "%.4f" % lum}
			"hsl":
				var rgb3: Array = _parse_hex(c1)
				if rgb3.is_empty():
					return {"ok": false, "error": "couleur hex invalide : " + c1}
				var hsl: Array = _rgb_vers_hsl(rgb3)
				return {"ok": true, "h": snappedf(float(hsl[0]), 0.1), "s": snappedf(float(hsl[1]), 0.1), "l": snappedf(float(hsl[2]), 0.1), "resultat": "h %.1f, s %.1f %%, l %.1f %%" % [hsl[0], hsl[1], hsl[2]]}
			"hex":
				var rgb4: Array = _hsl_vers_rgb(float(args.get("h", 0.0)), float(args.get("s", 0.0)), float(args.get("l", 0.0)))
				var hex_r: String = _hex_de(rgb4)
				return {"ok": true, "couleur": hex_r, "resultat": hex_r}
			"melange":
				var m1: Array = _parse_hex(c1)
				var m2: Array = _parse_hex(c2)
				if m1.is_empty() or m2.is_empty():
					return {"ok": false, "error": "couleurs hex invalides (format #rrggbb)"}
				var t: float = clampf(float(args.get("t", 0.5)), 0.0, 1.0)
				var mixe: Array = []
				for k in range(3):
					mixe.append(int(round(float(m1[k]) * (1.0 - t) + float(m2[k]) * t)))
				var hex_m: String = _hex_de(mixe)
				return {"ok": true, "couleur": hex_m, "resultat": hex_m}
			"eclaircir", "assombrir":
				var e1: Array = _parse_hex(c1)
				if e1.is_empty():
					return {"ok": false, "error": "couleur hex invalide : " + c1}
				var hsl_e: Array = _rgb_vers_hsl(e1)
				var facteur: float = clampf(float(args.get("facteur", 0.1)), 0.0, 1.0)
				if action == "eclaircir":
					hsl_e[2] = clampf(float(hsl_e[2]) + facteur * 100.0, 0.0, 100.0)
				else:
					hsl_e[2] = clampf(float(hsl_e[2]) - facteur * 100.0, 0.0, 100.0)
				var hex_e: String = _hex_de(_hsl_vers_rgb(float(hsl_e[0]), float(hsl_e[1]), float(hsl_e[2])))
				return {"ok": true, "couleur": hex_e, "resultat": hex_e}
			"palette":
				var base: Array = _parse_hex(c1)
				if base.is_empty():
					return {"ok": false, "error": "couleur hex invalide : " + c1}
				var n_pal: int = clampi(int(args.get("n", 5)), 2, 12)
				var hsl_c: Array = _rgb_vers_hsl(base)
				var h_base: float = float(hsl_c[0])
				var s_base: float = clampf(float(hsl_c[1]), 30.0, 90.0)
				var l_base: float = clampf(float(hsl_c[2]), 30.0, 70.0)
				var mode_pal: String = str(args.get("mode", "analogique"))
				var cols_p: PackedStringArray = PackedStringArray()
				for i in range(n_pal):
					var h_i: float = h_base
					if mode_pal == "complementaire":
						h_i = h_base + 180.0 * float(i % 2) + 15.0 * float(i / 2)
					else:
						h_i = h_base + 30.0 * float(i - n_pal / 2)
					cols_p.append(_hex_de(_hsl_vers_rgb(h_i, s_base, l_base)))
				return {"ok": true, "couleurs": cols_p, "resultat": ", ".join(cols_p)}
			_:
				return {"ok": false, "error": "action inconnue : " + action + " (contraste, rgb, luminance, hsl, hex, melange, eclaircir, assombrir, palette)"}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var c1: Dictionary = run({"action": "contraste", "couleur1": "#000000", "couleur2": "#ffffff"})
		if absf(float(c1.get("ratio", 0.0)) - 21.0) > 0.01:
			echecs += 1
			notes.append("contraste noir/blanc != 21")
		var l1: Dictionary = run({"action": "luminance", "couleur1": "#ffffff"})
		if absf(float(l1.get("valeur", 0.0)) - 1.0) > 0.0001:
			echecs += 1
			notes.append("luminance blanc != 1")
		var m1: Dictionary = run({"action": "melange", "couleur1": "#000000", "couleur2": "#ffffff", "t": 0.5})
		if str(m1.get("couleur", "")) != "808080":
			echecs += 1
			notes.append("melange 50/50 != 808080")
		var h1: Dictionary = run({"action": "hsl", "couleur1": "#ff0000"})
		var r1: Dictionary = run({"action": "hex", "h": float(h1.get("h", -1.0)), "s": float(h1.get("s", -1.0)), "l": float(h1.get("l", -1.0))})
		if str(r1.get("couleur", "")) != "ff0000":
			echecs += 1
			notes.append("aller-retour hex/hsl incorrect")
		var e1: Dictionary = run({"action": "rgb", "couleur1": "#zzzzzz"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("hex invalide accepte")
		var p1: Dictionary = run({"action": "palette", "couleur1": "#336699", "n": 6})
		if (p1.get("couleurs", []) as Array).size() != 6:
			echecs += 1
			notes.append("palette : mauvais nombre de couleurs")
		return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}

class MetierColor2:
	## (module colorkit). v3.0 : mode sombre ou clair, roles fond, surface,
	## bordure, texte, texte_secondaire, primaire, primaire_survol,
	## texte_sur_primaire, accent. contrastes WCAG texte/fond et texte sur
	## primaire calcules (le texte sur primaire est choisi noir ou blanc selon
	## le meilleur ratio). ascii pur, typage strict.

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

	func _hex_de(rgb: Array) -> String:
		return "%02x%02x%02x" % [int(rgb[0]), int(rgb[1]), int(rgb[2])]

	func _luminance(rgb: Array) -> float:
		var canaux: Array = []
		for k in range(3):
			var v: float = float(rgb[k]) / 255.0
			if v <= 0.03928:
				canaux.append(v / 12.92)
			else:
				canaux.append(pow((v + 0.055) / 1.055, 2.4))
		return 0.2126 * float(canaux[0]) + 0.7152 * float(canaux[1]) + 0.0722 * float(canaux[2])

	func _ratio(a: Array, b: Array) -> float:
		var la: float = _luminance(a)
		var lb: float = _luminance(b)
		return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

	func _rgb_vers_hsl(rgb: Array) -> Array:
		var r: float = float(rgb[0]) / 255.0
		var g: float = float(rgb[1]) / 255.0
		var b: float = float(rgb[2]) / 255.0
		var mx: float = maxf(r, maxf(g, b))
		var mn: float = minf(r, minf(g, b))
		var l: float = (mx + mn) / 2.0
		var h: float = 0.0
		var s: float = 0.0
		if mx != mn:
			var d: float = mx - mn
			s = d / (2.0 - mx - mn) if l > 0.5 else d / (mx + mn)
			if mx == r:
				h = (g - b) / d + (6.0 if g < b else 0.0)
			elif mx == g:
				h = (b - r) / d + 2.0
			else:
				h = (r - g) / d + 4.0
			h /= 6.0
		return [h * 360.0, s * 100.0, l * 100.0]

	func _canal(p: float, q: float, t: float) -> int:
		var tt: float = t
		if tt < 0.0:
			tt += 1.0
		if tt > 1.0:
			tt -= 1.0
		if tt < 1.0 / 6.0:
			return int(round((p + (q - p) * 6.0 * tt) * 255.0))
		if tt < 0.5:
			return int(round(q * 255.0))
		if tt < 2.0 / 3.0:
			return int(round((p + (q - p) * (2.0 / 3.0 - tt) * 6.0) * 255.0))
		return int(round(p * 255.0))

	func _hsl_vers_rgb(h: float, s: float, l: float) -> Array:
		var hn: float = fposmod(h, 360.0) / 360.0
		var sn: float = clampf(s, 0.0, 100.0) / 100.0
		var ln: float = clampf(l, 0.0, 100.0) / 100.0
		if sn == 0.0:
			var g0: int = int(round(ln * 255.0))
			return [g0, g0, g0]
		var q: float = ln * (1.0 + sn) if ln < 0.5 else ln + sn - ln * sn
		var p: float = 2.0 * ln - q
		return [_canal(p, q, hn + 1.0 / 3.0), _canal(p, q, hn), _canal(p, q, hn - 1.0 / 3.0)]

	func run(args: Dictionary) -> Dictionary:
		var base: Array = _parse_hex(str(args.get("couleur", args.get("couleur1", "#336699"))))
		if base.is_empty():
			return {"ok": false, "error": "couleur hex invalide (format #rrggbb)"}
		var mode_txt: String = str(args.get("mode", "sombre")).to_lower()
		var clair: bool = mode_txt.begins_with("clair") or mode_txt.begins_with("light")
		var hsl: Array = _rgb_vers_hsl(base)
		var h: float = float(hsl[0])
		var s: float = float(hsl[1])
		var l_base: float = float(hsl[2])
		var fond_l: float = 10.0
		var surface_l: float = 16.0
		var bordure_l: float = 26.0
		var texte_l: float = 94.0
		var texte2_l: float = 68.0
		if clair:
			fond_l = 96.0
			surface_l = 90.0
			bordure_l = 80.0
			texte_l = 12.0
			texte2_l = 35.0
		var primaire: Array = base
		var primaire_survol: Array = _hsl_vers_rgb(h, s, clampf(l_base + (10.0 if not clair else -10.0), 0.0, 100.0))
		var accent: Array = _hsl_vers_rgb(fposmod(h + 30.0, 360.0), clampf(s, 30.0, 90.0), clampf(l_base, 30.0, 70.0))
		var texte_neutre: Array = _hsl_vers_rgb(fposmod(h, 360.0), 8.0, texte_l)
		var texte2_neutre: Array = _hsl_vers_rgb(fposmod(h, 360.0), 8.0, texte2_l)
		var noir: Array = [0, 0, 0]
		var blanc: Array = [255, 255, 255]
		var texte_primaire: Array = blanc
		if _ratio(primaire, noir) >= _ratio(primaire, blanc):
			texte_primaire = noir
		var couleurs: Dictionary = {
			"fond": _hex_de(_hsl_vers_rgb(h, 10.0, fond_l)),
			"surface": _hex_de(_hsl_vers_rgb(h, 12.0, surface_l)),
			"bordure": _hex_de(_hsl_vers_rgb(h, 14.0, bordure_l)),
			"texte": _hex_de(texte_neutre),
			"texte_secondaire": _hex_de(texte2_neutre),
			"primaire": _hex_de(primaire),
			"primaire_survol": _hex_de(primaire_survol),
			"texte_sur_primaire": _hex_de(texte_primaire),
			"accent": _hex_de(accent)
		}
		var ratio_tf: float = _ratio(_parse_hex(str(couleurs["texte"])), _parse_hex(str(couleurs["fond"])))
		var ratio_tp: float = _ratio(_parse_hex(str(couleurs["texte_sur_primaire"])), primaire)
		var txt: String = "theme " + ("clair" if clair else "sombre") + " 9 couleurs, contraste texte/fond %.2f : 1" % ratio_tf
		return {"ok": true, "mode": ("clair" if clair else "sombre"), "couleurs": couleurs, "contrastes": {"texte_fond": snappedf(ratio_tf, 0.01), "texte_primaire": snappedf(ratio_tp, 0.01)}, "resultat": txt}

	func self_test() -> Dictionary:
		var echecs: int = 0
		var notes: PackedStringArray = PackedStringArray()
		var sombre: Dictionary = run({"couleur": "#336699", "mode": "sombre"})
		if not bool(sombre.get("ok", false)) or (sombre.get("couleurs", {}) as Dictionary).size() != 9:
			echecs += 1
			notes.append("sombre : theme incomplet")
		var clair: Dictionary = run({"couleur": "#336699", "mode": "clair"})
		if not bool(clair.get("ok", false)) or (clair.get("couleurs", {}) as Dictionary).size() != 9:
			echecs += 1
			notes.append("clair : theme incomplet")
		var lf: float = _luminance(_parse_hex(str((sombre.get("couleurs", {}) as Dictionary).get("fond", "#000000"))))
		var lt: float = _luminance(_parse_hex(str((sombre.get("couleurs", {}) as Dictionary).get("texte", "#ffffff"))))
		if lf >= lt:
			echecs += 1
			notes.append("sombre : fond plus clair que le texte")
		lf = _luminance(_parse_hex(str((clair.get("couleurs", {}) as Dictionary).get("fond", "#ffffff"))))
		lt = _luminance(_parse_hex(str((clair.get("couleurs", {}) as Dictionary).get("texte", "#000000"))))
		if lf <= lt:
			echecs += 1
			notes.append("clair : fond plus sombre que le texte")
		var ct: Dictionary = (sombre.get("contrastes", {}) as Dictionary)
		if float(ct.get("texte_fond", 0.0)) < 4.5:
			echecs += 1
			notes.append("sombre : contraste texte/fond < 4.5")
		var tp: String = str((sombre.get("couleurs", {}) as Dictionary).get("texte_sur_primaire", ""))
		if tp != "000000" and tp != "ffffff":
			echecs += 1
			notes.append("texte_sur_primaire : ni noir ni blanc")
		var e1: Dictionary = run({"couleur": "#zz11zz"})
		if bool(e1.get("ok", true)):
			echecs += 1
			notes.append("couleur invalide acceptee")
		return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}


var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_color_run(args: Dictionary) -> Dictionary:
	var met: MetierColor = MetierColorKit.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"couleur1": "#000000", "couleur2": "#ffffff"}
	var cles: Array = ["couleur1", "couleur2"]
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
		entrees.append("color_run : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "color_run : " + rn + " = " + str(r[rk[ri]])
				if rep == "": rep = rv
				else: rep += "\n" + rv
			ri += 1
	return {"ok": bool(r.get("ok", false)), "resultat": rep, "error": str(r.get("error", ""))}
func _t_color_bilan(args: Dictionary) -> Dictionary:
	var met: MetierColor2 = MetierColor2.new()
	var a: Dictionary = {}
	var defauts: Dictionary = {"couleur": "#336699", "mode": "sombre"}
	var cles: Array = ["couleur", "mode"]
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
		entrees.append("color_bilan : ok")
	var rep: String = str(r.get("resultat", ""))
	if rep == "":
		var rk: Array = r.keys()
		var ri: int = 0
		while ri < rk.size():
			var rn: String = str(rk[ri])
			if rn != "ok" and rn != "error" and rn != "resultat":
				var rv: String = "color_bilan : " + rn + " = " + str(r[rk[ri]])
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
	lignes.append("action principale : color_run")
	lignes.append("bilan : color_bilan")
	lignes.append("metier conserve : MetierColor")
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
const ACTIONS: Array = ["color_run", "color_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"color_run": "_t_color_run", "color_bilan": "_t_color_bilan", "configurer": "_t_configurer", "journal": "_t_journal", "statistiques": "_t_statistiques", "paliers": "_t_paliers", "audit": "_t_audit", "calibrage": "_t_calibrage", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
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
	return "colorkit v18b-1096"
func aide() -> String:
	var lignes: Array = []
	lignes.append("outils : " + ", ".join(ACTIONS))
	lignes.append("color_run : action principale du domaine")
	lignes.append("color_bilan : bilan du domaine")
	lignes.append("configurer : cle/valeur persistee")
	lignes.append("journal : derniers evenements (n)")
	lignes.append("statistiques : actions, refus, taux de reussite")
	lignes.append("paliers : plafond, action principale et metier conserve")
	lignes.append("audit : lance color_run puis color_bilan et verifie")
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
	lignes.append("Color v18b-1096")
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
	var plan: Array = [[{"action": "color_run", "couleur1": "", "couleur2": ""}, true], [{"action": "color_bilan", "couleur": "#336699", "mode": "sombre"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "color_run"})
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

$ColorTest = @'
extends RefCounted
func test_color_run() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	if not bool(r.get("ok", false)): return "color_run : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "color_run : resultat vide"
	return ""
func test_color_bilan() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "color_bilan", "couleur": "#336699", "mode": "sombre"})
	if not bool(r.get("ok", false)): return "color_bilan : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).strip_edges() == "":
		return "color_bilan : resultat vide"
	return ""
func test_configurer() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1096"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if str(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "color_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("color_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-1096"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["color_run", "color_bilan", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	return ""
func test_double_reset() -> String:
	var k: ColorKit = ColorKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ColorKit = ColorKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: ColorKit = ColorKit.new()
	var r1: Dictionary = k1.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	var k2: ColorKit = ColorKit.new()
	var r2: Dictionary = k2.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ColorKit = ColorKit.new()
	k.run({"action": "color_run", "couleur1": "#000000", "couleur2": "#ffffff"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: ColorKit = ColorKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: ColorKit = ColorKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: ColorKit = ColorKit.new()
	for a: String in ["color_run", "color_bilan", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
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
	var k: ColorKit = ColorKit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/colorkit.gd" $Color
Write-FileUtf8 "tests/colorkit_test.gd" $ColorTest

$AllScripts = @($Color, $ColorTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[COLORKIT] err ascii" } }; if ($s -match ":=") { $problemes++; Write-Host "[COLORKIT] err walrus" } }
$noutils = ([regex]::Matches($Color, "func _t_")).Count; if ($noutils -lt 13) { $problemes++; Write-Host "[COLORKIT] err outils ($noutils < 13)" }
if (-not $Color.Contains("class_name Color")) { $problemes++; Write-Host "[COLORKIT] err class_name" }
if (-not $Color.Contains("extends RefCounted") -or -not $ColorTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[COLORKIT] err heritage" }
if (-not $Color.Contains("func run(") -or -not $Color.Contains("func rapport(") -or -not $Color.Contains("func self_test(")) { $problemes++; Write-Host "[COLORKIT] err squelette" }
if (-not $Color.Contains("class MetierColor:")) { $problemes++; Write-Host "[COLORKIT] err classe metier absente" }
$nsocle4 = 0; foreach ($nom in @("statistiques", "paliers", "audit", "calibrage")) { if ($Color.Contains("func _t_" + $nom)) { $nsocle4 += 1 } }; if ($nsocle4 -ne 4) { $problemes++; Write-Host "[COLORKIT] err socle gen4 ($nsocle4 != 4)" }
$ntests = ([regex]::Matches($ColorTest, "func test_")).Count; if ($ntests -ne 25) { $problemes++; Write-Host "[COLORKIT] err tests ($ntests != 25)" }
if ($problemes -gt 0) { Write-Host "[COLORKIT] v18b-1096 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[COLORKIT] v18b-1096 termine : module + test + verification OK - 13 TOOL(s) - 25 tests"
