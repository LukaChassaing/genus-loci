class_name DesignStore
extends RefCounted
## Les conceptions gardées du mode libre (panneau « Conception », bouton « Garder ») : une liste de
## {nom, espece (id du registre), z ({axe: écarts-types}), curiosite} dans user://conceptions.json, relue à chaque
## appel (le panneau « Comparer » et le panneau « Conception » la partagent). `path` change pour les auto-tests.

static var path: String = "user://conceptions.json"


static func all() -> Array:
	if not FileAccess.file_exists(path):
		return []
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return []
	var data: Variant = JSON.parse_string(f.get_as_text())
	return data if data is Array else []


static func count() -> int:
	return all().size()


static func _write(list: Array) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(list, "\t"))


static func add(d: Dictionary) -> void:
	var list: Array = all()
	list.append(d)
	_write(list)


static func remove(i: int) -> void:
	var list: Array = all()
	if i >= 0 and i < list.size():
		list.remove_at(i)
		_write(list)


static func clear() -> void:
	_write([])
