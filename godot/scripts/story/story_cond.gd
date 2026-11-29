class_name StoryCond
extends RefCounted
## Conditions du récit (§6.2), évaluées sans eval ni Expression :
##   ["vrai", var] ["faux", var] ["==", var, v] ["!=", var, v] ["<", var, n] ["<=", var, n] [">", var, n]
##   [">=", var, n] ["a", objet_id] ["et", c, …] ["ou", c, …] ["non", c]
## `get_var(nom)` rend la valeur (null si absente), `has_item(id)` dit si l'objet est dans l'inventaire.

const OPS: PackedStringArray = ["vrai", "faux", "==", "!=", "<", "<=", ">", ">=", "a", "et", "ou", "non"]


static func eval(c: Variant, get_var: Callable, has_item: Callable) -> bool:
	if c == null:
		return true
	if not (c is Array) or (c as Array).is_empty():
		return false
	var a: Array = c
	var op: String = str(a[0])
	match op:
		"vrai":
			return _truthy(get_var.call(str(a[1])))
		"faux":
			return not _truthy(get_var.call(str(a[1])))
		"==", "!=":
			var eq: bool = _equal(get_var.call(str(a[1])), a[2])
			return eq if op == "==" else not eq
		"<", "<=", ">", ">=":
			var v: Variant = get_var.call(str(a[1]))
			if v == null or not (v is float or v is int or v is bool):
				return false
			var x: float = float(v)
			var n: float = float(a[2])
			match op:
				"<":
					return x < n
				"<=":
					return x <= n
				">":
					return x > n
			return x >= n
		"a":
			return bool(has_item.call(str(a[1])))
		"et":
			for sub: Variant in a.slice(1):
				if not eval(sub, get_var, has_item):
					return false
			return true
		"ou":
			for sub: Variant in a.slice(1):
				if eval(sub, get_var, has_item):
					return true
			return false
		"non":
			return not eval(a[1], get_var, has_item)
	return false


static func _truthy(v: Variant) -> bool:
	if v == null:
		return false
	if v is bool:
		return v
	if v is float or v is int:
		return float(v) != 0.0
	if v is String:
		return v != ""
	return true


static func _equal(v: Variant, w: Variant) -> bool:
	if v == null or w == null:
		return v == w
	if (v is float or v is int) and (w is float or w is int):
		return is_equal_approx(float(v), float(w))
	return str(v) == str(w)


## Les variables lues par une condition (linter).
static func variables(c: Variant) -> Array[String]:
	var out: Array[String] = []
	if not (c is Array) or (c as Array).is_empty():
		return out
	var a: Array = c
	var op: String = str(a[0])
	if op in ["et", "ou", "non"]:
		for sub: Variant in a.slice(1):
			out.append_array(variables(sub))
	elif op != "a" and a.size() > 1:
		out.append(str(a[1]))
	return out


## "" si la condition est bien formée, sinon le problème.
static func check(c: Variant) -> String:
	if c == null:
		return ""
	if not (c is Array) or (c as Array).is_empty():
		return "condition vide ou pas une liste"
	var a: Array = c
	var op: String = str(a[0])
	if not op in OPS:
		return "opérateur inconnu %s" % op
	match op:
		"vrai", "faux", "a":
			return "" if a.size() == 2 else "%s attend un argument" % op
		"non":
			return check(a[1]) if a.size() == 2 else "non attend une condition"
		"et", "ou":
			if a.size() < 3:
				return "%s attend au moins deux conditions" % op
			for sub: Variant in a.slice(1):
				var e: String = check(sub)
				if e != "":
					return e
			return ""
	if a.size() != 3:
		return "%s attend une variable et une valeur" % op
	if op in ["<", "<=", ">", ">="] and not (a[2] is float or a[2] is int):
		return "%s attend un nombre" % op
	return ""
