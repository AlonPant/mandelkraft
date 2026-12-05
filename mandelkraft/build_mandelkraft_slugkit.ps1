# ============================================================================
#  build_mandelkraft_slugkit.ps1 - MONOLITHE SLUGS v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : installe en plus l outil compagnon safe_name (TOOL safe_name) :
#  nettoyage de noms de fichiers (extension conservee, caracteres
#  interdits remplaces) et rendu unique dans un repertoire existant.
#  v2.0 : table SRC_CODES d accents, separateur parametrable, longueur
#  maximale, conservation des chiffres et tirets, auto-test integre
#  self_test().
#  v1.0 : creation initiale (slug ascii simple).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "slugify":
#        var sl_path: String = "res://addons/mandelkrafter/ai/tools/slugify.gd"
#        if not ResourceLoader.exists(sl_path):
#            return "ERROR: module slugkit absent (executez build_mandelkraft_slugkit.ps1)."
#        var sl: RefCounted = load(sl_path).new()
#        var sl_res: Dictionary = sl.call("run", args)
#        if not bool(sl_res.get("ok", false)):
#            return "ERROR: " + String(sl_res.get("error", ""))
#        return "OK: " + String(sl_res.get("resultat", ""))
#    "safe_name": (même pattern avec addons/mandelkrafter/ai/tools/safe_name.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_slugkit-v3-0"
# title: "build_mandelkraft_slugkit.ps1 (v3.0)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[SLUGKIT] installation du module slugs v3.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. slugify.gd : TOOL slugify
# ---------------------------------------------------------------------------
$Slugify = @'
extends RefCounted
## slugify : transformation d un texte en slug ascii (module slugkit).
## v2.0 : table SRC_CODES d accents, separateur parametrable, longueur
## maximale. ascii pur, typage strict.

const SRC_CODES: Dictionary = {
	"e_aigu": 233, "e_grave": 232, "e_circonflexe": 234, "e_tremma": 235,
	"a_aigu": 225, "a_grave": 224, "a_circonflexe": 226, "a_tremma": 228,
	"i_aigu": 237, "i_grave": 236, "i_circonflexe": 238, "i_tremma": 239,
	"o_aigu": 243, "o_grave": 242, "o_circonflexe": 244, "o_tremma": 246,
	"u_aigu": 250, "u_grave": 249, "u_circonflexe": 251, "u_tremma": 252,
	"c_cedille": 231, "y_tremma": 255, "n_tilde": 241, "ae": 230, "oe": 156, "ss": 223
}
const DST_CODES: Dictionary = {
	"e_aigu": "e", "e_grave": "e", "e_circonflexe": "e", "e_tremma": "e",
	"a_aigu": "a", "a_grave": "a", "a_circonflexe": "a", "a_tremma": "a",
	"i_aigu": "i", "i_grave": "i", "i_circonflexe": "i", "i_tremma": "i",
	"o_aigu": "o", "o_grave": "o", "o_circonflexe": "o", "o_tremma": "o",
	"u_aigu": "u", "u_grave": "u", "u_circonflexe": "u", "u_tremma": "u",
	"c_cedille": "c", "y_tremma": "y", "n_tilde": "n", "ae": "ae", "oe": "oe", "ss": "ss"
}

func _sans_accent(texte: String) -> String:
	var res: String = ""
	for c in texte:
		var code: int = c.unicode_at(0)
		var remplace: bool = false
		for cle in SRC_CODES.keys():
			if int(SRC_CODES[String(cle)]) == code:
				res += String(DST_CODES[String(cle)])
				remplace = true
				break
		if not remplace:
			res += c
	return res

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", args.get("s", "")))
	if texte == "":
		return {"ok": false, "error": "argument texte manquant"}
	var separateur: String = String(args.get("separateur", "-"))
	if separateur == "":
		separateur = "-"
	var longueur_max: int = int(args.get("longueur_max", 80))
	var base: String = _sans_accent(texte).to_lower()
	var slug: String = ""
	for c in base:
		var code: int = c.unicode_at(0)
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57):
			slug += c
		else:
			slug += separateur
	var sep_double: String = separateur + separateur
	while slug.contains(sep_double):
		slug = slug.replace(sep_double, separateur)
	slug = slug.strip_edges(true, true)
	if slug.begins_with(separateur):
		slug = slug.substr(separateur.length())
	if slug.ends_with(separateur):
		slug = slug.substr(0, slug.length() - separateur.length())
	if longueur_max > 0 and slug.length() > longueur_max:
		slug = slug.substr(0, longueur_max)
		if slug.ends_with(separateur):
			slug = slug.substr(0, slug.length() - separateur.length())
	if slug == "":
		return {"ok": false, "error": "slug vide apres nettoyage"}
	return {"ok": true, "slug": slug, "resultat": slug}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var e_accent: String = String.chr(233)
	var a_grave: String = String.chr(224)
	var c_cedille: String = String.chr(231)
	var s1: Dictionary = run({"texte": "Bonjour le Monde !"})
	if String(s1.get("slug", "")) != "bonjour-le-monde":
		echecs += 1
		notes.append("slug simple : bonjour-le-monde attendu")
	var s2: Dictionary = run({"texte": "Caf" + e_accent + " " + a_grave + " cr" + e_accent + "me"})
	if String(s2.get("slug", "")) != "cafe-a-creme":
		echecs += 1
		notes.append("accents : cafe-a-creme attendu")
	var s3: Dictionary = run({"texte": "Gar" + c_cedille + "on 2024", "separateur": "_"})
	if String(s3.get("slug", "")) != "garcon_2024":
		echecs += 1
		notes.append("separateur _ : garcon_2024 attendu")
	var s4: Dictionary = run({"texte": "A".repeat(100), "longueur_max": 20})
	if String(s4.get("slug", "")).length() != 20:
		echecs += 1
		notes.append("longueur_max : 20 caracteres attendus")
	var s5: Dictionary = run({"texte": "--multi   traits--"})
	if String(s5.get("slug", "")) != "multi-traits":
		echecs += 1
		notes.append("tirets : multi-traits attendu")
	var e1: Dictionary = run({})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/slugify.gd" $Slugify

