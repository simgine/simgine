class_name AppearanceBox
extends VBoxContainer
## The appearance section of the character editor.
##
## Shows the [AppearanceTabs] for each [CharacterVisual] type and keeps
## them in sync with the member's appearance.

signal modifier_changed(key: StringName, value: float)
signal item_selected(item: LookItem, swatch: LookSwatch)
signal item_deselected(item: LookItem)

var metadata_cache: VisualMetadataCache

var _current_tabs: AppearanceTabs

## Cached tab sets for different [CharacterVisual] types.
var _visual_tabs: Dictionary[GDScript, AppearanceTabs]


func _load_state(member: Character) -> void:
	Log.debug("Loading appearance for '%s'", member.name)
	var visual := member.visual
	var key: GDScript = visual.get_script()
	if not _visual_tabs.has(key):
		_visual_tabs[key] = _create_tabs(metadata_cache.get_or_load(visual))

	var tabs := _visual_tabs[key]
	if _current_tabs != tabs:
		if _current_tabs:
			_current_tabs.hide()

		_current_tabs = tabs
		tabs.show()

	tabs.load_state(visual)


func _deselect_item(item: LookItem) -> void:
	_current_tabs.deselect_item(item)


func _create_tabs(metadata: CharacterVisual.Metadata) -> AppearanceTabs:
	const APPEARANCE_TABS := preload("res://character_editor/appearance/appearance_tabs.tscn")
	var tabs: AppearanceTabs = APPEARANCE_TABS.instantiate()

	# The tabs must be in the tree before populating,
	# since we access @onready members later.
	add_child(tabs)

	tabs.body_tabs.populate(
		metadata.modifiers,
		metadata.left_modifier_suffix,
		metadata.right_modifier_suffix,
	)
	tabs.features_tabs.populate(metadata.items)
	tabs.wardrobe_tabs.populate(metadata.items)
	tabs.thumbnail_renderer.load_scene(metadata.thumbnail_scene_path)

	tabs.body_tabs.modifier_changed.connect(modifier_changed.emit)
	tabs.features_tabs.item_selected.connect(item_selected.emit)
	tabs.features_tabs.item_deselected.connect(item_deselected.emit)
	tabs.wardrobe_tabs.item_selected.connect(item_selected.emit)
	tabs.wardrobe_tabs.item_deselected.connect(item_deselected.emit)

	return tabs
