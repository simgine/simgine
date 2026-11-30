class_name VisualRandomizer
extends RefCounted
## Randomizes [CharacterVisual].

var rng := RandomNumberGenerator.new()


## Randomizes modifiers with [ModifierRollRule].
##
## The visual must be ready.
func randomize_modifiers(
	visual: CharacterVisual,
	modifier_params: Array[BodyModifierParams],
	gender: Character.Gender,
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
