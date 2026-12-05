# ============================================================================
#  build_mandelkraft_freshrankkit.ps1 - MONOLITHE FRAICHEUR MEMOIRE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.0 : TOOL freshrank_scan : score de fraicheur des souvenirs
#  (demi-vie parametrable), classement decroissant, purge des entrees
#  perimees sur demande. TOOL freshrank_set : declaration, retrait,
#  reglage de la demi-vie, purge. Store partage
#  user://ia/freshrank.json, ecritures atomiques (tmp + rename),
#  plafond 300 entrees, horodatage injectable (cle "maintenant").
#  Commande /freshrank. ascii pur, typage strict, pas de lambda.
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#    "freshrank_scan":
#        var fr_s_path: String = "res://addons/mandelkrafter/ai/core/freshrank_scan.gd"
#        if not ResourceLoader.exists(fr_s_path):
#            return "ERROR: module freshrankkit absent (executez build_mandelkraft_freshrankkit.ps1)."
#        var fr_s: RefCounted = load(fr_s_path).new()
#        var fr_s_res: Dictionary = fr_s.call("run", args)
#        if not bool(fr_s_res.get("ok", false)):
#            return "ERROR: " + String(fr_s_res.get("error", ""))
#        return "OK: " + String(fr_s_res.get("resultat", ""))
#    "freshrank_set": (meme pattern avec addons/mandelkrafter/ai/core/freshrank_set.gd)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft-freshrankkit-v1-0"
# title: "build_mandelkraft_freshrankkit.ps1 (v1.4)"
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

Write-Host "[FRESHRANKKIT] installation du module fraicheur des souvenirs v1.0..." -ForegroundColor Cyan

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

# 1. freshrank_set.gd : TOOL freshrank_set
# ---------------------------------------------------------------------------
$FreshrankSet = @'
class_name FreshRankSet
extends RefCounted
## freshrank_set : ecriture des souvenirs dates (module freshrankkit).
## v1.0 : actions declarer, retirer, regler (demi-vie en secondes),
## purger (retire les entrees dont l age depasse 7 demi-vies, soit un
## score inferieur a environ 0.008). Store partage
## user://ia/freshrank.json, ecritures atomiques (tmp + rename),
## plafond 300 entrees, horodatage injectable (cle "maintenant").
## ascii pur, typage strict, pas de lambda.

