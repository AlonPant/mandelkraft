# ============================================================================
#  v6.52 : correction : hex_tool : String.has -> find, pad_end -> rpad ; uuid_tool : HEXES.has -> HEXES.find ; color_tool : String.num supprime, "%.2f" % ratio.
#  RE-COPIER ce monolithe.
# ============================================================================

#  v6.43 : randkit absorbe (generation deterministe).
# ============================================================================
#  build_mandelkraft_hexkit.ps1 - MONOLITHE HEXADECIMAL v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/hex_tool.gd : HexTool (class_name,
#     RefCounted) : texte_vers_hex et hex_vers_texte (utf8 via Marshalls),
#     dump_hex (offset + octets + colonne ascii, largeur 16, plafond 4096
#     octets), est_hex (validation), report ; pur calcul, aucun fichier,
#     aucun reseau ;
#   - tests/hex_tool_test.gd : 8 tests headless.
#   - branchements : TOOL hex_dump (agentcorekit), commande /hex (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[HEXKIT] installation du module hexadecimal v6.40..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# 1. hex_tool.gd : conversions et dump hexadecimal (class_name HexTool)
# ---------------------------------------------------------------------------
$HexTool = @'
class_name HexTool
extends RefCounted
## HexTool : conversions hexadecimales et dump lisible.
## texte_vers_hex(texte) : utf8 -> chaine hexadecimale (Marshalls.raw_utf8).
## hex_vers_texte(hex) : inverse (valide avant conversion). est_hex(hex)
## verifie le format (paires, caracteres 0-9a-fA-F, plafond 131072).
## dump_hex(texte, largeur 16) : lignes offset + octets + colonne ascii,
## plafond 4096 octets. pur calcul : aucun fichier, aucun reseau.
## typage strict, ascii, tabs, aucun walrus.

const MAX_HEX: int = 131072
const MAX_DUMP: int = 4096

func est_hex(hex: String) -> bool:
	var h: String = hex.strip_edges().to_lower().replace(" ", "")
	if h.is_empty() or h.length() % 2 != 0 or h.length() > MAX_HEX:
		return false
	for c: String in h:
		if "0123456789abcdef".find(c) == -1:
			return false
	return true

func texte_vers_hex(texte: String) -> Dictionary:
	if texte == "":
		return {"ok": false, "hex": "", "error": "texte vide"}
	return {"ok": true, "hex": texte.to_utf8_buffer().hex_encode(), "error": ""}

func hex_vers_texte(hex: String) -> Dictionary:
	if not est_hex(hex):
		return {"ok": false, "texte": "", "error": "hex invalide (paires 0-9a-f attendues)"}
	var h: String = hex.strip_edges().to_lower().replace(" ", "")
	var octets: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < h.length():
		octets.append(("0x" + h.substr(i, 2)).hex_to_int())
		i += 2
	return {"ok": true, "texte": octets.get_string_from_utf8(), "error": ""}

