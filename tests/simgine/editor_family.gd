extends TestSuite


func test_member_randomization() -> void:
	const SEED := 42
	const EYE_SCALE: BodyModifier = preload(
		"res://characters/visuals/make_human/modifiers/eyes/eye_scale_decr_incr.tres"
	)
	var catalog := TestCatalog.new()
	catalog.modifier = EYE_SCALE

	var family := EditorFamily.new()
	family.catalog = catalog
	family.randomizer.rng.seed = SEED
	add_child(family)

	var added: Array[Character]
	family.member_added.connect(
		func(member: Character) -> void:
			added.append(member),
	)

	const HUMAN: CharacterType = preload("res://characters/types/human.tres")
	family.create_member(HUMAN)
	assert_eq(added.size(), 1)
	assert_eq(catalog.entry.modifiers.size(), 1, "the eye-scale modifier should resolve")

	var character := added[0]
	var params := catalog.entry.modifiers[0]

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var expected := EYE_SCALE.roll_rule.roll(
		rng,
		character.gender,
		params.value_range,
		params.default_value,
	)

	var visual := character.visual
	var left_key := EYE_SCALE.key + visual.metadata.left_modifier_suffix
	var right_key := EYE_SCALE.key + visual.metadata.right_modifier_suffix
	assert_approx_eq(visual.get_modifier(left_key), expected)
	assert_approx_eq(visual.get_modifier(right_key), expected)


# Override loading to resolve the fixture on the ready visual without seeding
# the metadata cache or letting other modifiers consume RNG draws.
class TestCatalog extends CharacterCatalog:
	var modifier: BodyModifier
	var entry := CharacterCatalog.Entry.new()


	func get_or_load(visual: CharacterVisual) -> CharacterCatalog.Entry:
		var modifiers: Dictionary[StringName, BodyModifier] = { modifier.key: modifier }
		entry.modifiers = visual.resolve_modifiers(modifiers)
		return entry
