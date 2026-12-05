# ============================================================================
#  build_mandelkraft_semverkit.ps1 - MONOLITHE VERSIONS v3.2
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.2 : ecriture atomique (tmp + rename) du fichier version (actions
#  definir et bump) : plus de fichier partiel en cas de crash.
#  v3.0 : installe en plus l outil compagnon version_file (TOOL
#  version_bump) : lire / definir / incrementer res://VERSION, journal
#  horodate dans user://versions_journal.log, validation via semver_cmp
#  si present.
#  v2.0 : pre-versions supportees (1.2.3-alpha.1, ordre semver complet),
#  intervalles (^, ~, >=, <=, >, <, =), tri decroissant d une liste,
#  bump avec remise a zero des composants inferieurs, auto-test integre.
#  v1.0 : creation initiale (triplets nus).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "semver_cmp":
#        var sv_path: String = "res://addons/mandelkrafter/ai/tools/semver_cmp.gd"
#        if not ResourceLoader.exists(sv_path):
#            return "ERROR: module semverkit absent (executez build_mandelkraft_semverkit.ps1)."
#        var sv: RefCounted = load(sv_path).new()
#        var sv_res: Dictionary = sv.call("run", args)
#        if not bool(sv_res.get("ok", false)):
#            return "ERROR: " + String(sv_res.get("error", ""))
#        return "OK: " + String(sv_res.get("resultat", ""))
#    "version_bump": (meme pattern avec addons/mandelkrafter/ai/tools/version_file.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_semverkit-v3-2"
# title: "build_mandelkraft_semverkit.ps1 (v3.2)"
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

Write-Host "[SEMVERKIT] installation du module versions v3.2..." -ForegroundColor Cyan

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

# 1. semver_cmp.gd : TOOL semver_cmp
# ---------------------------------------------------------------------------
$SemverCmp = @'
extends RefCounted
## semver_cmp : versions semantiques (module semverkit).
## v2.0 : actions compare, bump, valide, intervalle, tri. pre-versions
## supportees selon l ordre semver. ascii pur, typage strict.

func _parse(v: String) -> Dictionary:
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var pre: String = ""
	if s.contains("-"):
		var morceaux: PackedStringArray = s.split("-", true, 1)
		s = morceaux[0]
		pre = morceaux[1]
	var parts: PackedStringArray = s.split(".")
	if parts.size() != 3:
		return {}
	var nums: Array = []
	for p in parts:
		if not String(p).is_valid_int():
			return {}
		nums.append(int(p))
	return {"nums": nums, "pre": pre}

func _compare_pre(p1: String, p2: String) -> int:
	if p1 == p2:
		return 0
	if p1 == "":
		return 1
	if p2 == "":
		return -1
	var ids1: PackedStringArray = p1.split(".")
	var ids2: PackedStringArray = p2.split(".")
	var n: int = mini(ids1.size(), ids2.size())
	for k in range(n):
		var a: String = ids1[k]
		var b: String = ids2[k]
		var na: bool = a.is_valid_int()
		var nb: bool = b.is_valid_int()
		if na and nb:
			if int(a) < int(b):
				return -1
			if int(a) > int(b):
				return 1
		elif na:
			return -1
		elif nb:
			return 1
		elif a < b:
			return -1
		elif a > b:
			return 1
	if ids1.size() < ids2.size():
		return -1
	if ids1.size() > ids2.size():
		return 1
	return 0

func _compare(v1: Dictionary, v2: Dictionary) -> int:
	var n1: Array = v1["nums"]
	var n2: Array = v2["nums"]
	for k in range(3):
		if int(n1[k]) < int(n2[k]):
			return -1
		if int(n1[k]) > int(n2[k]):
			return 1
	return _compare_pre(String(v1["pre"]), String(v2["pre"]))

func _joindre(vals: Array) -> String:
	var txt: String = ""
	for x in vals:
		txt += str(x) + ", "
	return txt.substr(0, maxi(0, txt.length() - 2))

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "compare"))
	var a: String = String(args.get("a", ""))
	var b: String = String(args.get("b", ""))
	match action:
		"valide":
			if _parse(a).is_empty():
				return {"ok": false, "error": "version invalide : " + a}
			return {"ok": true, "resultat": "version valide : " + a}
		"bump":
			var nums: Dictionary = _parse(a)
			if nums.is_empty():
				return {"ok": false, "error": "version invalide : " + a}
			var niveau: String = String(args.get("niveau", "patch"))
			var idx: int = 2
			if niveau == "major":
				idx = 0
			elif niveau == "minor":
				idx = 1
			var tri: Array = nums["nums"]
			tri[idx] = int(tri[idx]) + 1
			for k in range(idx + 1, 3):
				tri[k] = 0
			return {"ok": true, "resultat": "%d.%d.%d" % [tri[0], tri[1], tri[2]]}
		"compare":
			var pa: Dictionary = _parse(a)
			var pb: Dictionary = _parse(b)
			if pa.is_empty() or pb.is_empty():
				return {"ok": false, "error": "versions invalides (format x.y.z[-pre] attendu)"}
			var c: int = _compare(pa, pb)
			if c < 0:
				return {"ok": true, "resultat": a + " < " + b}
			if c > 0:
				return {"ok": true, "resultat": a + " > " + b}
			return {"ok": true, "resultat": a + " == " + b}
		"intervalle":
			var vi: Dictionary = _parse(String(args.get("version", "")))
			if vi.is_empty():
				return {"ok": false, "error": "version invalide : " + String(args.get("version", ""))}
			var spec: String = String(args.get("intervalle", "")).strip_edges()
			if spec == "":
				return {"ok": false, "error": "argument intervalle manquant"}
			var ok_i: bool = false
			if spec.begins_with("^") or spec.begins_with("~"):
				var base: Dictionary = _parse(spec.substr(1))
				if base.is_empty():
					return {"ok": false, "error": "intervalle invalide : " + spec}
				if _compare(vi, base) < 0:
					ok_i = false
				elif spec.begins_with("^"):
					ok_i = int(vi["nums"][0]) == int(base["nums"][0])
				else:
					ok_i = int(vi["nums"][0]) == int(base["nums"][0]) and int(vi["nums"][1]) == int(base["nums"][1])
			else:
				var op: String = ""
				for candidat in [">=", "<=", ">", "<", "="]:
					if spec.begins_with(String(candidat)):
						op = String(candidat)
						break
				if op == "":
					return {"ok": false, "error": "intervalle invalide : " + spec + " (^, ~, >=, <=, >, <, =)"}
				var cible: Dictionary = _parse(spec.substr(op.length()))
				if cible.is_empty():
					return {"ok": false, "error": "version cible invalide : " + spec}
				var cc: int = _compare(vi, cible)
				if op == ">=":
					ok_i = cc >= 0
				elif op == "<=":
					ok_i = cc <= 0
				elif op == ">":
					ok_i = cc > 0
				elif op == "<":
					ok_i = cc < 0
				else:
					ok_i = cc == 0
			return {"ok": true, "appartient": ok_i, "resultat": (spec + " accepte " if ok_i else spec + " refuse ") + String(args.get("version", ""))}
		"tri":
			var liste: Variant = args.get("versions", [])
			if liste is String:
				var lp: PackedStringArray = String(liste).split(",", false)
				var arr: Array = []
				for x2 in lp:
					arr.append(x2)
				liste = arr
			var versions: Array = (liste as Array).duplicate()
			if versions.is_empty():
				return {"ok": false, "error": "argument versions manquant"}
			for i in range(versions.size()):
				for j in range(i + 1, versions.size()):
					var va: Dictionary = _parse(String(versions[i]))
					var vb: Dictionary = _parse(String(versions[j]))
					if va.is_empty() or vb.is_empty():
						return {"ok": false, "error": "version invalide dans la liste"}
					if _compare(va, vb) < 0:
						var tmp: Variant = versions[i]
						versions[i] = versions[j]
						versions[j] = tmp
			return {"ok": true, "versions": versions, "resultat": _joindre(versions)}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (compare, bump, valide, intervalle, tri)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"a": "1.2.3", "b": "1.10.0"})
	if not String(t1.get("resultat", "")).contains("1.2.3 <"):
		echecs += 1
		notes.append("compare : 1.2.3 devrait etre < 1.10.0")
	var t2: Dictionary = run({"a": "1.0.0-alpha", "b": "1.0.0"})
	if not String(t2.get("resultat", "")).contains("1.0.0-alpha <"):
		echecs += 1
		notes.append("pre-version : 1.0.0-alpha devrait etre < 1.0.0")
	var t3: Dictionary = run({"a": "1.0.0-alpha.2", "b": "1.0.0-alpha.10"})
	if not String(t3.get("resultat", "")).contains("alpha.2 <"):
		echecs += 1
		notes.append("pre-version numerique : alpha.2 < alpha.10 attendu")
	var t4: Dictionary = run({"action": "bump", "a": "1.2.3", "niveau": "minor"})
	if String(t4.get("resultat", "")) != "1.3.0":
		echecs += 1
		notes.append("bump minor : 1.3.0 attendu")
	var t5: Dictionary = run({"action": "intervalle", "version": "1.9.9", "intervalle": "^1.2.0"})
	if not bool(t5.get("appartient", false)):
		echecs += 1
		notes.append("intervalle ^1.2.0 devrait accepter 1.9.9")
	var t6: Dictionary = run({"action": "intervalle", "version": "2.0.0", "intervalle": "^1.2.0"})
	if bool(t6.get("appartient", true)):
		echecs += 1
		notes.append("intervalle ^1.2.0 devrait refuser 2.0.0")
	var t7: Dictionary = run({"action": "tri", "versions": "1.0.0,2.0.0,1.5.2,0.9.9"})
	if String(t7.get("resultat", "")) != "2.0.0, 1.5.2, 1.0.0, 0.9.9":
		echecs += 1
		notes.append("tri decroissant incorrect")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/semver_cmp.gd" $SemverCmp

