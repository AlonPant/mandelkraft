# ============================================================================
#  v6.53 : correction : json_path_table.gd has() appelait get(data, chemin) non qualifie,
#  resolu par le parseur comme Object.get (1 argument max) -> Parse Error ligne 48
#  erreur Too many arguments for get() call, ligne 48 : remplacee par l appel explicite get_valeur(data, chemin).
#  RE-COPIER ce monolithe.
# ============================================================================

# ============================================================================
#  v6.42 : FUSION de build_mandelkraft_jsonpathkit.ps1 (sections conservees byte-exact).
#  build_mandelkraft_tablekit.ps1 - MONOLITHE TABLEAUX TEXTE v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/table_tool.gd : TableTool (class_name,
#     RefCounted) : rendu de tableaux texte monospace (largeurs calculees,
#     bordures, alignement a gauche, troncature des cellules, plafonds),
#     table_from_dicos (cles communes), report ; pur calcul, aucun fichier,
#     aucun reseau ;
#   - tests/table_tool_test.gd : 8 tests headless.
#   - branchements : TOOL table_render (agentcorekit), commande /table (ui).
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

Write-Host "[TABLEKIT] installation du module tableaux texte v6.40..." -ForegroundColor Cyan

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
# 1. table_tool.gd : tableaux texte monospace (class_name TableTool)
# ---------------------------------------------------------------------------
$TableTool = @'
class_name TableTool
extends RefCounted
## TableTool : rendu de tableaux texte pour fenetres et logs de l agent.
## render(entetes, lignes, largeur_max_cellule 32, plafond 200 lignes) :
## colonnes dimensionnees au contenu, bordures + - |, troncature avec
## "...". table_from_dicos(dicos) : entetes = cles communes triees.
## pur calcul : aucun fichier, aucun reseau. typage strict, ascii, tabs,
## aucun walrus.

const MAX_CELLULE: int = 32
const MAX_LIGNES: int = 200

func _cellule(v: Variant, largeur: int) -> String:
	var s: String = str(v).replace("\n", " ").replace("\t", " ")
	if s.length() > largeur:
		s = s.substr(0, largeur - 3) + "..."
	return s.rpad(largeur)

func render(entetes: Array, lignes: Array, largeur_max: int = MAX_CELLULE) -> Dictionary:
	if entetes.is_empty():
		return {"ok": false, "table": "", "error": "entetes vides"}
	if lignes.size() > MAX_LIGNES:
		return {"ok": false, "table": "", "error": "trop de lignes (plafond 200)"}
	var lmax: int = clampi(largeur_max, 6, MAX_CELLULE)
	var largeurs: Array = []
	for i: int in range(entetes.size()):
		largeurs.append(mini(String(entetes[i]).length(), lmax))
	for ligne: Variant in lignes:
		var vals: Array = ligne as Array
		if vals.size() != entetes.size():
			return {"ok": false, "table": "", "error": "ligne de " + str(vals.size()) + " colonnes au lieu de " + str(entetes.size())}
		for i: int in range(vals.size()):
			var l: int = mini(str(vals[i]).length(), lmax)
			if l > int(largeurs[i]):
				largeurs[i] = l
	var separateur: String = "+"
	for l: int in largeurs:
		separateur += "-".repeat(l + 2) + "+"
	var sortie: PackedStringArray = PackedStringArray()
	sortie.append(separateur)
	var ligne_h: String = "|"
	for i: int in range(entetes.size()):
		ligne_h += " " + _cellule(entetes[i], int(largeurs[i])) + " |"
	sortie.append(ligne_h)
	sortie.append(separateur)
	for ligne: Variant in lignes:
		var vals: Array = ligne as Array
		var l2: String = "|"
		for i: int in range(vals.size()):
			l2 += " " + _cellule(vals[i], int(largeurs[i])) + " |"
		sortie.append(l2)
	sortie.append(separateur)
	return {"ok": true, "table": "\n".join(sortie), "error": ""}

