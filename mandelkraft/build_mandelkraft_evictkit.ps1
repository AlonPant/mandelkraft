# ============================================================================
#  build_mandelkraft_evictkit.ps1 - MONOLITHE EVICTION v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL evict_policy : declaration de politiques d eviction
#  (lru, lfu, taille, priorite) par store, plafond par store. TOOL
#  evict_run : application ou simulation d une eviction sur un jeu
#  d entrees fourni, journal horodate des evictions (plafond 100).
#  Store user://ia/evict.json, ecritures atomiques (tmp + rename).
#  Complement de lrukit (politiques multiples). Commande /evict.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "evict_policy":
#        var ev_p_path: String = "res://addons/mandelkrafter/ai/core/evict_policy.gd"
#        if not ResourceLoader.exists(ev_p_path):
#            return "ERROR: module evictkit absent (executez build_mandelkraft_evictkit.ps1)."
#        var ev_p: RefCounted = load(ev_p_path).new()
#        var ev_p_res: Dictionary = ev_p.call("run", args)
#        if not bool(ev_p_res.get("ok", false)):
#            return "ERROR: " + String(ev_p_res.get("error", ""))
#        return "OK: " + String(ev_p_res.get("resultat", ""))
#    "evict_run": (meme pattern avec addons/mandelkrafter/ai/core/evict_run.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft-evictkit-v1-0"
# title: "build_mandelkraft_evictkit.ps1 (v1.4)"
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

Write-Host "[EVICTKIT] installation du module politiques d eviction v1.0..." -ForegroundColor Cyan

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

# 1. evict_policy.gd : TOOL evict_policy
# ---------------------------------------------------------------------------
$EvictPolicy = @'
class_name EvictPolicy
extends RefCounted
## evict_policy : declaration des politiques d eviction (module
## evictkit). v1.0 : par store logique, une politique parmi lru, lfu,
## taille, priorite, avec un plafond d entrees (1..10000). Store
## user://ia/evict.json, ecritures atomiques (tmp + rename). ascii
## pur, typage strict, pas de lambda.

const POLITIQUES: Array = ["lru", "lfu", "taille", "priorite"]
const PLAFOND_JOURNAL: int = 100
const STORE_DEFAUT: String = "user://ia/evict.json"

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
	var action: String = String(args.get("action", ""))
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var politiques: Dictionary = racine.get("politiques", {}) as Dictionary
	if action == "declarer":
		var nom: String = String(args.get("nom", ""))
		if nom == "":
			return {"ok": false, "error": "nom de store manquant"}
		var politique: String = String(args.get("politique", "lru"))
		if not POLITIQUES.has(politique):
			return {"ok": false, "error": "politique inconnue : " + politique + " (lru, lfu, taille, priorite)"}
		var plafond: int = clampi(int(args.get("plafond", 100)), 1, 10000)
		politiques[nom] = {"politique": politique, "plafond": plafond}
	elif action == "retirer":
		var nom_r: String = String(args.get("nom", ""))
		if not politiques.has(nom_r):
			return {"ok": false, "error": "store inconnu : " + nom_r}
		politiques.erase(nom_r)
	elif action == "lister":
		var lignes: Array = []
		for nom_l in politiques.keys():
			var p: Dictionary = politiques[nom_l] as Dictionary
			lignes.append(nom_l + " : " + String(p.get("politique", "?")) + ", plafond " + str(int(p.get("plafond", 0))))
		var journal: Array = racine.get("journal", []) as Array
		return {"ok": true, "politiques": politiques, "journal_taille": journal.size(), "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune politique declaree"}
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["politiques"] = politiques
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(politiques.size()) + " politique(s) declaree(s)"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "evictkit", "version": "1.3", "classe": "EvictPolicy", "fichiers": ["addons/mandelkrafter/ai/core/evict_policy.gd", "addons/mandelkrafter/ai/core/evict_run.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_evict_policy.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "nom": "cache_ui", "politique": "lru", "plafond": 50, "store": chemin})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declarer : echec")
	var r2: Dictionary = run({"action": "declarer", "nom": "cache_ui", "politique": "lfu", "plafond": 80, "store": chemin})
	var r3: Dictionary = run({"action": "lister", "store": chemin})
	var politiques: Dictionary = r3.get("politiques", {}) as Dictionary
	if politiques.size() != 1 or int((politiques.get("cache_ui", {}) as Dictionary).get("plafond", -1)) != 80:
		echecs += 1
		notes.append("redeclaration : remplacement attendu (plafond 80)")
	var r4: Dictionary = run({"action": "declarer", "nom": "x", "politique": "inconnue", "store": chemin})
	if bool(r4.get("ok", true)):
		echecs += 1
		notes.append("politique inconnue acceptee")
	var r5: Dictionary = run({"action": "retirer", "nom": "cache_ui", "store": chemin})
	if not bool(r5.get("ok", false)):
		echecs += 1
		notes.append("retirer : echec")
	var r6: Dictionary = run({"action": "declarer", "politique": "lru", "store": chemin})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("nom manquant accepte")
	var r7: Dictionary = run({"action": "declarer", "nom": "gros", "politique": "lfu", "plafond": 99999, "store": chemin})
	var r8: Dictionary = run({"action": "lister", "store": chemin})
	var pol_r8: Dictionary = r8.get("politiques", {}) as Dictionary
	if not bool(r7.get("ok", false)) or int((pol_r8.get("gros", {}) as Dictionary).get("plafond", -1)) != 10000:
		echecs += 1
		notes.append("plafond : clamp a 10000 attendu")
	var r9: Dictionary = run({"action": "retirer", "nom": "inconnu", "store": chemin})
	if bool(r9.get("ok", true)):
		echecs += 1
		notes.append("retirer : store inconnu accepte")
	var r10: Dictionary = run({"action": "lister", "store": chemin + ".vide"})
	if String(r10.get("resultat", "")) != "aucune politique declaree":
		echecs += 1
		notes.append("lister : store vide mal gere")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/evict_policy.gd" $EvictPolicy

