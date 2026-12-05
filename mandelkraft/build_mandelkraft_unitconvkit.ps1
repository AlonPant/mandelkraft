# ============================================================================
#  build_mandelkraft_unitconvkit.ps1 - MONOLITHE CONVERSIONS v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : installe en plus l outil compagnon humanize (TOOL humanize) :
#  mise en forme lisible de tailles (o, Kio, Mio, Gio), de durees
#  (ms, s, min, h, j) et de grands nombres (k, M, Md). complemente
#  unit_conv pour l affichage.
#  v2.0 : familles longueur, masse, temperature, volume, donnees ;
#  action lister ; conversions croisees via unite de base ; auto-test
#  integre self_test().
#  v1.0 : creation initiale (longueur et masse seules).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "unit_conv":
#        var uc_path: String = "res://addons/mandelkrafter/ai/tools/unit_conv.gd"
#        if not ResourceLoader.exists(uc_path):
#            return "ERROR: module unitconvkit absent (executez build_mandelkraft_unitconvkit.ps1)."
#        var uc: RefCounted = load(uc_path).new()
#        var uc_res: Dictionary = uc.call("run", args)
#        if not bool(uc_res.get("ok", false)):
#            return "ERROR: " + String(uc_res.get("error", ""))
#        return "OK: " + String(uc_res.get("resultat", ""))
#    "humanize": (meme pattern avec addons/mandelkrafter/ai/tools/humanize.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_unitconvkit-v3-0"
# title: "build_mandelkraft_unitconvkit.ps1 (v3.0)"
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

Write-Host "[UNITCONVKIT] installation du module conversions v3.0..." -ForegroundColor Cyan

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

# 1. unit_conv.gd : TOOL unit_conv
# ---------------------------------------------------------------------------
$UnitConv = @'
extends RefCounted
## unit_conv : conversions d unites (module unitconvkit).
## v2.0 : familles longueur, masse, temperature, volume, donnees.
## action convertir (valeur, de, vers) et lister. ascii pur, typage strict.

const FAMILLES: Dictionary = {
	"longueur": {"mm": 0.001, "cm": 0.01, "m": 1.0, "km": 1000.0, "in": 0.0254, "ft": 0.3048, "mi": 1609.344},
	"masse": {"mg": 0.000001, "g": 0.001, "kg": 1.0, "t": 1000.0, "lb": 0.45359237, "oz": 0.028349523125},
	"volume": {"ml": 0.001, "cl": 0.01, "l": 1.0, "m3": 1000.0, "gal": 3.785411784},
	"donnees": {"o": 1.0, "kio": 1024.0, "mio": 1048576.0, "gio": 1073741824.0, "ko": 1000.0, "mo": 1000000.0, "go": 1000000000.0}
}

func _trouver_famille(u: String) -> String:
	var u_n: String = u.strip_edges().to_lower()
	for f_v in FAMILLES.keys():
		var table: Dictionary = FAMILLES[String(f_v)]
		if table.has(u_n):
			return String(f_v)
	return ""

func _convertir_lineaire(valeur: float, de: String, vers: String, table: Dictionary) -> float:
	return valeur * float(table[de.to_lower()]) / float(table[vers.to_lower()])

func _convertir_temperature(valeur: float, de: String, vers: String) -> float:
	var d: String = de.to_lower()
	var v: String = vers.to_lower()
	var c: float = valeur
	if d == "f":
		c = (valeur - 32.0) * 5.0 / 9.0
	elif d == "k":
		c = valeur - 273.15
	if v == "c":
		return c
	if v == "f":
		return c * 9.0 / 5.0 + 32.0
	if v == "k":
		return c + 273.15
	return NAN

