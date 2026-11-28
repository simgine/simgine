extends VBoxContainer

@export var _gender_group: ButtonGroup
@export var _animation_group: ButtonGroup

@onready var _first_name_edit: LineEdit = %FirstName
@onready var _last_name_edit: LineEdit = %LastName

@onready var _gender_buttons: Dictionary[Character.Gender, Button] = {
	Character.Gender.MALE: %Male,
	Character.Gender.FEMALE: %Female,
	Character.Gender.NON_BINARY: %NonBinary,
}
@onready var _animation_buttons: Dictionary[CharacterVisual.AnimationStyle, Button] = {
	CharacterVisual.AnimationStyle.FEMININE: %Feminine,
	CharacterVisual.AnimationStyle.MASCULINE: %Masculine,
}


func _on_current_member_changed(previous: Character, current: Character) -> void:
	if previous:
		_disconnect_character()

	_load_state(current)
	_connect_character(current)


func _disconnect_character() -> void:
	_first_name_edit.text_changed.disconnect(_set_first_name)
	_last_name_edit.text_changed.disconnect(_set_last_name)
	_gender_group.pressed.disconnect(_set_gender)
	_animation_group.pressed.disconnect(_set_animation)


func _connect_character(character: Character) -> void:
	_first_name_edit.text_changed.connect(_set_first_name.bind(character))
	_last_name_edit.text_changed.connect(_set_last_name.bind(character))
	_gender_group.pressed.connect(_set_gender.bind(character))
	_animation_group.pressed.connect(_set_animation.bind(character))


func _load_state(character: Character) -> void:
	_first_name_edit.text = character.first_name
	_last_name_edit.text = character.last_name
	_gender_buttons[character.gender].button_pressed = true
	_animation_buttons[character.visual.anim_style].button_pressed = true


func _set_first_name(value: String, character: Character) -> void:
	character.first_name = value


func _set_last_name(value: String, character: Character) -> void:
	character.last_name = value


func _set_gender(button: Button, character: Character) -> void:
	character.gender = _gender_buttons.find_key(button)


func _set_animation(button: Button, character: Character) -> void:
	character.visual.anim_style = _animation_buttons.find_key(button)
