class_name PatchKit
extends RefCounted
## PatchKit : application et previsualisation de patchs unifies standard
## (format @@ -a,b +c,d @@, produit par DiffEngine.unified et par les
## outils externes git diff).
##  - apply_unified(path, patch_texte) : contexte de chaque hunk verifie
##    par DiffEngine (refus integral en cas d ecart, jamais de modification
##    partielle), sauvegarde horodatee AVANT ecriture si SelfMod est
##    present, ecriture du resultat seulement si le patch est accepte.
##  - preview(path, patch_texte) : texte patche calcule SANS aucune
##    ecriture + stats {added, removed, common} pour la vue DiffView.
## dependances injectables pour les tests headless (le harnais -s ne
## charge pas les autoloads et les autres monolithes peuvent etre absents) :
## var engine (DiffEngine) et var selfmod (SelfMod), typees Object.
## typage strict, ascii.

var engine: Object = null
var selfmod: Object = null

func _resolve_engine() -> String:
	if engine != null:
		return ""
	var engine_path: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	if not ResourceLoader.exists(engine_path):
		return "moteur de diff absent (executez build_mandelkraft_diffkit.ps1)."
	engine = load(engine_path).new()
	return ""

func _resolve_selfmod() -> void:
	if selfmod != null:
		return
	var selfmod_path: String = "res://addons/mandelkrafter/ai/tools/self_mod.gd"
	if ResourceLoader.exists(selfmod_path):
		selfmod = load(selfmod_path).new()

func apply_unified(path: String, patch_texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "backup": "", "added": 0, "removed": 0}
	var target: String = path.strip_edges()
	if target == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(target):
		out["error"] = "fichier introuvable : " + target
		return out
	if patch_texte.strip_edges() == "":
		out["error"] = "patch vide"
		return out
	var err: String = _resolve_engine()
	if err != "":
		out["error"] = err
		return out
	var original: String = FileAccess.get_file_as_string(target)
	var applied: Dictionary = engine.call("apply_unified", original, patch_texte)
	if not bool(applied.get("ok", false)):
		out["error"] = str(applied.get("erreur", "patch refuse"))
		return out
	_resolve_selfmod()
	if selfmod != null:
		var bak: Dictionary = selfmod.call("make_backup", target)
		if bool(bak.get("ok", false)):
			out["backup"] = str(bak.get("backup", ""))
	var stats: Dictionary = engine.call("stats", original, str(applied.get("texte", "")))
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture impossible : " + target
		return out
	wf.store_string(str(applied.get("texte", "")))
	wf.close()
	out["ok"] = true
	out["path"] = target
	out["added"] = int(stats.get("added", 0))
	out["removed"] = int(stats.get("removed", 0))
	return out

func preview(path: String, patch_texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "texte": "", "added": 0, "removed": 0, "common": 0}
	var target: String = path.strip_edges()
	if target == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(target):
		out["error"] = "fichier introuvable : " + target
		return out
	var err: String = _resolve_engine()
	if err != "":
		out["error"] = err
		return out
	var original: String = FileAccess.get_file_as_string(target)
	var applied: Dictionary = engine.call("apply_unified", original, patch_texte)
	if not bool(applied.get("ok", false)):
		out["error"] = str(applied.get("erreur", "patch refuse"))
		return out
	var patched: String = str(applied.get("texte", ""))
	var stats: Dictionary = engine.call("stats", original, patched)
	out["ok"] = true
	out["path"] = target
	out["texte"] = patched
	out["added"] = int(stats.get("added", 0))
	out["removed"] = int(stats.get("removed", 0))
	out["common"] = int(stats.get("common", 0))
	return out
