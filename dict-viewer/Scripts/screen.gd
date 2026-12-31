extends Node

# UI
@onready var tree: Tree = $Tree
@onready var text_field: LineEdit = $LineEdit
# Confirm
@onready var color_rect: ColorRect = $Confirm_Screen/ColorRect
@onready var label: Label = $Confirm_Screen/Label
@onready var yes: Button = $Confirm_Screen/Yes
@onready var no: Button = $Confirm_Screen/No
# Warning
@onready var back_ground: ColorRect = $Warning_Screen/ColorRect
@onready var warning: Label = $Warning_Screen/Label
@onready var close: Button = $Warning_Screen/Close


# Vars
var dict: Dictionary = {}
var dict_name: String = "Example dictionary"
enum action {Add, Replace, Delete}
var undo_array: Array[Dictionary] = []
var redo_array: Array[Dictionary] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dict = {"Layer1-1": {"Layer2": {"Layer3-1": "This is unnecessary!", "Layer3-2": "Tests", "Layer3-3": "More Tests", "Layer3-4": "Even More?"}}, "Layer1-2": "Much shorter!", "Layer1-3": "Tests Again!"}
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


# Helper functions
func display_tree(dic: Dictionary, parent: TreeItem) -> void:
	for key in dic.keys():
		var item = tree.create_item(parent)
		item.set_text(0, str(key))
		if dic[key] is Dictionary:
			display_tree(dic[key], item)
		else:
			item.set_text(1, str(dic[key]))

func reset_tree(tree_obj: Tree, dic_name: String) -> void:
	tree_obj.clear()
	var root = tree_obj.create_item()
	root.set_text(0, dic_name)

func update_dict(dic: Dictionary, cur_key: String, col: int, req_act: action) -> Dictionary:
	var new_dic: Dictionary = {}
	for key in dic:
		if key == cur_key or (dic[key] is String and dic[key] == cur_key):
			match req_act:
				action.Add:
					if col == 0:
						new_dic[key] = dic[key]
						new_dic[text_field.text] = " "
					if col == 1:
						if dic[key] is String and dic[key] == " ":
							new_dic[key] = text_field.text
						elif dic[key] is Dictionary:
							new_dic[key] = update_dict(dic, dic[key].keys()[0], 0, req_act)
						else:
							new_dic[key] = {dic[key]: " ", text_field.text: " "}
				action.Replace:
					if col == 0:
						new_dic[text_field.text] = dic[key]
					if col == 1:
						new_dic[key] = text_field.text
				action.Delete:
					if col == 0:
						pass
					if col == 1:
						new_dic[key] = " "
		elif dic[key] is Dictionary:
			new_dic[key] = update_dict(dic[key], cur_key, col, req_act)
		else:
			new_dic[key] = dic[key]
	return new_dic

func replace_elem(dic: Dictionary) -> Dictionary:
	# Text of the cell to replace
	var cur_key = tree.get_selected().get_text(0)
	var col = tree.get_selected_column()
	var req_act = action.Replace
	if col > 1:
		display_warning("Cells outside of the first two columns are not supported by this application. Please remain within the supported bounds.")
		return dic

	return update_dict(dic, cur_key, col, req_act)

func add_elem(dic: Dictionary) -> Dictionary:
	var new_dic: Dictionary = {}
	
	if tree.get_selected() == tree.get_root() or tree.get_selected() == null:
		new_dic = dic
		new_dic[text_field.text] = " "
	else:
		var cur_key = tree.get_selected().get_text(0)
		var col = tree.get_selected_column()
		var req_act = action.Add
		if col > 1:
			display_warning("Cells outside of the first two columns are not supported by this application. Please remain within the supported bounds.")
			return dic
		new_dic = update_dict(dic, cur_key, col, req_act)
	
	return new_dic

func delete_elem(dic: Dictionary) -> Dictionary:
	var req_act = action.Delete
	# Search delete
	if text_field.text and not tree.get_selected():
		var result = search_matches(dic)
		var matches = result[0]
		var cols = result[1]
		var new_dict = dic
		for i in len(matches):
			new_dict = update_dict(new_dict, matches[i], int(cols[i]), req_act)
		return new_dict
		
	var cur_key = tree.get_selected().get_text(0)
	var col = tree.get_selected_column()
	if col > 1:
		display_warning("Cells outside of the first two columns are not supported by this application. Please remain within the supported bounds.")
		return dic
	
	return update_dict(dic, cur_key, col, req_act)

