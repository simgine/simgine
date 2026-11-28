class_name Character
extends Node3D

enum Gender {
	FEMALE,
	MALE,
	NON_BINARY,
}

@export var visual: CharacterVisual

var first_name: String
var last_name: String
var gender: Gender
