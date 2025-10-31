extends GraphEdit

#if cilck


@onready var menu=get_node("../menu")
func _on_popup_request(at_position: Vector2) -> void:
	print("popup at: ", at_position)
	menu.visible = true
	menu.set_position(at_position)
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == 1 and event.is_pressed():
			if !Rect2(menu.position, menu.size).has_point(event.position):
				menu.visible = false
			pass

func _on_connection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	connect_node(from_node, from_port, to_node, to_port)
	pass # Replace with function body.




func _on_disconnection_request(from_node: StringName, from_port: int, to_node: StringName, to_port: int) -> void:
	print("disconnect")
	disconnect_node(from_node, from_port, to_node, to_port)

func _on_delete_nodes_request(nodes: Array[StringName]) -> void:
	for no in get_children():
		if no.name in nodes:
			no.queue_free()
	pass # Replace with function body.
