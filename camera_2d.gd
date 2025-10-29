extends Camera2D

# 拖动相关变量
var is_dragging: bool = false
var drag_start_position: Vector2 = Vector2.ZERO # 记录拖动开始时的摄像机位置
var drag_start_mouse_position: Vector2 = Vector2.ZERO # 记录拖动开始时的全局鼠标位置

# 缩放相关常量
const ZOOM_SPEED: float = 0.1
const MIN_ZOOM: Vector2 = Vector2(0.2, 0.2)
const MAX_ZOOM: Vector2 = Vector2(3.0, 3.0)

# 在这里处理输入事件
func _unhandled_input(event: InputEvent) -> void:
    # --- 处理拖动开始/结束 (鼠标左键) ---
    if event is InputEventMouseButton:
        # 按下左键
        if event.button_index == MOUSE_BUTTON_LEFT:
            if event.is_pressed():
                is_dragging = true
                # 记录拖动开始时的摄像机位置
                drag_start_position = global_position
                # 记录拖动开始时的全局鼠标位置
                drag_start_mouse_position = get_global_mouse_position()
                # 捕获输入，防止事件向下传递
                get_viewport().set_input_as_handled()
            else:
                is_dragging = false
                get_viewport().set_input_as_handled()

    # --- 处理滚轮缩放 ---
    if event is InputEventMouseButton:
        var zoom_delta: float = 0.0
        
        # 滚轮向上滚 (放大)
        if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.is_pressed():
            zoom_delta = -ZOOM_SPEED
            get_viewport().set_input_as_handled()

        # 滚轮向下滚 (缩小)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.is_pressed():
            zoom_delta = ZOOM_SPEED
            get_viewport().set_input_as_handled()
        
        if zoom_delta != 0.0:
            var mouse_before_zoom: Vector2 = get_global_mouse_position()
            
            # 计算新的缩放值，并限制在最小/最大范围内
            var new_zoom_value: Vector2 = (zoom + Vector2.ONE * zoom_delta).clamp(MIN_ZOOM, MAX_ZOOM)
            zoom = new_zoom_value
            
            # 计算缩放后鼠标位置与旧鼠标位置的差异，并移动摄像机以保持鼠标点不变
            var mouse_after_zoom: Vector2 = get_global_mouse_position()
            global_position += (mouse_before_zoom - mouse_after_zoom)
            
            
    # --- 处理拖动中的移动 ---
    elif event is InputEventMouseMotion:
        if is_dragging:
            # 移动距离等于鼠标全局位置的差异 (相对运动)
            var mouse_current_global_pos: Vector2 = get_global_mouse_position()
            var mouse_delta: Vector2 = drag_start_mouse_position - mouse_current_global_pos
            
            # 摄像机的新位置 = 拖动起始位置 + 鼠标移动距离 (需要乘以当前的缩放，因为移动是针对世界坐标的)
            # 实际移动方向应该是鼠标在屏幕上的移动方向，然后乘以当前的缩放值
            # 摄像机移动的方向与鼠标移动的方向相反 (拖动物体，摄像机反向移动)
            
            # 使用 `drag_start_position` 减去鼠标的全局位移 (乘以 zoom 来抵消 zoom 的影响)
            # 这样可以保证屏幕上拖动的距离与世界坐标系的移动距离保持一致，且不受缩放影响
            # 最终的偏移量需要乘以当前的缩放值
            var move_offset: Vector2 = event.relative * zoom
            global_position -= move_offset
            
            get_viewport().set_input_as_handled()