func table_from_dicos(dicos: Array, largeur_max: int = MAX_CELLULE) -> Dictionary:
	if dicos.is_empty():
		return {"ok": false, "table": "", "error": "aucune donnee"}
	var cles: Array = []
	for d: Variant in dicos:
		var dd: Dictionary = d as Dictionary
		for k: Variant in dd:
			if not cles.has(String(k)):
				cles.append(String(k))
	cles.sort()
	var lignes: Array = []
	for d: Variant in dicos:
		var dd2: Dictionary = d as Dictionary
		var ligne: Array = []
		for k: String in cles:
			ligne.append(String(dd2.get(k, "")))
		lignes.append(ligne)
	return render(cles, lignes, largeur_max)

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "table : ERREUR : " + String(r.get("error", ""))
	return "table :\n" + String(r.get("table"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/table_tool.gd" $TableTool

# ---------------------------------------------------------------------------
# 2. tests/table_tool_test.gd : 8 tests headless (pur calcul).
# ---------------------------------------------------------------------------
$TableToolTest = @'
extends RefCounted
## tests de TableTool : rendu, largeurs, troncature, coherence des lignes,
## dicos, plafonds, cas limites, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/table_tool.gd")
	g.reload()
	return g.new()

func test_render_simple() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["Nom", "Age"], [["Ada", 36], ["Alan", 41]])
	if not bool(r.get("ok", false)):
		return "rendu en echec : " + str(r)
	var s: String = String(r.get("table", ""))
	if not s.contains("Ada") or not s.contains("36"):
		return "le tableau devrait contenir les valeurs"
	if not s.begins_with("+"):
		return "le tableau devrait commencer par une bordure"
	return ""

func test_largeurs() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["A", "B"], [["longvaleur", 1]])
	var s: String = String(r.get("table", ""))
	if not s.contains("longvaleur"):
		return "la colonne devrait s elargir au contenu"
	var lignes: PackedStringArray = s.split("\n", false)
	if lignes.size() != 5:
		return "entete + 1 ligne + 3 bordures = 5 lignes : " + str(lignes.size())
	return ""

func test_troncature() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["Texte"], [["x".repeat(50)]], 12)
	var s: String = String(r.get("table", ""))
	if not s.contains("..."):
		return "une cellule trop longue devrait etre tronquee"
	if s.contains("x".repeat(50)):
		return "la cellule ne devrait pas rester entiere"
	return ""

func test_coherence() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["A", "B"], [["seule"]])
	if bool(r.get("ok", false)):
		return "une ligne incoherente devrait echouer"
	if not String(r.get("error", "")).contains("au lieu de"):
		return "l erreur devrait expliquer : " + str(r)
	return ""

func test_dicos() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("table_from_dicos", [{"b": 2, "a": 1}, {"a": 3, "b": 4, "c": 5}])
	if not bool(r.get("ok", false)):
		return "rendu dicos en echec : " + str(r)
	var s: String = String(r.get("table", ""))
	if not s.contains("c") or not s.contains("5"):
		return "les cles communes devraient inclure c : " + s
	return ""

func test_plafonds() -> String:
	var t: RefCounted = _fresh()
	var grosses: Array = []
	for i: int in range(201):
		grosses.append([i])
	if bool(t.call("render", ["N"], grosses).get("ok", false)):
		return "plus de 200 lignes devrait echouer"
	if bool(t.call("render", [], []).get("ok", false)):
		return "des entetes vides devraient echouer"
	return ""

func test_valeurs_multilignes() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["V"], [["a\nb"]])
	if not bool(r.get("ok", false)):
		return "rendu en echec : " + str(r)
	var s: String = String(r.get("table", ""))
	if s.split("\n", false).size() != 5:
		return "les retours de ligne devraient etre aplaties"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not String(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("render", ["X"], [[1]])
	if not String(t.call("report", r)).begins_with("table :"):
		return "le report devrait contenir le tableau"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/table_tool_test.gd" $TableToolTest


$CsvKit = @'
class_name CsvKit
extends RefCounted
## CsvKit : lecture et ecriture CSV. parse(texte, delimiteur) : machine a
## etats (guillemets, guillemet double = echappement, delimiteur et retour
## ligne dans une cellule guillemee) ; serialize(rows, delimiteur) : cite
## une cellule des qu elle contient le delimiteur, un guillemet ou un
## retour ligne. plafonds : 10000 lignes, 64 colonnes, 4000 caracteres par
## cellule. aucun reseau, aucun arbre de scene : testable headless.
## ascii pur, typage strict.

const MAX_LIGNES: int = 10000
const MAX_COLONNES: int = 64
const MAX_CELLULE: int = 4000

func parse(texte: String, delimiteur: String = ",") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "lignes": [], "nb_lignes": 0}
	if delimiteur.length() != 1:
		out["error"] = "le delimiteur doit etre un seul caractere"
		return out
	if texte.is_empty():
		out["error"] = "texte vide"
		return out
	var lignes: Array = []
	var ligne: Array = []
	var cellule: String = ""
	var cite: bool = false
	var i: int = 0
	var n: int = texte.length()
	while i < n:
		if lignes.size() >= MAX_LIGNES:
			out["error"] = "plafond de lignes atteint (" + str(MAX_LIGNES) + ")"
			return out
		var c: String = texte[i]
		if cite:
			if c == "\"":
				if i + 1 < n and texte[i + 1] == "\"":
					cellule += "\""
					i += 2
					continue
				cite = false
			else:
				if cellule.length() >= MAX_CELLULE:
					out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
					return out
				cellule += c
		elif c == "\"":
			if cellule == "":
				cite = true
			else:
				out["error"] = "guillemet inattendu dans une cellule non citee"
				return out
		elif c == delimiteur:
			ligne.append(cellule)
			cellule = ""
		elif c == "\r":
			pass
		elif c == "\n":
			ligne.append(cellule)
			cellule = ""
			lignes.append(ligne)
			ligne = []
		else:
			if cellule.length() >= MAX_CELLULE:
				out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
				return out
			cellule += c
		i += 1
	if cite:
		out["error"] = "guillemet non ferme"
		return out
	if cellule != "" or not ligne.is_empty():
		ligne.append(cellule)
		lignes.append(ligne)
	for l in lignes:
		if (l as Array).size() > MAX_COLONNES:
			out["error"] = "trop de colonnes (plafond " + str(MAX_COLONNES) + ")"
			return out
	out["ok"] = true
	out["lignes"] = lignes
	out["nb_lignes"] = lignes.size()
	return out

