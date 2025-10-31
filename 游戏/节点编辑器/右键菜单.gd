extends Control

@onready var graph=get_node("../GraphEdit")
func new_node() -> void:
	var node = preload("res://游戏/节点编辑器/节点.tscn").instantiate()
	graph.add_child(node)
	node.position_offset=position
	node.title = "New Node"
	visible = false
	print("New node created at position: ", position)

func _ready() -> void:
	getbutton_node()

@export var but_fa:VBoxContainer

func getbutton_node():
	for no in v.build_node_json:
		var val=v.build_node_json[no]
		var but=Button.new()
		but.text=val.name
		but_fa.add_child(but)
