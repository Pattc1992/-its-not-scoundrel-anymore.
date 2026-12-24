extends Control

const TABLETOP_TEXTURE: Texture2D = preload("res://assets/alpha2/environment/tavern-tabletop-spilled-wine.webp")

func _ready() -> void:
	_build_foundation_screen()

func _build_foundation_screen() -> void:
	var background := TextureRect.new()
	background.texture = TABLETOP_TEXTURE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.018, 0.018, 0.36)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var safe_area := MarginContainer.new()
	safe_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_area.add_theme_constant_override("margin_left", 30)
	safe_area.add_theme_constant_override("margin_top", 48)
	safe_area.add_theme_constant_override("margin_right", 30)
	safe_area.add_theme_constant_override("margin_bottom", 48)
	add_child(safe_area)

	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 18)
	safe_area.add_child(content)

	var title := Label.new()
	title.text = "SPILT WINE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.88, 0.76, 0.48))
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "A new journey begins."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.94, 0.89, 0.77))
	content.add_child(subtitle)

	var note := Label.new()
	note.text = "Godot Android foundation\nApproved artwork imported locally"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 15)
	note.add_theme_color_override("font_color", Color(0.86, 0.82, 0.73))
	content.add_child(note)