# 2. safe_name.gd : TOOL safe_name (compagnon v3.0)
# ---------------------------------------------------------------------------
$SafeName = @'
extends RefCounted
## safe_name : noms de fichiers surs (module slugkit).
## v3.0 : actions nettoyer (caracteres interdits remplaces, extension
## conservee) et unique (rendu unique dans un repertoire existant en
## ajoutant _2, _3...). ascii pur, typage strict.

const INTERDITS: String = "\\/:*?\"<>|"

func _nettoyer_base(nom: String) -> String:
	var res: String = ""
	for c in nom:
		var code: int = c.unicode_at(0)
		if INTERDITS.contains(c) or code < 32 or code == 127:
			res += "_"
		else:
			res += c
	res = res.strip_edges()
	while res.contains("__"):
		res = res.replace("__", "_")
	if res == "":
		res = "sans_nom"
	return res

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "nettoyer"))
	var nom: String = String(args.get("nom", args.get("fichier", "")))
	if nom == "":
		return {"ok": false, "error": "argument nom manquant"}
	var nom_net: String = _nettoyer_base(nom)
	var extension: String = nom_net.get_extension()
	var noyau: String = nom_net.get_basename() if extension != "" else nom_net
	match action:
		"nettoyer":
			if extension != "":
				nom_net = noyau + "." + extension
			return {"ok": true, "nom": nom_net, "resultat": nom_net}
		"unique":
			var repertoire: String = String(args.get("repertoire", ""))
			if repertoire == "":
				return {"ok": false, "error": "argument repertoire manquant pour action unique"}
			var dir: DirAccess = DirAccess.open(repertoire)
			if dir == null:
				return {"ok": false, "error": "repertoire inaccessible : " + repertoire}
			var candidat: String = nom_net
			var compteur: int = 1
			while dir.file_exists(candidat):
				compteur += 1
				var suffixe: String = "_" + str(compteur)
				if extension != "":
					candidat = noyau + suffixe + "." + extension
				else:
					candidat = noyau + suffixe
			return {"ok": true, "nom": candidat, "resultat": candidat}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (nettoyer, unique)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var n1: Dictionary = run({"nom": "mon fichier (final).gd"})
	if String(n1.get("nom", "")) != "mon fichier (final).gd":
		echecs += 1
		notes.append("nom valide modifie a tort")
	var n2: Dictionary = run({"nom": "rapport: v2?.txt"})
	if String(n2.get("nom", "")) != "rapport_ v2_.txt":
		echecs += 1
		notes.append("caracteres interdits : rapport_ v2_.txt attendu")
	var n3: Dictionary = run({"nom": "sans_extension"})
	if String(n3.get("nom", "")) != "sans_extension":
		echecs += 1
		notes.append("nom sans extension modifie")
	var rep_t: String = "user://zk_safe_name"
	DirAccess.make_dir_recursive_absolute(rep_t)
	var f1: String = rep_t + "/doc.txt"
	var fa: FileAccess = FileAccess.open(f1, FileAccess.WRITE)
	if fa != null:
		fa.store_string("x")
		fa.close()
	var u1: Dictionary = run({"action": "unique", "nom": "doc.txt", "repertoire": rep_t})
	if String(u1.get("nom", "")) != "doc_2.txt":
		echecs += 1
		notes.append("unique : doc_2.txt attendu")
	var u2: Dictionary = run({"action": "unique", "nom": "autre.txt", "repertoire": rep_t})
	if String(u2.get("nom", "")) != "autre.txt":
		echecs += 1
		notes.append("unique : nom libre conserve")
	DirAccess.remove_absolute(f1)
	DirAccess.remove_absolute(rep_t)
	var e1: Dictionary = run({"action": "unique", "nom": "x.txt", "repertoire": "user://zk_repertoire_inexistant"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("repertoire inexistant accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/safe_name.gd" $SafeName

Write-Host "[SLUGKIT] termine." -ForegroundColor Cyan
