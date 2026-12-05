# servers/export/export_manager.gd - autoload ExportManager (socle v3.0)
extends Node
const VERSION: String = "3.0"
const DOSSIER_EXPORTS: String = "res://export_builds"
const PRESETS_NOMS: Dictionary = {"windows": "Windows Desktop", "linux": "Linux/X11", "web": "Web", "macos": "macOS"}
const PRESETS_CHEMINS: Dictionary = {"windows": "windows/Mandelkraft.exe", "linux": "linux/Mandelkraft.x86_64", "web": "web/index.html", "macos": "macos/Mandelkraft.dmg"}
signal export_finished(preset: String, ok: bool, sortie: String)
var _exports: Dictionary = {}
func enregistrer(nom: String, chemin: String) -> bool:
	if nom.is_empty() or chemin.is_empty():
		return false
	_exports[nom] = chemin
	return true
func liste() -> Array:
	return _exports.keys()
func chemin_de(nom: String) -> String:
	if _exports.has(nom):
		return str(_exports[nom])
	return ""
func compter() -> int:
	return _exports.size()
func export_by_slug(slug: String) -> String:
	var preset: String = slug.strip_edges().to_lower()
	if preset == "project":
		return exporter_projet_zip()
	if not PRESETS_NOMS.has(preset):
		export_finished.emit(preset, false, "preset inconnu : " + preset)
		return "ERREUR preset inconnu : " + preset
	var chemin: String = DOSSIER_EXPORTS.path_join(str(PRESETS_CHEMINS[preset]))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(chemin.get_base_dir()))
	var binaire: String = OS.get_executable_path()
	var args: PackedStringArray = PackedStringArray(["--headless", "--export-release", str(PRESETS_NOMS[preset]), ProjectSettings.globalize_path(chemin)])
	var sortie: Array = []
	var code: int = OS.execute(binaire, args, sortie, true)
	var ok: bool = code == 0
	var message: String = "export " + preset + " : code " + str(code)
	export_finished.emit(preset, ok, message)
	if ok:
		enregistrer(preset, chemin)
		return "OK " + chemin
	return "ERREUR " + message
func exporter_projet_zip() -> String:
	var chemin: String = DOSSIER_EXPORTS.path_join("projet_sources.zip")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER_EXPORTS))
	var zip: ZIPPacker = ZIPPacker.new()
	var err: Error = zip.open(ProjectSettings.globalize_path(chemin))
	if err != OK:
		export_finished.emit("project", false, "zip impossible : " + str(err))
		return "ERREUR zip impossible : " + str(err)
	_empaqueter_dossier("res://", zip)
	zip.close()
	enregistrer("project", chemin)
	export_finished.emit("project", true, chemin)
	return "OK " + chemin
func _empaqueter_dossier(dossier: String, zip: ZIPPacker) -> void:
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		if nom == "." or nom == ".." or nom == ".godot":
			nom = dir.get_next()
			continue
		var chemin: String = dossier.path_join(nom)
		if dir.current_is_dir():
			_empaqueter_dossier(chemin, zip)
		else:
			zip.start_file(chemin.trim_prefix("res://"))
			zip.write_file(FileAccess.get_file_as_string(chemin).to_utf8_buffer())
			zip.close_file()
		nom = dir.get_next()
	dir.list_dir_end()
func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"exports": _exports.size(), "dossier": DOSSIER_EXPORTS}, "error": ""}