func _formater(valeur: float) -> String:
	if is_equal_approx(valeur, roundf(valeur)) and absf(valeur) < 1e15:
		return str(int(round(valeur)))
	return "%.4f" % valeur

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "convertir"))
	match action:
		"lister":
			var lignes: PackedStringArray = PackedStringArray()
			for f_v in FAMILLES.keys():
				var table: Dictionary = FAMILLES[String(f_v)]
				var unites: PackedStringArray = PackedStringArray()
				for u_v in table.keys():
					unites.append(String(u_v))
				lignes.append(String(f_v) + " : " + ", ".join(unites))
			lignes.append("temperature : c, f, k")
			return {"ok": true, "familles": FAMILLES.keys(), "resultat": "\n".join(lignes)}
		"convertir":
			var de: String = String(args.get("de", ""))
			var vers: String = String(args.get("vers", ""))
			if de == "" or vers == "":
				return {"ok": false, "error": "arguments de / vers manquants"}
			var valeur: float = float(args.get("valeur", 0.0))
			var f_de: String = _trouver_famille(de)
			var f_vers: String = _trouver_famille(vers)
			if de.to_lower() in ["c", "f", "k"] or vers.to_lower() in ["c", "f", "k"]:
				if not (de.to_lower() in ["c", "f", "k"] and vers.to_lower() in ["c", "f", "k"]):
					return {"ok": false, "error": "temperature melangee a une autre famille"}
				var res_t: float = _convertir_temperature(valeur, de, vers)
				if is_nan(res_t):
					return {"ok": false, "error": "unite temperature inconnue : " + vers}
				return {"ok": true, "valeur": res_t, "resultat": _formater(valeur) + " " + de + " = " + _formater(res_t) + " " + vers}
			if f_de == "" or f_vers == "":
				return {"ok": false, "error": "unite inconnue : " + (de if f_de == "" else vers) + " (action lister pour la liste)"}
			if f_de != f_vers:
				return {"ok": false, "error": "familles differentes : " + f_de + " vs " + f_vers}
			var res: float = _convertir_lineaire(valeur, de, vers, FAMILLES[f_de])
			return {"ok": true, "valeur": res, "resultat": _formater(valeur) + " " + de + " = " + _formater(res) + " " + vers}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (convertir, lister)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"valeur": 1.0, "de": "km", "vers": "m"})
	if absf(float(t1.get("valeur", 0.0)) - 1000.0) > 1e-6:
		echecs += 1
		notes.append("1 km != 1000 m")
	var t2: Dictionary = run({"valeur": 100.0, "de": "c", "vers": "f"})
	if absf(float(t2.get("valeur", 0.0)) - 212.0) > 1e-6:
		echecs += 1
		notes.append("100 c != 212 f")
	var t3: Dictionary = run({"valeur": 0.0, "de": "c", "vers": "k"})
	if absf(float(t3.get("valeur", 0.0)) - 273.15) > 1e-6:
		echecs += 1
		notes.append("0 c != 273.15 k")
	var t4: Dictionary = run({"valeur": 1.0, "de": "kio", "vers": "o"})
	if absf(float(t4.get("valeur", 0.0)) - 1024.0) > 1e-6:
		echecs += 1
		notes.append("1 kio != 1024 o")
	var t5: Dictionary = run({"valeur": 1.0, "de": "kg", "vers": "lb"})
	if absf(float(t5.get("valeur", 0.0)) - 2.20462262) > 1e-4:
		echecs += 1
		notes.append("1 kg != 2.2046 lb")
	var e1: Dictionary = run({"valeur": 1.0, "de": "km", "vers": "kg"})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("familles differentes acceptees")
	var l1: Dictionary = run({"action": "lister"})
	if not bool(l1.get("ok", false)) or String(l1.get("resultat", "")) == "":
		echecs += 1
		notes.append("lister : resultat vide")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/unit_conv.gd" $UnitConv

# 2. humanize.gd : TOOL humanize (compagnon v3.0)
# ---------------------------------------------------------------------------
$Humanize = @'
extends RefCounted
## humanize : mise en forme lisible de tailles, durees et nombres
## (module unitconvkit). v3.0 : actions taille (o, Kio, Mio, Gio),
## duree (ms, s, min, h, j) et nombre (k, M, Md). ascii pur, typage strict.

