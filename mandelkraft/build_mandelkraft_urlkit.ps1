# ============================================================================
#  build_mandelkraft_urlkit.ps1 - MONOLITHE URL v1.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL url_encode : encodage/decodage percent-encoding (UTF-8).
#  TOOL compagnon url_parse : decoupe scheme/host/port/path/query/fragment
#  + parametres de requete. ascii pur, typage strict.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "url_encode":
#        var ue_path: String = "res://addons/mandelkrafter/ai/tools/url_encode.gd"
#        if not ResourceLoader.exists(ue_path):
#            return "ERROR: module urlkit absent (executez build_mandelkraft_urlkit.ps1)."
#        var ue: RefCounted = load(ue_path).new()
#        var ue_res: Dictionary = ue.call("run", args)
#        if not bool(ue_res.get("ok", false)):
#            return "ERROR: " + String(ue_res.get("error", ""))
#        return "OK: " + String(ue_res.get("resultat", ""))
#    "url_parse": (meme pattern avec addons/mandelkrafter/ai/tools/url_parse.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_urlkit-v1-0"
# title: "build_mandelkraft_urlkit.ps1 (v1.0)"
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

Write-Host "[URLKIT] installation du module url v1.0..." -ForegroundColor Cyan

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

# 1. url_encode.gd : TOOL url_encode
# ---------------------------------------------------------------------------
$UrlEncode = @'
extends RefCounted
## url_encode : percent-encoding UTF-8 (module urlkit).
## v1.0 : modes encode (octets non [A-Za-z0-9-_.~] -> %XX) et decode
## (%XX -> octets, '+' -> espace optionnel). ascii pur, typage strict.

func run(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", ""))
	var mode: String = String(args.get("mode", "encode"))
	match mode:
		"encode":
			return {"ok": true, "texte": _encode(texte), "resultat": _encode(texte)}
		"decode":
			var plus_espace: bool = bool(args.get("plus_espace", true))
			return {"ok": true, "texte": _decode(texte, plus_espace), "resultat": _decode(texte, plus_espace)}
		_:
			return {"ok": false, "error": "mode inconnu : " + mode + " (encode, decode)"}

func _encode(texte: String) -> String:
	var octets: PackedByteArray = texte.to_utf8_buffer()
	var res: String = ""
	for b in octets:
		var o: int = int(b)
		if (o >= 65 and o <= 90) or (o >= 97 and o <= 122) or (o >= 48 and o <= 57) or o == 45 or o == 95 or o == 46 or o == 126:
			res += String.chr(o)
		else:
			res += "%" + "%02X" % o
	return res

func _decode(texte: String, plus_espace: bool) -> String:
	var t: String = texte.replace("+", " ") if plus_espace else texte
	var octets: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < t.length():
		var c: String = t[i]
		if c == "%" and i + 2 < t.length():
			var hexa: String = t.substr(i + 1, 2)
			if hexa.is_valid_hex_number():
				octets.append(hexa.hex_to_int())
				i += 3
				continue
		octets.append(c.to_utf8_buffer()[0] if c.to_utf8_buffer().size() == 1 else 63)
		i += 1
	return octets.get_string_from_utf8()

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var e: String = _encode("a b/c~d")
	if e != "a%20b%2Fc~d":
		echecs += 1
		notes.append("encode : " + e)
	var d: String = _decode("a%20b%2Bc", true)
	if d != "a b+c":
		echecs += 1
		notes.append("decode : " + d)
	var r: Dictionary = run({"texte": "x", "mode": "erreur"})
	if bool(r.get("ok", true)):
		echecs += 1
		notes.append("mode inconnu accepte")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/url_encode.gd" $UrlEncode

# 2. url_parse.gd : TOOL url_parse (compagnon)
# ---------------------------------------------------------------------------
$UrlParse = @'
extends RefCounted
## url_parse : decoupe d une URL (module urlkit).
## v1.0 : scheme, host, port, path, query (parametres dedoublonnes),
## fragment. Decomposition par operations de chaine. ascii pur.

func run(args: Dictionary) -> Dictionary:
	var url: String = String(args.get("url", ""))
	if url == "":
		return {"ok": false, "error": "argument url manquant"}
	var fragment: String = ""
	var diese: int = url.find("#")
	if diese >= 0:
		fragment = url.substr(diese + 1)
		url = url.substr(0, diese)
	var scheme: String = ""
	var sep: int = url.find("://")
	if sep >= 0:
		scheme = url.substr(0, sep)
		url = url.substr(sep + 3)
	var query: String = ""
	var interrogation: int = url.find("?")
	if interrogation >= 0:
		query = url.substr(interrogation + 1)
		url = url.substr(0, interrogation)
	var host: String = url
	var path: String = "/"
	var barre: int = url.find("/")
	if barre >= 0:
		host = url.substr(0, barre)
		path = url.substr(barre)
	var port: String = ""
	var deux_points: int = host.rfind(":")
	if deux_points >= 0:
		var suffixe: String = host.substr(deux_points + 1)
		if suffixe.is_valid_int():
			port = suffixe
			host = host.substr(0, deux_points)
	var params: Dictionary = {}
	if query != "":
		for morceau in query.split("&"):
			var egal: int = String(morceau).find("=")
			if egal >= 0:
				params[String(morceau).substr(0, egal)] = String(morceau).substr(egal + 1)
			elif String(morceau) != "":
				params[String(morceau)] = ""
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append("scheme=" + scheme + " host=" + host + " port=" + (port if port != "" else "-"))
	lignes.append("path=" + path + " fragment=" + (fragment if fragment != "" else "-"))
	lignes.append("params : " + str(params.size()))
	for cle in params:
		lignes.append("  " + String(cle) + " = " + String(params[cle]))
	return {"ok": true, "scheme": scheme, "host": host, "port": port, "path": path, "fragment": fragment, "params": params, "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"url": "https://exemple.test:8443/chemin/page?x=1&y=deux#ancre"})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("parse : echec")
	else:
		if String(r.get("scheme", "")) != "https" or String(r.get("host", "")) != "exemple.test" or String(r.get("port", "")) != "8443":
			echecs += 1
			notes.append("parse : composants incorrects")
		if String(r.get("path", "")) != "/chemin/page" or String(r.get("fragment", "")) != "ancre":
			echecs += 1
			notes.append("parse : path/fragment incorrects")
		var params: Dictionary = r.get("params", {})
		if params.size() != 2 or String(params.get("y", "")) != "deux":
			echecs += 1
			notes.append("parse : params incorrects")
	var e1: Dictionary = run({"url": ""})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("url vide acceptee")
	return {"ok": echecs == 0, "tests": 2, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(2 - echecs) + "/2 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/url_parse.gd" $UrlParse

Write-Host "[URLKIT] termine." -ForegroundColor Cyan
