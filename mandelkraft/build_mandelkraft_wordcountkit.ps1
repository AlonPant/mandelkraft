#  v6.43 : uniqkit absorbe (comptage de texte).
# ============================================================================
#  build_mandelkraft_wordcountkit.ps1 - MONOLITHE COMPTAGE DE TEXTE v6.38
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/word_count.gd : WordCount (class_name,
#     RefCounted) : comptage de texte : mots, lignes, caracteres, mots
#     uniques, top N mots par frequence (tri par methode nommee _tri_freq,
#     PAS de lambda), plafond 1 Mo de texte, count_texte, count_fichier,
#     top_mots, report ;
#   - tests/word_count_test.gd : 8 tests headless (fichier temporaire
#     user:// nettoye, aucun reseau).
#   - branchements : TOOL word_count (servers), commande /wc (ui).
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

Write-Host "[WORDCOUNTKIT] installation du module comptage de texte v6.38..." -ForegroundColor Cyan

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
# 1. word_count.gd : comptage de texte (class_name WordCount)
# ---------------------------------------------------------------------------
$WordCount = @'
class_name WordCount
extends RefCounted
## WordCount : comptage de mots, lignes et caracteres, top des mots par
## frequence. texte plafonne a MAX_TAILLE (1 Mo). les mots sont des
## sequences de caracteres alphanumeriques (separateurs : tout le reste).
## count_fichier lit un fichier texte (absent = echec explique).
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_TAILLE: int = 1048576

var last_report: Dictionary = {}

func count_texte(texte: String) -> Dictionary:
	if texte.length() > MAX_TAILLE:
		return {"ok": false, "error": "texte trop long (max 1 Mo)"}
	var lignes: int = 0
	if texte != "":
		lignes = 1
		for c: String in texte:
			if c == "\n":
				lignes += 1
	var mots: PackedStringArray = texte.to_lower().split(" \t\n\r.,;:!?()[]{}\"'-_/", false)
	var freq: Dictionary = {}
	for m: String in mots:
		if m != "":
			freq[m] = int(freq.get(m, 0)) + 1
	return {"ok": true, "mots": mots.size(), "lignes": lignes, "caracteres": texte.length(), "uniques": freq.size(), "freq": freq, "error": ""}

func count_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier absent : " + chemin}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "ouverture impossible : " + chemin}
	var texte: String = f.get_as_text()
	f.close()
	return count_texte(texte)

func _tri_freq(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("n", 0)) > int(b.get("n", 0))

func top_mots(r: Dictionary, n: int = 10) -> Array:
	var freq: Dictionary = r.get("freq", {})
	var entrees: Array = []
	for k: Variant in freq.keys():
		entrees.append({"mot": String(k), "n": int(freq.get(k, 0))})
	entrees.sort_custom(Callable(self, "_tri_freq"))
	return entrees.slice(0, clampi(n, 1, 100))

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "wc : ERREUR : " + String(r.get("error", ""))
	return "wc : " + str(int(r.get("mots", 0))) + " mots, " + str(int(r.get("lignes", 0))) + " lignes, " + str(int(r.get("caracteres", 0))) + " caracteres, " + str(int(r.get("uniques", 0))) + " mots uniques"
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/word_count.gd" $WordCount

# ---------------------------------------------------------------------------
# 2. tests/word_count_test.gd : 8 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau).
# ---------------------------------------------------------------------------
$WordCountTest = @'
extends RefCounted
## tests de WordCount : comptage simple, lignes, uniques, top mots,
## fichier absent, fichier lu, texte vide, plafond report.

const TMP: String = "user://mk_wordcountkit_test/texte.txt"

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/word_count.gd")
	g.reload()
	return g.new()

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_wordcountkit_test"):
		d.dir_remove("mk_wordcountkit_test")

func test_comptage_simple() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "bonjour le monde")
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 3:
		return "3 mots attendus : " + str(r)
	return ""

func test_lignes() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "ligne un\nligne deux\nligne trois")
	if int(r.get("lignes", 0)) != 3:
		return "3 lignes attendues : " + str(r)
	return ""

func test_uniques() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "le chat le chien le chat")
	if int(r.get("mots", 0)) != 6 or int(r.get("uniques", 0)) != 3:
		return "6 mots et 3 uniques attendus : " + str(r)
	return ""

