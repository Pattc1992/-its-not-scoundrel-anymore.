extends Control

# Spilt Wine — first playable combat prototype.
# Native controls are drawn over the approved background. No transitions or animations.

const BG_PATH := "" # The user-supplied game background must be imported as its own asset before use.
const ENEMY_ART := [
	"bat.webp", "snakes.webp", "wolf.webp", "cave-crawler.webp",
	"goblin.webp", "raven.webp", "ghoul.webp", "spider.webp",
	"gargoyle.webp", "fiend.webp", "headless-horseman.webp",
	"queen-of-death.webp", "devil.webp"
]
const WEAPON_ART := [
	"rock.webp", "wooden-club.webp", "hatchet.webp", "mace.webp",
	"short-sword.webp", "longsword.webp", "twin-daggers.webp",
	"battleaxe.webp", "sword-and-shield.webp"
]
const GOLD := Color("#a6a276")
const INK := Color("#17140f")
const CREAM := Color("#f4eedc")

var rng := RandomNumberGenerator.new()
var room := 1
var hp := 50
var max_hp := 50
var phase := "foes"
var enemies: Array[Dictionary] = []
var weapon: Dictionary = {}
var room_item: Dictionary = {}
var kills := 0
var initial_enemy_count := 0
var log_text := "Tap the Foes deck to reveal this room's enemies."
var background: TextureRect
var enemy_row: HBoxContainer
var draw_row: HBoxContainer
var weapon_slot: PanelContainer
var hp_label: Label
var room_label: Label
var message_label: Label
var break_button: Button
var break_armed := false
var draw_foes_button: Button
var reward_button: Button
var bag_weapons: Array = [null, null]
var bag_items: Array = [null, null, null, null]
var royal_scrolls: Dictionary = {"J": null, "Q": null, "K": null}
var armed_scroll := ""
var used_potion_this_room := false
var bag_grid: GridContainer
var scroll_buttons: Dictionary = {}

func _ready() -> void:
	rng.randomize()
	_build_interface()
	_refresh()

func _build_interface() -> void:
	background = TextureRect.new()
	if ResourceLoader.exists(BG_PATH):
		background.texture = load(BG_PATH)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var shade := ColorRect.new()
	shade.color = Color(0.035, 0.028, 0.018, 0.28)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_top = 18
	scroll.offset_right = -16
	scroll.offset_bottom = -18
	add_child(scroll)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 18)
	scroll.add_child(page)

	var header := _section(page, "Spilt Wine", "A DUNGEON CRAWLER")
	var header_row := HBoxContainer.new()
	header.add_child(header_row)
	room_label = _label("ROOM 1", 18)
	hp_label = _label("♥ 50 / 50", 18)
	header_row.add_child(room_label)
	header_row.add_spacer(false)
	header_row.add_child(hp_label)

	var actions := HBoxContainer.new()
	header.add_child(actions)
	var help := _button("?", _show_help)
	var music := _button("♫", func(): _set_message("Music toggle will be connected with the audio system."))
	var restart := _button("↻", _restart)
	actions.add_child(help)
	actions.add_child(music)
	actions.add_child(restart)

	var foes_panel := _section(page, "THE FOES", "TAP A FOE TO ATTACK")
	enemy_row = HBoxContainer.new()
	enemy_row.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_row.add_theme_constant_override("separation", 8)
	foes_panel.add_child(enemy_row)

	draw_foes_button = _button("DRAW FOES", _draw_foes)
	foes_panel.add_child(draw_foes_button)

	var draw_panel := _section(page, "THE DRAW", "ROOM REWARD")
	draw_row = HBoxContainer.new()
	draw_row.alignment = BoxContainer.ALIGNMENT_CENTER
	draw_row.add_theme_constant_override("separation", 8)
	draw_panel.add_child(draw_row)
	reward_button = _button("DRAW", _draw_reward)
	draw_panel.add_child(reward_button)

	var table := _section(page, "YOUR TABLE", "FOES DEFEATED")
	var weapon_title := _label("WEAPON", 18)
	table.add_child(weapon_title)
	weapon_slot = PanelContainer.new()
	_style_slot(weapon_slot)
	table.add_child(weapon_slot)

	var lower := HBoxContainer.new()
	lower.add_theme_constant_override("separation", 8)
	table.add_child(lower)
	for rank in ["J", "Q", "K"]:
		var scroll_button := _button("SCROLL " + rank, _toggle_scroll.bind(rank))
		scroll_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lower.add_child(scroll_button)
		scroll_buttons[rank] = scroll_button
	break_button = _button("BREAK\nSWING", _toggle_break)
	lower.add_child(break_button)

	var bag := _section(page, "BAG", "0 / 6 SLOTS")
	bag_grid = GridContainer.new()
	bag_grid.columns = 3
	bag_grid.add_theme_constant_override("h_separation", 6)
	bag_grid.add_theme_constant_override("v_separation", 6)
	bag.add_child(bag_grid)

	message_label = _label(log_text, 16)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(message_label)

