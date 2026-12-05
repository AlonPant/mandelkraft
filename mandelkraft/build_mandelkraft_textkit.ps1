# ============================================================================
#  build_mandelkraft_textkit.ps1 - MONOLITHE MISE EN FORME TEXTE v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL text_wrap : repartit un texte sur des lignes d une
#  largeur donnee en coupant aux espaces (jamais en plein mot), avec
#  indentation optionnelle des lignes de suite. TOOL compagnon
#  text_ellip : tronque une chaine a une longueur max avec points de
#  suspension en fin ou au milieu. Utile pour les sorties console de
#  l agent et les panneaux a largeur fixe. ascii pur, typage strict.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "text_wrap":
#        var tw_path: String = "res://addons/mandelkrafter/ai/tools/text_wrap.gd"
#        if not ResourceLoader.exists(tw_path):
#            return "ERROR: module textkit absent (executez build_mandelkraft_textkit.ps1)."
#        var tw: RefCounted = load(tw_path).new()
#        var tw_res: Dictionary = tw.call("run", args)
#        if not bool(tw_res.get("ok", false)):
#            return "ERROR: " + String(tw_res.get("error", ""))
#        return "OK: " + String(tw_res.get("resultat", ""))
#    "text_ellip": (meme pattern avec addons/mandelkrafter/ai/tools/text_ellip.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_textkit-v1-0"
# title: "build_mandelkraft_textkit.ps1 (v1.0)"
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

Write-Host "[TEXTKIT] installation du module mise en forme texte v1.0..." -ForegroundColor Cyan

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

# 1. text_wrap.gd : TOOL text_wrap
# ---------------------------------------------------------------------------
$TextWrap = @'
extends RefCounted
## text_wrap : retour a la ligne aux espaces (module textkit).
## v1.0 : largeur par defaut 80 colonnes, indentation optionnelle des
## lignes de suite, mot plus long que la largeur coupe proprement.
## Plafond 5000 lignes produites. ascii pur, typage strict.

const PLAFOND: int = 5000

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	var largeur: int = int(args.get("largeur", 80))
	var retrait: String = String(args.get("retrait", ""))
	if largeur < 10 or largeur > 500:
		return {"ok": false, "error": "largeur hors bornes (10..500)"}
	var mots: PackedStringArray = texte.replace("\n", " \n ").split(" ", false)
	var lignes: PackedStringArray = PackedStringArray()
	var courante: String = ""
	for mot in mots:
		if lignes.size() >= PLAFOND:
			return {"ok": false, "error": "plafond de " + str(PLAFOND) + " lignes depasse"}
		if mot == "\n":
			lignes.append(courante)
			courante = ""
			continue
		var essai: String = (courante + " " + mot).strip_edges() if courante != "" else mot
		if essai.length() <= largeur:
			courante = essai
		elif courante == "":
			# mot plus long que la largeur : coupe en tranches.
			var reste: String = mot
			while reste.length() > largeur:
				lignes.append(reste.substr(0, largeur))
				reste = reste.substr(largeur)
			courante = reste
		else:
			lignes.append(courante)
			courante = mot
	if courante != "" or lignes.is_empty():
		lignes.append(courante)
	var sorties: PackedStringArray = PackedStringArray()
	for i in range(lignes.size()):
		if i == 0 or retrait == "":
			sorties.append(String(lignes[i]))
		else:
			sorties.append(retrait + String(lignes[i]))
	var rendu: String = "\n".join(sorties)
	return {"ok": true, "lignes": Array(sorties), "resultat": rendu}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "un deux trois quatre cinq six", "largeur": 12})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("wrap : echec")
	else:
		for l in (r.get("lignes", []) as Array):
			if String(l).length() > 12:
				echecs += 1
				notes.append("wrap : ligne trop longue : " + String(l))
	var r2: Dictionary = run({"texte": "abcdefghij", "largeur": 10})
	if String(r2.get("resultat", "")) != "abcdefghij":
		echecs += 1
		notes.append("wrap : mot exactement a la largeur")
	var e1: Dictionary = run({"texte": "x", "largeur": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("largeur hors bornes acceptee")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/text_wrap.gd" $TextWrap

# 2. text_ellip.gd : TOOL text_ellip (compagnon)
# ---------------------------------------------------------------------------
$TextEllip = @'
extends RefCounted
## text_ellip : troncature avec points de suspension (module textkit).
## v1.0 : mode "fin" (defaut) ou "milieu", largeur min 5. ascii pur,
## typage strict.

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	var max_chars: int = int(args.get("max", 40))
	var milieu: bool = bool(args.get("milieu", false))
	if max_chars < 5 or max_chars > 10000:
		return {"ok": false, "error": "max hors bornes (5..10000)"}
	if texte.length() <= max_chars:
		return {"ok": true, "texte": texte, "resultat": texte}
	var sortie: String = ""
	if milieu:
		var garde: int = (max_chars - 3) / 2
		sortie = texte.substr(0, garde) + "..." + texte.substr(texte.length() - (max_chars - 3 - garde))
	else:
		sortie = texte.substr(0, max_chars - 3) + "..."
	return {"ok": true, "texte": sortie, "resultat": sortie}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"texte": "abcdefghij", "max": 8})
	if String(r.get("texte", "")) != "abcde...":
		echecs += 1
		notes.append("fin : attendu abcde..., obtenu " + String(r.get("texte", "")))
	var r2: Dictionary = run({"texte": "abcdefghij", "max": 8, "milieu": true})
	var t2: String = String(r2.get("texte", ""))
	if t2.length() != 8 or not t2.contains("..."):
		echecs += 1
		notes.append("milieu : longueur ou ellipsis incorrects : " + t2)
	var r3: Dictionary = run({"texte": "court", "max": 40})
	if String(r3.get("texte", "")) != "court":
		echecs += 1
		notes.append("court : ne doit pas etre tronque")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/text_ellip.gd" $TextEllip

Write-Host "[TEXTKIT] termine." -ForegroundColor Cyan