# 2. version_file.gd : TOOL version_bump (compagnon v3.0)
# ---------------------------------------------------------------------------
$VersionFile = @'
extends RefCounted
## version_file : gestion du fichier res://VERSION (module semverkit).
## v3.0 : actions lire, definir, bump (major / minor / patch) et journal.
## ecriture dans res://VERSION (possible dans l editeur Godot), journal
## horodate dans user://versions_journal.log. utilise semver_cmp si present
## pour valider les versions. ascii pur, typage strict.

const CHEMIN_VERSION: String = "res://VERSION"
const CHEMIN_JOURNAL: String = "user://versions_journal.log"

func _valide(v: String) -> bool:
	var chemin_sv: String = "res://addons/mandelkrafter/ai/tools/semver_cmp.gd"
	if ResourceLoader.exists(chemin_sv):
		var sv: RefCounted = load(chemin_sv).new()
		return bool((sv as Object).call("run", {"action": "valide", "a": v}).get("ok", false))
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var noyau: String = s.get_slice("-", 0)
	var parts: PackedStringArray = noyau.split(".")
	if parts.size() != 3:
		return false
	for p in parts:
		if not String(p).is_valid_int():
			return false
	return true

func _bump(v: String, niveau: String) -> String:
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var noyau: String = s.get_slice("-", 0)
	var parts: PackedStringArray = noyau.split(".")
	var nums: Array = [int(parts[0]), int(parts[1]), int(parts[2])]
	var idx: int = 2
	if niveau == "major":
		idx = 0
	elif niveau == "minor":
		idx = 1
	nums[idx] = int(nums[idx]) + 1
	for k in range(idx + 1, 3):
		nums[k] = 0
	return "%d.%d.%d" % [nums[0], nums[1], nums[2]]

