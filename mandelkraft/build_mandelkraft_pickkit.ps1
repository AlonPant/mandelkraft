# ============================================================================
#  build_mandelkraft_pickkit.ps1 - MONOLITHE CHOIX PONDERES v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL weighted_pick : choix pondere deterministe (graine).
#  TOOL compagnon weighted_sample : echantillon pondere SANS remise
#  (le poids du tire est retire). Complement de RandTool (randkit),
#  qui offre choix uniforme, melange et echantillon uniforme : ici les
#  poids sont inegaux. LCG meme famille que deckkit. Plafond 1000
#  elements. Calcul pur : aucune ecriture fichier. ascii pur, typage
#  strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "weighted_pick":
#        var wp_path: String = "res://addons/mandelkrafter/ai/tools/weighted_pick.gd"
#        if not ResourceLoader.exists(wp_path):
#            return "ERROR: module pickkit absent (executez build_mandelkraft_pickkit.ps1)."
#        var wp: RefCounted = load(wp_path).new()
#        var wp_res: Dictionary = wp.call("run", args)
#        if not bool(wp_res.get("ok", false)):
#            return "ERROR: " + String(wp_res.get("error", ""))
#        return "OK: " + String(wp_res.get("resultat", ""))
#    "weighted_sample": (meme pattern avec addons/mandelkrafter/ai/tools/weighted_sample.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_pickkit-v1-0"
# title: "build_mandelkraft_pickkit.ps1 (v1.0)"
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

Write-Host "[PICKKIT] installation du module choix ponderes v1.0..." -ForegroundColor Cyan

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

# 1. weighted_pick.gd : TOOL weighted_pick
# ---------------------------------------------------------------------------
$WeightedPick = @'
extends RefCounted
## weighted_pick : choix pondere deterministe (module pickkit).
## v1.0 : cles = tableau d elements, poids = tableau d entiers positifs
## (meme taille). Tirage par somme cumulee avec LCG (graine). Plafond
## 1000 elements. Calcul pur : aucune ecriture fichier. ascii pur,
## typage strict.

const PLAFOND: int = 1000

func _lcg(etat: int) -> Array:
	var v: int = (etat * 6364136223846793005 + 1442695040888963407) & 0x7FFFFFFFFFFFFFFF
	return [v, int(v >> 33)]

func run(args: Dictionary) -> Dictionary:
	var cles: Variant = args.get("cles", [])
	var poids: Variant = args.get("poids", [])
	var graine: int = int(args.get("graine", 1))
	if not (cles is Array) or not (poids is Array):
		return {"ok": false, "error": "cles et poids doivent etre des tableaux"}
	if (cles as Array).is_empty() or (cles as Array).size() != (poids as Array).size():
		return {"ok": false, "error": "cles et poids doivent etre de meme taille non vide"}
	if (cles as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " elements depasse"}
	if graine < 0:
		return {"ok": false, "error": "graine negative refusee"}
	var total: int = 0
	for p in poids as Array:
		var pv: int = int(p)
		if pv <= 0:
			return {"ok": false, "error": "poids doit etre un entier positif : " + str(p)}
		total += pv
	var tirage: Array = _lcg(graine + 1)
	var objectif: int = int(tirage[1]) % total
	var cumul: int = 0
	var cles_a: Array = cles as Array
	var poids_a: Array = poids as Array
	for i in range(cles_a.size()):
		cumul += int(poids_a[i])
		if objectif < cumul:
			return {"ok": true, "choix": String(str(cles_a[i])), "resultat": str(cles_a[i]) + " (poids " + str(poids_a[i]) + "/" + str(total) + ")"}
	return {"ok": true, "choix": String(str(cles_a[cles_a.size() - 1])), "resultat": str(cles_a[cles_a.size() - 1])}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"cles": ["a", "b"], "poids": [1, 0 + 1], "graine": 5})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("pick : echec")
	var r2: Dictionary = run({"cles": ["a"], "poids": [7], "graine": 99})
	if String(r2.get("choix", "")) != "a":
		echecs += 1
		notes.append("element unique : doit toujours etre choisi")
	var e1: Dictionary = run({"cles": ["a"], "poids": [0]})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("poids nul accepte")
	var e2: Dictionary = run({"cles": ["a", "b"], "poids": [1]})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("tailles differentes acceptees")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/weighted_pick.gd" $WeightedPick

# 2. weighted_sample.gd : TOOL weighted_sample (compagnon)
# ---------------------------------------------------------------------------
$WeightedSample = @'
extends RefCounted
## weighted_sample : echantillon pondere sans remise (module pickkit).
## v1.0 : tire n elements distincts, le poids du tire est retire a
## chaque pas. Plafond 1000 elements, n <= nombre d elements. Calcul
## pur : aucune ecriture fichier. ascii pur, typage strict.

const PLAFOND: int = 1000

func run(args: Dictionary) -> Dictionary:
	var cles: Variant = args.get("cles", [])
	var poids: Variant = args.get("poids", [])
	var n: int = int(args.get("n", 1))
	var graine: int = int(args.get("graine", 1))
	if not (cles is Array) or not (poids is Array):
		return {"ok": false, "error": "cles et poids doivent etre des tableaux"}
	if (cles as Array).is_empty() or (cles as Array).size() != (poids as Array).size():
		return {"ok": false, "error": "cles et poids doivent etre de meme taille non vide"}
	if (cles as Array).size() > PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " elements depasse"}
	if n < 1 or n > (cles as Array).size():
		return {"ok": false, "error": "n hors bornes (1.." + str((cles as Array).size()) + ") : " + str(n)}
	if graine < 0:
		return {"ok": false, "error": "graine negative refusee"}
	var restants: Array = []
	for i in range((cles as Array).size()):
		restants.append({"cle": str((cles as Array)[i]), "poids": int((poids as Array)[i])})
	var etat: int = graine + 1
	var tirage: Array = []
	for tour in range(n):
		var total: int = 0
		for e in restants:
			total += int((e as Dictionary)["poids"])
		if total <= 0:
			break
		etat = (etat * 6364136223846793005 + 1442695040888963407) & 0x7FFFFFFFFFFFFFFF
		var objectif: int = int(etat >> 33) % total
		var cumul: int = 0
		for i in range(restants.size()):
			cumul += int((restants[i] as Dictionary)["poids"])
			if objectif < cumul:
				tirage.append(String((restants[i] as Dictionary)["cle"]))
				restants.remove_at(i)
				break
	return {"ok": true, "tirage": tirage, "resultat": str(tirage.size()) + " tire(s) : " + ", ".join(PackedStringArray(tirage))}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"cles": ["a", "b", "c"], "poids": [1, 1, 1], "n": 3, "graine": 4})
	var t: Array = r.get("tirage", []) as Array
	if t.size() != 3:
		echecs += 1
		notes.append("n=3 : attendu 3 tires")
	else:
		var vus: Dictionary = {}
		for e in t:
			if vus.has(String(e)):
				echecs += 1
				notes.append("doublon dans le tirage : " + String(e))
			vus[String(e)] = true
	var r2: Dictionary = run({"cles": ["a", "b", "c"], "poids": [9, 1, 1], "n": 1, "graine": 2})
	if not bool(r2.get("ok", false)):
		echecs += 1
		notes.append("pick unique : echec")
	var e1: Dictionary = run({"cles": ["a"], "poids": [1], "n": 2})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("n superieur a la taille accepte")
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/weighted_sample.gd" $WeightedSample

Write-Host "[PICKKIT] termine." -ForegroundColor Cyan
