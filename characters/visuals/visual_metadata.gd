class_name VisualMetadata
extends Resource
## Metadata for [CharacterVisual]

## Directory to recursively search for [LookItem] resources.
@export_dir var item_dir: String

## Directory to recursively search for [BodyModifier] resources.
@export_dir var modifier_dir: String

## Directory to recursively search for [Pose] resources.
@export_dir var pose_dir: String

## Identifier used to match compatible [AnimationClip]s.
@export var skeleton_profile: StringName

## Suffix appended to a modifier's base key to address its left-side value.
@export var left_modifier_suffix: StringName

## Suffix appended to a modifier's base key to address its right-side value.
@export var right_modifier_suffix: StringName

## Scene used to preview [LookItem]s.
##
## Its root must be a [CharacterVisual].
@export_file("*.tscn") var thumbnail_scene_path: String