const PLAFOND_ENTREES: int = 300
const DEMI_VIE_DEFAUT: int = 1209600
const PLAFOND_DEMI_VIE: int = 31536000
const FACTEUR_PERIME: int = 7
const STORE_DEFAUT: String = "user://ia/freshrank.json"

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
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	if action == "declarer":
		var cle: String = String(args.get("cle", ""))
		if cle == "":
			return {"ok": false, "error": "cle manquante"}
		if not entrees.has(cle) and entrees.size() >= PLAFOND_ENTREES:
			return {"ok": false, "error": "plafond de " + str(PLAFOND_ENTREES) + " entrees atteint"}
		entrees[cle] = {"horodatage": _maintenant(args)}
	elif action == "retirer":
		var cle_r: String = String(args.get("cle", ""))
		if not entrees.has(cle_r):
			return {"ok": false, "error": "entree inconnue : " + cle_r}
		entrees.erase(cle_r)
	elif action == "regler":
		var demi_vie: int = clampi(int(args.get("demi_vie", DEMI_VIE_DEFAUT)), 60, PLAFOND_DEMI_VIE)
		racine["demi_vie"] = demi_vie
	elif action == "purger":
		var demi_vie_p: int = int(racine.get("demi_vie", DEMI_VIE_DEFAUT))
		var t: int = _maintenant(args)
		var retirees: int = 0
		for cle_g in entrees.keys():
			var e_g: Dictionary = entrees[cle_g] as Dictionary
			if t - int(e_g.get("horodatage", 0)) > FACTEUR_PERIME * demi_vie_p:
				entrees.erase(cle_g)
				retirees += 1
		racine["entrees"] = entrees
		racine["derniere_purge"] = t
		if not _ecrire_atomique(chemin, racine):
			return {"ok": false, "error": "ecriture impossible : " + chemin}
		return {"ok": true, "retirees": retirees, "resultat": str(retirees) + " entree(s) perimee(s) retiree(s)"}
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
	return {"kit": "freshrankkit", "version": "1.3", "classe": "FreshRankSet", "fichiers": ["addons/mandelkrafter/ai/core/freshrank_set.gd", "addons/mandelkrafter/ai/core/freshrank_scan.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_freshrank.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"action": "declarer", "cle": "a", "store": chemin, "maintenant": 1000})
	var r2: Dictionary = run({"action": "declarer", "cle": "b", "store": chemin, "maintenant": 1000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false))):
		echecs += 1
		notes.append("declarer : echec")
	var r3: Dictionary = run({"action": "regler", "demi_vie": 100, "store": chemin})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("regler : echec")
	var r4: Dictionary = run({"action": "purger", "store": chemin, "maintenant": 1000 + 7 * 100 + 1})
	if int(r4.get("retirees", -1)) != 2:
		echecs += 1
		notes.append("purger : 2 entrees perimees attendues, obtenu " + str(r4.get("retirees")))
	var r5: Dictionary = run({"action": "declarer", "cle": "c", "store": chemin, "maintenant": 2000})
	var r6: Dictionary = run({"action": "retirer", "cle": "c", "store": chemin})
	if not (bool(r5.get("ok", false)) and bool(r6.get("ok", false))):
		echecs += 1
		notes.append("retrait : echec")
	var r7: Dictionary = run({"action": "action_inconnue", "store": chemin})
	if bool(r7.get("ok", true)):
		echecs += 1
		notes.append("action inconnue acceptee")
	var r8: Dictionary = run({"action": "declarer", "store": chemin, "maintenant": 1000})
	if bool(r8.get("ok", true)):
		echecs += 1
		notes.append("cle manquante acceptee")
	var r9: Dictionary = run({"action": "retirer", "cle": "inconnue", "store": chemin})
	if bool(r9.get("ok", true)):
		echecs += 1
		notes.append("retirer : entree inconnue acceptee")
	var r10: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 3000})
	var r10b: Dictionary = run({"action": "declarer", "cle": "d", "store": chemin, "maintenant": 5000})
	var store_rd: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var d_apres: Dictionary = store_rd.get("d", {}) as Dictionary
	if not (bool(r10.get("ok", false)) and bool(r10b.get("ok", false))) or int(d_apres.get("horodatage", -1)) != 5000 or store_rd.size() != 1:
		echecs += 1
		notes.append("redeclaration : remplacement attendu (horodatage 5000, 1 entree)")
	var r11: Dictionary = run({"action": "regler", "demi_vie": 1, "store": chemin})
	var racine_rd: Dictionary = _lire_store(chemin)
	if not bool(r11.get("ok", false)) or int(racine_rd.get("demi_vie", -1)) != 60:
		echecs += 1
		notes.append("demi-vie : clamp a 60 attendu")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/freshrank_set.gd" $FreshrankSet

# 2. freshrank_scan.gd : TOOL freshrank_scan
# ---------------------------------------------------------------------------
$FreshrankScan = @'
class_name FreshRankScan
extends RefCounted
## freshrank_scan : score de fraicheur des souvenirs (module
## freshrankkit). v1.0 : score = 0.5 ^ (age / demi_vie), classement
## decroissant, rapport des N meilleurs, purge des perimees sur
## demande (age > 7 demi-vies). Ecriture atomique si purge. ascii
## pur, typage strict, pas de lambda.

const PLAFOND_TOP: int = 50
const DEMI_VIE_DEFAUT: int = 1209600
const FACTEUR_PERIME: int = 7
const STORE_DEFAUT: String = "user://ia/freshrank.json"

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

## comparateur nomme : score decroissant (pas de lambda).
func _cmp_score(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("score", 0.0)) > float(b.get("score", 0.0))

func run(args: Dictionary) -> Dictionary:
	var chemin: String = String(args.get("store", STORE_DEFAUT))
	var racine: Dictionary = _lire_store(chemin)
	var entrees: Dictionary = racine.get("entrees", {}) as Dictionary
	var demi_vie: int = clampi(int(racine.get("demi_vie", DEMI_VIE_DEFAUT)), 60, PLAFOND_DEMI_VIE)
	var t: int = _maintenant(args)
	var classes: Array = []
	for cle in entrees.keys():
		var e: Dictionary = entrees[cle] as Dictionary
		var age: float = float(t - int(e.get("horodatage", 0)))
		if age < 0.0:
			age = 0.0
		classes.append({"cle": cle, "score": pow(0.5, age / float(demi_vie))})
	classes.sort_custom(_cmp_score)
	var top: Array = []
	var compteur: int = 0
	for c in classes:
		if compteur >= PLAFOND_TOP:
			break
		top.append(c)
		compteur += 1
	var purges: int = 0
	var purger: bool = bool(args.get("purger", false))
	if purger:
		for c in classes:
			if float(c.get("score", 0.0)) < 0.008:
				entrees.erase(String(c.get("cle", "")))
				purges += 1
		if purges > 0:
			racine["entrees"] = entrees
			if not _ecrire_atomique(chemin, racine):
				return {"ok": false, "error": "ecriture impossible : " + chemin}
	var lignes: Array = []
	for c in top:
		lignes.append(String(c.get("cle", "")) + " : " + str(snappedf(float(c.get("score", 0.0)), 0.001)))
	return {"ok": true, "demi_vie": demi_vie, "total": entrees.size(), "top": top, "purges": purges, "resultat": "\n".join(lignes) if lignes.size() > 0 else "aucune entree"}

