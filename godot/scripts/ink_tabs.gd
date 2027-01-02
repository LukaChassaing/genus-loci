class_name InkTabs
extends HBoxContainer
## Une rangée d'onglets en liens d'encre (kit papier, PaperKit) : [[id, libellé], …], l'actif en encre foncée.
## `changed(id)` quand on en choisit un autre. Les onglets sont à GUTTER les uns des autres.

signal changed(id: String)

var current: String


func _init(items: Array, p_current: String, prefix: String = "Onglet_") -> void:
	current = p_current
	add_theme_constant_override("separation", UiStyle.GUTTER)
	for it: Array in items:
		var id: String = String(it[0])
		var b: InkLink = InkLink.new(String(it[1]), func() -> void:
			if id != current:
				current = id
				changed.emit(id))
		b.name = prefix + id
		b.selected = id == p_current
		add_child(b)
