class_name DeltaSer
extends RefCounted
## DeltaSer : encodage binaire delta par XOR d un tableau d entiers 64
## bits. format : 4 octets (nombre d elements) puis 8 octets par element
## (XOR avec la valeur precedente, premiere valeur brute). valeurs
## repetees = octets nuls. plafond 4096 elements.

const MAX_ELEMENTS: int = 4096

func encode(valeurs: PackedInt64Array) -> PackedByteArray:
	var n: int = valeurs.size()
	if n > MAX_ELEMENTS:
		return PackedByteArray()
	var octets: PackedByteArray = PackedByteArray()
	octets.resize(4 + n * 8)
	octets.encode_s32(0, n)
	var precedent: int = 0
	for i: int in n:
		var v: int = valeurs[i]
		octets.encode_s64(4 + i * 8, v ^ precedent)
		precedent = v
	return octets

func decode(octets: PackedByteArray) -> Dictionary:
	if octets.size() < 4:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "entete absent"}
	var n: int = octets.decode_s32(0)
	if n < 0 or n > MAX_ELEMENTS:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "nombre d elements invalide"}
	if octets.size() < 4 + n * 8:
		return {"ok": false, "valeurs": PackedInt64Array(), "error": "donnees tronquees"}
	var sortie: PackedInt64Array = PackedInt64Array()
	var precedent: int = 0
	for i: int in n:
		var v: int = octets.decode_s64(4 + i * 8) ^ precedent
		sortie.append(v)
		precedent = v
	return {"ok": true, "valeurs": sortie, "error": ""}
