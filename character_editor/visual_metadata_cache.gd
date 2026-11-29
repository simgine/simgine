class_name VisualMetadataCache
extends RefCounted

var _by_script: Dictionary[GDScript, CharacterVisual.Metadata]


func get_or_load(visual: CharacterVisual) -> CharacterVisual.Metadata:
	var key: GDScript = visual.get_script()
	if not _by_script.has(key):
		_by_script[key] = visual.load_metadata()
	return _by_script[key]
