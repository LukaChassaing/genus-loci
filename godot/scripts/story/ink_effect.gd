class_name InkEffect
extends RichTextEffect
## Balise [encre] : chaque lettre monte d'une opacité nulle à pleine, avec un dédoublement décalé qui se résorbe
## (un flou simulé) et une teinte brun-noir, comme une encre qui remonte le fil du bois (§7.5). Le Lieu seul.
## `start` : le temps (s, Time) où la réplique a commencé ; la vitesse est de 45 lettres par seconde.

var bbcode: String = "encre"
var start: float = 0.0
var cps: float = 45.0
var instant: bool = false


func _process_custom_fx(fx: CharFXTransform) -> bool:
	var now: float = Time.get_ticks_msec() / 1000.0
	var t: float = 1.0 if instant else clampf((now - start) * cps / 1.0 - float(fx.relative_index), 0.0, 24.0) / 24.0
	var a: float = smoothstep(0.0, 1.0, t)
	var ink: Color = Color(0.17, 0.10, 0.05)
	fx.color = Color(ink.r, ink.g, ink.b, a * fx.color.a)
	fx.offset = Vector2(0.0, (1.0 - a) * 3.0)
	return true