func dump_hex(texte: String, largeur: int = 16) -> Dictionary:
	var octets: PackedByteArray = texte.to_utf8_buffer()
	if octets.size() > MAX_DUMP:
		return {"ok": false, "dump": "", "error": "texte trop long (plafond 4096 octets)"}
	var l: int = clampi(largeur, 4, 64)
	var lignes: PackedStringArray = PackedStringArray()
	var offset: int = 0
	while offset < octets.size():
		var partie: PackedByteArray = octets.slice(offset, offset + l)
		var hexpart: String = ""
		var ascpart: String = ""
		for o: int in partie:
			hexpart += "%02x " % o
			if o >= 32 and o <= 126:
				ascpart += String.chr(o)
			else:
				ascpart += "."
		lignes.append("%08x  %s %s" % [offset, hexpart.strip_edges().rpad(l * 3 - 1), ascpart])
		offset += l
	return {"ok": true, "dump": "\n".join(lignes), "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "hex : ERREUR : " + String(r.get("error", ""))
	if r.has("dump"):
		return "hex :\n" + String(r.get("dump"))
	if r.has("texte"):
		return "hex : texte : " + String(r.get("texte"))
	return "hex : " + String(r.get("hex"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/hex_tool.gd" $HexTool

# ---------------------------------------------------------------------------
# 2. tests/hex_tool_test.gd : 8 tests headless (pur calcul).
# ---------------------------------------------------------------------------
$HexToolTest = @'
extends RefCounted
## tests de HexTool : aller-retour utf8, validation, dump, colonne ascii,
## plafonds, cas limites, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/hex_tool.gd")
	g.reload()
	return g.new()

func test_aller_retour() -> String:
	var t: RefCounted = _fresh()
	var e: Dictionary = t.call("texte_vers_hex", "Abc123")
	if not bool(e.get("ok", false)):
		return "encodage en echec : " + str(e)
	var d: Dictionary = t.call("hex_vers_texte", String(e.get("hex", "")))
	if String(d.get("texte", "")) != "Abc123":
		return "aller-retour attendu Abc123 : " + str(d)
	return ""

func test_est_hex() -> String:
	var t: RefCounted = _fresh()
	if not bool(t.call("est_hex", "deadBEEF")):
		return "deadBEEF devrait etre valide"
	if bool(t.call("est_hex", "xyz")):
		return "xyz devrait etre refuse"
	if bool(t.call("est_hex", "abc")):
		return "une longueur impaire devrait etre refusee"
	if bool(t.call("est_hex", "")):
		return "une chaine vide devrait etre refusee"
	return ""

func test_hex_invalide() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("hex_vers_texte", "zz")
	if bool(r.get("ok", false)):
		return "un hex invalide devrait echouer"
	if not String(r.get("error", "")).contains("invalide"):
		return "l erreur devrait expliquer : " + str(r)
	return ""

func test_dump_simple() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "AB")
	if not bool(r.get("ok", false)):
		return "dump en echec : " + str(r)
	if not String(r.get("dump", "")).contains("4142"):
		return "le dump devrait contenir 4142 : " + str(r)
	if not String(r.get("dump", "")).contains("AB"):
		return "la colonne ascii devrait contenir AB"
	return ""

func test_dump_offsets() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "x".repeat(20), 8)
	if not bool(r.get("ok", false)):
		return "dump en echec : " + str(r)
	if not String(r.get("dump", "")).contains("00000010"):
		return "le second offset devrait etre 00000010"
	return ""

func test_dump_plafond() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("dump_hex", "x".repeat(5000)).get("ok", false)):
		return "un dump de plus de 4096 octets devrait echouer"
	if bool(t.call("texte_vers_hex", "").get("ok", false)):
		return "un texte vide devrait echouer"
	return ""

