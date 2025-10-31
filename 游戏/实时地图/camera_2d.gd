extends Node2D

var camera = self
var scla = 2
var isdrap = false
var startpos = Vector2.ZERO
var startcampos = Vector2.ZERO
#@onready var backg=get_node("backcolor")
var move_speed = 600.0

@export var spcontrol:Control

func _ready() -> void:
	camera.zoom = Vector2(scla, scla)

	# camera.limit_left=0
	# camera.limit_top=0
	# camera.limit_right=max_x
	# camera.limit_bottom=max_y
	
func _input(event: InputEvent) -> void:
	
	if event is InputEventMouseButton:
		if !Rect2(spcontrol.position, spcontrol.size).has_point(event.position):
			return
		if event.button_index == 4:
			startpos = Vector2.ZERO
			if scla > 10: return
			scla += 0.05 + scla ** 2 / 100.0
			#print(scla)
			
		elif event.button_index == 5:
			startpos = Vector2.ZERO
			if scla < 0.3: return
			scla -= 0.05 + scla ** 2 / 100.0
			#print(scla)
		
		if event.button_index == 2 || event.button_index == 1:
			if event.is_pressed():
				isdrap = true
				startpos = event.position
				startcampos = camera.position
			else:
				isdrap = false
				startpos = Vector2.ZERO
	
	if isdrap:
		if !Rect2(spcontrol.position, spcontrol.size).has_point(event.position):
			isdrap = false
			startpos = Vector2.ZERO
			return
		if startpos != Vector2.ZERO && event is InputEventMouse:
			var offset = startpos - event.position
			camera.position = startcampos + offset / (scla)
	#press g to reset pos
	
func _process(delta: float) -> void:
	#print(scla)
	camera.zoom = lerp(camera.zoom, Vector2(scla, scla), 10 * delta)
