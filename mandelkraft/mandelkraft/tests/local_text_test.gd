extends RefCounted
## tests de LocalText : francais par defaut, anglais, langue invalide
## refusee, cle absente renvoyee telle quelle.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/local_text.gd").new()

func test_fr_defaut() -> String:
	var m: RefCounted = _make()
	var t: String = str(m.call("t", "undo"))
	if t == "" or t == "undo":
		return "la cle undo devrait avoir un texte francais"
	return ""

func test_en() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee"
	var t: String = str(m.call("t", "undo"))
	if t == "" or t == "undo":
		return "la cle undo devrait avoir un texte anglais"
	return ""

func test_langue_invalide() -> String:
	var m: RefCounted = _make()
	if bool(m.call("set_langue", "de")):
		return "une langue non couverte devrait etre refusee"
	if not bool(m.call("set_langue", "FR")):
		return "la casse de la langue devrait etre pliee"
	return ""

func test_cle_absente() -> String:
	var m: RefCounted = _make()
	var t: String = str(m.call("t", "cle_absente_zzz"))
	if t != "cle_absente_zzz":
		return "une cle absente devrait renvoyer la cle"
	return ""

func test_cles_erreurs() -> String:
	var m: RefCounted = _make()
	var t: String = str(m.call("t", "err_module"))
	if t == "" or t == "err_module":
		return "la cle err_module devrait avoir un texte francais"
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee"
	var te: String = str(m.call("t", "err_module"))
	if te == t:
		return "la cle err_module devrait changer selon la langue"
	return ""

func test_t2() -> String:
	var m: RefCounted = _make()
	var s: String = str(m.call("t2", "err_json", "ligne 12"))
	if not s.contains("structure json invalide") or not s.contains("ligne 12"):
		return "t2 devrait concatener message localise et detail"
	var s2: String = str(m.call("t2", "sys_demarrage", ""))
	if s2.contains(" : "):
		return "t2 sans detail ne devrait pas ajouter de separateur"
	return ""

func test_pont_langpack() -> String:
	## v6.19 : avec le monolithe langkit present, LangPack fait autorite ;
	## le pont ne doit casser AUCUNE cle locale (meme texte final, que le
	## pont soit actif ou non) et refuser une langue inconnue.
	var m: RefCounted = _make()
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee (pont langkit actif ou non)"
	var te: String = str(m.call("t", "executer"))
	if te != "run the typed task or command":
		return "la cle executer devrait rester servie en anglais via le pont : " + te
	if bool(m.call("set_langue", "de")):
		return "une langue inconnue devrait etre refusee"
	var tf: String = str(m.call("t", "telem"))
	if tf == "telem":
		return "la nouvelle cle telem devrait etre servie"
	return ""
