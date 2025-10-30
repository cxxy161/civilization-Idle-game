extends Control

@onready var graph=get_node("../GraphEdit")
func new_node() -> void:
	var node = preload("res://游戏/节点编辑器/节点.tscn").instantiate()
	graph.add_child(node)
	node.position_offset=position
	node.title = "New Node"
	visible = false
	print("New node created at position: ", position)
