class_name ColorTool
extends RefCounted
## ColorTool : conversions et contraste. hex_to_rgb accepte #RRGGBB et
## RRGGBB (hex valide 6 caracteres). luminance relative (sRGB lineaire),
## ratio de contraste WCAG (1.0 a 21.0), lisibilite (noir ou blanc).
## pur calcul : aucun fichier, aucun reseau. typage strict, ascii, tabs.

const HEX_CHARS: String = "0123456789abcdefABCDEF"

func _canal_depuis_hex(pair: String) -> int:
	var fort: int = HEX_CHARS.find(pair[0])
	var faible: int = HEX_CHARS.find(pair[1])
	if fort == -1 or faible == -1:
		return -1
	return fort * 16 + faible

func hex_to_rgb(hex: String) -> Dictionary:
	var h: String = hex.strip_edges()
	if h.begins_with("#"):
		h = h.substr(1)
	if h.length() != 6:
		return {"ok": false, "r": 0, "g": 0, "b": 0, "error": "hex invalide (6 caracteres attendus) : " + hex}
	var r: int = _canal_depuis_hex(h.substr(0, 2))
	var g: int = _canal_depuis_hex(h.substr(2, 2))
	var b: int = _canal_depuis_hex(h.substr(4, 2))
	if r == -1 or g == -1 or b == -1:
		return {"ok": false, "r": 0, "g": 0, "b": 0, "error": "caractere non hexadecimal : " + hex}
	return {"ok": true, "r": r, "g": g, "b": b, "error": ""}

func rgb_to_hex(r: int, g: int, b: int) -> String:
	var rr: int = clampi(r, 0, 255)
	var gg: int = clampi(g, 0, 255)
	var bb: int = clampi(b, 0, 255)
	return "%02x%02x%02x" % [rr, gg, bb]

func _canal_lineaire(c: int) -> float:
	var v: float = float(c) / 255.0
	if v <= 0.03928:
		return v / 12.92
	return pow((v + 0.055) / 1.055, 2.4)

func luminance(hex: String) -> float:
	var rgb: Dictionary = hex_to_rgb(hex)
	if not bool(rgb.get("ok", false)):
		return -1.0
	return 0.2126 * _canal_lineaire(int(rgb.get("r", 0))) + 0.7152 * _canal_lineaire(int(rgb.get("g", 0))) + 0.0722 * _canal_lineaire(int(rgb.get("b", 0)))

func ratio_contraste(hex_a: String, hex_b: String) -> float:
	var la: float = luminance(hex_a)
	var lb: float = luminance(hex_b)
	if la < 0.0 or lb < 0.0:
		return -1.0
	var clair: float = maxf(la, lb)
	var sombre: float = minf(la, lb)
	return (clair + 0.05) / (sombre + 0.05)

func lisibilite(hex_fond: String) -> String:
	var l: float = luminance(hex_fond)
	if l < 0.0:
		return ""
	if l > 0.35:
		return "noir"
	return "blanc"

func report(hex_a: String, hex_b: String) -> String:
	var ratio: float = ratio_contraste(hex_a, hex_b)
	if ratio < 0.0:
		return "color : ERREUR : hex invalide"
	var verdict: String = "insuffisant"
	if ratio >= 7.0:
		verdict = "AAA"
	elif ratio >= 4.5:
		verdict = "AA"
	elif ratio >= 3.0:
		verdict = "AA gros texte"
	return "color : contraste " + hex_a + " / " + hex_b + " = " + ("%.2f" % ratio) + " (" + verdict + ") ; texte recommande sur " + hex_a + " : " + lisibilite(hex_a)
