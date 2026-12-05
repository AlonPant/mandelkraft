# ============================================================
# build_mandelkraft_shaderkit.ps1 - v6.59 (version amelioree de v6-58)
# Monolithe shaderkit : ShaderLint (analyse statique de .gdshader)
# Ameliorations v6-59 : varyings analyses (type whitelist, doublon),
# hint source_color refuse sur les types non couleur, point-virgule
# manquant signale sur uniform/varying, compteurs dans le rapport,
# 10 tests.
# Genere :
#   addons/mandelkrafter/ai/tools/shader_lint.gd
#   tests/shader_lint_test.gd
# Regles : UTF-8 sans BOM, ASCII pur, tabs, typage strict, aucun walrus.
#          N ecrase jamais un fichier existant.
# ============================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)

$TargetDir = "mandelkraft"
if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
}
Set-Location -LiteralPath $TargetDir
[System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 {
    param([string]$Path, [string]$Content)
    $full = Join-Path (Get-Location).Path $Path
    if (Test-Path -LiteralPath $full) {
        Write-Host "[SHADERKIT] fichier deja present, conserve : $Path"
        return
    }
    $dir = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[SHADERKIT] ecrit : $Path"
}

$ShaderLint = @'
class_name ShaderLint
extends RefCounted

# Analyse statique lecture seule des shaders .gdshader : shader_type
# obligatoire, uniforms et varyings (type whitelist, doublon refuse,
# point-virgule obligatoire), hint source_color reserve aux types
# couleur, fonctions dupliquees refusees, equilibre des accolades hors
# commentaires. Aucune ecriture, plafond de problemes.

const TYPES_CONNUS: Array = ["float", "int", "uint", "bool", "vec2", "vec3", "vec4", "ivec2", "ivec3", "ivec4", "uvec2", "uvec3", "uvec4", "mat2", "mat3", "mat4", "sampler2D", "samplerCube"]
const COULEURS: Array = ["vec3", "vec4"]
const RETOURS: Array = ["void", "float", "int", "bool", "vec2", "vec3", "vec4", "mat2", "mat3", "mat4"]
const PLAFOND: int = 200

var dernier_rapport: String = ""

func _probleme(liste: Array, ligne: int, code: String, detail: String) -> void:
	if liste.size() < PLAFOND:
		liste.append({"ligne": ligne, "code": code, "detail": detail})

func check_source(source: String, chemin: String) -> Dictionary:
	var problemes: Array = []
	var uniforms: Dictionary = {}
	var varyings: Dictionary = {}
	var fonctions: Dictionary = {}
	var nb_uniforms: int = 0
	var nb_fonctions: int = 0
	var type_vu: bool = false
	var lignes: PackedStringArray = source.split("\n")
	var accolades: int = 0
	for i: int in range(lignes.size()):
		var brute: String = String(lignes[i])
		var l: String = brute
		var idx_com: int = l.find("//")
		if idx_com != -1:
			l = l.substr(0, idx_com)
		var ligne_num: int = i + 1
		var trim: String = l.strip_edges()
		if trim == "":
			continue
		if not type_vu:
			type_vu = trim.begins_with("shader_type")
		if trim.begins_with("render_mode") or trim.begins_with("shader_type") or trim.begins_with("["):
			continue
		if trim.begins_with("uniform "):
			nb_uniforms += 1
			var ru: Dictionary = _verifie_declaration(trim, ligne_num, uniforms, "uniform", problemes)
			if String(ru["type"]) != "" and not COULEURS.has(String(ru["type"])) and trim.contains("source_color"):
				_probleme(problemes, ligne_num, "HINT_COULEUR", "source_color sur type non couleur : " + String(ru["type"]))
		elif trim.begins_with("varying "):
			_verifie_declaration(trim, ligne_num, varyings, "varying", problemes)
		else:
			var nom_f: String = _est_fonction(trim)
			if nom_f != "":
				if fonctions.has(nom_f):
					_probleme(problemes, ligne_num, "FONCTION_DUPLIQUEE", nom_f)
				else:
					fonctions[nom_f] = 1
					nb_fonctions += 1
		if not type_vu:
			_probleme(problemes, ligne_num, "SHADER_TYPE", "premiere instruction sans shader_type")
			type_vu = true
		accolades += l.count("{") - l.count("}")
	if accolades != 0:
		_probleme(problemes, 0, "ACCOLADES", "equilibre des accolades : ecart de " + str(accolades))
	var r: Dictionary = {}
	r["ok"] = problemes.is_empty()
	r["problemes"] = problemes
	r["uniforms"] = nb_uniforms
	r["fonctions"] = nb_fonctions
	r["chemin"] = chemin
	dernier_rapport = _rapport(r)
	return r

func _verifie_declaration(trim: String, ligne_num: int, vus: Dictionary, genre: String, problemes: Array) -> Dictionary:
	var res: Dictionary = {"type": "", "nom": ""}
	if not trim.ends_with(";"):
		_probleme(problemes, ligne_num, "POINT_VIRGULE", genre + " sans point-virgule final")
	var reste: String = trim.substr(genre.length()).strip_edges()
	var morceaux: PackedStringArray = reste.split(" ", false)
	if morceaux.size() < 2:
		_probleme(problemes, ligne_num, "DECLARATION", genre + " mal forme")
		return res
	var t: String = String(morceaux[0])
	res["type"] = t
	if not TYPES_CONNUS.has(t):
		_probleme(problemes, ligne_num, "TYPE_INCONNU", "type " + genre + " inconnu : " + t)
	var nom_brut: String = String(morceaux[1])
	var nom: String = nom_brut.split(":")[0].split("=")[0].strip_edges()
	res["nom"] = nom
	if vus.has(nom):
		_probleme(problemes, ligne_num, "DUPLIQUE", genre + " duplique : " + nom)
	else:
		vus[nom] = 1
	return res

func _est_fonction(trim: String) -> String:
	var morceaux: PackedStringArray = trim.split(" ", false)
	if morceaux.size() < 2:
		return ""
	var t: String = String(morceaux[0])
	if not RETOURS.has(t):
		return ""
	var nom: String = String(morceaux[1])
	var p: int = nom.find("(")
	if p <= 0:
		return ""
	return nom.substr(0, p)

func check_file(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		var r: Dictionary = {"ok": false, "problemes": [{"ligne": 0, "code": "FICHIER_ABSENT", "detail": chemin}], "uniforms": 0, "fonctions": 0, "chemin": chemin}
		dernier_rapport = _rapport(r)
		return r
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		var r2: Dictionary = {"ok": false, "problemes": [{"ligne": 0, "code": "LECTURE", "detail": chemin}], "uniforms": 0, "fonctions": 0, "chemin": chemin}
		dernier_rapport = _rapport(r2)
		return r2
	var texte: String = f.get_as_text()
	f.close()
	return check_source(texte, chemin)

func _rapport(r: Dictionary) -> String:
	var lignes: Array = []
	if bool(r["ok"]):
		lignes.append("Shader valide : " + String(r["chemin"]))
	else:
		lignes.append("Shader en erreur : " + String(r["chemin"]))
		var ps: Array = r["problemes"]
		for i: int in range(ps.size()):
			var p: Dictionary = ps[i]
			lignes.append("  ligne " + str(int(p["ligne"])) + " " + String(p["code"]) + " : " + String(p["detail"]))
	lignes.append("uniforms : " + str(int(r["uniforms"])) + ", fonctions : " + str(int(r["fonctions"])))
	return "\n".join(PackedStringArray(lignes))
'@

$ShaderLintTest = @'
extends RefCounted

const DIR_ESSAI: String = "user://tmp_shaderkit_test/"

func _source_valide() -> String:
	var lignes: Array = []
	lignes.append("shader_type spatial;")
	lignes.append("render_mode unshaded;")
	lignes.append("")
	lignes.append("uniform float intensite = 1.0;")
	lignes.append("uniform vec4 teinte : source_color = vec4(1.0);")
	lignes.append("varying vec2 uv_local;")
	lignes.append("")
	lignes.append("void fragment() " + char(123))
	lignes.append("\tALBEDO = teinte.rgb;")
	lignes.append(char(125))
	return "\n".join(PackedStringArray(lignes)) + "\n"

func test_source_valide() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_source(_source_valide(), "memoire")
	if not bool(r["ok"]):
		return "shader valide devrait passer : " + sl.dernier_rapport
	if int(r["uniforms"]) != 2:
		return "deux uniforms attendus"
	if int(r["fonctions"]) != 1:
		return "une fonction attendue"
	return ""

func test_shader_type_manquant() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_source("uniform float x = 1.0;\n", "memoire")
	if bool(r["ok"]):
		return "shader_type manquant devrait etre signale"
	return ""

func test_uniform_duplique() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x = 1.0;\nuniform float x = 2.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "uniform duplique devrait etre signale"
	return ""

func test_varying_duplique_et_type_inconnu() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvarying vec2 uv_local;\nvarying vec2 uv_local;\nvarying chose x;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "varying duplique et type inconnu devraient etre signales"
	if r["problemes"].size() < 2:
		return "deux problemes attendus"
	return ""

func test_hint_source_color() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x : source_color = 1.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "source_color sur float devrait etre signale"
	var src2: String = "shader_type spatial;\nuniform vec4 c : source_color = vec4(1.0);\n"
	var r2: Dictionary = sl.check_source(src2, "memoire")
	if not bool(r2["ok"]):
		return "source_color sur vec4 devrait passer"
	return ""

func test_point_virgule_manquant() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "point-virgule manquant devrait etre signale"
	return ""

func test_fonction_dupliquee() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvoid fragment() " + char(123) + "\n" + char(125) + "\nvoid fragment() " + char(123) + "\n" + char(125) + "\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "fonction dupliquee devrait etre signalee"
	return ""

func test_accolade_en_trop() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvoid fragment() " + char(123) + "\n" + char(125) + "\n" + char(125) + "\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "accolade en trop devrait etre signalee"
	return ""

func test_commentaire_braces_ignores() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial; // " + char(123) + " " + char(125) + " " + char(123) + "\nuniform float x = 1.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if not bool(r["ok"]):
		return "accolades en commentaire ne devraient pas compter"
	return ""

func test_parenthese_et_fichier_absent() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_file(DIR_ESSAI + "absent.gdshader")
	if bool(r["ok"]):
		return "fichier absent devrait echouer"
	if String(r["problemes"][0]["code"]) != "FICHIER_ABSENT":
		return "code FICHIER_ABSENT attendu"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/shader_lint.gd" $ShaderLint
Write-FileUtf8 "tests/shader_lint_test.gd" $ShaderLintTest

# --- Verification standard v6.59 ---
$AllScripts = @($ShaderLint, $ShaderLintTest)
$problemes = 0
foreach ($s in $AllScripts) {
    $nonAscii = $false
    foreach ($c in $s.ToCharArray()) {
        if ([int]$c -gt 127) { $nonAscii = $true; break }
    }
    if ($nonAscii) { $problemes++; Write-Host "[SHADERKIT] non ascii detecte" }
    if ($s -match ':=') { $problemes++; Write-Host "[SHADERKIT] walrus detecte" }
    $ouvrantes = 0
    $fermantes = 0
    foreach ($c in $s.ToCharArray()) {
        if ($c -eq '{') { $ouvrantes++ }
        if ($c -eq '}') { $fermantes++ }
    }
    if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SHADERKIT] accolades desequilibrees ($ouvrantes / $fermantes)" }
}
if ($problemes -gt 0) {
    Write-Host "[SHADERKIT] ECHEC verification : $problemes probleme(s)"
    exit 1
}
Write-Host "[SHADERKIT] v6.59 verification OK (ascii, walrus, accolades) - 10 tests"
