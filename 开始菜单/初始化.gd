extends Control

func _ready() -> void:
	input_json()
	await get_tree().create_timer(0.1).timeout
	var _err = get_tree().change_scene_to_file("res://游戏/实时地图/游戏窗口.tscn")
	pass

func input_json():
	#get build_node.json
	var file = FileAccess.open("res://游戏/json/build_node.json", FileAccess.READ)
	var json_text = file.get_as_text()
	file.close()
	var json = JSON.parse_string(json_text)
	v.build_node_json = json
