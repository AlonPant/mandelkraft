extends RefCounted
## tests de HealthWebhooks : enregistrement, refus, abonnements, notify
## avec sender injectable, file sortante, historique et stats. aucun reseau.

var _urls_recues: Array = []

func _sender(url: String, corps: String) -> Dictionary:
	_urls_recues.append(url)
	return {"ok": true, "error": "", "corps": corps}

func _hw() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/net/health_webhook.gd").new()

func test_register_et_liste() -> String:
	var h: RefCounted = _hw()
	var r: Dictionary = h.call("register", "surveillance", "https://exemple.local/hook", ["deploy", "health"])
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + str(r.get("error", ""))
	var noms: Array = h.call("list_webhooks")
	if (noms as Array).size() != 1 or str(noms[0]) != "surveillance":
		return "liste de webhooks attendue : surveillance"
	return ""

func test_register_refus() -> String:
	var h: RefCounted = _hw()
	h.call("register", "surveillance", "https://exemple.local/hook", ["deploy"])
	var dbl: Dictionary = h.call("register", "surveillance", "https://exemple.local/autre", ["deploy"])
	if bool(dbl.get("ok", true)):
		return "un doublon de webhook devrait etre refuse"
	var url: Dictionary = h.call("register", "autre", "ftp://exemple.local", ["deploy"])
	if bool(url.get("ok", true)):
		return "une url non http devrait etre refusee"
	var ev: Dictionary = h.call("register", "autre", "https://exemple.local", ["inconnu"])
	if bool(ev.get("ok", true)):
		return "un evenement inconnu devrait etre refuse"
	var vide: Dictionary = h.call("register", "autre", "https://exemple.local", [])
	if bool(vide.get("ok", true)):
		return "un abonnement vide devrait etre refuse"
	var nom: Dictionary = h.call("register", "Nom Invalide", "https://exemple.local", ["deploy"])
	if bool(nom.get("ok", true)):
		return "un nom invalide devrait etre refuse"
	return ""

func test_plafond_webhooks() -> String:
	var h: RefCounted = _hw()
	var i: int = 0
	while i < 8:
		var r: Dictionary = h.call("register", "hook_" + str(i), "https://exemple.local/" + str(i), ["deploy"])
		if not bool(r.get("ok", false)):
			return "les 8 premiers webhooks devraient passer : " + str(r.get("error", ""))
		i += 1
	var trop: Dictionary = h.call("register", "hook_en_trop", "https://exemple.local/x", ["deploy"])
	if bool(trop.get("ok", true)):
		return "le 9e webhook devrait etre refuse (plafond 8)"
	if not bool(h.call("unregister", "hook_0")):
		return "le retrait d un webhook devrait reussir"
	if not bool(h.call("register", "hook_en_trop", "https://exemple.local/x", ["deploy"])):
		return "apres retrait un nouveau webhook devrait passer"
	return ""

func test_subscribed() -> String:
	var h: RefCounted = _hw()
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("register", "sante_hook", "https://exemple.local/s", ["health", "deploy"])
	var dep: Array = h.call("subscribed", "deploy")
	if (dep as Array).size() != 2:
		return "2 webhooks abonnes a deploy attendus"
	var hea: Array = h.call("subscribed", "health")
	if (hea as Array).size() != 1 or str(hea[0]) != "sante_hook":
		return "sante_hook seul attendu sur health"
	if not (h.call("subscribed", "crash") as Array).is_empty():
		return "aucun abonne a crash attendu"
	return ""

func test_build_payload() -> String:
	var h: RefCounted = _hw()
	var p: Dictionary = h.call("build_payload", "deploy", {"version": "1.2.3"})
	if str(p.get("evenement", "")) != "deploy":
		return "evenement attendu dans le payload"
	if str(p.get("source", "")) != "mandelkraft":
		return "source mandelkraft attendue"
	if str(p.get("horodatage", "")).is_empty():
		return "horodatage attendu"
	var d: Dictionary = p.get("donnees", {})
	if str(d.get("version", "")) != "1.2.3":
		return "donnees transmises attendues"
	return ""

func test_notify_sender() -> String:
	var h: RefCounted = _hw()
	h.set("sender", Callable(self, "_sender"))
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy", "crash"])
	var res: Array = h.call("notify", "deploy", {"etat": "ok"})
	if (res as Array).size() != 1:
		return "1 notification attendue"
	var e: Dictionary = res[0]
	if not bool(e.get("ok", false)):
		return "le sender injectable devrait avoir ete appele"
	if (_urls_recues as Array).size() != 1 or str(_urls_recues[0]) != "https://exemple.local/d":
		return "l url du webhook abonne devrait etre appelee"
	if (h.call("notify", "health", {}) as Array).size() != 0:
		return "aucune notification attendue sans abonne a health"
	return ""

func test_file_sortante() -> String:
	var h: RefCounted = _hw()
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("notify", "deploy", {"etat": "ok"})
	var file: Array = h.call("take_outgoing")
	if (file as Array).size() != 1:
		return "1 corps en file sortante attendu"
	var e: Dictionary = file[0]
	if str(e.get("url", "")) != "https://exemple.local/d":
		return "l url devrait accompagner le corps en file"
	if str(e.get("corps", "")).find("deploy") < 0:
		return "le corps JSON devrait contenir l evenement"
	if not (h.call("take_outgoing") as Array).is_empty():
		return "la file devrait etre videe apres take_outgoing"
	return ""

func test_history_et_stats() -> String:
	var h: RefCounted = _hw()
	h.set("sender", Callable(self, "_sender"))
	h.call("register", "deploy_hook", "https://exemple.local/d", ["deploy"])
	h.call("notify", "deploy", {})
	h.call("notify", "deploy", {})
	var hist: Array = h.call("history")
	if (hist as Array).size() != 2:
		return "2 entrees d historique attendues"
	var s: Dictionary = h.call("stats")
	if int(s.get("webhooks", 0)) != 1 or int(s.get("decisions", 0)) != 2:
		return "stats incoherentes : " + str(s)
	h.call("clear_history")
	if not (h.call("history") as Array).is_empty():
		return "l historique devrait etre vide apres clear_history"
	return ""
