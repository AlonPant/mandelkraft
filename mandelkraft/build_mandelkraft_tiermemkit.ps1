# ============================================================================
#  build_mandelkraft_tiermemkit.ps1 - MONOLITHE MEMOIRE TIERS v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL tiermem_status : comptabilite de la memoire a trois
#  niveaux (chaud, tiede, froid) et rapport par niveau. TOOL
#  tiermem_set : declaration, toucher, promotion, relegation, purge
#  par inactivite, vidage. Store partage user://ia/tiermem.json,
#  ecritures atomiques (tmp + rename), plafond 200 entrees,
#  horodatage injectable (cle "maintenant"). Commande /tiermem.
#  ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "tiermem_status":
#        var tm_s_path: String = "res://addons/mandelkrafter/ai/core/tiermem_status.gd"
#        if not ResourceLoader.exists(tm_s_path):
#            return "ERROR: module tiermemkit absent (executez build_mandelkraft_tiermemkit.ps1)."
#        var tm_s: RefCounted = load(tm_s_path).new()
#        var tm_s_res: Dictionary = tm_s.call("run", args)
#        if not bool(tm_s_res.get("ok", false)):
#            return "ERROR: " + String(tm_s_res.get("error", ""))
#        return "OK: " + String(tm_s_res.get("resultat", ""))
#    "tiermem_set": (meme pattern avec addons/mandelkrafter/ai/core/tiermem_set.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft-tiermemkit-v1-0"
# title: "build_mandelkraft_tiermemkit.ps1 (v1.4)"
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

Write-Host "[TIERMEMKIT] installation du module memoire a trois niveaux v1.0..." -ForegroundColor Cyan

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

# 1. tiermem_set.gd : TOOL tiermem_set
# ---------------------------------------------------------------------------
$TiermemSet = @'
class_name TierMemSet
extends RefCounted
## tiermem_set : ecriture de la memoire a trois niveaux (module tiermemkit).
## v1.0 : niveaux chaud, tiede, froid. Actions : declarer, toucher,
## promouvoir, releguer, purger (relegation automatique par inactivite),
## vider. Store partage user://ia/tiermem.json, ecritures atomiques
## (tmp + rename), plafond 200 entrees, horodatage injectable (cle
## "maintenant"). ascii pur, typage strict, pas de lambda.

const PLAFOND_ENTREES: int = 200
const PLAFOND_SEUIL: int = 31536000
const NIVEAUX: Array = ["chaud", "tiede", "froid"]
const STORE_DEFAUT: String = "user://ia/tiermem.json"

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