func test_caracteres_non_ascii() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "\t")
	if not String(r.get("dump", "")).contains("."):
		return "un octet non imprimable devrait devenir un point"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not String(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var e: Dictionary = t.call("texte_vers_hex", "ok")
	if not String(t.call("report", e)).contains(String(e.get("hex", ""))):
		return "le report devrait citer l hex"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/hex_tool_test.gd" $HexToolTest


$ColorTool = @'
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
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/color_tool.gd" $ColorTool

# ---------------------------------------------------------------------------
# 2. tests/color_tool_test.gd : 8 tests headless (pur calcul).
# ---------------------------------------------------------------------------
$ColorToolTest = @'
extends RefCounted
## tests de ColorTool : conversions hex, erreurs, luminance, contraste
## noir/blanc, lisibilite, report, bornage rgb_to_hex, casse.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/color_tool.gd")
	g.reload()
	return g.new()

func test_hex_to_rgb() -> String:
	var c: RefCounted = _fresh()
	var r: Dictionary = c.call("hex_to_rgb", "#FF8000")
	if not bool(r.get("ok", false)) or int(r.get("r", 0)) != 255 or int(r.get("g", 0)) != 128 or int(r.get("b", 0)) != 0:
		return "#FF8000 devrait donner 255/128/0 : " + str(r)
	return ""

func test_hex_sans_diese() -> String:
	var c: RefCounted = _fresh()
	var r: Dictionary = c.call("hex_to_rgb", "ff8000")
	if not bool(r.get("ok", false)) or int(r.get("r", 0)) != 255:
		return "le hex sans diese devrait etre accepte : " + str(r)
	return ""

func test_hex_invalide() -> String:
	var c: RefCounted = _fresh()
	if bool(c.call("hex_to_rgb", "#FF80").get("ok", false)):
		return "un hex trop court devrait etre refuse"
	if bool(c.call("hex_to_rgb", "#GG8000").get("ok", false)):
		return "un hex non hexadecimal devrait etre refuse"
	return ""

func test_rgb_to_hex_et_aller_retour() -> String:
	var c: RefCounted = _fresh()
	var hex: String = String(c.call("rgb_to_hex", 255, 128, 0))
	if hex != "ff8000":
		return "rgb_to_hex devrait donner ff8000 : " + hex
	var r: Dictionary = c.call("hex_to_rgb", hex)
	if int(r.get("g", 0)) != 128:
		return "l aller-retour devrait conserver le canal vert"
	return ""

func test_bornage_rgb() -> String:
	var c: RefCounted = _fresh()
	if String(c.call("rgb_to_hex", 300, -5, 0)) != "ff0000":
		return "rgb_to_hex devrait borner les canaux a 0-255"
	return ""

func test_contraste_noir_blanc() -> String:
	var c: RefCounted = _fresh()
	var r: float = float(c.call("ratio_contraste", "#000000", "#FFFFFF"))
	if r < 20.9 or r > 21.1:
		return "le contraste noir/blanc devrait valoir 21 : " + str(r)
	return ""

func test_contraste_identique() -> String:
	var c: RefCounted = _fresh()
	var r: float = float(c.call("ratio_contraste", "#808080", "#808080"))
	if r < 0.99 or r > 1.01:
		return "le contraste d une couleur avec elle-meme devrait valoir 1 : " + str(r)
	return ""

func test_lisibilite_et_report() -> String:
	var c: RefCounted = _fresh()
	if String(c.call("lisibilite", "#FFFFFF")) != "noir":
		return "sur fond blanc le texte devrait etre noir"
	if String(c.call("lisibilite", "#000000")) != "blanc":
		return "sur fond noir le texte devrait etre blanc"
	var rep: String = String(c.call("report", "#000000", "#FFFFFF"))
	if not rep.contains("AAA"):
		return "le report devrait annoncer AAA pour noir/blanc : " + rep
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/color_tool_test.gd" $ColorToolTest


# 1. rand_tool.gd : aleatoire deterministe (class_name RandTool)
# ---------------------------------------------------------------------------
$RandTool = @'
class_name RandTool
extends RefCounted
## RandTool : aleatoire DETERMINISTE par graine (LCG 1103515245, comme
## backoffkit). meme graine = meme sequence, donc reproductible et testable.
## int_borne(graine, mini, maxi) entier dans [mini, maxi] (bornes inversees
## corrigees), flottant(graine) dans [0, 1), choix(graine, liste) un element,
## melange(graine, liste) Fisher-Yates, echantillon(graine, liste, n) sans
## remise. pur calcul : aucun fichier, aucun reseau. typage strict, ascii,
## tabs, aucun walrus.

const A: int = 1103515245
const C: int = 12345
const M: int = 2147483648

func _suivant(etat: int) -> int:
	return (etat * A + C) % M

func int_borne(graine: int, mini: int, maxi: int) -> Dictionary:
	if maxi < mini:
		var tmp: int = mini
		mini = maxi
		maxi = tmp
	var etat: int = _suivant(graine % M)
	var amplitude: int = maxi - mini + 1
	return {"ok": true, "valeur": mini + int(etat % amplitude), "error": ""}

func flottant(graine: int) -> float:
	var etat: int = _suivant(graine % M)
	return float(etat) / float(M)

func choix(graine: int, liste: Array) -> Dictionary:
	if liste.is_empty():
		return {"ok": false, "valeur": null, "error": "liste vide"}
	var r: Dictionary = int_borne(graine, 0, liste.size() - 1)
	return {"ok": true, "valeur": liste[int(r.get("valeur", 0))], "error": ""}

func melange(graine: int, liste: Array) -> Array:
	var out: Array = liste.duplicate()
	var etat: int = graine % M
	var i: int = out.size() - 1
	while i > 0:
		etat = _suivant(etat)
		var j: int = int(etat % (i + 1))
		var tmp: Variant = out[i]
		out[i] = out[j]
		out[j] = tmp
		i -= 1
	return out

func echantillon(graine: int, liste: Array, n: int) -> Dictionary:
	if n < 0 or n > liste.size():
		return {"ok": false, "valeurs": [], "error": "taille hors bornes"}
	var mel: Array = melange(graine, liste)
	var out: Array = []
	for i: int in range(n):
		out.append(mel[i])
	return {"ok": true, "valeurs": out, "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "rand : ERREUR : " + String(r.get("error", ""))
	if r.has("valeurs"):
		return "rand : " + str(r.get("valeurs"))
	return "rand : " + str(r.get("valeur"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/rand_tool.gd" $RandTool

# ---------------------------------------------------------------------------
# 2. tests/rand_tool_test.gd : 8 tests headless (pur calcul).
# ---------------------------------------------------------------------------
$RandToolTest = @'
extends RefCounted
## tests de RandTool : determinisme, bornes, choix, melange, echantillon,
## listes vides, bornes inversees, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/rand_tool.gd")
	g.reload()
	return g.new()

func test_determinisme() -> String:
	var t: RefCounted = _fresh()
	var a: Dictionary = t.call("int_borne", 42, 0, 100)
	var b: Dictionary = t.call("int_borne", 42, 0, 100)
	if int(a.get("valeur", -1)) != int(b.get("valeur", -2)):
		return "meme graine devrait donner la meme valeur"
	return ""

func test_bornes() -> String:
	var t: RefCounted = _fresh()
	for graine: int in range(1, 30):
		var r: Dictionary = t.call("int_borne", graine, 5, 9)
		var v: int = int(r.get("valeur", -1))
		if v < 5 or v > 9:
			return "valeur hors bornes : " + str(v)
	return ""

func test_bornes_inversees() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("int_borne", 7, 9, 5)
	if not bool(r.get("ok", false)) or int(r.get("valeur", -1)) < 5 or int(r.get("valeur", -1)) > 9:
		return "bornes inversees devraient etre corrigees : " + str(r)
	return ""

func test_flottant() -> String:
	var t: RefCounted = _fresh()
	for graine: int in range(1, 20):
		var f: float = float(t.call("flottant", graine))
		if f < 0.0 or f >= 1.0:
			return "flottant hors [0, 1) : " + str(f)
	return ""

func test_choix() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("choix", 3, ["a", "b", "c"])
	if not bool(r.get("ok", false)) or not ["a", "b", "c"].has(r.get("valeur")):
		return "choix devrait appartenir a la liste : " + str(r)
	if bool(t.call("choix", 3, []).get("ok", false)):
		return "une liste vide devrait echouer"
	return ""

func test_melange() -> String:
	var t: RefCounted = _fresh()
	var src: Array = [1, 2, 3, 4, 5, 6, 7, 8]
	var m1: Array = t.call("melange", 11, src)
	var m2: Array = t.call("melange", 11, src)
	if m1 != m2:
		return "meme graine devrait donner le meme melange"
	if m1.size() != src.size():
		return "le melange devrait conserver la taille"
	var somme: int = 0
	for v: Variant in m1:
		somme += int(v)
	if somme != 36:
		return "le melange devrait conserver les elements"
	return ""

func test_echantillon() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("echantillon", 5, [1, 2, 3, 4, 5], 3)
	if not bool(r.get("ok", false)) or (r.get("valeurs", []) as Array).size() != 3:
		return "echantillon de 3 attendu : " + str(r)
	if bool(t.call("echantillon", 5, [1, 2], 5).get("ok", false)):
		return "n superieur a la taille devrait echouer"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not String(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("int_borne", 9, 0, 10)
	if not String(t.call("report", r)).begins_with("rand : "):
		return "le report devrait citer la valeur"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/rand_tool_test.gd" $RandToolTest


$UuidTool = @'
class_name UuidTool
extends RefCounted
## UuidTool : identifiants uniques DETERMINISTES par graine (derivee LCG).
## genere(graine) : format canonique 8-4-4-4-12 (variante 4 au 3e groupe :
## chiffre 4, deux bits de tete 10 au 4e groupe). genere_lot(graine, n)
## : n identifiants distincts (plafond 64). court(graine) : 8 caracteres.
## est_uuid(u) : validation de format. pur calcul : aucun fichier, aucun
## reseau. typage strict, ascii, tabs, aucun walrus.

const A: int = 1103515245
const C: int = 12345
const M: int = 2147483648
const HEXES: String = "0123456789abcdef"
const MAX_LOT: int = 64

func _hexa(etat: int, n: int, graine: int) -> String:
	var out: String = ""
	var e: int = (etat * A + C) % M
	for i: int in range(n):
		out += HEXES[e % 16]
		e = (e * A + C) % M
	return out

func genere(graine: int) -> String:
	var g1: String = _hexa(graine, 8, graine)
	var g2: String = _hexa(graine + 1, 4, graine)
	var g3: String = "4" + _hexa(graine + 2, 3, graine)
	var g4: String = HEXES[8 + (graine % 4)] + _hexa(graine + 3, 3, graine)
	var g5: String = _hexa(graine + 4, 12, graine)
	return g1 + "-" + g2 + "-" + g3 + "-" + g4 + "-" + g5

func genere_lot(graine: int, n: int) -> Dictionary:
	if n < 1 or n > MAX_LOT:
		return {"ok": false, "uuids": [], "error": "lot hors bornes (1 a 64)"}
	var out: Array = []
	var vus: Dictionary = {}
	var i: int = 0
	while out.size() < n:
		var u: String = genere(graine + i * 7919)
		if not vus.has(u):
			vus[u] = true
			out.append(u)
		i += 1
	return {"ok": true, "uuids": out, "error": ""}

func court(graine: int) -> String:
	return _hexa(graine, 8, graine)

func est_uuid(u: String) -> bool:
	var parties: PackedStringArray = u.to_lower().split("-", false)
	if parties.size() != 5:
		return false
	var tailles: Array = [8, 4, 4, 4, 12]
	for i: int in range(5):
		if parties[i].length() != int(tailles[i]):
			return false
		for c: String in parties[i]:
			if HEXES.find(c) == -1:
				return false
	if parties[2].substr(0, 1) != "4":
		return false
	return true

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "uuid : ERREUR : " + String(r.get("error", ""))
	return "uuid : " + str(r.get("uuids"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/uuid_tool.gd" $UuidTool

# ---------------------------------------------------------------------------
# 2. tests/uuid_tool_test.gd : 8 tests headless (pur calcul).
# ---------------------------------------------------------------------------
$UuidToolTest = @'
extends RefCounted
## tests de UuidTool : format, determinisme, unicite de lot, bornes,
## validation, court, variante, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/uuid_tool.gd")
	g.reload()
	return g.new()

func test_format() -> String:
	var t: RefCounted = _fresh()
	var u: String = String(t.call("genere", 42))
	if not bool(t.call("est_uuid", u)):
		return "uuid genere devrait etre valide : " + u
	if u.length() != 36:
		return "un uuid fait 36 caracteres : " + u
	return ""

func test_determinisme() -> String:
	var t: RefCounted = _fresh()
	if String(t.call("genere", 7)) != String(t.call("genere", 7)):
		return "meme graine devrait donner le meme uuid"
	return ""

func test_variante() -> String:
	var t: RefCounted = _fresh()
	var u: String = String(t.call("genere", 123))
	if u.split("-")[2].substr(0, 1) != "4":
		return "le 3e groupe devrait commencer par 4 : " + u
	return ""

func test_lot() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("genere_lot", 5, 10)
	var us: Array = r.get("uuids", [])
	if not bool(r.get("ok", false)) or us.size() != 10:
		return "lot de 10 attendu : " + str(r)
	var vus: Dictionary = {}
	for u: Variant in us:
		if vus.has(u):
			return "doublon dans le lot : " + str(u)
		vus[String(u)] = true
	return ""

func test_lot_bornes() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("genere_lot", 5, 0).get("ok", false)):
		return "un lot de 0 devrait echouer"
	if bool(t.call("genere_lot", 5, 65).get("ok", false)):
		return "un lot de 65 devrait echouer"
	return ""

func test_est_uuid() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("est_uuid", "pas-un-uuid")):
		return "un format libre devrait etre refuse"
	if bool(t.call("est_uuid", "12345678-1234-41234-1234-123456789012")):
		return "une mauvaise taille devrait etre refusee"
	if bool(t.call("est_uuid", "12345678-1234-3123-1234-123456789012")):
		return "une variante autre que 4 devrait etre refusee"
	return ""

func test_court() -> String:
	var t: RefCounted = _fresh()
	var c: String = String(t.call("court", 99))
	if c.length() != 8:
		return "l identifiant court fait 8 caracteres : " + c
	if String(t.call("court", 99)) != c:
		return "l identifiant court devrait etre deterministe"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not String(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("genere_lot", 3, 2)
	if not String(t.call("report", r)).begins_with("uuid : "):
		return "le report devrait citer les uuids"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/uuid_tool_test.gd" $UuidToolTest


# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($HexTool, $HexToolTest, $ColorTool, $ColorToolTest, $RandTool, $RandToolTest, $UuidTool, $UuidToolTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[HEXKIT] module hexadecimal v6.52 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[HEXKIT] branchements : TOOL hex_dump (agentcorekit), commande /hex (ui)." -ForegroundColor Green
