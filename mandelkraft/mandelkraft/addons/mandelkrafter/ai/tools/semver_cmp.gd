extends RefCounted
## semver_cmp : versions semantiques (module semverkit).
## v2.0 : actions compare, bump, valide, intervalle, tri. pre-versions
## supportees selon l ordre semver. ascii pur, typage strict.

func _parse(v: String) -> Dictionary:
	var s: String = v.strip_edges().to_lower()
	if s.begins_with("v"):
		s = s.substr(1)
	var pre: String = ""
	if s.contains("-"):
		var morceaux: PackedStringArray = s.split("-", true, 1)
		s = morceaux[0]
		pre = morceaux[1]
	var parts: PackedStringArray = s.split(".")
	if parts.size() != 3:
		return {}
	var nums: Array = []
	for p in parts:
		if not str(p).is_valid_int():
			return {}
		nums.append(int(p))
	return {"nums": nums, "pre": pre}

func _compare_pre(p1: String, p2: String) -> int:
	if p1 == p2:
		return 0
	if p1 == "":
		return 1
	if p2 == "":
		return -1
	var ids1: PackedStringArray = p1.split(".")
	var ids2: PackedStringArray = p2.split(".")
	var n: int = mini(ids1.size(), ids2.size())
	for k in range(n):
		var a: String = ids1[k]
		var b: String = ids2[k]
		var na: bool = a.is_valid_int()
		var nb: bool = b.is_valid_int()
		if na and nb:
			if int(a) < int(b):
				return -1
			if int(a) > int(b):
				return 1
		elif na:
			return -1
		elif nb:
			return 1
		elif a < b:
			return -1
		elif a > b:
			return 1
	if ids1.size() < ids2.size():
		return -1
	if ids1.size() > ids2.size():
		return 1
	return 0

func _compare(v1: Dictionary, v2: Dictionary) -> int:
	var n1: Array = v1["nums"]
	var n2: Array = v2["nums"]
	for k in range(3):
		if int(n1[k]) < int(n2[k]):
			return -1
		if int(n1[k]) > int(n2[k]):
			return 1
	return _compare_pre(str(v1["pre"]), str(v2["pre"]))