func serialize(rows: Array, delimiteur: String = ",") -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "texte": ""}
	if delimiteur.length() != 1:
		out["error"] = "le delimiteur doit etre un seul caractere"
		return out
	if rows.size() > MAX_LIGNES:
		out["error"] = "plafond de lignes atteint (" + str(MAX_LIGNES) + ")"
		return out
	var sorties: Array = []
	for r in rows:
		var cells: Array = r as Array
		if cells == null:
			out["error"] = "chaque ligne doit etre un tableau"
			return out
		if cells.size() > MAX_COLONNES:
			out["error"] = "trop de colonnes (plafond " + str(MAX_COLONNES) + ")"
			return out
		var ligne_s: String = ""
		var premier: bool = true
		for c in cells:
			var cellule: String = String(c)
			if cellule.length() > MAX_CELLULE:
				out["error"] = "cellule trop longue (plafond " + str(MAX_CELLULE) + ")"
				return out
			if cellule.contains(delimiteur) or cellule.contains("\"") or cellule.contains("\n"):
				cellule = "\"" + cellule.replace("\"", "\"\"") + "\""
			if not premier:
				ligne_s += delimiteur
			premier = false
			ligne_s += cellule
		sorties.append(ligne_s)
	out["ok"] = true
	out["texte"] = "\n".join(sorties)
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/csv_kit.gd" $CsvKit

# ---------------------------------------------------------------------------
# 2. csv_kit_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$CsvKitTest = @'
extends RefCounted
## tests de CsvKit : 8 tests headless.

func _csv() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/csv_kit.gd").new()

func test_parse_simple() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "a,b,c\n1,2,3\n")
	if not bool(r.get("ok", false)):
		return "parse simple devrait reussir : " + String(r.get("error", ""))
	if int(r.get("nb_lignes", 0)) != 2:
		return "2 lignes attendues"
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if String(l0[0]) != "a" or String(l0[2]) != "c":
		return "les cellules attendues ne correspondent pas"
	return ""

func test_delimiteur_cite() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"a,b\",c\n")
	if not bool(r.get("ok", false)):
		return "parse cite devrait reussir : " + String(r.get("error", ""))
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if String(l0[0]) != "a,b" or String(l0[1]) != "c":
		return "la cellule citee devrait contenir le delimiteur"
	return ""

func test_guillemet_double() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"il a dit \"\"bonjour\"\"\",fin\n")
	if not bool(r.get("ok", false)):
		return "parse echappe devrait reussir : " + String(r.get("error", ""))
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if String(l0[0]) != "il a dit \"bonjour\"":
		return "le guillemet double devrait devenir un guillemet simple"
	return ""

func test_retour_ligne_cite() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"ligne1\nligne2\",suite\n")
	if not bool(r.get("ok", false)):
		return "le retour ligne cite devrait passer : " + String(r.get("error", ""))
	if int(r.get("nb_lignes", 0)) != 1:
		return "une seule ligne logique attendue"
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if String(l0[0]) != "ligne1\nligne2":
		return "la cellule devrait contenir le retour ligne"
	return ""

