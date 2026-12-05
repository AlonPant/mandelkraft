# ============================================================================
#  build_mandelkraft_memauditkit.ps1 - MONOLITHE AUDIT MEMOIRE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL memaudit_run : audit memoire horodate (inventaire des
#  stores fournis : entrees, octets, taux d occupation, orphelins),
#  historique plafonne a 20 audits. TOOL memaudit_diff : comparaison
#  de deux audits (deltas par store, orphelins apparus ou disparus).
#  Store user://ia/memaudit.json, ecritures atomiques (tmp + rename),
#  horodatage injectable (cle "maintenant"). Complement de
#  memreportkit. Commande /memaudit. ascii pur, typage strict, pas de
#  lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "memaudit_run":
#        var ma_r_path: String = "res://addons/mandelkrafter/ai/core/memaudit_run.gd"
#        if not ResourceLoader.exists(ma_r_path):
#            return "ERROR: module memauditkit absent (executez build_mandelkraft_memauditkit.ps1)."
#        var ma_r: RefCounted = load(ma_r_path).new()
#        var ma_r_res: Dictionary = ma_r.call("run", args)
#        if not bool(ma_r_res.get("ok", false)):
#            return "ERROR: " + String(ma_r_res.get("error", ""))
#        return "OK: " + String(ma_r_res.get("resultat", ""))
#    "memaudit_diff": (meme pattern avec addons/mandelkrafter/ai/core/memaudit_diff.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft-memauditkit-v1-0"
# title: "build_mandelkraft_memauditkit.ps1 (v1.4)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[MEMAUDITKIT] installation du module audit memoire v1.0..." -ForegroundColor Cyan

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

# 1. memaudit_run.gd : TOOL memaudit_run
# ---------------------------------------------------------------------------
$MemauditRun = @'
class_name MemAuditRun
extends RefCounted
## memaudit_run : audit memoire horodate (module memauditkit).
## v1.0 : inventaire des stores fournis (entrees, octets, taux
## d occupation, orphelins declares), rapport texte, historique
## plafonne a 20 audits dans user://ia/memaudit.json, ecriture
## atomique (tmp + rename), horodatage injectable (cle "maintenant").
## ascii pur, typage strict, pas de lambda.

const PLAFOND_AUDITS: int = 20
const STORE_DEFAUT: String = "user://ia/memaudit.json"

func _maintenant(args: Dictionary) -> int:
	return int(args.get("maintenant", int(Time.get_unix_time_from_system())))

