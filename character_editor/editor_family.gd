class_name EditorFamily
extends Node3D

## Emitted when a member is created and added to the family.
signal member_added(character: Character)

## Emitted when the selected member changes.
signal current_member_changed(member: Character)

## Emitted when an item is removed from the current member's look.
signal item_removed(item: LookItem)

## Emitted when the member items and modifiers are randomized.
signal randomized(member: Character)

var randomizer := VisualRandomizer.new()

## The character currently shown on the scene.
##
## Setting it hides the previously active character.
var _current_member: Character


func create_member(character_type: CharacterType) -> void:
	const DEFAULT_POSE: Pose = preload(
		"res://characters/visuals/make_human/data/poses/callharvey3d_standingnatural/standingnatural.tres"
	)
	Log.info("Creating '%s'", character_type.name)
	var member := character_type.create()
	if not member:
		return

	add_child(member)

	randomizer.randomize(member)
	member.visual.set_pose(DEFAULT_POSE)

	member_added.emit(member)


func randomize() -> void:
	if not _current_member:
		return

	set_block_signals(true) # Don't emit item_removed.
	randomizer.randomize(_current_member)
	set_block_signals(false)
	randomized.emit(_current_member)


func _remove_member(index: int) -> void:
	var member: Character = get_child(index)
	Log.info("Removing '%s'", member.name)
	remove_child(member)
	member.queue_free()


func _set_current_member(index: int) -> void:
	var member: Character = get_child(index)

	if _current_member == member:
		return

	if _current_member:
		_current_member.visual.look.item_removed.disconnect(item_removed.emit)
		_current_member.hide()

	Log.info("Selecting '%s'", member.name)
	_current_member = member
	_current_member.show()
	_current_member.visual.look.item_removed.connect(item_removed.emit)
	current_member_changed.emit(_current_member)


func _set_first_name(value: String) -> void:
	if _current_member:
		_current_member.first_name = value


func _set_last_name(value: String) -> void:
	if _current_member:
		_current_member.last_name = value


func _set_gender(value: Character.Gender) -> void:
	if _current_member:
		_current_member.gender = value


func _set_animation_style(value: CharacterVisual.AnimationStyle) -> void:
	if _current_member:
		_current_member.visual.anim_style = value


func _set_modifier(key: StringName, value: float) -> void:
	if _current_member:
		_current_member.visual.set_modifier(key, value)


func _apply_item(item: LookItem, swatch: LookSwatch) -> void:
	if _current_member:
		_current_member.visual.look.apply(item, swatch)


func _remove_item(item: LookItem) -> void:
	if _current_member:
		_current_member.visual.look.remove(item)
