extends VBoxContainer

signal gender_changed(value: Character.Gender)
signal animation_style_changed(value: CharacterVisual.AnimationStyle)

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


func _ready() -> void:
	for gender in _gender_buttons:
		_gender_buttons[gender].pressed.connect(gender_changed.emit.bind(gender))
	for style in _animation_buttons:
		_animation_buttons[style].pressed.connect(animation_style_changed.emit.bind(style))


func _load_state(character: Character) -> void:
	_first_name_edit.text = character.first_name
	_last_name_edit.text = character.last_name
	_gender_buttons[character.gender].button_pressed = true
	_animation_buttons[character.visual.anim_style].button_pressed = true
