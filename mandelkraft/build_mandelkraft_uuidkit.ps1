# ============================================================================
#  build_mandelkraft_uuidkit.ps1 - MONOLITHE IDENTIFIANTS v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : installe en plus l outil compagnon id_codec (TOOL id_codec) :
#  validation des identifiants, extraction de l horodatage (uuid v7 : 12
#  premiers chiffres hex ; ulid : 10 premiers caracteres Crockford base32)
#  et comparaison d ordre entre deux identifiants.
#  v2.0 : formats v4, v7 (ordonne dans le temps, indexable), ulid (Crockford
#  base32) et court (alphabet url 64 caracteres), generation en lot jusqu a
#  256, casse configurable, auto-test integre self_test().
#  v1.0 : creation initiale (v4 seul).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "uuid_gen":
#        var ug_path: String = "res://addons/mandelkrafter/ai/tools/uuid_gen.gd"
#        if not ResourceLoader.exists(ug_path):
#            return "ERROR: module uuidkit absent (executez build_mandelkraft_uuidkit.ps1)."
#        var ug: RefCounted = load(ug_path).new()
#        var ug_res: Dictionary = ug.call("run", args)
#        if not bool(ug_res.get("ok", false)):
#            return "ERROR: " + String(ug_res.get("error", ""))
#        return "OK: " + String(ug_res.get("resultat", ""))
#    "id_codec": (meme pattern avec addons/mandelkrafter/ai/tools/id_codec.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_uuidkit-v3-0"
# title: "build_mandelkraft_uuidkit.ps1 (v3.0)"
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

Write-Host "[UUIDKIT] installation du module identifiants v3.0..." -ForegroundColor Cyan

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

# 1. uuid_gen.gd : TOOL uuid_gen
# ---------------------------------------------------------------------------
$UuidGen = @'
extends RefCounted
## uuid_gen : identifiants uniques (module uuidkit).
## v2.0 : formats v4, v7, ulid, court. ascii pur, typage strict.

const ALPHABET32: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const ALPHABET64: String = "-_0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

func run(args: Dictionary) -> Dictionary:
	var format: String = String(args.get("format", "v4"))
	var n: int = clampi(int(args.get("n", 1)), 1, 256)
	var maj: bool = String(args.get("casse", "min")).to_lower().begins_with("maj")
	var crypto: Crypto = Crypto.new()
	var ids: PackedStringArray = PackedStringArray()
	for _i in range(n):
		match format:
			"v4":
				ids.append(_v4(crypto, maj))
			"v7":
				ids.append(_v7(crypto, maj))
			"ulid":
				ids.append(_ulid(crypto))
			"court":
				ids.append(_court(crypto, int(args.get("longueur", 21))))
			_:
				return {"ok": false, "error": "format inconnu : " + format + " (v4, v7, ulid, court)"}
	return {"ok": true, "uuids": ids, "resultat": "\n".join(ids)}

func _v4(crypto: Crypto, maj: bool) -> String:
	var octets: PackedByteArray = crypto.generate_random_bytes(16)
	octets[6] = (octets[6] & 0x0F) | 0x40
	octets[8] = (octets[8] & 0x3F) | 0x80
	return _formate(octets, maj)

func _v7(crypto: Crypto, maj: bool) -> String:
	var octets: PackedByteArray = crypto.generate_random_bytes(16)
	var ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	for k in range(6):
		octets[5 - k] = (ms >> (8 * k)) & 0xFF
	octets[6] = (octets[6] & 0x0F) | 0x70
	octets[8] = (octets[8] & 0x3F) | 0x80
	return _formate(octets, maj)

func _formate(octets: PackedByteArray, maj: bool) -> String:
	var hexs: String = octets.hex_encode()
	var u: String = "%s-%s-%s-%s-%s" % [hexs.substr(0, 8), hexs.substr(8, 4), hexs.substr(12, 4), hexs.substr(16, 4), hexs.substr(20, 12)]
	if maj:
		return u.to_upper()
	return u

func _ulid(crypto: Crypto) -> String:
	var ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	var reste: int = ms
	var temps: String = ""
	for _k in range(10):
		temps = ALPHABET32[reste % 32] + temps
		reste = int(reste / 32)
	var hasard: String = ""
	for o in crypto.generate_random_bytes(10):
		hasard += ALPHABET32[int(o) % 32]
	return temps + hasard

