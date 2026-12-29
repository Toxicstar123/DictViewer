extends Node
@onready var tree: Tree = $Tree
var dict: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dict = {"Layer1": {"Layer2": {"Layer3": "This is unnecessary!"}}}
	var root = tree.create_item()
	root.set_text(0,"Example dict")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Confirm"):
		display_tree(dict)

func display_tree(dic: Dictionary) -> void:
	for key in dic.keys():
		print(key)
		if dic[key] is Dictionary:
			display_tree(dic[key])
		else:
			print(dic[key])
	
	