func test_aller_retour() -> String:
	var k: RefCounted = _csv()
	var rows: Array = [["nom", "note"], ["duval", "a, b et c"], ["vide", ""]]
	var s: Dictionary = k.call("serialize", rows, ",")
	if not bool(s.get("ok", false)):
		return "serialize devrait reussir : " + String(s.get("error", ""))
	var p: Dictionary = k.call("parse", String(s.get("texte", "")), ",")
	if not bool(p.get("ok", false)):
		return "le texte serialize devrait repasser au parse : " + String(p.get("error", ""))
	var l1: Array = ((p.get("lignes", []) as Array)[1]) as Array
	if String(l1[1]) != "a, b et c":
		return "l aller-retour devrait conserver la cellule citee"
	return ""

func test_delimiteur_invalide() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "a;b\n", ";,")
	if bool(r.get("ok", true)):
		return "un delimiteur de 2 caracteres devrait etre refuse"
	var r2: Dictionary = k.call("serialize", [["a"]], "")
	if bool(r2.get("ok", true)):
		return "un delimiteur vide devrait etre refuse"
	return ""

func test_trop_de_colonnes() -> String:
	var k: RefCounted = _csv()
	var rows: Array = []
	var i: int = 0
	var ligne: Array = []
	while i < 65:
		ligne.append("c" + str(i))
		i += 1
	rows.append(ligne)
	var r: Dictionary = k.call("serialize", rows, ",")
	if bool(r.get("ok", true)):
		return "65 colonnes devraient etre refusees"
	return ""

func test_cellule_trop_longue() -> String:
	var k: RefCounted = _csv()
	var gros: String = ""
	var i2: int = 0
	while i2 < 401:
		gros += "0123456789"
		i2 += 1
	var r: Dictionary = k.call("parse", gros + ",fin\n")
	if bool(r.get("ok", true)):
		return "une cellule au-dela du plafond devrait etre refusee"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/csv_kit_test.gd" $CsvKitTest


# --- sections fusionnees depuis build_mandelkraft_jsonpathkit.ps1 (contenu byte-exact, v6.42) ---
# 1. json_path_table.gd : lecture pointee de structures JSON (class_name TableJsonPath)
# ---------------------------------------------------------------------------
$TableJsonPath = @'
class_name TableJsonPath
extends RefCounted
## TableJsonPath : lecture pointee d une structure JSON en memoire. le chemin
## "missions.0.nom" descend dans les Dictionary par cle et dans les Array
## par index numerique. plafonds stricts (12 segments, 32 caracteres par
## segment). parse lit un fichier JSON (absent ou corrompu = echec explique).
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_SEGMENTS: int = 12
const MAX_SEGMENT: int = 32

var last_report: Dictionary = {}

func _segments(chemin: String) -> Dictionary:
	if chemin.strip_edges() == "":
		return {"ok": false, "segments": [], "error": "chemin vide"}
	var morceaux: PackedStringArray = chemin.split(".")
	if morceaux.size() > MAX_SEGMENTS:
		return {"ok": false, "segments": [], "error": "trop de segments (max 12)"}
	for m: String in morceaux:
		if m == "" or m.length() > MAX_SEGMENT:
			return {"ok": false, "segments": [], "error": "segment vide ou trop long"}
	return {"ok": true, "segments": Array(morceaux), "error": ""}

func get_valeur(data: Variant, chemin: String) -> Dictionary:
	var s: Dictionary = _segments(chemin)
	if not bool(s.get("ok", false)):
		return {"ok": false, "valeur": null, "error": String(s.get("error", ""))}
	var courant: Variant = data
	for seg: String in s.get("segments", []):
		var t: int = typeof(courant)
		if t == TYPE_DICTIONARY:
			if not (courant as Dictionary).has(seg):
				return {"ok": false, "valeur": null, "error": "cle absente : " + seg}
			courant = (courant as Dictionary).get(seg)
		elif t == TYPE_ARRAY:
			if not seg.is_valid_int():
				return {"ok": false, "valeur": null, "error": "index non numerique : " + seg}
			var idx: int = int(seg)
			if idx < 0 or idx >= (courant as Array).size():
				return {"ok": false, "valeur": null, "error": "index hors bornes : " + seg}
			courant = (courant as Array)[idx]
		else:
			return {"ok": false, "valeur": null, "error": "le chemin sort de la structure a : " + seg}
	return {"ok": true, "valeur": courant, "error": ""}

func has(data: Variant, chemin: String) -> bool:
	return bool(get_valeur(data, chemin).get("ok", false))

