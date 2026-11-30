class_name AppearanceBox
extends VBoxContainer
## The appearance section of the character editor.
##
## Shows the [AppearanceTabs] for each [VisualMetadata] resource and keeps
## them in sync with the member's appearance.

signal modifier_changed(key: StringName, value: float)
signal item_selected(item: LookItem, swatch: LookSwatch)
signal item_deselected(item: LookItem)

var catalog: CharacterCatalog

var _current_tabs: AppearanceTabs

## Cached tab sets for different visual configurations.
var _visual_tabs: Dictionary[VisualMetadata, AppearanceTabs]


func _load_state(member: Character) -> void:
	Log.debug("Loading appearance for '%s'", member.name)
	var visual := member.visual
	var tabs: AppearanceTabs = _visual_tabs.get(visual.metadata)
	if not tabs:
		tabs = _create_tabs(visual)
		_visual_tabs[visual.metadata] = tabs

	if _current_tabs != tabs:
		if _current_tabs:
			_current_tabs.hide()

		_current_tabs = tabs
		tabs.show()

	tabs.load_state(visual)


func _deselect_item(item: LookItem) -> void:
	_current_tabs.deselect_item(item)


func _create_tabs(visual: CharacterVisual) -> AppearanceTabs:
	const APPEARANCE_TABS := preload("res://character_editor/appearance/appearance_tabs.tscn")
	var tabs: AppearanceTabs = APPEARANCE_TABS.instantiate()

	# The tabs must be in the tree before populating,
	# since we access @onready members later.
	add_child(tabs)

	var metadata := visual.metadata
	var catalog_entry := catalog.get_or_load(visual)
	tabs.body_tabs.populate(
		catalog_entry.modifiers,
		metadata.left_modifier_suffix,
		metadata.right_modifier_suffix,
	)
	tabs.features_tabs.populate(catalog_entry.items)
	tabs.wardrobe_tabs.populate(catalog_entry.items)
	tabs.thumbnail_renderer.load_scene(metadata.thumbnail_scene_path)

	tabs.body_tabs.modifier_changed.connect(modifier_changed.emit)
	tabs.features_tabs.item_selected.connect(item_selected.emit)
	tabs.features_tabs.item_deselected.connect(item_deselected.emit)
	tabs.wardrobe_tabs.item_selected.connect(item_selected.emit)
	tabs.wardrobe_tabs.item_deselected.connect(item_deselected.emit)

	return tabs