func _court(crypto: Crypto, longueur: int) -> String:
	var l: int = clampi(longueur, 8, 64)
	var s: String = ""
	for _k in range(l):
		s += ALPHABET64[crypto.generate_random_bytes(1)[0] % 64]
	return s

func _est_uuid(u: String, version: String) -> bool:
	if u.length() != 36:
		return false
	if u[8] != "-" or u[13] != "-" or u[18] != "-" or u[23] != "-":
		return false
	if u[14] != version:
		return false
	if version == "4":
		return "89ab".contains(u[19])
	return true

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var v4_res: Dictionary = run({"format": "v4", "n": 1})
	var u4: String = String((v4_res.get("uuids", []) as Array)[0]) if not (v4_res.get("uuids", []) as Array).is_empty() else ""
	if not _est_uuid(u4, "4"):
		echecs += 1
		notes.append("v4 : format invalide")
	var v7_res: Dictionary = run({"format": "v7", "n": 1})
	var u7: String = String((v7_res.get("uuids", []) as Array)[0]) if not (v7_res.get("uuids", []) as Array).is_empty() else ""
	if not _est_uuid(u7, "7"):
		echecs += 1
		notes.append("v7 : format invalide")
	var ul_res: Dictionary = run({"format": "ulid", "n": 1})
	var ul: String = String((ul_res.get("uuids", []) as Array)[0]) if not (ul_res.get("uuids", []) as Array).is_empty() else ""
	if ul.length() != 26:
		echecs += 1
		notes.append("ulid : longueur != 26")
	else:
		for ch in ul:
			if not ALPHABET32.contains(ch):
				echecs += 1
				notes.append("ulid : caractere hors alphabet Crockford")
				break
	var co_res: Dictionary = run({"format": "court", "n": 1, "longueur": 16})
	var co: String = String((co_res.get("uuids", []) as Array)[0]) if not (co_res.get("uuids", []) as Array).is_empty() else ""
	if co.length() != 16:
		echecs += 1
		notes.append("court : longueur non respectee")
	var lot: Dictionary = run({"format": "v4", "n": 50})
	var uniques: Dictionary = {}
	for id_v in lot.get("uuids", []):
		uniques[String(id_v)] = true
	if uniques.size() != 50:
		echecs += 1
		notes.append("v4 : collision dans un lot de 50")
	var maj_res: Dictionary = run({"format": "v4", "n": 1, "casse": "maj"})
	var um: String = String((maj_res.get("uuids", []) as Array)[0]) if not (maj_res.get("uuids", []) as Array).is_empty() else ""
	if um != um.to_upper():
		echecs += 1
		notes.append("casse maj non respectee")
	var mauvais: Dictionary = run({"format": "inconnu"})
	if bool(mauvais.get("ok", true)):
		echecs += 1
		notes.append("format inconnu accepte")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/uuid_gen.gd" $UuidGen

# 2. id_codec.gd : TOOL id_codec (compagnon v3.0)
# ---------------------------------------------------------------------------
$IdCodec = @'
extends RefCounted
## id_codec : decode et compare les identifiants du module uuidkit.
## v3.0 : actions valide (uuid v4 / v7 / ulid), horodatage (uuid v7 : 12
## premiers chiffres hex ; ulid : 10 premiers caracteres Crockford base32)
## et ordre (quel identifiant est anterieur). ascii pur, typage strict.

const ALPHABET32: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"

func _est_uuid(u: String, version: String) -> bool:
	if u.length() != 36:
		return false
	if u[8] != "-" or u[13] != "-" or u[18] != "-" or u[23] != "-":
		return false
	if u[14] != version:
		return false
	if version == "4":
		return "89ab".contains(u[19])
	return true

func _est_ulid(u: String) -> bool:
	if u.length() != 26:
		return false
	var haut: String = u.to_upper()
	for k in range(26):
		if not ALPHABET32.contains(haut[k]):
			return false
	return true

