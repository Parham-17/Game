class_name InteractionBase
extends Control

## Base contract for every in-chapter interaction.
## A chapter's `interaction` block is handed in via setup(); the interaction runs
## in-frame and emits ONE signal when done. Main.gd merges the effects through the
## existing GameState._apply_effects()/complete_chapter() path — no new state API.

signal interaction_finished(result: Dictionary)

var config: Dictionary = {}
var state                      # reference to the GameState autoload

func setup(cfg: Dictionary, game_state) -> void:
	config = cfg
	state = game_state
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build()

# Subclasses override this to build their UI from `config`.
func _build() -> void:
	pass

# Subclasses call this exactly once to hand control back to Main.gd.
func _finish(outcome: String, effects: Dictionary, choice_id := "") -> void:
	interaction_finished.emit({
		"outcome": outcome,
		"effects": effects,
		"binds_choice": bool(config.get("binds_choice", false)),
		"choice_id": choice_id,
	})
