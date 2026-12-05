# ============================================================================
#  build_mandelkraft_randkit.ps1 - MONOLITHE ALEATOIRE v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : installe en plus l outil compagnon dice_roller (TOOL dice_roll) :
#  notation jdr 3d6+2, 4d20kh1 (garde les k plus hauts), 2d6kl1 (les k plus
#  bas), d100, graine optionnelle.
#  v2.0 : kinds etendus (int, float, choix, tirage, des, melange, bool, hex,
#  gauss), choix pondere par poids, tirage sans remise, options acceptees en
#  liste ou chaine separee par des virgules, auto-test integre self_test().
#  v1.0 : creation initiale.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "rand_gen":
#        var rg_path: String = "res://addons/mandelkrafter/ai/tools/rand_gen.gd"
#        if not ResourceLoader.exists(rg_path):
#            return "ERROR: module randkit absent (executez build_mandelkraft_randkit.ps1)."
#        var rg: RefCounted = load(rg_path).new()
#        var rg_res: Dictionary = rg.call("run", args)
#        if not bool(rg_res.get("ok", false)):
#            return "ERROR: " + String(rg_res.get("error", ""))
#        return "OK: " + String(rg_res.get("resultat", ""))
#    "dice_roll": (meme pattern avec addons/mandelkrafter/ai/tools/dice_roller.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_randkit-v3-0"
# title: "build_mandelkraft_randkit.ps1 (v3.0)"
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

Write-Host "[RANDKIT] installation du module aleatoire v3.0..." -ForegroundColor Cyan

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

# 1. rand_gen.gd : TOOL rand_gen
# ---------------------------------------------------------------------------
$RandGen = @'
extends RefCounted
## rand_gen : generation de valeurs aleatoires (module randkit).
## v2.0 : kinds int, float, choix (poids optionnels), tirage sans remise,
## des, melange, bool, hex, gauss. graine optionnelle = determinisme.
## ascii pur, typage strict.

const HEXA: String = "0123456789abcdef"

func _options_de(args: Dictionary) -> Array:
	var opts: Variant = args.get("options", [])
	if opts is String:
		var parts: PackedStringArray = String(opts).split(",", false)
		var out: Array = []
		for p in parts:
			out.append(p)
		return out
	return opts

func _joindre(vals: Array) -> String:
	var txt: String = ""
	for v in vals:
		txt += str(v) + ", "
	return txt.substr(0, maxi(0, txt.length() - 2))