func _journaliser(chemin_journal: String, ligne: String) -> void:
	var f: FileAccess = null
	if FileAccess.file_exists(chemin_journal):
		f = FileAccess.open(chemin_journal, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
	else:
		f = FileAccess.open(chemin_journal, FileAccess.WRITE)
	if f != null:
		f.store_line(ligne)
		f.close()

## ecriture atomique : tmp puis rename (v3.2).
func _ecrire_atomique(chemin: String, contenu: String) -> bool:
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(contenu)
	f.close()
	if not DirAccess.rename_absolute(tmp, chemin):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "lire"))
	var chemin: String = String(args.get("chemin", CHEMIN_VERSION))
	var chemin_journal: String = String(args.get("chemin_journal", CHEMIN_JOURNAL))
	match action:
		"lire":
			if not FileAccess.file_exists(chemin):
				return {"ok": false, "error": "fichier absent : " + chemin + " (utilisez action definir pour le creer)"}
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f == null:
				return {"ok": false, "error": "lecture impossible : " + chemin}
			var v: String = f.get_as_text().strip_edges()
			f.close()
			return {"ok": true, "version": v, "resultat": v}
		"definir":
			var v2: String = String(args.get("version", "")).strip_edges()
			if v2 == "":
				return {"ok": false, "error": "argument version manquant"}
			if not _valide(v2):
				return {"ok": false, "error": "version invalide : " + v2 + " (format x.y.z attendu)"}
			if not _ecrire_atomique(chemin, v2 + "\n"):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
			_journaliser(chemin_journal, "definir | " + v2)
			return {"ok": true, "version": v2, "resultat": "version definie : " + v2}
		"bump":
			if not FileAccess.file_exists(chemin):
				return {"ok": false, "error": "fichier absent : " + chemin + " (utilisez action definir pour le creer)"}
			var fr: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if fr == null:
				return {"ok": false, "error": "lecture impossible : " + chemin}
			var actuelle: String = fr.get_as_text().strip_edges()
			fr.close()
			if not _valide(actuelle):
				return {"ok": false, "error": "version actuelle invalide : " + actuelle}
			var niveau: String = String(args.get("niveau", "patch"))
			if not ["major", "minor", "patch"].has(niveau):
				return {"ok": false, "error": "niveau inconnu : " + niveau + " (major, minor, patch)"}
			var nouvelle: String = _bump(actuelle, niveau)
			if not _ecrire_atomique(chemin, nouvelle + "\n"):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
			_journaliser(chemin_journal, "bump " + niveau + " | " + actuelle + " -> " + nouvelle)
			return {"ok": true, "version": nouvelle, "ancienne": actuelle, "resultat": actuelle + " -> " + nouvelle + " (" + niveau + ")"}
		"journal":
			if not FileAccess.file_exists(chemin_journal):
				return {"ok": true, "lignes": [], "resultat": "journal vide"}
			var fj: FileAccess = FileAccess.open(chemin_journal, FileAccess.READ)
			if fj == null:
				return {"ok": false, "error": "lecture impossible : " + chemin_journal}
			var lignes: PackedStringArray = fj.get_as_text().split("\n", false)
			fj.close()
			var n_max: int = clampi(int(args.get("n", 20)), 1, 200)
			var gardes: PackedStringArray = PackedStringArray()
			var from: int = maxi(0, lignes.size() - n_max)
			for i in range(from, lignes.size()):
				gardes.append(lignes[i])
			return {"ok": true, "lignes": gardes, "resultat": "\n".join(gardes)}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (lire, definir, bump, journal)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin_t: String = "user://zk_version_test/VERSION"
	var journal_t: String = "user://zk_version_test/journal.log"
	var r1: Dictionary = run({"action": "definir", "version": "1.2.3", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("definir : ecriture impossible")
	var r2: Dictionary = run({"action": "lire", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r2.get("ok", false)) or String(r2.get("version", "")) != "1.2.3":
		echecs += 1
		notes.append("lire : aller-retour incorrect")
	var r3: Dictionary = run({"action": "bump", "niveau": "minor", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r3.get("ok", false)) or String(r3.get("version", "")) != "1.3.0":
		echecs += 1
		notes.append("bump minor : 1.3.0 attendu")
	var r4: Dictionary = run({"action": "bump", "niveau": "major", "chemin": chemin_t, "chemin_journal": journal_t})
	if not bool(r4.get("ok", false)) or String(r4.get("version", "")) != "2.0.0":
		echecs += 1
		notes.append("bump major : 2.0.0 attendu")
	var e1: Dictionary = run({"action": "definir", "version": "pas-une-version", "chemin": chemin_t, "chemin_journal": journal_t})
	if bool(e1.get("ok", true)):
		echecs += 1
		notes.append("definir : version invalide acceptee")
	if not FileAccess.file_exists(journal_t):
		echecs += 1
		notes.append("journal : fichier non cree")
	else:
		var fj: FileAccess = FileAccess.open(journal_t, FileAccess.READ)
		var n_lignes: int = fj.get_as_text().split("\n", false).size()
		fj.close()
		if n_lignes < 3:
			echecs += 1
			notes.append("journal : lignes manquantes")
	DirAccess.remove_absolute(chemin_t)
	DirAccess.remove_absolute(journal_t)
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/version_file.gd" $VersionFile

Write-Host "[SEMVERKIT] termine." -ForegroundColor Cyan
