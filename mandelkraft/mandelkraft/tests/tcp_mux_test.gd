extends RefCounted

func _m() -> MuxTcpMux:
	var m: MuxTcpMux = MuxTcpMux.new()
	return m

func test_instantane_aller_retour() -> String:
	var m: MuxTcpMux = _m()
	var trame: PackedByteArray = m.encoder(1, 1, "abc".to_utf8_buffer())
	m.alimente(trame)
	var snap: Dictionary = m.vers_dico()
	m.alimente(trame)
	if not m.charger_dico(snap):
		return "la restauration devrait reussir"
	if m.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if m.en_attente_octets() != trame.size() or m.extraire().size() != 1:
		return "la trame devrait etre restoree intacte"
	return ""
func test_aller_retour() -> String:
	var m: MuxTcpMux = _m()
	var charge: PackedByteArray = "salut".to_utf8_buffer()
	var trame: PackedByteArray = m.encoder(3, 42, charge)
	if trame.size() != MuxTcpMux.TETE + charge.size():
		return "la trame devrait faire tete + charge"
	m.alimente(trame)
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "1 trame devrait etre extraite"
	var f: Dictionary = sortis[0]
	if int(f.get("canal", -1)) != 3 or int(f.get("seq", -1)) != 42:
		return "canal et seq devraient etre conserves"
	if str(PackedByteArray(f.get("charge", PackedByteArray())).get_string_from_utf8()) != "salut":
		return "la charge devrait etre restituee"
	return ""

func test_deux_trames_enchainees() -> String:
	var m: MuxTcpMux = _m()
	var t1: PackedByteArray = m.encoder(0, 1, "a".to_utf8_buffer())
	var t2: PackedByteArray = m.encoder(1, 2, "bb".to_utf8_buffer())
	m.alimente(t1)
	m.alimente(t2)
	var sortis: Array = m.extraire()
	if sortis.size() != 2:
		return "2 trames devraient etre extraites"
	return ""

func test_trame_incomplete_poll() -> String:
	var m: MuxTcpMux = _m()
	var trame: PackedByteArray = m.encoder(2, 7, "donnees".to_utf8_buffer())
	m.alimente(trame.slice(0, 4))
	if not bool(m.trame_incomplete()):
		return "la trame devrait etre signalee incomplete"
	if m.extraire().size() != 0:
		return "aucune trame ne devrait sortir avant d etre complete"
	m.alimente(trame.slice(4, trame.size()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "la trame completee devrait sortir au poll suivant"
	return ""

func test_charge_vide() -> String:
	var m: MuxTcpMux = _m()
	m.alimente(m.encoder(1, 1, PackedByteArray()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "une trame a charge vide devrait sortir"
	if PackedByteArray(sortis[0].get("charge", PackedByteArray())).size() != 0:
		return "la charge devrait etre vide"
	return ""

func test_bornes() -> String:
	var m: MuxTcpMux = _m()
	if m.encoder(-1, 0, PackedByteArray()).size() != 0:
		return "un canal negatif devrait produire une trame vide"
	if m.encoder(0, 70000, PackedByteArray()).size() != 0:
		return "une seq hors bornes devrait produire une trame vide"
	if m.encoder(0, 0, PackedByteArray()).size() != MuxTcpMux.TETE:
		return "une trame minimale devrait faire la taille de tete"
	return ""

func test_octets_par_morceaux() -> String:
	var m: MuxTcpMux = _m()
	var trame: PackedByteArray = m.encoder(9, 500, "fragmentee".to_utf8_buffer())
	m.alimente(trame.slice(0, 2))
	m.alimente(trame.slice(2, 6))
	if m.extraire().size() != 0:
		return "rien ne devrait sortir d un flux partial"
	m.alimente(trame.slice(6, trame.size()))
	var sortis: Array = m.extraire()
	if sortis.size() != 1:
		return "la trame reconstituee devrait sortir"
	if int(sortis[0].get("seq", -1)) != 500:
		return "la sequence devrait etre restituee"
	return ""

func test_stats_et_reset() -> String:
	var m: MuxTcpMux = _m()
	m.alimente(m.encoder(1, 1, "x".to_utf8_buffer()))
	m.extraire()
	var s: Dictionary = m.stats()
	if int(s.get("emises", -1)) != 1 or int(s.get("recues", -1)) != 1:
		return "les compteurs devraient etre a 1"
	m.reset()
	if int(m.stats().get("emises", -2)) != 0:
		return "apres reset les compteurs devraient etre a zero"
	return ""

func test_rapport() -> String:
	var m: MuxTcpMux = _m()
	m.encoder(1, 1, "x".to_utf8_buffer())
	if str(m.rapport()).find("1 trame(s) emise(s)") < 0:
		return "le rapport devrait compter les trames emises"
	return ""