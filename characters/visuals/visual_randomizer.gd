class_name VisualRandomizer
extends RefCounted
## Randomizes [CharacterVisual].

var rng := RandomNumberGenerator.new()
var catalog: CharacterCatalog


func randomize(character: Character) -> void:
	var entry := catalog.get_or_load(character.visual)
	_randomize_modifiers(character.visual, character.gender, entry.modifiers)
	_randomize_items(character.visual.look, character.gender, entry.items)


## Randomizes modifiers with [ModifierRollRule].
##
## The visual must be ready.
func _randomize_modifiers(
	visual: CharacterVisual,
	gender: Character.Gender,
	modifier_params: Array[BodyModifierParams],
) -> void:
	var metadata := visual.metadata
	for params in modifier_params:
		var modifier := params.modifier
		if not modifier.roll_rule:
			continue

		var value := modifier.roll_rule.roll(rng, gender, params.value_range, params.default_value)
		if params.has_left_and_right:
			visual.set_modifier(modifier.key + metadata.left_modifier_suffix, value)
			visual.set_modifier(modifier.key + metadata.right_modifier_suffix, value)
		else:
			visual.set_modifier(modifier.key, value)


## Randomizes [param look].
##
## The [param items] values must be typed arrays of [LookItem].
func _randomize_items(
	look: CharacterLook,
	gender: Character.Gender,
	items: Dictionary[LookSlot, Array],
) -> void:
	var wardrobe_slots: Array[LookSlot]
	for slot in items:
		if slot.permanent:
			_fill(look, _eligible(items[slot], gender))
		else:
			wardrobe_slots.append(slot)

	# Highest chance first, so a rarer slot overrides the common ones it conflicts with.
	wardrobe_slots.sort_custom(
		func(a: LookSlot, b: LookSlot) -> bool:
			return a.get_rand_chance(gender) > b.get_rand_chance(gender),
	)

	for slot in wardrobe_slots:
		if rng.randf() >= slot.get_rand_chance(gender):
			look.clear_slot(slot)
			continue

		var candidates := _eligible(items[slot], gender)
		if candidates.is_empty():
			look.clear_slot(slot)
		else:
			_fill(look, candidates)


## Returns the items from [param items] matching [param gender].
static func _eligible(items: Array[LookItem], gender: Character.Gender) -> Array[LookItem]:
	var candidates: Array[LookItem]
	for item in items:
		if item.matches_gender(gender):
			candidates.append(item)
	return candidates


## Picks a candidate and one of its swatches at random and applies them.
func _fill(look: CharacterLook, candidates: Array[LookItem]) -> void:
	if candidates.is_empty():
		return

	var item := candidates[rng.randi_range(0, candidates.size() - 1)]
	var swatch: LookSwatch = null
	if not item.swatches.is_empty():
		swatch = item.swatches[rng.randi_range(0, item.swatches.size() - 1)]

	look.apply(item, swatch)
