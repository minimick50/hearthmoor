class_name BankTab
extends Button
## A tab in the bank. Items can be dropped on it.

var tab := 0

func _can_drop_data(_at: Vector2, d: Variant) -> bool: return d is Dictionary and d.has("bank")
func _drop_data(_at: Vector2, d: Variant) -> void: Game.hud.windows.bank_move(d.bank, tab)