func _lire_store(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {}
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		return donnees
	return {}

func _ecrire_atomique(chemin: String, donnees: Dictionary) -> bool:
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(donnees))
	f.close()
	if DirAccess.rename_absolute(tmp, chemin) != OK:
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var stores: Dictionary = args.get("stores", {}) as Dictionary
	if stores.is_empty():
		return {"ok": false, "error": "aucun store fourni"}
	var orphelins: Array = args.get("orphelins", []) as Array
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var t: int = _maintenant(args)
	var inventaire: Dictionary = {}
	var lignes: Array = []
	for nom in stores.keys():
		var s: Dictionary = stores[nom] as Dictionary
		var entrees: int = int(s.get("entrees", 0))
		var octets: int = int(s.get("octets", 0))
		var plafond: int = int(s.get("plafond", 0))
		var taux: float = -1.0
		if plafond > 0:
			taux = float(octets) / float(plafond)
		inventaire[nom] = {"entrees": entrees, "octets": octets, "plafond": plafond, "taux": taux, "orphelins": orphelins.size()}
		var taux_txt: String = "n/a" if taux < 0.0 else str(snappedf(taux, 0.01))
		lignes.append(nom + " : " + str(entrees) + " entree(s), " + str(octets) + " o, occupation " + taux_txt)
	var racine: Dictionary = _lire_store(chemin)
	var audits: Array = racine.get("audits", []) as Array
	audits.append({"horodatage": t, "stores": inventaire, "orphelins": orphelins})
	while audits.size() > PLAFOND_AUDITS:
		audits.pop_front()
	racine["audits"] = audits
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	lignes.append("orphelins declares : " + str(orphelins.size()))
	return {"ok": true, "inventaire": inventaire, "audits": audits.size(), "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memauditkit", "version": "1.3", "classe": "MemAuditRun", "fichiers": ["addons/mandelkrafter/ai/core/memaudit_run.gd", "addons/mandelkrafter/ai/core/memaudit_diff.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_memaudit.json"
	DirAccess.remove_absolute(chemin)
	var stores: Dictionary = {"cache": {"entrees": 10, "octets": 500, "plafond": 1000}, "index": {"entrees": 3, "octets": 100, "plafond": 0}}
	var r1: Dictionary = run({"stores": stores, "orphelins": ["x"], "store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)) or int(r1.get("audits", -1)) != 1:
		echecs += 1
		notes.append("premier audit : 1 attendu")
	var r2: Dictionary = run({"stores": stores, "store": chemin, "maintenant": 2000})
	if int(r2.get("audits", -1)) != 2:
		echecs += 1
		notes.append("second audit : 2 attendus")
	var inventaire: Dictionary = r2.get("inventaire", {}) as Dictionary
	var cache: Dictionary = inventaire.get("cache", {}) as Dictionary
	if absf(float(cache.get("taux", -2.0)) - 0.5) > 0.001:
		echecs += 1
		notes.append("taux d occupation : 0.5 attendu")
	var index: Dictionary = inventaire.get("index", {}) as Dictionary
	if float(index.get("taux", 0.0)) != -1.0:
		echecs += 1
		notes.append("plafond 0 : taux n/a (-1) attendu")
	var r3: Dictionary = run({"stores": {}, "store": chemin})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("stores vides : refus attendu")
	var r1_inv: Dictionary = r1.get("inventaire", {}) as Dictionary
	var cache_r1: Dictionary = r1_inv.get("cache", {}) as Dictionary
	if int(cache_r1.get("orphelins", -1)) != 1:
		echecs += 1
		notes.append("orphelins : 1 attendu au premier audit")
	var r2_inv: Dictionary = r2.get("inventaire", {}) as Dictionary
	var cache_r2: Dictionary = r2_inv.get("cache", {}) as Dictionary
	if int(cache_r2.get("orphelins", -1)) != 0:
		echecs += 1
		notes.append("orphelins : 0 attendu au second audit")
	var gros: Dictionary = {"audits": []}
	var audits_gros: Array = gros["audits"] as Array
	for i in range(25):
		audits_gros.append({"horodatage": i, "stores": {}, "orphelins": []})
	if not _ecrire_atomique(chemin, gros):
		echecs += 1
		notes.append("store factice : ecriture impossible")
	else:
		var r4: Dictionary = run({"stores": stores, "store": chemin, "maintenant": 9000})
		if int(r4.get("audits", -1)) != 20:
			echecs += 1
			notes.append("plafond : 20 audits conserves attendu")
		var racine_r4: Dictionary = _lire_store(chemin)
		var audits_r4: Array = racine_r4.get("audits", []) as Array
		if int((audits_r4[0] as Dictionary).get("horodatage", -1)) != 5:
			echecs += 1
			notes.append("plafond : les plus anciens purges d abord (horodatage 5 en tete)")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/memaudit_run.gd" $MemauditRun

# 2. memaudit_diff.gd : TOOL memaudit_diff
# ---------------------------------------------------------------------------
$MemauditDiff = @'
class_name MemAuditDiff
extends RefCounted
## memaudit_diff : comparaison de deux audits (module memauditkit).
## v1.0 : deltas par store (entrees, octets) et orphelins apparus ou
## disparus entre deux audits de user://ia/memaudit.json (par defaut
## les deux plus recents, ou indices passes en argument). Lecture
## seule. ascii pur, typage strict, pas de lambda.

const STORE_DEFAUT: String = "user://ia/memaudit.json"

func _lire_store(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return {}
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		return donnees
	return {}

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var audits: Array = _lire_store(chemin).get("audits", []) as Array
	if audits.size() < 2:
		return {"ok": false, "error": "il faut au moins deux audits pour comparer"}
	var indice_a: int = clampi(int(args.get("indice_a", audits.size() - 2)), 0, audits.size() - 1)
	var indice_b: int = clampi(int(args.get("indice_b", audits.size() - 1)), 0, audits.size() - 1)
	if indice_a == indice_b:
		return {"ok": false, "error": "les deux indices designent le meme audit"}
	var audit_a: Dictionary = audits[indice_a] as Dictionary
	var audit_b: Dictionary = audits[indice_b] as Dictionary
	var stores_a: Dictionary = audit_a.get("stores", {}) as Dictionary
	var stores_b: Dictionary = audit_b.get("stores", {}) as Dictionary
	var deltas: Dictionary = {}
	var lignes: Array = []
	for nom in stores_b.keys():
		var sb: Dictionary = stores_b[nom] as Dictionary
		var sa: Dictionary = stores_a.get(nom, {}) as Dictionary
		var d_entrees: int = int(sb.get("entrees", 0)) - int(sa.get("entrees", 0))
		var d_octets: int = int(sb.get("octets", 0)) - int(sa.get("octets", 0))
		deltas[nom] = {"entrees": d_entrees, "octets": d_octets}
		lignes.append(nom + " : " + ("+" if d_entrees >= 0 else "") + str(d_entrees) + " entree(s), " + ("+" if d_octets >= 0 else "") + str(d_octets) + " o")
	for nom_a in stores_a.keys():
		if not stores_b.has(nom_a):
			lignes.append(nom_a + " : store disparu")
	var orph_a: Array = audit_a.get("orphelins", []) as Array
	var orph_b: Array = audit_b.get("orphelins", []) as Array
	var apparus: Array = []
	var disparus: Array = []
	for o in orph_b:
		if not orph_a.has(o):
			apparus.append(o)
	for o in orph_a:
		if not orph_b.has(o):
			disparus.append(o)
	return {"ok": true, "deltas": deltas, "orphelins_apparus": apparus, "orphelins_disparus": disparus, "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memauditkit", "version": "1.3", "classe": "MemAuditDiff", "fichiers": ["addons/mandelkrafter/ai/core/memaudit_run.gd", "addons/mandelkrafter/ai/core/memaudit_diff.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_memaudit_diff.json"
	DirAccess.remove_absolute(chemin)
	var racine: Dictionary = {"audits": [
		{"horodatage": 1000, "stores": {"cache": {"entrees": 10, "octets": 500, "plafond": 1000, "taux": 0.5, "orphelins": 0}}, "orphelins": ["x"]},
		{"horodatage": 2000, "stores": {"cache": {"entrees": 8, "octets": 400, "plafond": 1000, "taux": 0.4, "orphelins": 0}}, "orphelins": ["x", "y"]}
	]}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(racine))
	f.close()
	var r1: Dictionary = run({"store": chemin})
	var deltas: Dictionary = r1.get("deltas", {}) as Dictionary
	var cache: Dictionary = deltas.get("cache", {}) as Dictionary
	if int(cache.get("entrees", 0)) != -2 or int(cache.get("octets", 0)) != -100:
		echecs += 1
		notes.append("deltas attendus : -2 entrees, -100 o")
	var apparus: Array = r1.get("orphelins_apparus", []) as Array
	if apparus != ["y"]:
		echecs += 1
		notes.append("orphelin y attendu parmi les apparus")
	var r2: Dictionary = run({"store": chemin, "indice_a": 0, "indice_b": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("indices identiques : refus attendu")
	var r3: Dictionary = run({"store": chemin + ".vide"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("store absent : refus attendu")
	var racine_2: Dictionary = {"audits": [
		{"horodatage": 1000, "stores": {"cache": {"entrees": 10, "octets": 500}, "vieux": {"entrees": 4, "octets": 40}}, "orphelins": ["x", "w"]},
		{"horodatage": 2000, "stores": {"cache": {"entrees": 12, "octets": 600}}, "orphelins": ["x"]}
	]}
	var f2: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f2.store_string(JSON.stringify(racine_2))
	f2.close()
	var r4: Dictionary = run({"store": chemin})
	var deltas_r4: Dictionary = r4.get("deltas", {}) as Dictionary
	if deltas_r4.has("vieux") or int((deltas_r4.get("cache", {}) as Dictionary).get("entrees", 0)) != 2:
		echecs += 1
		notes.append("store disparu : vieux hors deltas, cache +2 attendus")
	if String(r4.get("resultat", "")).find("vieux : store disparu") < 0:
		echecs += 1
		notes.append("store disparu : ligne de rapport attendue")
	var disparus_r4: Array = r4.get("orphelins_disparus", []) as Array
	if disparus_r4 != ["w"]:
		echecs += 1
		notes.append("orphelin w attendu parmi les disparus")
	var r5: Dictionary = run({"store": chemin, "indice_a": 0, "indice_b": 1})
	var deltas_r5: Dictionary = r5.get("deltas", {}) as Dictionary
	if int((deltas_r5.get("cache", {}) as Dictionary).get("entrees", 0)) != 2:
		echecs += 1
		notes.append("indices explicites : meme delta attendu")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/memaudit_diff.gd" $MemauditDiff

Write-Host "[MEMAUDITKIT] termine." -ForegroundColor Cyan