func _joindre(vals: Array) -> String:
	var txt: String = ""
	for x in vals:
		txt += str(x) + ", "
	return txt.substr(0, maxi(0, txt.length() - 2))

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "compare"))
	var a: String = str(args.get("a", ""))
	var b: String = str(args.get("b", ""))
	match action:
		"valide":
			if _parse(a).is_empty():
				return {"ok": false, "error": "version invalide : " + a}
			return {"ok": true, "resultat": "version valide : " + a}
		"bump":
			var nums: Dictionary = _parse(a)
			if nums.is_empty():
				return {"ok": false, "error": "version invalide : " + a}
			var niveau: String = str(args.get("niveau", "patch"))
			var idx: int = 2
			if niveau == "major":
				idx = 0
			elif niveau == "minor":
				idx = 1
			var tri: Array = nums["nums"]
			tri[idx] = int(tri[idx]) + 1
			for k in range(idx + 1, 3):
				tri[k] = 0
			return {"ok": true, "resultat": "%d.%d.%d" % [tri[0], tri[1], tri[2]]}
		"compare":
			var pa: Dictionary = _parse(a)
			var pb: Dictionary = _parse(b)
			if pa.is_empty() or pb.is_empty():
				return {"ok": false, "error": "versions invalides (format x.y.z[-pre] attendu)"}
			var c: int = _compare(pa, pb)
			if c < 0:
				return {"ok": true, "resultat": a + " < " + b}
			if c > 0:
				return {"ok": true, "resultat": a + " > " + b}
			return {"ok": true, "resultat": a + " == " + b}
		"intervalle":
			var vi: Dictionary = _parse(str(args.get("version", "")))
			if vi.is_empty():
				return {"ok": false, "error": "version invalide : " + str(args.get("version", ""))}
			var spec: String = str(args.get("intervalle", "")).strip_edges()
			if spec == "":
				return {"ok": false, "error": "argument intervalle manquant"}
			var ok_i: bool = false
			if spec.begins_with("^") or spec.begins_with("~"):
				var base: Dictionary = _parse(spec.substr(1))
				if base.is_empty():
					return {"ok": false, "error": "intervalle invalide : " + spec}
				if _compare(vi, base) < 0:
					ok_i = false
				elif spec.begins_with("^"):
					ok_i = int(vi["nums"][0]) == int(base["nums"][0])
				else:
					ok_i = int(vi["nums"][0]) == int(base["nums"][0]) and int(vi["nums"][1]) == int(base["nums"][1])
			else:
				var op: String = ""
				for candidat in [">=", "<=", ">", "<", "="]:
					if spec.begins_with(str(candidat)):
						op = str(candidat)
						break
				if op == "":
					return {"ok": false, "error": "intervalle invalide : " + spec + " (^, ~, >=, <=, >, <, =)"}
				var cible: Dictionary = _parse(spec.substr(op.length()))
				if cible.is_empty():
					return {"ok": false, "error": "version cible invalide : " + spec}
				var cc: int = _compare(vi, cible)
				if op == ">=":
					ok_i = cc >= 0
				elif op == "<=":
					ok_i = cc <= 0
				elif op == ">":
					ok_i = cc > 0
				elif op == "<":
					ok_i = cc < 0
				else:
					ok_i = cc == 0
			return {"ok": true, "appartient": ok_i, "resultat": (spec + " accepte " if ok_i else spec + " refuse ") + str(args.get("version", ""))}
		"tri":
			var liste: Variant = args.get("versions", [])
			if liste is String:
				var lp: PackedStringArray = str(liste).split(",", false)
				var arr: Array = []
				for x2 in lp:
					arr.append(x2)
				liste = arr
			var versions: Array = (liste as Array).duplicate()
			if versions.is_empty():
				return {"ok": false, "error": "argument versions manquant"}
			for i in range(versions.size()):
				for j in range(i + 1, versions.size()):
					var va: Dictionary = _parse(str(versions[i]))
					var vb: Dictionary = _parse(str(versions[j]))
					if va.is_empty() or vb.is_empty():
						return {"ok": false, "error": "version invalide dans la liste"}
					if _compare(va, vb) < 0:
						var tmp: Variant = versions[i]
						versions[i] = versions[j]
						versions[j] = tmp
			return {"ok": true, "versions": versions, "resultat": _joindre(versions)}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (compare, bump, valide, intervalle, tri)"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var t1: Dictionary = run({"a": "1.2.3", "b": "1.10.0"})
	if not str(t1.get("resultat", "")).contains("1.2.3 <"):
		echecs += 1
		notes.append("compare : 1.2.3 devrait etre < 1.10.0")
	var t2: Dictionary = run({"a": "1.0.0-alpha", "b": "1.0.0"})
	if not str(t2.get("resultat", "")).contains("1.0.0-alpha <"):
		echecs += 1
		notes.append("pre-version : 1.0.0-alpha devrait etre < 1.0.0")
	var t3: Dictionary = run({"a": "1.0.0-alpha.2", "b": "1.0.0-alpha.10"})
	if not str(t3.get("resultat", "")).contains("alpha.2 <"):
		echecs += 1
		notes.append("pre-version numerique : alpha.2 < alpha.10 attendu")
	var t4: Dictionary = run({"action": "bump", "a": "1.2.3", "niveau": "minor"})
	if str(t4.get("resultat", "")) != "1.3.0":
		echecs += 1
		notes.append("bump minor : 1.3.0 attendu")
	var t5: Dictionary = run({"action": "intervalle", "version": "1.9.9", "intervalle": "^1.2.0"})
	if not bool(t5.get("appartient", false)):
		echecs += 1
		notes.append("intervalle ^1.2.0 devrait accepter 1.9.9")
	var t6: Dictionary = run({"action": "intervalle", "version": "2.0.0", "intervalle": "^1.2.0"})
	if bool(t6.get("appartient", true)):
		echecs += 1
		notes.append("intervalle ^1.2.0 devrait refuser 2.0.0")
	var t7: Dictionary = run({"action": "tri", "versions": "1.0.0,2.0.0,1.5.2,0.9.9"})
	if str(t7.get("resultat", "")) != "2.0.0, 1.5.2, 1.0.0, 0.9.9":
		echecs += 1
		notes.append("tri decroissant incorrect")
	return {"ok": echecs == 0, "tests": 7, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(7 - echecs) + "/7 tests reussis"}