func search_matches(dic: Dictionary) -> Array:
	var matches: PackedStringArray = []
	var cols: PackedStringArray = []
	var perfect_match: bool = false
	for key in dic:
		# Search key for match
		var res = check_match(key)
		if res[0]:
			if res[1]:
				perfect_match = true
				return [[key], ["0"], perfect_match]
			matches.append(key)
			cols.append("0")
		if dic[key] is Dictionary:
			res = search_matches(dic[key])
			perfect_match = res[2]
			if perfect_match:
				return res
			matches.append_array(res[0])
			cols.append_array(res[1])
		elif dic[key] is String:
			res = check_match(dic[key])
			if res[0]:
				if res[1]:
					perfect_match = true
					return [[dic[key]], ["1"], perfect_match]
				matches.append(dic[key])
				cols.append("1")
	return [matches, cols, perfect_match]

func check_match(word: String) -> Array:
	var cur_letter = 0
	var perfect_match: bool = false
	if word == text_field.text:
		perfect_match = true
		return [true, perfect_match]
	for letter in word:
		if letter.to_lower() == text_field.text[cur_letter].to_lower():
			cur_letter += 1
		if cur_letter == len(text_field.text):
			return [true, perfect_match]
	return [false, perfect_match]

func find_matches(elems: PackedStringArray, dic: Dictionary) -> Dictionary:
	var temp_dict: Dictionary = {}
	for elem in elems:
		for key in dic:
			if key == elem or (dic[key] is String and dic[key] == elem):
				temp_dict[key] = dic[key]
			elif dic[key] is Dictionary:
				var copy_dict = find_matches(elems, dic[key])
				if not copy_dict.is_empty():
					temp_dict[key] = copy_dict
			else:
				pass
	return temp_dict

func display_warning(message: String) -> void:
	back_ground.visible = true
	close.visible = true
	warning.text = message
	warning.visible = true


# Button functions
func _on_replace_pressed() -> void:
	if not text_field.text:
		display_warning("Cannot replace with an empty string. Please either provide some input, or use the delete function.")
		return
	else:
		undo_array.append(dict)
	if tree.get_selected() == tree.get_root() or tree.get_selected() == null:
		dict_name = text_field.text
	else:
		dict = replace_elem(dict)
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

func _on_add_pressed() -> void:
	if not text_field.text:
		display_warning("Cannot add an empty value. Please provide some input text.")
		return
	else:
		undo_array.append(dict)
	dict = add_elem(dict)
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())
	
func _on_delete_pressed() -> void:
	if tree.get_selected():
		var cur_text = tree.get_selected().get_text(tree.get_selected_column())
		label.text = "Are you certain you want\n to delete everything under \n" + str(cur_text) + " ?"
	elif text_field.text:
		var matches: PackedStringArray = search_matches(dict)[0]
		label.text = "Are you certain you want\n to delete everything under \n" + str(matches) + " ?"
	else:
		label.text = "Are you certain you want\n to clear the current dictionary?"
	color_rect.visible = true
	label.visible = true
	yes.visible = true
	no.visible = true

func _on_search_pressed() -> void:
	if not text_field.text:
		reset_tree(tree, dict_name)
		display_tree(dict, tree.get_root())
		return
	var matches: PackedStringArray = search_matches(dict)[0]
	var temp_dict: Dictionary = find_matches(matches, dict)
	reset_tree(tree, dict_name)
	display_tree(temp_dict, tree.get_root())


# Confirm screen functions
func _on_yes_pressed() -> void:
	color_rect.visible = false
	label.visible = false
	yes.visible = false
	no.visible = false
	undo_array.append(dict)
	if not tree.get_selected() and not text_field.text:
		dict = {}
	else:
		dict = delete_elem(dict)
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

func _on_no_pressed() -> void:
	color_rect.visible = false
	label.visible = false
	yes.visible = false
	no.visible = false

func _on_undo_pressed() -> void:
	if undo_array.is_empty():
		display_warning("Cannot undo without existing history.")
		return
	redo_array.append(dict)
	dict = undo_array.pop_back()
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

func _on_redo_pressed() -> void:
	if redo_array.is_empty():
		display_warning("Cannot redo without existing history.")
		return
	undo_array.append(dict)
	dict = redo_array.pop_back()
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

func _on_close_pressed() -> void:
	back_ground.visible = false
	warning.visible = false
	close.visible = false