func test_top_mots() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "le chat le chien le chat")
	var top: Array = w.call("top_mots", r, 2)
	if top.size() != 2:
		return "top de 2 attendu"
	var premier: Dictionary = top[0]
	if String(premier.get("mot", "")) != "le" or int(premier.get("n", 0)) != 3:
		return "le mot le plus frequent devrait etre le (x3) : " + str(premier)
	return ""

func test_texte_vide() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "")
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 0 or int(r.get("lignes", 0)) != 0:
		return "un texte vide devrait donner zero partout : " + str(r)
	return ""

func test_fichier() -> String:
	_clean()
	DirAccess.make_dir_recursive_absolute("user://mk_wordcountkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("alpha beta\nalpha")
	f.close()
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_fichier", TMP)
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 3 or int(r.get("lignes", 0)) != 2:
		return "le fichier devrait compter 3 mots sur 2 lignes : " + str(r)
	_clean()
	return ""

func test_fichier_absent() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_fichier", "user://mk_wordcountkit_test/absent.txt")
	if bool(r.get("ok", false)):
		return "un fichier absent devrait echouer"
	if not String(r.get("error", "")).contains("absent"):
		return "l erreur devrait expliquer l absence : " + str(r)
	return ""

func test_report() -> String:
	var w: RefCounted = _fresh()
	var rep: String = String(w.call("report", {"ok": false, "error": "test"}))
	if not rep.contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = w.call("count_texte", "un deux trois")
	if not String(w.call("report", r)).contains("3 mots"):
		return "le report devrait citer le nombre de mots : " + String(w.call("report", r))
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/word_count_test.gd" $WordCountTest


$LocCounter = @'
class_name LocCounter
extends RefCounted

## Statistiques de lignes de code par extension.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const PLAFOND_FICHIERS: int = 2000
const PLAFOND_TAILLE: int = 524288
const PROFONDEUR_MAX: int = 8
const EXTENSIONS: Array = [".gd", ".md", ".json", ".cfg", ".txt", ".tscn", ".tres"]

var last_report: String = ""

func _extension(nom: String) -> String:
	for ext in EXTENSIONS:
		if nom.ends_with(String(ext)):
			return String(ext)
	return ""

func _compte_fichier(chemin: String, ext: String, par_ext: Dictionary, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	if f.get_length() > PLAFOND_TAILLE:
		f.close()
		return
	var stats: Dictionary = par_ext.get(ext, {"fichiers": 0, "code": 0, "commentaires": 0, "vides": 0, "total": 0})
	stats["fichiers"] = int(stats.get("fichiers", 0)) + 1
	while not f.eof_reached():
		var ligne: String = f.get_line()
		if ligne == "" and f.eof_reached():
			break
		stats["total"] = int(stats.get("total", 0)) + 1
		total[0] = int(total[0]) + 1
		var nu: String = ligne.strip_edges()
		if nu == "":
			stats["vides"] = int(stats.get("vides", 0)) + 1
		elif nu.begins_with("#"):
			stats["commentaires"] = int(stats.get("commentaires", 0)) + 1
		else:
			stats["code"] = int(stats.get("code", 0)) + 1
	f.close()
	par_ext[ext] = stats

func _scan(dossier: String, par_ext: Dictionary, total: Array, fichiers: Array, profondeur: int) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS or profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if entree != ".godot" and entree != ".git" and not entree.begins_with("."):
				_scan(chemin, par_ext, total, fichiers, profondeur + 1)
		else:
			var ext: String = _extension(entree)
			if ext != "":
				fichiers.append(chemin)
				_compte_fichier(chemin, ext, par_ext, total)
		entree = d.get_next()
	d.list_dir_end()

func count(dossier: String) -> Dictionary:
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "par_ext": {}, "total": 0, "fichiers": 0}
	var par_ext: Dictionary = {}
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, par_ext, total, fichiers, 0)
	return {"ok": true, "error": "", "par_ext": par_ext, "total": int(total[0]), "fichiers": fichiers.size()}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + String(res.get("error", ""))
		return last_report
	var exts: Array = []
	for ext in res.get("par_ext", {}).keys():
		exts.append(String(ext))
	exts.sort()
	var tries: Array = []
	while exts.size() > 0:
		var meilleur: String = ""
		var meilleur_total: int = -1
		for ext in exts:
			var st: Dictionary = res.get("par_ext", {}).get(ext, {})
			var t: int = int(st.get("total", 0))
			if t > meilleur_total:
				meilleur_total = t
				meilleur = ext
		tries.append(meilleur)
		exts.erase(meilleur)
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " ligne(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	for ext in tries:
		var st2: Dictionary = res.get("par_ext", {}).get(ext, {})
		lignes.append(ext + " : " + str(int(st2.get("fichiers", 0))) + " fichier(s), " + str(int(st2.get("total", 0))) + " lignes (code " + str(int(st2.get("code", 0))) + ", commentaires " + str(int(st2.get("commentaires", 0))) + ", vides " + str(int(st2.get("vides", 0))) + ")")
	last_report = "\n".join(lignes)
	return last_report
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/loc_counter.gd" $LocCounter