func _index_niveau(niveau: String) -> int:
	for i in range(NIVEAUX.size()):
		if String(NIVEAUX[i]) == niveau:
			return i
	return -1

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", ""))
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	if action == "declarer":
		var cle: String = String(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if not entrees.has(cle) and entrees.size() >= PLAFOND_ENTREES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_ENTREES) + " entrees atteint"}
		var niveau: String = String(args.get("niveau", "chaud"))
		if _index_niveau(niveau) < 0:
			return {"ok": false, "error": "niveau inconnu : " + niveau}
		entrees[cle] = {"niveau": niveau, "horodatage": _maintenant(args), "usages": 0}
	elif action == "toucher":
		var cle_t: String = String(args.get("cle", ""))
		if not entrees.has(cle_t):
			return {"ok": false, "error": "entree inconnue : " + cle_t}
		var e_t: Dictionary = entrees[cle_t] as Dictionary
		e_t["horodatage"] = _maintenant(args)
		e_t["usages"] = int(e_t.get("usages", 0)) + 1
	elif action == "promouvoir" or action == "releguer":
		var cle_p: String = String(args.get("cle", ""))
		if not entrees.has(cle_p):
			return {"ok": false, "error": "entree inconnue : " + cle_p}
		var e_p: Dictionary = entrees[cle_p] as Dictionary
		var idx: int = _index_niveau(String(e_p.get("niveau", "froid")))
		if action == "promouvoir":
			if idx <= 0:
				return {"ok": false, "error": "entree deja au niveau chaud"}
			idx -= 1
		else:
			if idx >= NIVEAUX.size() - 1:
				return {"ok": false, "error": "entree deja au niveau froid"}
			idx += 1
		e_p["niveau"] = String(NIVEAUX[idx])
	elif action == "purger":
		var seuil: int = clampi(int(args.get("seuil", 604800)), 1, PLAFOND_SEUIL)
		var t: int = _maintenant(args)
		var releguees: int = 0
		for cle_g in entrees.keys():
			var e_g: Dictionary = entrees[cle_g] as Dictionary
			var idx_g: int = _index_niveau(String(e_g.get("niveau", "froid")))
			if t - int(e_g.get("horodatage", 0)) > seuil and idx_g < NIVEAUX.size() - 1:
				e_g["niveau"] = String(NIVEAUX[idx_g + 1])
				releguees += 1
		racine["entrees"] = entrees
		racine["derniere_purge"] = t
		if not _ecrire_atomique(chemin, racine):
			return {"ok": false, "error": "ecriture impossible : " + chemin}
		return {"ok": true, "releguees": releguees, "resultat": str(releguees) + " entree(s) releguee(s) apres inactivite de " + str(seuil) + " s"}
	elif action == "vider":
		entrees = {}
	else:
		return {"ok": false, "error": "action inconnue : " + action}
	racine["entrees"] = entrees
	if not _ecrire_atomique(chemin, racine):
		return {"ok": false, "error": "ecriture impossible : " + chemin}
	return {"ok": true, "resultat": action + " : " + str(entrees.size()) + " entree(s) en store"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "tiermemkit", "version": "1.3", "classe": "TierMemSet", "fichiers": ["addons/mandelkrafter/ai/core/tiermem_set.gd", "addons/mandelkrafter/ai/core/tiermem_status.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_tiermem.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "cle": "a", "store": chemin, "maintenant": 1000})
	var r2: Dictionary = run({"action": "declarer", "cle": "b", "store": chemin, "maintenant": 1000})
	var r3: Dictionary = run({"action": "declarer", "cle": "c", "store": chemin, "maintenant": 1000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false)) and bool(r3.get("ok", false))):
		echecs += 1
		notes.append("declarer : echec")
	var r4: Dictionary = run({"action": "purger", "store": chemin, "seuil": 100, "maintenant": 5000})
	if int(r4.get("releguees", -1)) != 3:
		echecs += 1
		notes.append("purger : 3 relegations attendues, obtenu " + str(r4.get("releguees")))
	var r5: Dictionary = run({"action": "promouvoir", "cle": "a", "store": chemin})
	var r6: Dictionary = run({"action": "promouvoir", "cle": "a", "store": chemin})
	if not bool(r5.get("ok", false)) or bool(r6.get("ok", false)):
		echecs += 1
		notes.append("promotion : tiede vers chaud attendu puis refus")
	var r7: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r7.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r7b: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 1000})
	var r7c: Dictionary = run({"action": "toucher", "cle": "d", "store": chemin, "maintenant": 2000})
	var store_td: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var d_apres: Dictionary = store_td.get("d", {}) as Dictionary
	if not bool(r7c.get("ok", false)) or int(d_apres.get("usages", -1)) != 1:
		echecs += 1
		notes.append("toucher : usages 1 attendu")
	var r7d: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	var r7e: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	var r7g: Dictionary = run({"action": "releguer", "cle": "d", "store": chemin})
	if not bool(r7d.get("ok", false)) or not bool(r7e.get("ok", false)) or bool(r7g.get("ok", false)):
		echecs += 1
		notes.append("relegation : deux reussites puis refus attendus")
	var r7f: Dictionary = run({"action": "declarer", "cle": "e", "niveau": "glacial", "store": chemin})
	if bool(r7f.get("ok", true)):
		echecs += 1
		notes.append("niveau inconnu accepte")
	var r8: Dictionary = run({"action": "vider", "store": chemin})
	var apres: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if not bool(r8.get("ok", false)) or apres.size() != 0:
		echecs += 1
		notes.append("vider : store non vide")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/tiermem_set.gd" $TiermemSet

# 2. tiermem_status.gd : TOOL tiermem_status
# ---------------------------------------------------------------------------
$TiermemStatus = @'
class_name TierMemStatus
extends RefCounted
## tiermem_status : comptabilite de la memoire a trois niveaux
## (module tiermemkit). v1.0 : compteurs et listes par niveau
## (chaud, tiede, froid), rapport texte. Lecture seule : aucune
## ecriture fichier. ascii pur, typage strict, pas de lambda.