func _section(parent: Node, title: String, right: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.045, 0.035, 0.16)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 9)
	panel.add_child(col)
	var headings := HBoxContainer.new()
	col.add_child(headings)
	headings.add_child(_label(title, 19))
	headings.add_spacer(false)
	headings.add_child(_label(right, 11))
	return col

func _style_slot(panel: PanelContainer) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.02, 0.02, 0.65)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)

func _label(value: String, size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", CREAM)
	return label

func _button(value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(76, 54)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", CREAM)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.065, 0.055, 0.9)
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.pressed.connect(action)
	return button

func _draw_foes() -> void:
	if phase != "foes":
		return
	enemies.clear()
	var count := 1 if room == 1 else (2 if room == 2 else rng.randi_range(1, 3))
	for i in range(count):
		var tier := "easy"
		if room > 5:
			var medium_chance := float(room - 5) / 15.0
			if room >= 20 or rng.randf() < medium_chance:
				tier = "medium"
		var value := rng.randi_range(2, 5) if room == 1 else (rng.randi_range(2, 6) if room == 2 else (rng.randi_range(2, 6) if tier == "easy" else rng.randi_range(7, 11)))
		var art := ENEMY_ART[rng.randi_range(0, ENEMY_ART.size() - 1)]
		var suit := "♠" if rng.randf() < 0.5 else "♣"
		enemies.append({"name": art.get_basename().replace("-", " ").capitalize(), "art": art, "hp": value, "max_hp": value, "atk": value, "tier": tier, "trait": ("IRON" if suit == "♠" else "BRUTAL") if tier == "medium" else "", "suit": suit})
	initial_enemy_count = count
	kills = 0
	used_potion_this_room = false
	phase = "draw"
	log_text = "%d foe(s) appeared. Draw a room reward." % count
	_refresh()

func _draw_reward() -> void:
	if phase != "draw":
		return
	if room == 1:
		var val := rng.randi_range(6, 8)
		weapon = _make_weapon(val)
		log_text = "Starter weapon drawn: %d damage." % val
	else:
		var roll := rng.randf() * 100.0
		if roll < 30:
			weapon = _make_weapon(rng.randi_range(4 + mini(3, int(room / 8)), 10))
			log_text = "Weapon reward drawn."
		elif roll < 60:
			room_item = {"kind": "potion", "value": rng.randi_range(5, 11)}
			log_text = "Potion reward: restore %d HP." % room_item.value
		elif roll < 70:
			room_item = {"kind": "mystery"}
			log_text = "Mystery reward drawn."
		elif roll < 76:
			hp = mini(max_hp, hp + 10)
			log_text = "Red Ace: +10 HP."
		elif roll < 82:
			hp = mini(max_hp + 60, hp + 50)
			max_hp = maxi(max_hp, hp)
			log_text = "Joker: +50 HP buffer (maximum may rise by 60)."
		else:
			log_text = "No reward this draw."
	phase = "combat"
	_refresh()

func _make_weapon(value: int) -> Dictionary:
	return {"kind": "weapon", "value": value, "dur": clampi(roundi(float(value) / 2.0) + 1, 2, 6), "art": WEAPON_ART[rng.randi_range(0, WEAPON_ART.size() - 1)]}

func _attack(index: int) -> void:
	if phase != "combat" or index < 0 or index >= enemies.size():
		return
	var foe: Dictionary = enemies[index]
	var damage := 2 if weapon.is_empty() else int(weapon.value)
	var pierce := false
	var heal_bonus := 0
	if armed_scroll != "" and not royal_scrolls[armed_scroll].is_empty():
		if armed_scroll == "J":
			damage += 4
			pierce = true
		elif armed_scroll == "Q":
			heal_bonus = 6
		elif armed_scroll == "K":
			damage += 8
		royal_scrolls[armed_scroll] = null
		armed_scroll = ""
	var shattered := false
	if break_armed and not weapon.is_empty() and int(weapon.dur) == 1:
		damage = int(weapon.value)
		weapon.clear()
		break_armed = false
		shattered = true
	elif not weapon.is_empty():
		weapon.dur = int(weapon.dur) - 1
		if int(weapon.dur) <= 0:
			weapon.clear()
			shattered = true
	if foe.trait == "IRON" and not pierce:
		damage = maxi(1, damage - 2)
	foe.hp = int(foe.hp) - damage
	if heal_bonus > 0:
		hp = mini(max_hp, hp + heal_bonus)
	if int(foe.hp) <= 0:
		enemies.remove_at(index)
		kills += 1
		log_text = "Defeated %s for %d damage." % [foe.name, damage]
	else:
		var enraged := foe.trait == "BRUTAL" and float(foe.hp) < float(foe.max_hp) / 2.0
		var incoming := int(foe.atk) + (2 if enraged else 0)
		hp -= incoming
		log_text = "Hit %s for %d. Counterattack: %d damage%s." % [foe.name, damage, incoming, " (ENRAGED)" if enraged else ""]
	if hp <= 0:
		hp = 0
		phase = "gameover"
		log_text = "You fell in Room %d. Restart to try again." % room
	elif shattered:
		log_text += " Your weapon shattered."
	if enemies.is_empty() or kills >= (1 if initial_enemy_count <= 1 else 2):
		_auto_loot()
		if room % 5 == 0:
			phase = "treasure"
			log_text += " Treasure room! Claim your reward."
		else:
			phase = "room_clear"
			log_text += " Room cleared."
	_refresh()

func _toggle_break() -> void:
	if weapon.is_empty() or int(weapon.dur) != 1 or phase != "combat":
		return
	break_armed = not break_armed
	log_text = "Break Swing armed." if break_armed else "Break Swing cancelled."
	_refresh()

func _advance_room() -> void:
	if phase == "treasure":
		if room >= 20:
			phase = "complete"
			log_text = "All 20 rooms cleared. Ruthless mode unlocks in a future update."
			_refresh()
			return
		room += 1
		phase = "foes"
		enemies.clear()
		room_item.clear()
		initial_enemy_count = 0
		kills = 0
		log_text = "Treasure claimed. Room %d begins." % room
		_refresh()
		return
	if phase != "room_clear":
		return
	if room >= 20:
		phase = "complete"
		log_text = "All 20 rooms cleared. Ruthless mode unlocks in a future update."
	else:
		room += 1
		phase = "foes"
		enemies.clear()
		room_item.clear()
		initial_enemy_count = 0
		kills = 0
		log_text = "Room %d. Draw the foes." % room
	_refresh()

func _restart() -> void:
	room = 1
	hp = 50
	max_hp = 50
	phase = "foes"
	enemies.clear()
	weapon.clear()
	room_item.clear()
	kills = 0
	initial_enemy_count = 0
	break_armed = false
	log_text = "New run. Tap the Foes deck."
	_refresh()

func _auto_loot() -> void:
	if not room_item.is_empty():
		if room_item.get("kind") == "weapon":
			var wi := bag_weapons.find(null)
			if wi >= 0:
				bag_weapons[wi] = room_item.duplicate(true)
		else:
			var ii := bag_items.find(null)
			if ii >= 0:
				bag_items[ii] = room_item.duplicate(true)
		room_item.clear()
	if room % 5 == 0:
		var ranks := ["J", "Q", "K"]
		var rank: String = ranks[rng.randi_range(0, 2)]
		var w := _make_weapon(rng.randi_range(6 + mini(3, int(room / 10)), 11))
		if bag_weapons.find(null) >= 0:
			bag_weapons[bag_weapons.find(null)] = w
		royal_scrolls[rank] = {"name": {"J":"Scroll of the Pierce","Q":"Scroll of the Lifebringer","K":"Scroll of the Executioner"}[rank]}
		var potion := {"kind":"potion","value":rng.randi_range(7,13)}
		if bag_items.find(null) >= 0:
			bag_items[bag_items.find(null)] = potion

func _toggle_scroll(rank: String) -> void:
	if royal_scrolls[rank] == null:
		return
	armed_scroll = "" if armed_scroll == rank else rank
	log_text = "Scroll %s armed for your next attack." % rank if armed_scroll != "" else "Scroll disarmed."
	_refresh()

func _show_help() -> void:
	_set_message("Tap DRAW FOES, then DRAW for a reward. Tap an enemy to attack. Weapons lose durability after each strike. This is an early combat test, not the complete ruleset.")

func _set_message(value: String) -> void:
	log_text = value
	_refresh()

func _refresh() -> void:
	if not is_node_ready() or enemy_row == null:
		return
	room_label.text = "ROOM %d" % room
	hp_label.text = "♥ %d / %d" % [hp, max_hp]
	message_label.text = log_text
	draw_foes_button.text = "DRAW FOES" if phase == "foes" else "FOES REVEALED"
	draw_foes_button.disabled = phase != "foes"
	reward_button.text = "DRAW REWARD" if phase == "draw" else "REWARD DRAWN"
	reward_button.disabled = phase != "draw"
	for child in enemy_row.get_children():
		child.queue_free()
	for i in range(enemies.size()):
		var foe: Dictionary = enemies[i]
		var button := _button("%s\\nHP %d / %d\\nATK %d" % [foe.name, foe.hp, foe.max_hp, foe.atk], _attack.bind(i))
		button.custom_minimum_size = Vector2(105, 150)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var enemy_texture_path := "res://assets/alpha2/cards/enemies/" + str(foe.art)
		if ResourceLoader.exists(enemy_texture_path):
			button.icon = load(enemy_texture_path)
			button.expand_icon = true
			button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		enemy_row.add_child(button)
	for child in draw_row.get_children():
		child.queue_free()
	if not room_item.is_empty() and room_item.get("kind") == "potion":
		draw_row.add_child(_button("POTION\\n+%d HP" % room_item.value, _claim_potion))
	elif not room_item.is_empty():
		draw_row.add_child(_button(str(room_item.get("kind","ITEM")).to_upper(), _claim_special_item))
	elif phase == "treasure":
		draw_row.add_child(_button("TREASURE\\nNEXT ROOM", _advance_room))
	if phase == "room_clear":
		draw_row.add_child(_button("NEXT ROOM", _advance_room))
	elif phase == "complete":
		draw_row.add_child(_button("RUN COMPLETE", func(): _set_message("You completed the base 20-room run.")))
	for child in weapon_slot.get_children():
		child.queue_free()
	var weapon_label := _label("UNARMED — FISTS: 2 DMG" if weapon.is_empty() else "WEAPON — %d DMG  |  DURABILITY %d" % [weapon.value, weapon.dur], 16)
	weapon_slot.add_child(weapon_label)
	for rank in ["J", "Q", "K"]:
		scroll_buttons[rank].disabled = royal_scrolls[rank] == null
		scroll_buttons[rank].text = ("▶ " if armed_scroll == rank else "") + (rank + " — READY" if royal_scrolls[rank] != null else rank + " — EMPTY")
	for child in bag_grid.get_children():
		child.queue_free()
	for i in range(6):
		var slot_button: Button
		if i < 2:
			var weapon_item = bag_weapons[i]
			slot_button = _button("WEAPON\\nEMPTY" if weapon_item == null else "WEAPON\\n%d DMG" % weapon_item.value, _equip_bag_weapon.bind(i))
		else:
			var bag_item = bag_items[i - 2]
			slot_button = _button("ITEM\\nEMPTY" if bag_item == null else str(bag_item.get("kind","ITEM")).to_upper() + "\\nUSE", _use_bag_item.bind(i - 2))
		slot_button.custom_minimum_size = Vector2(88, 68)
		bag_grid.add_child(slot_button)
	break_button.disabled = weapon.is_empty() or int(weapon.dur) != 1 or phase != "combat"
	break_button.text = "BREAK SWING\\nARMED" if break_armed else "BREAK SWING"

func _claim_special_item() -> void:
	if room_item.is_empty():
		return
	var kind: String = str(room_item.get("kind", ""))
	if kind == "ace":
		hp = mini(max_hp, hp + 10)
		log_text = "Red Ace: +10 HP."
	elif kind == "joker":
		max_hp = maxi(max_hp, 60)
		hp = mini(60, hp + 10)
		log_text = "Joker: maximum HP raised to 60 and +10 HP."
	elif kind == "mystery":
		if rng.randf() < 0.5:
			hp = mini(max_hp, hp + 7)
			log_text = "Mystery blessed tonic: +7 HP."
		else:
			hp = maxi(1, hp - 4)
			log_text = "Mystery cursed trap: -4 HP."
	room_item.clear()
	_refresh()

func _claim_potion() -> void:
	if room_item.is_empty() or room_item.kind != "potion":
		return
	if used_potion_this_room:
		var slot := bag_items.find(null)
		if slot >= 0:
			bag_items[slot] = room_item.duplicate(true)
			log_text = "Potion limit reached. Stashed in Bag."
			room_item.clear()
		else:
			log_text = "Bag item slots are full."
	else:
		hp = mini(max_hp, hp + int(room_item.value))
		used_potion_this_room = true
		log_text = "Potion used. HP restored."
		room_item.clear()
	_refresh()

func _equip_bag_weapon(index: int) -> void:
	if index < 0 or index >= bag_weapons.size() or bag_weapons[index] == null:
		return
	var old = weapon
	weapon = bag_weapons[index]
	bag_weapons[index] = old if not old.is_empty() else null
	break_armed = false
	log_text = "Swapped weapon from Bag."
	_refresh()

func _use_bag_item(index: int) -> void:
	if index < 0 or index >= bag_items.size() or bag_items[index] == null:
		return
	var item: Dictionary = bag_items[index]
	match item.get("kind",""):
		"potion":
			hp = mini(max_hp, hp + int(item.value))
			log_text = "Bag potion used."
		"ace":
			hp = mini(max_hp, hp + 10)
			log_text = "Red Ace: +10 HP."
		"mystery":
			if rng.randf() < 0.5:
				hp = mini(max_hp, hp + 7)
				log_text = "Mystery blessed tonic: +7 HP."
			else:
				hp = maxi(1, hp - 4)
				log_text = "Mystery cursed trap: -4 HP."
		"joker":
			max_hp = maxi(max_hp, 60)
			hp = mini(60, hp + 10)
			log_text = "Joker: maximum HP raised to 60 and +10 HP."
		bag_items[index] = null
	_refresh()