# ---------------------------------------------------------------------------
# 2. tests/loc_counter_test.gd : 8 tests headless
# ---------------------------------------------------------------------------
$LocCounterTest = @'
extends RefCounted

const TMP: String = "user://mk_loccountkit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/loc_counter.gd").new()

func _rmpath(chemin: String) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	elif DirAccess.dir_exists_absolute(chemin):
		var d: DirAccess = DirAccess.open(chemin)
		if d != null:
			d.list_dir_begin()
			var e: String = d.get_next()
			while e != "":
				_rmpath(chemin.path_join(e))
				e = d.get_next()
			d.list_dir_end()
		DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _ecrire(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(TMP.path_join(nom), FileAccess.WRITE)
	if f != null:
		f.store_string(contenu)
		f.close()

func test_dossier_absent() -> String:
	_wipe()
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP + "/nullepart")
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_comptage_simple() -> String:
	_wipe()
	_ecrire("a.gd", "var x: int = 1\n\n# commentaire\nvar y: int = 2\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("total", 0)) != 4:
		return "quatre lignes attendues"
	var st: Dictionary = r.get("par_ext", {}).get(".gd", {})
	if int(st.get("code", 0)) != 2:
		return "deux lignes de code attendues"
	if int(st.get("commentaires", 0)) != 1:
		return "un commentaire attendu"
	if int(st.get("vides", 0)) != 1:
		return "une ligne vide attendue"
	return ""

func test_extension_non_suivie() -> String:
	_wipe()
	_ecrire("b.png", "donnees binaires\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("fichiers", 0)) != 0:
		return "le .png ne devrait pas etre compte"
	return ""

func test_plusieurs_extensions() -> String:
	_wipe()
	_ecrire("c.gd", "var a: int = 1\n")
	_ecrire("d.md", "# titre\ntexte\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var pe: Dictionary = r.get("par_ext", {})
	if not pe.has(".gd") or not pe.has(".md"):
		return "les deux extensions devraient etre comptees"
	return ""

func test_lignes_avec_espaces() -> String:
	_wipe()
	_ecrire("e.gd", "   \n\t\nvar z: int = 0\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var st: Dictionary = r.get("par_ext", {}).get(".gd", {})
	if int(st.get("vides", 0)) != 2:
		return "deux lignes blanches attendues (espaces et tabulation)"
	return ""

func test_total_global() -> String:
	_wipe()
	_ecrire("f.gd", "a\nb\n")
	_ecrire("g.md", "c\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("total", 0)) != 3:
		return "trois lignes au total attendues"
	return ""

func test_fichiers_compte() -> String:
	_wipe()
	_ecrire("h.gd", "a\n")
	_ecrire("i.gd", "b\n")
	_ecrire("j.txt", "c\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("fichiers", 0)) != 3:
		return "trois fichiers attendus"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("k.gd", "a\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var rep: String = String(l.call("report", r))
	if not rep.contains(".gd"):
		return "le rapport devrait citer l extension .gd"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [
		"test_dossier_absent", "test_comptage_simple", "test_extension_non_suivie",
		"test_plusieurs_extensions", "test_lignes_avec_espaces", "test_total_global",
		"test_fichiers_compte", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("LOCCOUNTKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
'@
Write-FileUtf8 "$TargetDir/tests/loc_counter_test.gd" $LocCounterTest



# ============================================================================
#  build_mandelkraft_uniqkit.ps1 - MONOLITHE UNIQUE v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/uniq_tool.gd : UniqTool (class_name,
#     RefCounted) : dedoublonnage de lignes en memoire (insensible a la casse
#     optionnel, comptage des occurrences, tri alphabetique ou par frequence),
#     pur calcul, aucun fichier, aucun reseau ;
#   - tests/uniq_tool_test.gd : 8 tests headless.
#   - branchements : TOOL uniq_lines (agentcorekit), commande /uniq (ui).
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[UNIQKIT] installation du module unique v6.40..." -ForegroundColor Cyan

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

$UniqTool = @'
class_name UniqTool
extends RefCounted

## dedoublonnage de lignes pour l agent mandelkraft.
## insensible a la casse optionnel, comptage des occurrences, tri
## alphabetique ou par frequence. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

func dedoublonne(texte: String, insensible: bool, tri: String) -> Dictionary:
	var lignes: PackedStringArray = texte.split("\n")
	var compte: Dictionary = {}
	var ordre: Array = []
	for l in lignes:
		var cle: String = l
		if insensible:
			cle = l.to_lower()
		if compte.has(cle):
			compte[cle] = int(compte[cle]) + 1
		else:
			compte[cle] = 1
			ordre.append(cle)
	var occurrences: Dictionary = {}
	for cle in ordre:
		occurrences[cle] = int(compte[cle])
	var uniques: Array = ordre.duplicate()
	if tri == "alphabetique":
		uniques.sort()
	elif tri == "frequence":
		uniques.sort_custom(Callable(self, "_tri_cle").bind(compte))
	var total: int = lignes.size()
	return {
		"ok": true,
		"lignes": uniques,
		"occurrences": occurrences,
		"total": total,
		"uniques": uniques.size()
	}

func _tri_cle(a: String, b: String, compte: Dictionary) -> bool:
	var ca: int = int(compte.get(a, 0))
	var cb: int = int(compte.get(b, 0))
	if ca != cb:
		return ca > cb
	return a < b

func report(r: Dictionary) -> String:
	if not bool(r.get("ok", false)):
		return "unique : echec"
	return "unique : " + str(int(r.get("uniques", 0))) + " / " + str(int(r.get("total", 0)))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/uniq_tool.gd" $UniqTool

$UniqToolTest = @'
extends RefCounted

## tests headless du module uniqkit (UniqTool).
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/uniq_tool.gd").new()

func test_basique() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "a\nb\na", false, "alphabetique")
	if int(r.get("uniques", 0)) != 2:
		return "basique : 2 uniques attendus"
	if int(r.get("total", 0)) != 3:
		return "basique : 3 lignes attendues"
	return ""

func test_casse() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "A\na\nB", true, "alphabetique")
	if int(r.get("uniques", 0)) != 2:
		return "casse : 2 uniques attendus en insensible"
	var r2: Dictionary = t.call("dedoublonne", "A\na\nB", false, "alphabetique")
	if int(r2.get("uniques", 0)) != 3:
		return "casse : 3 uniques attendus en sensible"
	return ""

func test_occurrences() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "x\nx\nx\ny", false, "alphabetique")
	var occ: Dictionary = r.get("occurrences", {})
	if int(occ.get("x", 0)) != 3:
		return "occurrences : 3 attendues pour x"
	if int(occ.get("y", 0)) != 1:
		return "occurrences : 1 attendue pour y"
	return ""

func test_tri_alphabetique() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "c\na\nb", false, "alphabetique")
	var lignes: Array = r.get("lignes", [])
	if String(lignes[0]) != "a":
		return "tri : a attendu en premier"
	return ""

func test_tri_frequence() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "z\nz\na", false, "frequence")
	var lignes: Array = r.get("lignes", [])
	if String(lignes[0]) != "z":
		return "tri frequence : z attendu en premier"
	return ""

func test_vide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "", false, "alphabetique")
	if int(r.get("total", 1)) != 1:
		return "vide : 1 ligne attendue (chaine vide)"
	if int(r.get("uniques", 1)) != 1:
		return "vide : 1 unique attendue"
	return ""

func test_extras() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", " a \na\nb", false, "alphabetique")
	if int(r.get("uniques", 0)) != 3:
		return "extras : espaces significatifs attendus (3 uniques)"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("dedoublonne", "a\na", false, "alphabetique")
	if String(t.call("report", r)) != "unique : 1 / 2":
		return "report : inattendu " + String(t.call("report", r))
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/uniq_tool_test.gd" $UniqToolTest

# ---------------------------------------------------------------------------
# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($WordCount, $WordCountTest, $LocCounter, $LocCounterTest, $UniqTool, $UniqToolTest)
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
Write-Host "[WORDCOUNTKIT] module comptage de texte v6.38 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[WORDCOUNTKIT] branchements : TOOL word_count (servers), commande /wc (ui)." -ForegroundColor Green