const NIVEAUX: Array = ["chaud", "tiede", "froid"]
const PLAFOND_LISTE: int = 50
const STORE_DEFAUT: String = "user://ia/tiermem.json"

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
	var entrees: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var comptes: Dictionary = {"chaud": 0, "tiede": 0, "froid": 0}
	var listes: Dictionary = {"chaud": [], "tiede": [], "froid": []}
	for cle in entrees.keys():
		var e: Dictionary = entrees[cle] as Dictionary
		var niveau: String = String(e.get("niveau", "froid"))
		if comptes.has(niveau):
			comptes[niveau] = int(comptes[niveau]) + 1
			var liste: Array = listes[niveau] as Array
			if liste.size() < PLAFOND_LISTE:
				liste.append(cle)
	var lignes: Array = []
	for niveau in NIVEAUX:
		lignes.append(String(niveau) + " : " + str(int(comptes[String(niveau)])) + " entree(s)")
	return {"ok": true, "comptes": comptes, "listes": listes, "total": entrees.size(), "resultat": "\n".join(lignes)}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "tiermemkit", "version": "1.3", "classe": "TierMemStatus", "fichiers": ["addons/mandelkrafter/ai/core/tiermem_set.gd", "addons/mandelkrafter/ai/core/tiermem_status.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_tiermem_status.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store absent : total 0 attendu")
	var factice: Dictionary = {"entrees": {"a": {"niveau": "chaud", "horodatage": 1, "usages": 0}, "b": {"niveau": "froid", "horodatage": 2, "usages": 0}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin})
	var comptes: Dictionary = r2.get("comptes", {}) as Dictionary
	if int(comptes.get("chaud", -1)) != 1 or int(comptes.get("froid", -1)) != 1 or int(comptes.get("tiede", -1)) != 0:
		echecs += 1
		notes.append("comptes attendus chaud=1, tiede=0, froid=1")
	var fc: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fc.store_string("pas du json")
	fc.close()
	var r3: Dictionary = run({"store": chemin})
	if not bool(r3.get("ok", false)) or int(r3.get("total", -1)) != 0:
		echecs += 1
		notes.append("store corrompu : traite comme vide attendu")
	var fd: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fd.store_string(JSON.stringify({"entrees": {"a": {"niveau": "chaud", "horodatage": 1, "usages": 0}, "z": {"niveau": "archaique", "horodatage": 2, "usages": 0}}}))
	fd.close()
	var r4: Dictionary = run({"store": chemin})
	var comptes_r4: Dictionary = r4.get("comptes", {}) as Dictionary
	if int(comptes_r4.get("chaud", -1)) != 1 or int(r4.get("total", -1)) != 2:
		echecs += 1
		notes.append("niveau inconnu : ignore des comptes mais compte au total")
	var listes_r4: Dictionary = r4.get("listes", {}) as Dictionary
	var liste_chaud: Array = listes_r4.get("chaud", []) as Array
	if liste_chaud.size() != 1 or String(liste_chaud[0]) != "a":
		echecs += 1
		notes.append("liste chaud : a attendu")
	if not (listes_r4.get("tiede", []) as Array).is_empty():
		echecs += 1
		notes.append("liste tiede : vide attendu")
	var gros: Dictionary = {"entrees": {}}
	var entrees_gros: Dictionary = gros["entrees"] as Dictionary
	for i in range(60):
		entrees_gros[str(i)] = {"niveau": "chaud", "horodatage": 1, "usages": 0}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r5: Dictionary = run({"store": chemin})
	var listes_r5: Dictionary = r5.get("listes", {}) as Dictionary
	if int(r5.get("total", -1)) != 60 or (listes_r5.get("chaud", []) as Array).size() != 50:
		echecs += 1
		notes.append("plafond de liste : 50 cles listees sur 60 attendu")
	var r6: Dictionary = run({"store": chemin})
	var lignes_r6: Array = String(r6.get("resultat", "")).split("\n")
	if lignes_r6.size() != 3:
		echecs += 1
		notes.append("rapport : 3 lignes attendues")
	DirAccess.remove_absolute(chemin)
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/tiermem_status.gd" $TiermemStatus

Write-Host "[TIERMEMKIT] termine." -ForegroundColor Cyan
