extends Node

@onready var _family: EditorFamily = $EditorFamily
@onready var _appearance_box: AppearanceBox = %AppearanceBox
@onready var _add_member_button: AddMemberButton = %AddMember


func _ready() -> void:
	var catalog := CharacterCatalog.new()
	_appearance_box.catalog = catalog
	_family.randomizer.catalog = catalog

	var types := CharacterType.load_all()
	if types.is_empty():
		_add_member_button.disabled = true
	else:
		_add_member_button.populate(types)
		_family.create_member(types[0])
