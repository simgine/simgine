class_name AddMemberButton
extends UpMenuButton

signal type_selected(character_type: CharacterType)


func _ready() -> void:
	super()
	get_popup().index_pressed.connect(_emit_type_selected)


func populate(types: Array[CharacterType]) -> void:
	var popup := get_popup()
	popup.clear()
	for type in types:
		Log.debug("Adding '%s' to menu", type.name)
		popup.add_item(type.name)
		popup.set_item_metadata(popup.item_count - 1, type)


func _emit_type_selected(index: int) -> void:
	var type := get_popup().get_item_metadata(index) as CharacterType
	Log.info("Selected '%s'", type.name)
	type_selected.emit(type)