func _horodatage_ms(u: String) -> int:
	if _est_uuid(u, "7"):
		return int(u.substr(0, 12).hex_to_int())
	if _est_ulid(u):
		var haut2: String = u.to_upper()
		var ms: int = 0
		for k in range(10):
			ms = ms * 32 + ALPHABET32.find(haut2[k])
		return ms
	return -1

func _date_iso(ms: int) -> String:
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(int(ms / 1000))
	return "%04d-%02d-%02d %02d:%02d:%02d UTC" % [int(d["year"]), int(d["month"]), int(d["day"]), int(d["hour"]), int(d["minute"]), int(d["second"])]

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "valide"))
	var id_a: String = String(args.get("id", "")).strip_edges()
	match action:
		"valide":
			if id_a == "":
				return {"ok": false, "error": "argument id manquant"}
			if _est_uuid(id_a, "4"):
				return {"ok": true, "type": "uuid_v4", "resultat": "uuid v4 valide"}
			if _est_uuid(id_a, "7"):
				return {"ok": true, "type": "uuid_v7", "resultat": "uuid v7 valide"}
			if _est_ulid(id_a):
				return {"ok": true, "type": "ulid", "resultat": "ulid valide"}
			return {"ok": false, "error": "identifiant non reconnu (uuid v4, v7 ou ulid attendu) : " + id_a}
		"horodatage":
			var ms: int = _horodatage_ms(id_a)
			if ms < 0:
				return {"ok": false, "error": "cet identifiant ne porte pas d horodatage (uuid v7 ou ulid attendu)"}
			var date: String = _date_iso(ms)
			return {"ok": true, "ms": ms, "date": date, "resultat": date}
		"ordre":
			var id_b: String = String(args.get("autre", args.get("b", ""))).strip_edges()
			var ms_a: int = _horodatage_ms(id_a)
			var ms_b: int = _horodatage_ms(id_b)
			if ms_a < 0 or ms_b < 0:
				return {"ok": false, "error": "ordre : deux identifiants horodates requis (uuid v7 ou ulid)"}
			if ms_a < ms_b:
				return {"ok": true, "ordre": [id_a, id_b], "resultat": id_a + " est anterieur a " + id_b}
			if ms_a > ms_b:
				return {"ok": true, "ordre": [id_b, id_a], "resultat": id_b + " est anterieur a " + id_a}
			return {"ok": true, "ordre": [id_a, id_b], "resultat": "memes horodatages, ordre arbitraire"}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (valide, horodatage, ordre)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "valide", "id": "123e4567-e89b-42d3-a456-426614174000"})
	if not bool(r1.get("ok", false)) or String(r1.get("type", "")) != "uuid_v4":
		echecs += 1
		notes.append("valide : uuid v4 bien forme refuse")
	var v7: String = "018f3c2e-7a1b-7abc-9abc-123456789abc"
	var r2: Dictionary = run({"action": "horodatage", "id": v7})
	if not bool(r2.get("ok", false)) or int(r2.get("ms", -1)) != int("018f3c2e7a1b".hex_to_int()):
		echecs += 1
		notes.append("horodatage : ms du uuid v7 incorrects")
	var ulid: String = "01ARZ3NDEKTSV4RRFFQ69G5FAV"
	var r3: Dictionary = run({"action": "horodatage", "id": ulid})
	if not bool(r3.get("ok", false)) or String(r3.get("date", "")).length() != 20:
		echecs += 1
		notes.append("horodatage : date ulid absente ou mal formatee")
	var r4: Dictionary = run({"action": "horodatage", "id": "123e4567-e89b-42d3-a456-426614174000"})
	if bool(r4.get("ok", true)):
		echecs += 1
		notes.append("horodatage : uuid v4 (sans horodatage) accepte")
	var r5: Dictionary = run({"action": "ordre", "id": "017fffff-ffff-7abc-9abc-123456789abc", "autre": v7})
	if not bool(r5.get("ok", false)) or not String(r5.get("resultat", "")).begins_with("017fffff"):
		echecs += 1
		notes.append("ordre : anterieur mal identifie")
	var r6: Dictionary = run({"action": "valide", "id": "pas-un-id"})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("valide : identifiant invalide accepte")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/id_codec.gd" $IdCodec

Write-Host "[UUIDKIT] termine." -ForegroundColor Cyan
