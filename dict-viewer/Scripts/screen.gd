extends Node

# UI
@onready var tree: Tree = $Tree
@onready var text_field: LineEdit = $LineEdit
# Confirm
@onready var color_rect: ColorRect = $Confirm_Screen/ColorRect
@onready var label: Label = $Confirm_Screen/Label
@onready var yes: Button = $Confirm_Screen/Yes
@onready var no: Button = $Confirm_Screen/No

# Vars
var dict: Dictionary = {}
var dict_name: String = "Example dictionary"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dict = {"Layer1-1": {"Layer2": {"Layer3": "This is unnecessary!"}}, "Layer1-2": "Much shorter!"}
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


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

func edit_dict(dic: Dictionary) -> Dictionary:
	# new_dic holds the updated copy of dict and will be used to replace dict at the end
	var new_dic: Dictionary = {}
	# Text of the cell to replace
	var cur_key = tree.get_selected().get_text(0)
	var col = tree.get_selected_column()
	# Find the key in dict
	for key in dic:
		# Match
		if key == cur_key:
			# If col == 0, rename the key
			# If col == 1, reasign the value of the key
			if col == 0:
				new_dic[text_field.text] = dic[key]
			if col == 1:
				new_dic[key] = text_field.text
		# Recursively continue searching
		elif dic[key] is Dictionary:
			new_dic[key] = edit_dict(dic[key])
		# No match, just keep going
		else:
			new_dic[key] = dic[key]
	return new_dic

func add_elem(dic: Dictionary) -> Dictionary:
	var new_dic: Dictionary = {}
	if tree.get_selected() == tree.get_root() or tree.get_selected() == null:
		new_dic = dic
		new_dic[text_field.text] = " "
	else:
		var cur_key = tree.get_selected().get_text(0)
		var col = tree.get_selected_column()
		if col > 1:
			return dic
		for key in dic:
			if key == cur_key:
				if col == 0:
					new_dic[key] = dic[key]
					new_dic[text_field.text] = " "
				if col == 1:
					if dic[key] == " ":
						new_dic[key] = text_field.text
					else:
						new_dic[key] = {dic[key]: " ", text_field.text: " "}
			elif dic[key] is Dictionary:
				new_dic[key] = add_elem(dic[key])
			# No match, just keep going
			else:
				new_dic[key] = dic[key]
	return new_dic

func delete_elem(dic: Dictionary) -> Dictionary:
	var new_dic: Dictionary = {}
	var cur_key = tree.get_selected().get_text(0)
	var col = tree.get_selected_column()
	if col > 1:
		return dic
	for key in dic:
		if key == cur_key:
			if col == 0:
				pass
			if col == 1:
				new_dic[key] = " "
		elif dic[key] is Dictionary:
			new_dic[key] = delete_elem(dic[key])
		# No match, just keep going
		else:
			new_dic[key] = dic[key]
	return new_dic

func _on_replace_pressed() -> void:
	if not text_field.text:
		return
	if tree.get_selected() == tree.get_root() or tree.get_selected() == null:
		dict_name = text_field.text
	else:
		dict = edit_dict(dict)
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())

func _on_add_pressed() -> void:
	if not text_field.text:
		return
	dict = add_elem(dict)
	reset_tree(tree, dict_name)
	display_tree(dict, tree.get_root())
	
func _on_delete_pressed() -> void:
	if tree.get_selected():
		var cur_text = tree.get_selected().get_text(tree.get_selected_column())
		label.text = "Are you certain you want\n to delete everything under \n" + str(cur_text) + " ?"
	else:
		label.text = "Are you certain you want\n to clear the current dictionary?"
	color_rect.visible = true
	label.visible = true
	yes.visible = true
	no.visible = true

# Confirm screen functions
func _on_yes_pressed() -> void:
	color_rect.visible = false
	label.visible = false
	yes.visible = false
	no.visible = false
	if not tree.get_selected():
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
