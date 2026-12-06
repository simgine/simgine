@tool
class_name LookItem
extends Resource
## An appearance item, such as clothing, hair, or eyes, displayed by
## [CharacterVisual].
##
## Holds only metadata and a path to the visual asset, so actual assets are
## loaded on instantiation.

enum Gender {
	UNISEX,
	FEMALE,
	MALE,
}

## Directory with where to search for swatches.
const _SWATCHES_DIR := "swatches"

## Display name.
@export var name: String

## License under which the asset is released.
@export var license: String

## Author of the asset.
@export var author: String

## The gender this item is intended for.
@export var gender: Gender

## Descriptors such as `denim` or `curly`.
##
## Shouldn't duplicate information from [member gender] or [member outfit_categories].
@export var tags: PackedStringArray

## Outfit categories in which the item is shown by default.
##
## An empty list means the item is displayed for all categories.
@export var outfit_categories: Array[OutfitCategory]

## Occupied slot.
##
## Items without a slot are skipped at load time.
@export var slot: LookSlot

## Visual asset to load.
##
## Supported resource types depend on the [CharacterVisual] implementation.
@export_file var asset_path: String

## Alternative asset variants.
##
## Loaded lazily on first access in from [constant _SWATCHES_DIR] relative
## to this resource path.
var swatches: Array[LookSwatch]:
	get = _get_swatches

var _swatches_loaded: bool


## Returns whether the items occupy conflicting slots.
func conflicts_with(other: LookItem) -> bool:
	if not other:
		return false

	return slot.conflicts_with(other.slot)


## Returns whether the item suits a character of the given gender.
##
## Unisex items suit anyone, and a non-binary character suits any item.
func matches_gender(character_gender: Character.Gender) -> bool:
	if gender == Gender.UNISEX or character_gender == Character.Gender.NON_BINARY:
		return true

	if character_gender == Character.Gender.FEMALE:
		return gender == Gender.FEMALE
	return gender == Gender.MALE


## Loads all items in the given directory recursively.
##
## [constant _SWATCHES_DIR] will be ignored. Slots and the items within each
## slot are sorted by name.
static func load_from(dir: String) -> Dictionary[LookSlot, Array]:
	var items: Array[LookItem]
	_load_recursively(dir, items)
	items.sort_custom(_sort_by_slot_and_name)
	return _group_by_slot(items)


func _get_swatches() -> Array[LookSwatch]:
	if _swatches_loaded:
		return swatches

	_swatches_loaded = true
	if resource_path and not is_built_in():
		var dir := resource_path.get_base_dir().path_join(_SWATCHES_DIR)
		swatches = LookSwatch.load_from(dir)

	return swatches


static func _load_recursively(dir_path: String, items: Array[LookItem]) -> void:
	for entry in ResourceLoader.list_directory(dir_path):
		var path := dir_path.path_join(entry)

		if entry.ends_with("/"):
			if entry != _SWATCHES_DIR + "/":
				_load_recursively(path, items)
			continue

		if entry.get_extension() not in ["tres", "res"]:
			continue

		var item := ResourceLoader.load(path) as LookItem
		if not item:
			Log.warn("Loaded resource '%s' is not a LookItem, skipping", path)
		elif not item.slot:
			Log.warn("'%s' has no slot, skipping", path)
		else:
			items.append(item)


static func _sort_by_slot_and_name(a: LookItem, b: LookItem) -> bool:
	if a.slot != b.slot:
		return a.slot.name.naturalnocasecmp_to(b.slot.name) < 0

	return a.name.naturalnocasecmp_to(b.name) < 0


static func _group_by_slot(items: Array[LookItem]) -> Dictionary[LookSlot, Array]:
	var slot_items: Dictionary[LookSlot, Array]
	for item in items:
		slot_items.get_or_add(item.slot, [] as Array[LookItem]).append(item)
	return slot_items


func _to_string() -> String:
	return "LookItem('%s', '%s')" % [name, asset_path]
