class_name CronTool
extends RefCounted

## regles de planification type crontab pour l agent mandelkraft.
## regle a 5 champs : minute (0-59) heure (0-23) jour (1-31) mois (1-12)
## jour de semaine (0-6, 0 = dimanche). champs : * (joker), nombre,
## liste a,b, plage a-b, pas */n. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

const PAS_MAX: int = 527040

func parse_regle(regle: String) -> Dictionary:
	var champs: PackedStringArray = regle.strip_edges().split(" ", false)
	if champs.size() != 5:
		return {"ok": false, "error": "regle : 5 champs attendus (min heure jour mois jsemaine)"}
	var bornes: Array = [[0, 59], [0, 23], [1, 31], [1, 12], [0, 6]]
	var vals: Array = []
	for i: int in range(5):
		var v: Array = _champ(str(champs[i]), int(bornes[i][0]), int(bornes[i][1]))
		if v.is_empty():
			return {"ok": false, "error": "champ " + str(i + 1) + " invalide : " + str(champs[i])}
		vals.append(v)
	return {"ok": true, "error": "", "vals": vals}

func _champ(c: String, mini: int, maxi: int) -> Array:
	var out: Array = []
	if c == "*":
		return out
	var pas: int = 1
	var corps: String = c
	if c.begins_with("*/"):
		corps = c.substr(2)
		pas = int(corps)
		if pas < 1:
			return []
		corps = "*"
	if corps == "*":
		var k: int = mini
		while k <= maxi:
			if (k - mini) % pas == 0:
				out.append(k)
			k += 1
		return out
	for partie: String in corps.split(","):
		var plage: PackedStringArray = partie.split("-")
		if plage.size() == 2:
			var a: int = int(plage[0])
			var b: int = int(plage[1])
			if a < mini or b > maxi or a > b:
				return []
			var j: int = a
			while j <= b:
				out.append(j)
				j += 1
		else:
			var n: int = int(partie)
			if n < mini or n > maxi:
				return []
			out.append(n)
	return out

func prochaines_depuis(regle: String, epoch: int, nb: int) -> Dictionary:
	var p: Dictionary = parse_regle(regle)
	if not bool(p.get("ok", false)):
		return p
	var vals: Array = p.get("vals", [])
	var limite: int = nb if nb <= 64 else 64
	var dates: Array = []
	var curseur: int = (int(epoch / 60.0) + 1) * 60
	var pas: int = 0
	while dates.size() < limite and pas < PAS_MAX:
		var d: Dictionary = Time.get_datetime_dict_from_unix_time(curseur)
		if _matche(vals, d):
			dates.append(Time.get_unix_time_from_datetime_dict(d))
		curseur += 60
		pas += 1
	if dates.size() < limite:
		return {"ok": false, "error": "aucune occurrence trouvee dans la fenetre de recherche", "dates": []}
	return {"ok": true, "error": "", "dates": dates}

func _matche(vals: Array, d: Dictionary) -> bool:
	var champs: Array = [int(d.get("minute", 0)), int(d.get("hour", 0)), int(d.get("day", 1)), int(d.get("month", 1)), int(d.get("weekday", 0))]
	for i: int in range(5):
		var v: Array = vals[i]
		if not v.is_empty() and not v.has(champs[i]):
			return false
	return true

func prochaines(regle: String, nb: int) -> Dictionary:
	return prochaines_depuis(regle, int(Time.get_unix_time_from_system()), nb)

func report(r: Dictionary) -> String:
	var dates: Array = r.get("dates", [])
	var morceaux: Array = []
	for e: int in dates:
		var d: Dictionary = Time.get_datetime_dict_from_unix_time(e)
		morceaux.append("%04d-%02d-%02d %02d:%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0)), int(d.get("hour", 0)), int(d.get("minute", 0))])
	return "cron : " + str(morceaux.size()) + " occurrence(s) : " + ", ".join(morceaux)
