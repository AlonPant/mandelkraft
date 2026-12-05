class_name BatchExec
extends RefCounted
## BatchExec : execution ATOMIQUE d une liste d operations.
## chaque operation = {"outil": String, "target": String, "args": Dictionary}
## ; les handlers sont fournis par un dictionnaire de Callables injecte :
##  - exec(operation) -> Dictionary {ok, error} : applique l operation ;
##  - snapshot(target) -> Variant : instantane AVANT la premiere operation
##    qui touche la cible ;
##  - restore(target, instantane) -> Dictionary {ok, error}.
## au premier echec : plus aucune operation n est executee, tous les
## instantanes sont restaurees, le bilan porte failed_index et rolled_back.
## handlers injectes : testable headless sans autoload ni reseau.
## typage strict, ascii.

func run(ops: Array, handlers: Dictionary) -> Dictionary:
	var out: Dictionary = {"ok": true, "error": "", "executed": 0, "results": [], "failed_index": -1, "rolled_back": false}
	if ops.is_empty():
		out["ok"] = false
		out["error"] = "aucune operation fournie"
		return out
	if not handlers.has("exec") or not handlers.has("snapshot") or not handlers.has("restore"):
		out["ok"] = false
		out["error"] = "handlers requis absents (exec, snapshot, restore)"
		return out
	var exec: Callable = handlers["exec"]
	var snapshots: Dictionary = {}
	var i: int = 0
	while i < ops.size():
		var op_v: Variant = ops[i]
		if not (op_v is Dictionary):
			out["ok"] = false
			out["failed_index"] = i
			out["error"] = "operation " + str(i) + " : dictionnaire attendu"
			break
		var op: Dictionary = op_v
		var target: String = str(op.get("target", ""))
		if target != "" and not snapshots.has(target):
			snapshots[target] = handlers["snapshot"].call(target)
		var res: Variant = exec.call(op)
		var resd: Dictionary = {"ok": false, "error": "reponse invalide du handler"}
		if res is Dictionary:
			resd = res
		(out["results"] as Array).append(resd)
		if not bool(resd.get("ok", false)):
			out["ok"] = false
			out["failed_index"] = i
			out["error"] = "operation " + str(i) + " (" + str(op.get("outil", "?")) + ") : " + str(resd.get("error", ""))
			break
		out["executed"] = i + 1
		i += 1
	if not bool(out["ok"]):
		var restored: bool = true
		for target in snapshots.keys():
			var r: Variant = handlers["restore"].call(str(target), snapshots[target])
			if (r is Dictionary) and not bool((r as Dictionary).get("ok", false)):
				restored = false
		out["rolled_back"] = true
		if restored:
			out["error"] += " | retour arriere : ok"
		else:
			out["error"] += " | retour arriere : PARTIEL"
	return out
