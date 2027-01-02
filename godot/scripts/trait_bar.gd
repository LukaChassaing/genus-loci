class_name TraitBar
extends Control
## Un caractère héréditaire (kit papier, PaperKit) : le repère de l'espèce au milieu, la zone attendue d'un
## croisement (`spread`), le point (`value`, en écarts-types additifs, borné à ± `bound`).

var value: float = 0.0
var spread: float = 0.0
var bound: float = 2.0

func _draw() -> void:
	var y: float = size.y * 0.5
	var x_of: Callable = func(v: float) -> float: return size.x * (0.5 + 0.5 * clampf(v / maxf(bound, 0.1), -1.0, 1.0))
	draw_line(Vector2(0, y), Vector2(size.x, y), Color(UiStyle.P_LINE, 0.45), 4.0, true)
	if spread > 0.0:
		var a: float = x_of.call(value - spread)
		var b: float = x_of.call(value + spread)
		draw_rect(Rect2(a, y - 5.0, b - a, 10.0), Color(UiStyle.P_ACCENT, 0.25))
	draw_line(Vector2(size.x * 0.5, y - 8.0), Vector2(size.x * 0.5, y + 8.0), UiStyle.P_DIM, 2.0, true)
	draw_circle(Vector2(x_of.call(value), y), 7.0, Color(1, 0.98, 0.92))
	draw_circle(Vector2(x_of.call(value), y), 5.5, UiStyle.P_GOOD if spread == 0.0 else UiStyle.P_ACCENT)
