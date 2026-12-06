extends RefCounted
## signal_graph : graphe texte des signaux (module signalkit).
## v1.0 : agrege signal_scan par signal : declare dans, emis dans,
## connecte dans. Tri alphabetique via methode nommee (pas de lambda).
## ascii pur, typage strict.

const PLAFOND: int = 100

func run(args: Dictionary) -> Dictionary:
	var cible: String = str(args.get("path", "res://addons/mandelkrafter/ai/"))
	var ss_path: String = "res://addons/mandelkrafter/ai/tools/signal_scan.gd"
	if not ResourceLoader.exists(ss_path):
		return {"ok": false, "error": "module signal_scan absent (executez build_mandelkraft_signalkit.ps1)"}
	var ss: RefCounted = load(ss_path).new()
	var scan: Dictionary = ss.call("run", {"path": cible})
	if not bool(scan.get("ok", false)):
		return {"ok": false, "error": str(scan.get("error", "scan impossible"))}
	var index: Dictionary = {}
	for e in scan.get("entrees", []) as Array:
		var entree: Dictionary = e
		var nom_signal: String = str(entree.get("signal", ""))
		if nom_signal == "":
			continue
		if not index.has(nom_signal):
			index[nom_signal] = {"declare": PackedStringArray(), "emis": PackedStringArray(), "connecte": PackedStringArray()}
		var fiche: Dictionary = index[nom_signal]
		var type: String = str(entree.get("type", ""))
		var ref: String = str(entree.get("fichier", "")) + ":" + str(entree.get("ligne", 0))
		var cle: String = "declare"
		if type == "emis" or type == "emis_direct":
			cle = "emis"
		elif type == "connecte":
			cle = "connecte"
		(fiche[cle] as PackedStringArray).append(ref)
	var noms: PackedStringArray = PackedStringArray()
	for nom_signal in index:
		noms.append(str(nom_signal))
	noms.sort_custom(_tri_alpha)
	if noms.size() > PLAFOND:
		noms = noms.slice(0, PLAFOND)
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(noms.size()) + " signal(aux)")
	for nom_signal in noms:
		fiche = index[nom_signal]
		lignes.append("  signal " + str(nom_signal) + " :")
		lignes.append("    declare  : " + (", ".join(fiche.get("declare", PackedStringArray())) if (fiche.get("declare", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
		lignes.append("    emis     : " + (", ".join(fiche.get("emis", PackedStringArray())) if (fiche.get("emis", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
		lignes.append("    connecte : " + (", ".join(fiche.get("connecte", PackedStringArray())) if (fiche.get("connecte", PackedStringArray()) as PackedStringArray).size() > 0 else "-"))
	return {"ok": true, "signaux": Array(noms), "resultat": "\n".join(lignes)}

## comparateur nomme (convention : pas de lambda).
func _tri_alpha(a: String, b: String) -> bool:
	return a < b

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_signal_graph_test.gd"
	DirAccess.remove_absolute(tmp)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("signal vider\n\tvider.emit()\n")
		f.close()
	var r: Dictionary = run({"path": tmp})
	if not bool(r.get("ok", false)) or (r.get("signaux", []) as Array).size() != 1:
		echecs += 1
		notes.append("graphe : 1 signal attendu")
	DirAccess.remove_absolute(tmp)
	return {"ok": echecs == 0, "tests": 1, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(1 - echecs) + "/1 test reussi"}
