extends TestSuite

const EYES := preload(
	"res://characters/visuals/make_human/items/eyes/high_poly_eye/high_poly_eyes.tres"
)

const PONYTAIL := preload(
	"res://characters/visuals/make_human/items/hair/ponytail01/ponytail01.tres"
)
const BRAID := preload("res://characters/visuals/make_human/items/hair/braid01/braid01.tres")
const PONYTAIL_BLACK := preload(
	"res://characters/visuals/make_human/items/hair/ponytail01/swatches/dariush086_ponytail01_black/dariush086_ponytail01_black.tres"
)


func test_replace_item() -> void:
	var look := CharacterLook.new()
	look.apply(BRAID)

	var events: Array[Array]
	look.item_removed.connect(
		func(item: LookItem) -> void:
			events.append(["removed", item]),
	)
	look.item_applied.connect(
		func(item: LookItem, swatch: LookSwatch) -> void:
			assert_eq(swatch, look.get_swatch(item), "the swatch is stored before the signal")
			events.append(["applied", item, swatch]),
	)

	look.apply(PONYTAIL, PONYTAIL_BLACK)

	assert_eq(events, [["removed", BRAID], ["applied", PONYTAIL, PONYTAIL_BLACK]])
	assert_eq(look.items, { PONYTAIL: PONYTAIL_BLACK })


func test_replace_conflicting_items() -> void:
	var conflicting := LookItem.new()
	conflicting.slot = LookSlot.new()
	conflicting.slot.conflicts.append(BRAID.slot)

	var look := CharacterLook.new()
	look.apply(conflicting)
	look.apply(BRAID)

	assert_eq(look.items, { BRAID: null })


func test_item_validation() -> void:
	var selection: Dictionary[LookItem, LookSwatch]
	selection[null] = PONYTAIL_BLACK
	selection[PONYTAIL] = PONYTAIL_BLACK
	selection[BRAID] = PONYTAIL_BLACK

	var look := CharacterLook.new()
	var swatches: Array[LookSwatch]
	look.item_applied.connect(
		func(_item: LookItem, swatch: LookSwatch) -> void:
			swatches.append(swatch),
	)

	expect_warning("Ignoring an invalid")
	expect_warning("does not belong to")
	look.items = selection

	assert_eq(look.items, { BRAID: null }, "the later item wins without the foreign swatch")
	assert_eq(swatches, [PONYTAIL_BLACK, null], "the signal reports only actually applied swatches")


func test_swatch_changes() -> void:
	var look := CharacterLook.new()
	look.apply(PONYTAIL)

	var changes: Array[LookSwatch]
	look.item_applied.connect(
		func(_item: LookItem, swatch: LookSwatch) -> void:
			changes.append(swatch),
	)
	look.item_removed.connect(
		func(_item: LookItem) -> void:
			panic("The item was detached"),
	)

	look.apply(PONYTAIL, PONYTAIL_BLACK)
	assert_eq(look.get_swatch(PONYTAIL), PONYTAIL_BLACK)
	assert_eq(changes, [PONYTAIL_BLACK])

	look.apply(PONYTAIL, PONYTAIL_BLACK)
	assert_eq(changes, [PONYTAIL_BLACK], "applying the same swatch is a no-op")

	look.apply(PONYTAIL, null)
	assert_eq(look.get_swatch(PONYTAIL), null)
	assert_eq(changes, [PONYTAIL_BLACK, null])


func test_remove_item() -> void:
	var look := CharacterLook.new()
	look.apply(PONYTAIL)
	look.apply(EYES)

	var removed: Array[LookItem]
	look.item_removed.connect(
		func(item: LookItem) -> void:
			removed.append(item),
	)

	look.remove(PONYTAIL)

	assert_eq(look.items, { EYES: null })
	assert_eq(removed, [PONYTAIL])


func test_clear_items() -> void:
	var look := CharacterLook.new()
	look.apply(PONYTAIL)
	look.apply(EYES)

	var removed: Array[LookItem]
	look.item_removed.connect(
		func(item: LookItem) -> void:
			removed.append(item),
	)

	look.items = { }

	assert(look.items.is_empty())
	assert_eq(removed, [PONYTAIL, EYES])


func test_save_restore() -> void:
	var look := CharacterLook.new()
	look.apply(PONYTAIL, PONYTAIL_BLACK)
	look.apply(EYES)

	var file := FileAccess.create_temp(FileAccess.READ, "character_look", "tres")
	var path := file.get_path_absolute()
	assert_eq(ResourceSaver.save(look, path), OK)

	var saved := ResourceLoader.load(path) as CharacterLook
	assert_eq(saved.items, { PONYTAIL: PONYTAIL_BLACK, EYES: null })
