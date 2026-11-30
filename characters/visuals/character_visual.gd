@tool
@abstract
class_name CharacterVisual
extends Node3D
## Visual representation of a character.

enum AnimationStyle {
	FEMININE,
	MASCULINE,
}

## Emitted when the body modifiers change.
signal body_changed

## Currently attached items.
@export var look: CharacterLook = CharacterLook.new():
	set = _set_look

## Metadata shared across all instances.
@export var metadata: VisualMetadata

## Animation style of the character.
var anim_style: AnimationStyle


func _ready() -> void:
	_connect_look(look)
	for item in look.items:
		_apply_item(item, look.get_swatch(item))


## Replaces the old look with a new one.
func _set_look(new_look: CharacterLook) -> void:
	if look == new_look:
		return

	var previous := look
	look = new_look
	if not is_node_ready():
		return

	Log.trace("Removing old look")
	_disconnect_look(previous)
	for item in previous.items:
		if item and not look.items.has(item):
			_detach_item(item)

	Log.trace("Adding new look")
	_connect_look(look)
	for item in look.items:
		var swatch := look.get_swatch(item)
		if not previous.items.has(item) or previous.get_swatch(item) != swatch:
			_apply_item(item, swatch)


func _connect_look(new_look: CharacterLook) -> void:
	new_look.item_applied.connect(_apply_item)
	new_look.item_removed.connect(_detach_item)


func _disconnect_look(old_look: CharacterLook) -> void:
	old_look.item_applied.disconnect(_apply_item)
	old_look.item_removed.disconnect(_detach_item)


## Attaches item's visual if missing and applies its swatch.
##
## A null swatch means the item's default appearance.
## The node should be ready before calling this.
@abstract
func _apply_item(item: LookItem, swatch: LookSwatch) -> void


## Removes item's visual.
##
## Does nothing if the item is not attached.
## The node should be ready before calling this.
@abstract
func _detach_item(item: LookItem) -> void


## Returns the attached item's mesh instance, or [code]null[/code] if it has none.
@abstract
func get_item_mesh(_item: LookItem) -> MeshInstance3D


## Resolves supported [BodyModifier]s, removing matched entries from [param modifiers].
##
## The result is grouped by category.
## The node should be ready before calling this.
@abstract
func resolve_modifiers(modifiers: Dictionary[StringName, BodyModifier]) -> Array[BodyModifierParams]


## Returns the position of the given bone in world space.
@abstract
func get_bone_position(bone: String) -> Vector3


## Returns the current value of a modifier.
##
## The node should be ready before calling this.
@abstract
func get_modifier(key: StringName) -> float


## Sets a modifier value.
##
## The node should be ready before calling this.
func set_modifier(key: StringName, value: float) -> void:
	_apply_modifier(key, value)
	body_changed.emit()


## Applies a modifier value to the visual.
@abstract
func _apply_modifier(key: StringName, value: float) -> void


## Applies [param pose] to the character's skeleton, or resets it to rest if null.
##
## The node should be ready before calling this.
@abstract
func set_pose(pose: Pose) -> void
