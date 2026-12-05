class_name ChunkTool
extends RefCounted

## decoupage et reassemblage de textes en blocs base64 indexes avec
## controle d integrite SHA-256. pur calcul, aucun reseau, aucun fichier.
## typage strict, ascii sans accents.

const TAILLE_DEFAUT: int = 49152

func decoupe(texte: String, taille_bloc: int) -> Array:
	if taille_bloc < 256:
		taille_bloc = 256
	if taille_bloc > 262144:
		taille_bloc = 262144
	var octets: PackedByteArray = texte.to_utf8_buffer()
	var empreinte: String = texte.sha256_text()
	var blocs: Array = []
	var total: int = 0
	if octets.size() == 0:
		total = 1
	else:
		total = int(ceil(float(octets.size()) / float(taille_bloc)))
	for i in range(total):
		var debut: int = i * taille_bloc
		var fin: int = mini(debut + taille_bloc, octets.size())
		var morceau: PackedByteArray = octets.slice(debut, fin)
		var donnees: String = ""
		if not morceau.is_empty():
			donnees = Marshalls.raw_to_base64(morceau)
		blocs.append({
			"index": i,
			"total": total,
			"donnees": donnees,
			"empreinte": empreinte
		})
	return blocs

func reassemble(blocs: Array) -> Dictionary:
	if blocs.is_empty():
		return {"ok": false, "erreur": "aucun bloc"}
	var total: int = int(blocs[0].get("total", 0))
	if total <= 0 or blocs.size() != total:
		return {"ok": false, "erreur": "total incoherent"}
	var par_index: Dictionary = {}
	for b in blocs:
		var d: Dictionary = b
		var i: int = int(d.get("index", -1))
		if i < 0 or i >= total or par_index.has(i):
			return {"ok": false, "erreur": "index invalide ou double"}
		par_index[i] = String(d.get("donnees", ""))
	var octets: PackedByteArray = PackedByteArray()
	for i in range(total):
		var morceau: PackedByteArray = PackedByteArray()
		if not String(par_index[i]).is_empty():
			morceau = Marshalls.base64_to_raw(String(par_index[i]))
		if morceau.is_empty() and not String(par_index[i]).is_empty():
			return {"ok": false, "erreur": "bloc " + str(i) + " illisible"}
		octets.append_array(morceau)
	var texte: String = octets.get_string_from_utf8()
	var empreinte: String = String(blocs[0].get("empreinte", ""))
	if not empreinte.is_empty() and texte.sha256_text() != empreinte:
		return {"ok": false, "erreur": "empreinte SHA-256 differente"}
	return {"ok": true, "texte": texte, "blocs": total}

func report(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "chunk : " + str(int(r.get("blocs", 0))) + " bloc(s) reassembles"
	return "chunk : echec - " + String(r.get("erreur", "?"))
