# ============================================================================
#  build_mandelkraft_pinmemkit.ps1 - MONOLITHE EPINGLE MEMOIRE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL pinmem_add : declaration et retrait d entrees memoire
#  non evictables (contexte permanent, bilans), plafond 100. TOOL
#  pinmem_list : liste triee des epingles et verification qu une
#  liste d evictions proposees les respecte. Store partage
#  user://ia/pinmem.json, ecritures atomiques (tmp + rename),
#  horodatage injectable (cle "maintenant"). Cooperation prevue avec
#  evictkit. Commande /pinmem. ascii pur, typage strict, pas de
#  lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "pinmem_add":
#        var pm_a_path: String = "res://addons/mandelkrafter/ai/core/pinmem_add.gd"
#        if not ResourceLoader.exists(pm_a_path):
#            return "ERROR: module pinmemkit absent (executez build_mandelkraft_pinmemkit.ps1)."
#        var pm_a: RefCounted = load(pm_a_path).new()
#        var pm_a_res: Dictionary = pm_a.call("run", args)
#        if not bool(pm_a_res.get("ok", false)):
#            return "ERROR: " + String(pm_a_res.get("error", ""))
#        return "OK: " + String(pm_a_res.get("resultat", ""))
#    "pinmem_list": (meme pattern avec addons/mandelkrafter/ai/core/pinmem_list.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft-pinmemkit-v1-0"
# title: "build_mandelkraft_pinmemkit.ps1 (v1.4)"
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

Write-Host "[PINMEMKIT] installation du module epingle memoire v1.0..." -ForegroundColor Cyan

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

# 1. pinmem_add.gd : TOOL pinmem_add
# ---------------------------------------------------------------------------
$PinmemAdd = @'
class_name PinMemAdd
extends RefCounted
## pinmem_add : declaration d epingles memoire (module pinmemkit).
## v1.0 : entrees non evictables (contexte permanent, bilans),
## actions ajouter (avec motif, refus des doublons) et retirer,
## plafond 100. Store partage user://ia/pinmem.json, ecritures
## atomiques (tmp + rename), horodatage injectable (cle
## "maintenant"). ascii pur, typage strict, pas de lambda.

const PLAFOND_EPINGLES: int = 100
const STORE_DEFAUT: String = "user://ia/pinmem.json"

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
	var action: String = String(args.get("action", ""))
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var epingles: Dictionary = racine.get("epingles", {}) as Dictionary
	if action == "ajouter":
		var cle: String = String(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if epingles.has(cle):
			return {"ok": false, "error": "entree deja epinglee : " + cle}
		if epingles.size() >= PLAFOND_EPINGLES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_EPINGLES) + " epingles atteint"}
		epingles[cle] = {"motif": String(args.get("motif", "")), "horodatage": _maintenant(args)}
	elif action == "retirer":
		var cle_r: String = String(args.get("cle", ""))
		if not epingles.has(cle_r):
			return {"ok": false, "error": "entree non epinglee : " + cle_r}
		epingles.erase(cle_r)
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["epingles"] = epingles
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(epingles.size()) + " epingle(s)"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinmemkit", "version": "1.3", "classe": "PinMemAdd", "fichiers": ["addons/mandelkrafter/ai/core/pinmem_add.gd", "addons/mandelkrafter/ai/core/pinmem_list.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_pinmem.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "ajouter", "cle": "bilan_v6", "motif": "contexte permanent", "store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("ajouter : echec")
	var r2: Dictionary = run({"action": "ajouter", "cle": "bilan_v6", "store": chemin})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("doublon : refus attendu")
	var r3: Dictionary = run({"action": "retirer", "cle": "inconnue", "store": chemin})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("retrait d une entree non epinglee : refus attendu")
	var r4: Dictionary = run({"action": "retirer", "cle": "bilan_v6", "store": chemin})
	if not bool(r4.get("ok", false)):
		echecs += 1
		notes.append("retrait : echec")
	var r5: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r5.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r6: Dictionary = run({"action": "ajouter", "store": chemin})
	if bool(r6.get("ok", true)):
		echecs += 1
		notes.append("cle manquante acceptee")
	var r7: Dictionary = run({"action": "ajouter", "cle": "pref", "motif": "reglages utilisateur", "store": chemin, "maintenant": 2000})
	var store_r7: Dictionary = _lire_store(chemin).get("epingles", {}) as Dictionary
	var pref_r7: Dictionary = store_r7.get("pref", {}) as Dictionary
	if not bool(r7.get("ok", false)) or String(pref_r7.get("motif", "")) != "reglages utilisateur":
		echecs += 1
		notes.append("motif : enregistrement attendu")
	var gros: Dictionary = {"epingles": {}}
	var epingles_gros: Dictionary = gros["epingles"] as Dictionary
	for i in range(100):
		epingles_gros[str(i)] = {"motif": "remplissage", "horodatage": 1}
	if not _ecrire_atomique(chemin, gros):
		echecs += 1
		notes.append("store factice : ecriture impossible")
	else:
		var r8: Dictionary = run({"action": "ajouter", "cle": "en_trop", "store": chemin})
		if bool(r8.get("ok", true)):
			echecs += 1
			notes.append("plafond de 100 : refus attendu")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/pinmem_add.gd" $PinmemAdd