# 2. evict_run.gd : TOOL evict_run
# ---------------------------------------------------------------------------
$EvictRun = @'
class_name EvictRun
extends RefCounted
## evict_run : application ou simulation d une eviction (module
## evictkit). v1.0 : trie les entrees fournies selon la politique du
## store (lru : plus ancien acces d abord ; lfu : moins d usages
## d abord ; taille : plus gros d abord ; priorite : priorite la plus
## basse d abord) et evince au-dela du plafond. Simulation par defaut
## ; en application reelle, journal horodate (plafond 100) dans
## user://ia/evict.json, ecriture atomique. ascii pur, typage strict,
## pas de lambda.

const PLAFOND_JOURNAL: int = 100
const PLAFOND_DEFAUT: int = 100
const STORE_DEFAUT: String = "user://ia/evict.json"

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

## comparateurs nommes par politique (pas de lambda).
func _cmp_lru(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("dernier_acces", 0)) < int(b.get("dernier_acces", 0))

func _cmp_lfu(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("usages", 0)) < int(b.get("usages", 0))

func _cmp_taille(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("taille", 0)) > int(b.get("taille", 0))

func _cmp_priorite(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("priorite", 0)) < int(b.get("priorite", 0))

func run(args: Dictionary) -> Dictionary:
	var nom: String = String(args.get("store", "defaut"))
	var entrees: Array = args.get("entrees", []) as Array
	if entrees.is_empty():
		return {"ok": false, "error": "aucune entree fournie"}
	var simulation: bool = bool(args.get("simulation", true))
	var politique: String = "lru"
	var plafond: int = PLAFOND_DEFAUT
	var chemin: String = String(args.get("store_path", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var politiques: Dictionary = racine.get("politiques", {}) as Dictionary
	if politiques.has(nom):
		var p: Dictionary = politiques[nom] as Dictionary
		politique = String(p.get("politique", "lru"))
		plafond = clampi(int(p.get("plafond", PLAFOND_DEFAUT)), 1, 10000)
	var copie: Array = []
	for e in entrees:
		copie.append(e as Dictionary)
	if politique == "lfu":
		copie.sort_custom(_cmp_lfu)
	elif politique == "taille":
		copie.sort_custom(_cmp_taille)
	elif politique == "priorite":
		copie.sort_custom(_cmp_priorite)
	else:
		copie.sort_custom(_cmp_lru)
	var evincees: Array = []
	while copie.size() > plafond:
		var evincee: Dictionary = copie.pop_front() as Dictionary
		evincees.append(String(evincee.get("cle", "")))
	if not simulation:
		var journal: Array = racine.get("journal", []) as Array
		journal.append({"horodatage": _maintenant(args), "store": nom, "politique": politique, "evincees": evincees})
		while journal.size() > PLAFOND_JOURNAL:
			journal.pop_front()
		racine["journal"] = journal
		if not _ecrire_atomique(chemin, racine):
			return {"ok": false, "error": "ecriture impossible : " + chemin}
	var mode: String = "simulation" if simulation else "application"
	return {"ok": true, "politique": politique, "plafond": plafond, "evincees": evincees, "conserves": copie.size(), "resultat": mode + " : " + str(evincees.size()) + " entree(s) a evincer sur " + str(entrees.size())}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "evictkit", "version": "1.3", "classe": "EvictRun", "fichiers": ["addons/mandelkrafter/ai/core/evict_policy.gd", "addons/mandelkrafter/ai/core/evict_run.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_evict_run.json"
	DirAccess.remove_absolute(chemin)
	var entrees: Array = [
		{"cle": "a", "dernier_acces": 10, "usages": 5, "taille": 100, "priorite": 3},
		{"cle": "b", "dernier_acces": 30, "usages": 1, "taille": 900, "priorite": 1},
		{"cle": "c", "dernier_acces": 20, "usages": 9, "taille": 500, "priorite": 2}
	]
	var r1: Dictionary = run({"store": "t", "entrees": entrees, "simulation": true, "store_path": chemin})
	if String(r1.get("politique", "")) != "lru" or (r1.get("evincees", []) as Array) != ["a"]:
		echecs += 1
		notes.append("lru sans politique declaree : a attendu (acces le plus ancien)")
	var politique_factice: Dictionary = {"politiques": {"t": {"politique": "taille", "plafond": 1}}}
	if not _ecrire_atomique(chemin, politique_factice):
		echecs += 1
		notes.append("store factice : ecriture impossible")
	else:
		var r2c: Dictionary = run({"store": "t", "entrees": entrees, "simulation": true, "store_path": chemin})
		if (r2c.get("evincees", []) as Array) != ["b", "c"]:
			echecs += 1
			notes.append("taille : b puis c attendus (les plus gros d abord)")
	var r3: Dictionary = run({"store": "t", "entrees": entrees, "simulation": false, "store_path": chemin, "maintenant": 5000})
	if bool(r3.get("ok", false)):
		var racine: Dictionary = _lire_store(chemin)
		var journal: Array = racine.get("journal", []) as Array
		if journal.size() != 1:
			echecs += 1
			notes.append("journal : 1 entree attendue apres application")
	var r4: Dictionary = run({"store": "aucun", "entrees": [], "store_path": chemin})
	if bool(r4.get("ok", true)):
		echecs += 1
		notes.append("entrees vides : refus attendu")
	var pol_lfu: Dictionary = {"politiques": {"t": {"politique": "lfu", "plafond": 1}}}
	if not _ecrire_atomique(chemin, pol_lfu):
		echecs += 1
		notes.append("store factice lfu : ecriture impossible")
	else:
		var r5: Dictionary = run({"store": "t", "entrees": entrees, "simulation": true, "store_path": chemin})
		if (r5.get("evincees", []) as Array) != ["b"]:
			echecs += 1
			notes.append("lfu : b attendu (moins d usages)")
	var pol_pr: Dictionary = {"politiques": {"t": {"politique": "priorite", "plafond": 1}}}
	if not _ecrire_atomique(chemin, pol_pr):
		echecs += 1
		notes.append("store factice priorite : ecriture impossible")
	else:
		var r6: Dictionary = run({"store": "t", "entrees": entrees, "simulation": true, "store_path": chemin})
		if (r6.get("evincees", []) as Array) != ["b"]:
			echecs += 1
			notes.append("priorite : b attendu (priorite la plus basse)")
	var r7: Dictionary = run({"store": "defaut", "entrees": entrees, "simulation": true, "store_path": chemin + ".vide"})
	if int(r7.get("plafond", -1)) != 100 or (r7.get("evincees", []) as Array).size() != 0 or int(r7.get("conserves", -1)) != 3:
		echecs += 1
		notes.append("sans politique : plafond 100, rien evince")
	var racine_sim: Dictionary = _lire_store(chemin + ".vide")
	if racine_sim.has("journal"):
		echecs += 1
		notes.append("simulation : aucune ecriture de journal attendue")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/evict_run.gd" $EvictRun

Write-Host "[EVICTKIT] termine." -ForegroundColor Cyan
