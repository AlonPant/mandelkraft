class_name NetChunker
extends RefCounted
## NetChunker : decoupage et reassemblage integre des fichiers transferes
## par le hub ENet.
##  - encode_file(chemin, taille_bloc) : lit le fichier, renvoie les blocs
##    base64, leur nombre et l empreinte sha256 du contenu complet ;
##  - assemble(fragments, total, empreinte) : reassemble et VERIFIE :
##    fragment manquant ou empreinte differente = refus sans ecriture ;
##  - write_assembled(chemin, fragments, total, empreinte) : assemble puis
##    ecrit (dossiers parents crees).
## typage strict, ascii.

const DEFAULT_CHUNK: int = 16384

func _sha256_hex(donnees: PackedByteArray) -> String:
	## empreinte sha256 hexadecimale d un tableau d octets.
	## PIEGE v6.24 : PackedByteArray n a PAS de sha256_text() (methode de
	## String uniquement) : passage obligatoire par HashingContext.
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(donnees)
	return ctx.finish().hex_encode()

func encode_file(path: String, chunk_size: int = DEFAULT_CHUNK) -> Dictionary:
	var chunks: PackedStringArray = PackedStringArray()
	var out: Dictionary = {"ok": false, "error": "", "chunks": PackedStringArray(), "total": 0, "hash": ""}
	if not FileAccess.file_exists(path):
		out["error"] = "fichier introuvable : " + path
		return out
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() == 0:
		out["error"] = "fichier vide ou illisible : " + path
		return out
	var cs: int = clampi(chunk_size, 1024, 262144)
	out["hash"] = _sha256_hex(bytes)
	var i: int = 0
	while i < bytes.size():
		var end: int = mini(i + cs, bytes.size())
		chunks.append(Marshalls.raw_to_base64(bytes.slice(i, end)))
		i += cs
	out["chunks"] = chunks
	out["total"] = chunks.size()
	out["ok"] = true
	return out

func assemble(parts: Dictionary, total: int, expected_hash: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "bytes": PackedByteArray()}
	if total <= 0:
		out["error"] = "total de fragments invalide"
		return out
	if parts.size() != total:
		out["error"] = "fragments incomplets (" + str(parts.size()) + "/" + str(total) + ")"
		return out
	var all: PackedByteArray = PackedByteArray()
	var i: int = 0
	while i < total:
		if not parts.has(i):
			out["error"] = "fragment manquant : " + str(i)
			return out
		var raw: PackedByteArray = Marshalls.base64_to_raw(str(parts[i]))
		if raw.is_empty():
			out["error"] = "fragment illisible : " + str(i)
			return out
		all.append_array(raw)
		i += 1
	if expected_hash != "" and _sha256_hex(all) != expected_hash:
		out["error"] = "empreinte invalide : transfert corrompu"
		return out
	out["bytes"] = all
	out["ok"] = true
	return out

func write_assembled(path: String, parts: Dictionary, total: int, expected_hash: String) -> Dictionary:
	var a: Dictionary = assemble(parts, total, expected_hash)
	if not bool(a.get("ok", false)):
		return {"ok": false, "error": str(a.get("error", "")), "size": 0}
	var bytes: PackedByteArray = a.get("bytes", PackedByteArray())
	var parent: String = path.get_base_dir()
	if parent != "" and not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + path, "size": 0}
	f.store_buffer(bytes)
	f.close()
	return {"ok": true, "error": "", "size": bytes.size()}
