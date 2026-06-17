class_name InteractionRegistry
extends RefCounted

## Maps an interaction `type` to its script. New signature interactions become a new
## file here + a data block in chapters.json — never a new branch in Main.gd.

const SCRIPTS := {
	"light_trace": preload("res://scripts/interactions/LightTrace.gd"),
	"pulse_decode": preload("res://scripts/interactions/PulseDecode.gd"),
	"weight_bridge": preload("res://scripts/interactions/WeightBridge.gd"),
}

static func has_type(type: String) -> bool:
	return SCRIPTS.has(type)

static func create(cfg: Dictionary) -> InteractionBase:
	var type := String(cfg.get("type", ""))
	if SCRIPTS.has(type):
		var script: GDScript = SCRIPTS[type]
		return script.new()
	return null