func run(args: Dictionary) -> Dictionary:
	var kind: String = String(args.get("kind", args.get("type", "int")))
	var n: int = clampi(int(args.get("n", 1)), 1, 256)
	var graine: int = int(args.get("seed", -1))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if graine >= 0:
		rng.seed = graine
	else:
		rng.randomize()
	var vals: Array = []
	match kind:
		"int":
			var mini: int = int(args.get("min", 0))
			var maxi: int = int(args.get("max", 100))
			if maxi < mini:
				return {"ok": false, "error": "max inferieur a min"}
			for _i in range(n):
				vals.append(rng.randi_range(mini, maxi))
		"float":
			var fmin: float = float(args.get("fmin", args.get("min", 0.0)))
			var fmax: float = float(args.get("fmax", args.get("max", 1.0)))
			if fmax < fmin:
				return {"ok": false, "error": "fmax inferieur a fmin"}
			var decimales: int = clampi(int(args.get("decimales", 4)), 0, 8)
			for _i in range(n):
				vals.append(snappedf(rng.randf_range(fmin, fmax), pow(0.1, decimales)))
		"choix":
			var opts: Array = _options_de(args)
			if (opts as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			var poids: Array = args.get("poids", [])
			var total: int = 0
			var cumuls: Array = []
			if not (poids as Array).is_empty() and poids.size() == opts.size():
				for p_v in poids:
					total += maxi(1, int(p_v))
					cumuls.append(total)
			for _i in range(n):
				if total > 0:
					var t: int = rng.randi_range(1, total)
					var idx: int = 0
					while idx < cumuls.size() - 1 and t > int(cumuls[idx]):
						idx += 1
					vals.append(String(opts[idx]))
				else:
					vals.append(String(opts[rng.randi_range(0, opts.size() - 1)]))
		"tirage":
			var opts2: Array = _options_de(args)
			if (opts2 as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			if n > opts2.size():
				return {"ok": false, "error": "tirage sans remise impossible : n > " + str(opts2.size())}
			var sac: Array = opts2.duplicate()
			for i in range(sac.size() - 1, 0, -1):
				var j: int = rng.randi_range(0, i)
				var tmp: Variant = sac[i]
				sac[i] = sac[j]
				sac[j] = tmp
			vals = sac.slice(0, n)
		"des":
			var faces: int = clampi(int(args.get("faces", 6)), 2, 1000)
			var somme: int = 0
			for _i in range(n):
				var tir: int = rng.randi_range(1, faces)
				vals.append(tir)
				somme += tir
			return {"ok": true, "valeurs": vals, "somme": somme, "resultat": _joindre(vals) + " (somme " + str(somme) + ")"}
		"melange":
			var opts3: Array = _options_de(args)
			if (opts3 as Array).is_empty():
				return {"ok": false, "error": "argument options manquant"}
			var sac2: Array = opts3.duplicate()
			for i2 in range(sac2.size() - 1, 0, -1):
				var j2: int = rng.randi_range(0, i2)
				var tmp2: Variant = sac2[i2]
				sac2[i2] = sac2[j2]
				sac2[j2] = tmp2
			vals = sac2
		"bool":
			for _i in range(n):
				vals.append("vrai" if rng.randf() < 0.5 else "faux")
		"hex":
			var longueur: int = clampi(int(args.get("longueur", 8)), 1, 128)
			for _i in range(n):
				var s: String = ""
				for _k in range(longueur):
					s += HEXA[rng.randi_range(0, 15)]
				vals.append(s)
		"gauss":
			var moyenne: float = float(args.get("moyenne", 0.0))
			var ecart: float = float(args.get("ecart", 1.0))
			if ecart < 0.0:
				return {"ok": false, "error": "ecart type negatif"}
			for _i in range(n):
				vals.append(snappedf(moyenne + rng.randfn(0.0, ecart), 0.0001))
		_:
			return {"ok": false, "error": "kind inconnu : " + kind + " (int, float, choix, tirage, des, melange, bool, hex, gauss)"}
	return {"ok": true, "valeurs": vals, "resultat": _joindre(vals)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var a1: Dictionary = run({"kind": "int", "min": 0, "max": 1000, "n": 10, "seed": 42})
	var a2: Dictionary = run({"kind": "int", "min": 0, "max": 1000, "n": 10, "seed": 42})
	if String(a1.get("resultat", "x")) != String(a2.get("resultat", "y")):
		echecs += 1
		notes.append("determinisme : meme graine, resultats differents")
	var dans_bornes: bool = true
	for v_v in a1.get("valeurs", []):
		var v: int = int(v_v)
		if v < 0 or v > 1000:
			dans_bornes = false
	if not dans_bornes:
		echecs += 1
		notes.append("bornes int : valeur hors intervalle")
	var t1: Dictionary = run({"kind": "tirage", "options": "a,b,c,d,e", "n": 4, "seed": 7})
	var uniques: Dictionary = {}
	for t_v in t1.get("valeurs", []):
		uniques[str(t_v)] = true
	if uniques.size() != 4:
		echecs += 1
		notes.append("tirage sans remise : doublons ou mauvais nombre")
	var e1: Dictionary = run({"kind": "int", "min": 10, "max": 5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("arguments invalides : min > max accepte")
	var e2: Dictionary = run({"kind": "tirage", "options": "a,b", "n": 5})
	if bool(e2.get("ok", true)):
		echecs += 1
		notes.append("arguments invalides : tirage n > taille accepte")
	var m1: Dictionary = run({"kind": "melange", "options": "a,b,c,d,e", "seed": 3})
	if (m1.get("valeurs", []) as Array).size() != 5:
		echecs += 1
		notes.append("melange : elements perdus")
	var h1: Dictionary = run({"kind": "hex", "longueur": 12, "n": 5, "seed": 1})
	var ok_hex: bool = true
	for s_v in h1.get("valeurs", []):
		var s: String = String(s_v)
		if s.length() != 12:
			ok_hex = false
		for ch in s:
			if not HEXA.contains(ch):
				ok_hex = false
	if not ok_hex:
		echecs += 1
		notes.append("hex : format ou charset invalide")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/rand_gen.gd" $RandGen

# 2. dice_roller.gd : TOOL dice_roll (compagnon v3.0)
# ---------------------------------------------------------------------------
$DiceRoller = @'
extends RefCounted
## dice_roller : lanceurs de des en notation jdr (module randkit).
## v3.0 : notation "3d6+2", "4d20kh1" (garde les k plus hauts), "2d6kl1"
## (garde les k plus bas), "d100". graine optionnelle = determinisme.
## ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var notation: String = String(args.get("notation", args.get("des", ""))).strip_edges().to_lower().replace(" ", "")
	if notation == "":
		notation = "1d6"
	var graine: int = int(args.get("seed", -1))
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if graine >= 0:
		rng.seed = graine
	else:
		rng.randomize()
	var reg: RegEx = RegEx.create_from_string("^([0-9]*)d([0-9]+)(?:(kh|kl)([0-9]+))?([+-][0-9]+)?$")
	var m: RegExMatch = reg.search(notation)
	if m == null:
		return {"ok": false, "error": "notation invalide : " + notation + " (exemples : 3d6+2, 4d20kh1, 2d6kl1, d100)"}
	var n: int = 1
	if m.get_string(1) != "":
		n = clampi(int(m.get_string(1)), 1, 100)
	var faces: int = clampi(int(m.get_string(2)), 2, 1000)
	var mode: String = m.get_string(3)
	var k: int = 1
	if m.get_string(4) != "":
		k = clampi(int(m.get_string(4)), 1, n)
	var bonus: int = 0
	if m.get_string(5) != "":
		bonus = int(m.get_string(5))
	var tirs: Array = []
	for _i in range(n):
		tirs.append(rng.randi_range(1, faces))
	var gardes: Array = tirs.duplicate()
	if mode == "kh":
		gardes.sort()
		gardes = (gardes as Array).slice(n - k)
	elif mode == "kl":
		gardes.sort()
		gardes = (gardes as Array).slice(0, k)
	var total: int = bonus
	for g in gardes:
		total += int(g)
	var detail: String = ""
	for t in tirs:
		detail += str(t) + " "
	return {"ok": true, "total": total, "tirs": tirs, "gardes": gardes, "resultat": notation + " -> [" + detail.strip_edges() + "] = " + str(total)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"notation": "4d20kh1", "seed": 5})
	if not bool(t1.get("ok", false)) or (t1.get("tirs", []) as Array).size() != 4 or (t1.get("gardes", []) as Array).size() != 1:
		echecs += 1
		notes.append("kh : tirage ou garde incorrect")
	else:
		var plus_haut: int = 0
		for t_v in t1.get("tirs", []):
			plus_haut = maxi(plus_haut, int(t_v))
		if int((t1.get("gardes", []) as Array)[0]) != plus_haut:
			echecs += 1
			notes.append("kh : le des garde n est pas le plus haut")
	var t2: Dictionary = run({"notation": "2d6kl1", "seed": 5})
	if not bool(t2.get("ok", false)) or (t2.get("gardes", []) as Array).size() != 1:
		echecs += 1
		notes.append("kl : tirage ou garde incorrect")
	else:
		var plus_bas: int = 7
		for t2_v in t2.get("tirs", []):
			plus_bas = mini(plus_bas, int(t2_v))
		if int((t2.get("gardes", []) as Array)[0]) != plus_bas:
			echecs += 1
			notes.append("kl : le des garde n est pas le plus bas")
	var t3: Dictionary = run({"notation": "3d6+2", "seed": 9})
	var somme: int = 2
	for t3_v in t3.get("tirs", []):
		somme += int(t3_v)
	if int(t3.get("total", -1)) != somme:
		echecs += 1
		notes.append("bonus : total != somme + bonus")
	var t4: Dictionary = run({"notation": "d100", "seed": 3})
	var d: int = int(t4.get("total", 0))
	if d < 1 or d > 100:
		echecs += 1
		notes.append("d100 : hors intervalle")
	var t5: Dictionary = run({"notation": "10d10", "seed": 1})
	if (t5.get("tirs", []) as Array).size() != 10:
		echecs += 1
		notes.append("lot : nombre de des incorrect")
	var e1: Dictionary = run({"notation": "3x6+!"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("notation invalide acceptee")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/dice_roller.gd" $DiceRoller

Write-Host "[RANDKIT] termine." -ForegroundColor Cyan
