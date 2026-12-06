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

	var look := CharacterLook.new()
	_randomize(look, [top, bottom, full], Character.Gender.MALE)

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

	var female_look := CharacterLook.new()
	_randomize(female_look, [male_top, female_bottom], Character.Gender.FEMALE)
	assert(not female_look.get_item(top_slot))
	assert_eq(female_look.get_item(bottom_slot), female_bottom)

	var male_look := CharacterLook.new()
	_randomize(male_look, [male_top, female_bottom], Character.Gender.MALE)
	assert_eq(male_look.get_item(top_slot), male_top)

	var non_binary_look := CharacterLook.new()
	_randomize(non_binary_look, [male_top, female_bottom], Character.Gender.NON_BINARY)
	assert_eq(non_binary_look.get_item(top_slot), male_top)
	assert_eq(non_binary_look.get_item(bottom_slot), female_bottom)


func test_clear_unrefilled_slots() -> void:
	var hat_slot := LookSlot.new()
	hat_slot.rand_chance = 0.0 # Set the chance to zero to force the miss.

	var hat := LookItem.new()
	hat.slot = hat_slot

	var look := CharacterLook.new()
	look.apply(hat)
	assert_eq(look.get_item(hat_slot), hat)

	_randomize(look, [hat], Character.Gender.MALE)
	assert(not look.get_item(hat_slot))


func test_permanent_slots() -> void:
	var skin_slot := LookSlot.new()
	skin_slot.permanent = true
	skin_slot.rand_chance = 0.0 # Force a miss to verify the chance is ignored.
	var skin := LookItem.new()
	skin.slot = skin_slot

	var look := CharacterLook.new()
	_randomize(look, [skin], Character.Gender.MALE)
	assert_eq(look.get_item(skin_slot), skin)


func test_swatch_randomization() -> void:
	var hair_slot := LookSlot.new()
	var swatch := LookSwatch.new()
	var hair := LookItem.new()
	hair.slot = hair_slot
	hair.swatches.append(swatch)

	var look := CharacterLook.new()
	_randomize(look, [hair], Character.Gender.MALE)

	assert_eq(look.get_item(hair_slot), hair)
	assert_eq(look.get_swatch(hair), swatch)


static func _randomize(
	look: CharacterLook,
	items: Array[LookItem],
	gender: Character.Gender,
) -> void:
	var grouped: Dictionary[LookSlot, Array]
	for item in items:
		grouped.get_or_add(item.slot, [] as Array[LookItem]).append(item)

	VisualRandomizer.new().randomize_items(look, grouped, gender)