func parse(fichier: String) -> Dictionary:
	if not FileAccess.file_exists(fichier):
		return {"ok": false, "data": null, "error": "fichier absent : " + fichier}
	var f: FileAccess = FileAccess.open(fichier, FileAccess.READ)
	if f == null:
		return {"ok": false, "data": null, "error": "ouverture impossible : " + fichier}
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) == TYPE_NIL:
		return {"ok": false, "data": null, "error": "json invalide : " + fichier}
	return {"ok": true, "data": data, "error": ""}

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "json : ERREUR : " + String(r.get("error", ""))
	return "json : " + JSON.stringify(r.get("valeur"), "  ")
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/json_path_table.gd" $TableJsonPath

# ---------------------------------------------------------------------------
# 2. tests/json_path_table_test.gd : 8 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau).
# ---------------------------------------------------------------------------
$JsonPathTest = @'
extends RefCounted
## tests de TableJsonPath : descente simple, index de tableau, combinaison,
## erreurs (cle absente, index hors bornes, non numerique), plafonds,
## parse de fichier, fichier corrompu, has.

const TMP: String = "user://mk_jsonpathkit_test/data.json"

var echantillon: Dictionary = {"projet": {"nom": "mandelkraft", "kits": ["a", "b", "c"], "profond": {"liste": [10, {"cache": 42}]}}}

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/json_path_table.gd")
	g.reload()
	return g.new()

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")

func test_cle_simple() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.nom")
	if not bool(r.get("ok", false)) or String(r.get("valeur", "")) != "mandelkraft":
		return "projet.nom devrait valoir mandelkraft : " + str(r)
	return ""

func test_index_tableau() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.kits.1")
	if not bool(r.get("ok", false)) or String(r.get("valeur", "")) != "b":
		return "projet.kits.1 devrait valoir b : " + str(r)
	return ""

func test_profond() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.profond.liste.1.cache")
	if not bool(r.get("ok", false)) or int(r.get("valeur", 0)) != 42:
		return "le chemin profond devrait trouver 42 : " + str(r)
	return ""

func test_erreurs() -> String:
	var j: RefCounted = _fresh()
	if bool(j.call("get_valeur", echantillon, "projet.absent").get("ok", false)):
		return "une cle absente devrait echouer"
	if bool(j.call("get_valeur", echantillon, "projet.kits.9").get("ok", false)):
		return "un index hors bornes devrait echouer"
	if bool(j.call("get_valeur", echantillon, "projet.kits.x").get("ok", false)):
		return "un index non numerique devrait echouer"
	if bool(j.call("get_valeur", echantillon, "").get("ok", false)):
		return "un chemin vide devrait echouer"
	return ""

func test_has() -> String:
	var j: RefCounted = _fresh()
	if not bool(j.call("has", echantillon, "projet.nom")):
		return "has devrait confirmer projet.nom"
	if bool(j.call("has", echantillon, "projet.absent")):
		return "has devrait refuser projet.absent"
	return ""

func test_plafond_segments() -> String:
	var j: RefCounted = _fresh()
	var chemin: String = "a"
	var i: int = 0
	while i < 15:
		chemin += ".b"
		i += 1
	if bool(j.call("get_valeur", echantillon, chemin).get("ok", false)):
		return "un chemin de plus de 12 segments devrait etre refuse"
	return ""

func test_parse_fichier() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_jsonpathkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("{\"cle\": {\"valeur\": 7}}")
	f.close()
	var j: RefCounted = _fresh()
	var p: Dictionary = j.call("parse", TMP)
	if not bool(p.get("ok", false)):
		return "le parse devrait reussir : " + str(p)
	var r: Dictionary = j.call("get_valeur", p.get("data"), "cle.valeur")
	if int(r.get("valeur", 0)) != 7:
		return "la lecture pointee apres parse devrait trouver 7 : " + str(r)
	_clean()
	return ""

func test_parse_corrompu() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_jsonpathkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("pas du json ]")
	f.close()
	var j: RefCounted = _fresh()
	if bool(j.call("parse", TMP).get("ok", false)):
		return "un fichier corrompu devrait echouer"
	if bool(j.call("parse", "user://mk_jsonpathkit_test/absent.json").get("ok", false)):
		return "un fichier absent devrait echouer"
	_clean()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/json_path_table_test.gd" $JsonPathTest

# ---------------------------------------------------------------------------
# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($TableTool, $TableToolTest, $CsvKit, $CsvKitTest, $TableJsonPath,$JsonPathTest)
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
Write-Host "[TABLEKIT] module tableaux texte v6.52 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[TABLEKIT] branchements : TOOL table_render (agentcorekit), commande /table (ui)." -ForegroundColor Green
