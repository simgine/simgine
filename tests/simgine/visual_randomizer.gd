extends TestSuite


func test_one_piece_precedence() -> void:
	var top_slot := LookSlot.new()
	var bottom_slot := LookSlot.new()
	var full_slot := LookSlot.new()
	full_slot.conflicts = [top_slot, bottom_slot]

	var top := LookItem.new()
	top.slot = top_slot
	var bottom := LookItem.new()
	bottom.slot = bottom_slot
	var full := LookItem.new()
	full.slot = full_slot

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([top, bottom, full])

	var character := _create_human(Character.Gender.MALE)
	randomizer.randomize(character)
	var look := character.visual.look
	assert_eq(
		look.get_item(full_slot),
		full,
		"the full-body slot is processed last and its item overrides the separates",
	)
	assert(not look.get_item(top_slot))
	assert(not look.get_item(bottom_slot))


func test_gender_filtering() -> void:
	var top_slot := LookSlot.new()
	var bottom_slot := LookSlot.new()

	var male_top := LookItem.new()
	male_top.slot = top_slot
	male_top.gender = LookItem.Gender.MALE

	var female_bottom := LookItem.new()
	female_bottom.slot = bottom_slot
	female_bottom.gender = LookItem.Gender.FEMALE

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([male_top, female_bottom])

	var female := _create_human(Character.Gender.FEMALE)
	randomizer.randomize(female)
	assert(not female.visual.look.get_item(top_slot))
	assert_eq(female.visual.look.get_item(bottom_slot), female_bottom)

	var male := _create_human(Character.Gender.MALE)
	randomizer.randomize(male)
	assert_eq(male.visual.look.get_item(top_slot), male_top)
	assert(not male.visual.look.get_item(bottom_slot))

	var non_binary := _create_human(Character.Gender.NON_BINARY)
	randomizer.randomize(non_binary)
	assert_eq(non_binary.visual.look.get_item(top_slot), male_top)
	assert_eq(non_binary.visual.look.get_item(bottom_slot), female_bottom)


func test_clear_unrefilled_slots() -> void:
	var hat_slot := LookSlot.new()
	hat_slot.rand_chance = { LookSlot.GenderMatch.ANY: 0.0 } # Set the chance to zero to force the miss.

	var hat := LookItem.new()
	hat.slot = hat_slot

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([hat])

	var character := _create_human(Character.Gender.MALE)
	character.visual.look.apply(hat)
	randomizer.randomize(character)
	assert(not character.visual.look.get_item(hat_slot))


func test_permanent_slots() -> void:
	var skin_slot := LookSlot.new()
	skin_slot.permanent = true
	skin_slot.rand_chance = { LookSlot.GenderMatch.ANY: 0.0 } # Force a miss to verify the chance is ignored.

	var skin := LookItem.new()
	skin.slot = skin_slot

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([skin])

	var character := _create_human(Character.Gender.MALE)
	randomizer.randomize(character)
	assert_eq(character.visual.look.get_item(skin_slot), skin)


func test_gender_based_chance() -> void:
	var slot := LookSlot.new()
	slot.rand_chance = {
		LookSlot.GenderMatch.FEMALE: 1.0,
		LookSlot.GenderMatch.MALE: 0.0,
		LookSlot.GenderMatch.ANY: 1.0,
	}

	var item := LookItem.new()
	item.slot = slot

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([item])

	var female := _create_human(Character.Gender.FEMALE)
	randomizer.randomize(female)
	assert_eq(female.visual.look.get_item(slot), item)

	var male := _create_human(Character.Gender.MALE)
	randomizer.randomize(male)
	assert(not male.visual.look.get_item(slot))

	var non_binary := _create_human(Character.Gender.NON_BINARY)
	randomizer.randomize(non_binary)
	assert_eq(non_binary.visual.look.get_item(slot), item)


func test_swatch_randomization() -> void:
	var hair_slot := LookSlot.new()
	var swatch := LookSwatch.new()
	var hair := LookItem.new()
	hair.slot = hair_slot
	hair.swatches.append(swatch)

	var randomizer := VisualRandomizer.new()
	randomizer.catalog = TestCatalog.from_items([hair])

	var character := _create_human(Character.Gender.MALE)
	randomizer.randomize(character)
	var look := character.visual.look
	assert_eq(look.get_item(hair_slot), hair)
	assert_eq(look.get_swatch(hair), swatch)


func test_modifier_randomization() -> void:
	const SEED := 42
	const EYE_SCALE: BodyModifier = preload(
		"res://characters/visuals/make_human/modifiers/eyes/eye_scale_decr_incr.tres"
	)

	var character := _create_human(Character.Gender.FEMALE)
	add_child(character)

	var catalog := TestCatalog.from_modifiers(character.visual, [EYE_SCALE])
	var randomizer := VisualRandomizer.new()
	randomizer.catalog = catalog
	randomizer.rng.seed = SEED
	randomizer.randomize(character)

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var params := catalog.entry.modifiers[0]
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


static func _create_human(gender: Character.Gender) -> Character:
	const HUMAN: CharacterType = preload("res://characters/types/human.tres")
	var character := HUMAN.create()
	character.gender = gender
	return character


class TestCatalog extends CharacterCatalog:
	var entry := CharacterCatalog.Entry.new()


	func get_or_load(_visual: CharacterVisual) -> CharacterCatalog.Entry:
		return entry


	static func from_items(items: Array[LookItem]) -> TestCatalog:
		var by_slot: Dictionary[LookSlot, Array]
		for item in items:
			by_slot.get_or_add(item.slot, [] as Array[LookItem]).append(item)

		var catalog := TestCatalog.new()
		catalog.entry.items = by_slot
		return catalog


	static func from_modifiers(
		visual: CharacterVisual,
		modifiers: Array[BodyModifier],
	) -> TestCatalog:
		var by_key: Dictionary[StringName, BodyModifier]
		for modifier in modifiers:
			by_key[modifier.key] = modifier

		var catalog := TestCatalog.new()
		catalog.entry.modifiers = visual.resolve_modifiers(by_key)
		return catalog
