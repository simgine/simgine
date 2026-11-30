class_name CharacterCatalog
extends RefCounted
## Discovers appearance content and caches it per [VisualMetadata] resource.

var _entries: Dictionary[VisualMetadata, Entry]


## Loads the entry for a ready visual, or reuses the entry for its shared metadata.
func get_or_load(visual: CharacterVisual) -> Entry:
	var metadata := visual.metadata
	var entry: Entry = _entries.get(metadata)
	if entry:
		return entry

	entry = Entry.new()
	if metadata.item_dir:
		entry.items = LookItem.load_from(metadata.item_dir)

	if metadata.modifier_dir:
		var modifiers := BodyModifier.load_from(metadata.modifier_dir)
		entry.modifiers = visual.resolve_modifiers(modifiers)
		for name in modifiers:
			var modifier := modifiers[name]
			Log.warn(
				"BodyModifier '%s' is not supported by the visual, skipping",
				modifier.resource_path,
			)

	_entries[metadata] = entry
	return entry


class Entry:
	## Available look items, grouped by slot.
	var items: Array[LookItem]

	## Supported body modifiers, grouped by category.
	var modifiers: Array[BodyModifierParams]