# 2. pinmem_list.gd : TOOL pinmem_list
# ---------------------------------------------------------------------------
$PinmemList = @'
class_name PinMemList
extends RefCounted
## pinmem_list : consultation des epingles memoire (module pinmemkit).
## v1.0 : liste triee des entrees epinglees et verification qu une
## liste d evictions proposees les respecte (epingle = protegee).
## Lecture seule. ascii pur, typage strict, pas de lambda.

const PLAFOND_LISTE: int = 100
const STORE_DEFAUT: String = "user://ia/pinmem.json"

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
	var epingles: Dictionary = _lire_store(chemin).get("epingles", {}) as Dictionary
	var cles: Array = []
	for cle in epingles.keys():
		cles.append(cle)
	cles.sort()
	var liste: Array = []
	var compteur: int = 0
	for cle in cles:
		if compteur >= PLAFOND_LISTE:
			break
		var e: Dictionary = epingles[cle] as Dictionary
		liste.append({"cle": cle, "motif": String(e.get("motif", ""))})
		compteur += 1
	var evictions: Array = args.get("evictions", []) as Array
	var protegees: Array = []
	var libres: Array = []
	for ev in evictions:
		var cle_ev: String = String(ev)
		if epingles.has(cle_ev):
			protegees.append(cle_ev)
		else:
			libres.append(cle_ev)
	var lignes: Array = []
	for l in liste:
		lignes.append(String(l.get("cle", "")) + " (" + String(l.get("motif", "")) + ")")
	if evictions.size() > 0:
		lignes.append("evictions protegees : " + str(protegees.size()) + ", libres : " + str(libres.size()))
	return {"ok": true, "epingles": liste, "total": epingles.size(), "protegees": protegees, "libres": libres, "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune epingle"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinmemkit", "version": "1.3", "classe": "PinMemList", "fichiers": ["addons/mandelkrafter/ai/core/pinmem_add.gd", "addons/mandelkrafter/ai/core/pinmem_list.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_pinmem_list.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store absent : total 0 attendu")
	var factice: Dictionary = {"epingles": {"bilan": {"motif": "permanent", "horodatage": 1}, "contexte": {"motif": "session", "horodatage": 2}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin, "evictions": ["bilan", "autre"]})
	var protegees: Array = r2.get("protegees", []) as Array
	var libres: Array = r2.get("libres", []) as Array
	if protegees != ["bilan"] or libres != ["autre"]:
		echecs += 1
		notes.append("evictions : bilan protege, autre libre attendus")
	var epingles: Array = r2.get("epingles", []) as Array
	if epingles.size() != 2 or String((epingles[0] as Dictionary).get("cle", "")) != "bilan":
		echecs += 1
		notes.append("liste triee : bilan attendu en premier")
	if String(r1.get("resultat", "")) != "aucune epingle":
		echecs += 1
		notes.append("store absent : rapport aucune epingle attendu")
	if String(r2.get("resultat", "")).find("bilan (permanent)") < 0:
		echecs += 1
		notes.append("rapport : motif entre parentheses attendu")
	var r2b: Dictionary = run({"store": chemin})
	if String(r2b.get("resultat", "")).find("evictions protegees") >= 0:
		echecs += 1
		notes.append("sans evictions : pas de ligne de bilan attendue")
	var gros: Dictionary = {"epingles": {}}
	var epingles_gros: Dictionary = gros["epingles"] as Dictionary
	for i in range(120):
		epingles_gros[str(i)] = {"motif": "remplissage", "horodatage": 1}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r3: Dictionary = run({"store": chemin})
	if (r3.get("epingles", []) as Array).size() != 100 or int(r3.get("total", -1)) != 120:
		echecs += 1
		notes.append("plafond de liste : 100 sur 120 attendu")
	var tri: Dictionary = {"epingles": {"bilan": {"motif": "permanent", "horodatage": 1}, "contexte": {"motif": "session", "horodatage": 2}, "azerty": {"motif": "test", "horodatage": 3}}}
	var ft: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	ft.store_string(JSON.stringify(tri))
	ft.close()
	var r4: Dictionary = run({"store": chemin})
	var liste_r4: Array = r4.get("epingles", []) as Array
	if String((liste_r4[0] as Dictionary).get("cle", "")) != "azerty":
		echecs += 1
		notes.append("tri alphabetique : azerty attendu en premier")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/pinmem_list.gd" $PinmemList

Write-Host "[PINMEMKIT] termine." -ForegroundColor Cyan