func aide() -> Array:
	var methodes: Array = ["run(args: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "freshrankkit", "version": "1.3", "classe": "FreshRankScan", "fichiers": ["addons/mandelkrafter/ai/core/freshrank_set.gd", "addons/mandelkrafter/ai/core/freshrank_scan.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var chemin: String = "user://zk_freshrank_scan.json"
	DirAccess.remove_absolute(chemin)
	var r1: Dictionary = run({"store": chemin, "maintenant": 1000})
	if not bool(r1.get("ok", false)) or int(r1.get("total", -1)) != 0:
		echecs += 1
		notes.append("store vide : total 0 attendu")
	var factice: Dictionary = {"demi_vie": 1000, "entrees": {"recent": {"horodatage": 1000}, "ancien": {"horodatage": 0}, "moyen": {"horodatage": 500}}}
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(factice))
	f.close()
	var r2: Dictionary = run({"store": chemin, "maintenant": 1000})
	var top: Array = r2.get("top", []) as Array
	if top.size() != 3 or String((top[0] as Dictionary).get("cle", "")) != "recent":
		echecs += 1
		notes.append("classement : recent attendu en tete")
	var r3: Dictionary = run({"store": chemin, "maintenant": 9000, "purger": true})
	if int(r3.get("purges", -1)) != 2:
		echecs += 1
		notes.append("purge : 2 perimees attendues, obtenu " + str(r3.get("purges")))
	var apres: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if apres.size() != 1 or not apres.has("recent"):
		echecs += 1
		notes.append("apres purge : seul recent doit rester")
	var factice_f: Dictionary = {"demi_vie": 1000, "entrees": {"futur": {"horodatage": 5000}, "passe": {"horodatage": 0}}}
	var ff: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	ff.store_string(JSON.stringify(factice_f))
	ff.close()
	var r4: Dictionary = run({"store": chemin, "maintenant": 1000})
	var top_r4: Array = r4.get("top", []) as Array
	if top_r4.size() != 2 or String((top_r4[0] as Dictionary).get("cle", "")) != "futur" or float((top_r4[0] as Dictionary).get("score", 0.0)) < 0.999:
		echecs += 1
		notes.append("age negatif : score 1.0 attendu pour l entree future")
	var racine_dv: Dictionary = _lire_store(chemin)
	racine_dv["demi_vie"] = 1
	var fv: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fv.store_string(JSON.stringify(racine_dv))
	fv.close()
	var r5: Dictionary = run({"store": chemin, "maintenant": 1000})
	if int(r5.get("demi_vie", -1)) != 60:
		echecs += 1
		notes.append("demi-vie : clamp a 60 attendu")
	var gros: Dictionary = {"demi_vie": 1000, "entrees": {}}
	var entrees_gros: Dictionary = gros["entrees"] as Dictionary
	for i in range(60):
		entrees_gros[str(i)] = {"horodatage": 1000}
	var fg: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	fg.store_string(JSON.stringify(gros))
	fg.close()
	var r6: Dictionary = run({"store": chemin, "maintenant": 1000})
	if (r6.get("top", []) as Array).size() != 50 or int(r6.get("total", -1)) != 60:
		echecs += 1
		notes.append("plafond top : 50 sur 60 attendu")
	var avant: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	var r7: Dictionary = run({"store": chemin, "maintenant": 100000000, "purger": false})
	var apres_r7: Dictionary = _lire_store(chemin).get("entrees", {}) as Dictionary
	if int(r7.get("purges", -1)) != 0 or apres_r7.size() != avant.size():
		echecs += 1
		notes.append("purger false : aucune ecriture attendue")
	DirAccess.remove_absolute(chemin)
	DirAccess.remove_absolute(chemin + ".tmp")
	return {"ok": echecs == 0, "tests": 8, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(8 - echecs) + "/8 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/freshrank_scan.gd" $FreshrankScan

Write-Host "[FRESHRANKKIT] termine." -ForegroundColor Cyan
