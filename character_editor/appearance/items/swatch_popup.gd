class_name SwatchPopup
extends PopupPanel
## A popup for swatch selection.

signal swatch_selected(swatch: LookSwatch)

@onready var _list: ItemList = $ItemList

## Catches clicks outside the popup so they don't reach any other controls.
var _click_catcher: Control


func clear_swatches() -> void:
	_list.clear()


## Adds a swatch to the list in the popup.
##
## A null swatch represents the item's original appearance.
func add_swatch(swatch: LookSwatch, icon: Texture2D) -> void:
	var index := _list.add_item("")
	# ItemList doesn't listen for the icon texture's changed signal when the icon
	# is passed to add_item(), but it does when assigned via set_item_icon().
	# This is probably a bug.
	_list.set_item_icon(index, icon)
	_list.set_item_tooltip(index, "Original" if swatch == null else swatch.name)
	_list.set_item_metadata(index, swatch)


## Selects given swatch in the list.
##
## A null swatch represents the item's original appearance.
func select_swatch(swatch: LookSwatch) -> void:
	for index in _list.item_count:
		if _list.get_item_metadata(index) == swatch:
			_list.select(index)
			break

	Log.warn("Unable to select missing %s", swatch)


## Centers the popup below [param icon_rect], which is in screen coordinates.
func display(icon_rect: Rect2) -> void:
	var popup_size := _calculate_size(_list.item_count)
	var popup_pos := Vector2i(
		int(icon_rect.get_center().x - popup_size.x / 2.0),
		int(icon_rect.end.y),
	)
	_show_click_catcher()

	popup(Rect2i(popup_pos, popup_size))


func _select_swatch(index: int) -> void:
	swatch_selected.emit(_list.get_item_metadata(index))
	hide()


func _calculate_size(item_count: int) -> Vector2i:
	const ROWS := 2 # Number of rows before the list scrolls.

	var icon_size := _list.get_fixed_icon_size()
	var h_separation := _list.get_theme_constant("h_separation")
	var v_separation := _list.get_theme_constant("v_separation")
	var col_width := _list.get_fixed_column_width()
	var cell := Vector2(col_width + h_separation, icon_size.y + v_separation)

	var columns := _list.get_max_columns()
	var list_size := cell * Vector2(columns, ROWS)
	if item_count > columns * ROWS:
		const SCROLL_GAP := 4
		list_size.x += _list.get_v_scroll_bar().get_minimum_size().x + SCROLL_GAP

	var list_padding := _list.get_theme_stylebox("panel").get_minimum_size()
	var popup_padding := get_theme_stylebox("panel").get_minimum_size()
	return Vector2i(list_size + list_padding + popup_padding)


## Adds a click catcher over the root window, so the click dismissing
## the popup is not passed to the controls underneath it.
func _show_click_catcher() -> void:
	assert(
		not _click_catcher,
		"The click catcher blocks outside clicks, so you can't open another popup while the current one is still open",
	)

	_click_catcher = Control.new()
	_click_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_click_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().root.add_child(_click_catcher)


func _remove_click_catcher() -> void:
	_click_catcher.queue_free()
	_click_catcher = null
