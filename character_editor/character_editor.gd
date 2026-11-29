extends Node

@onready var _family: EditorFamily = $EditorFamily
@onready var _appearance_box: AppearanceBox = %AppearanceBox
@onready var _add_member_button: AddMemberButton = %AddMember


func _ready() -> void:
	var metadata_cache := VisualMetadataCache.new()
	_appearance_box.metadata_cache = metadata_cache

	var types := CharacterType.load_all()
	if types.is_empty():
		_add_member_button.disabled = true
	else:
		_add_member_button.populate(types)
		_family.create_member(types[0])