func _taille(octets: float) -> Dictionary:
	var unites: Array = ["o", "Kio", "Mio", "Gio", "Tio"]
	var v: float = octets
	var i: int = 0
	while v >= 1024.0 and i < unites.size() - 1:
		v /= 1024.0
		i += 1
	return {"valeur": v, "unite": String(unites[i])}

func _duree(ms: float) -> Dictionary:
	if ms < 1000.0:
		return {"valeur": ms, "unite": "ms"}
	if ms < 60000.0:
		return {"valeur": ms / 1000.0, "unite": "s"}
	if ms < 3600000.0:
		return {"valeur": ms / 60000.0, "unite": "min"}
	if ms < 86400000.0:
		return {"valeur": ms / 3600000.0, "unite": "h"}
	return {"valeur": ms / 86400000.0, "unite": "j"}

func _nombre(n: float) -> Dictionary:
	var v_abs: float = absf(n)
	if v_abs >= 1e9:
		return {"valeur": n / 1e9, "unite": "Md"}
	if v_abs >= 1e6:
		return {"valeur": n / 1e6, "unite": "M"}
	if v_abs >= 1e3:
		return {"valeur": n / 1e3, "unite": "k"}
	return {"valeur": n, "unite": ""}

func _formater(valeur: float) -> String:
	if absf(valeur - roundf(valeur)) < 1e-9 and absf(valeur) < 1e15:
		return str(int(round(valeur)))
	return "%.1f" % valeur

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "taille"))
	match action:
		"taille":
			var octets: float = float(args.get("octets", args.get("valeur", 0.0)))
			if octets < 0.0:
				return {"ok": false, "error": "octets negatif"}
			var t: Dictionary = _taille(octets)
			var txt: String = _formater(float(t["valeur"])) + " " + String(t["unite"])
			return {"ok": true, "texte": txt, "resultat": txt}
		"duree":
			var ms: float = float(args.get("ms", args.get("valeur", 0.0)))
			if ms < 0.0:
				return {"ok": false, "error": "duree negative"}
			var d: Dictionary = _duree(ms)
			var txt_d: String = _formater(float(d["valeur"])) + " " + String(d["unite"])
			return {"ok": true, "texte": txt_d, "resultat": txt_d}
		"nombre":
			var n: float = float(args.get("n", args.get("valeur", 0.0)))
			var nb: Dictionary = _nombre(n)
			var txt_n: String = _formater(float(nb["valeur"]))
			if String(nb["unite"]) != "":
				txt_n += " " + String(nb["unite"])
			return {"ok": true, "texte": txt_n, "resultat": txt_n}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (taille, duree, nombre)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"action": "taille", "octets": 2048})
	if String(t1.get("texte", "")) != "2 Kio":
		echecs += 1
		notes.append("taille 2048 != 2 Kio")
	var t2: Dictionary = run({"action": "taille", "octets": 1048576})
	if String(t2.get("texte", "")) != "1 Mio":
		echecs += 1
		notes.append("taille 1048576 != 1 Mio")
	var t3: Dictionary = run({"action": "duree", "ms": 90000})
	if String(t3.get("texte", "")) != "1.5 min":
		echecs += 1
		notes.append("duree 90000 ms != 1.5 min")
	var t4: Dictionary = run({"action": "duree", "ms": 500})
	if String(t4.get("texte", "")) != "500 ms":
		echecs += 1
		notes.append("duree 500 ms incorrecte")
	var t5: Dictionary = run({"action": "nombre", "n": 2500})
	if String(t5.get("texte", "")) != "2.5 k":
		echecs += 1
		notes.append("nombre 2500 != 2.5 k")
	var t6: Dictionary = run({"action": "nombre", "n": 42})
	if String(t6.get("texte", "")) != "42":
		echecs += 1
		notes.append("nombre 42 incorrecte")
	var e1: Dictionary = run({"action": "taille", "octets": -5})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("octets negatif accepte")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/humanize.gd" $Humanize

Write-Host "[UNITCONVKIT] termine." -ForegroundColor Cyan
