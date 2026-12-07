## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(32, 32)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new(GRID)
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var playersegments: Array[MeshInstance3D] = []
var rivalsegments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var food_object := MeshInstance3D.new()
var point_label := Label.new()
var gameover_label := Label.new()
var kills_label := Label.new()
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	_build_stage()
	_draw_dragon()
	_draw_food()
	_draw_food_dis()
	instantiate_lose_screen()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.dragon.turn(DIRECTIONS[action])
	if (
		event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode == KEY_R
		and session.dragon.lost
	):
		_reset()


func _reset() -> void:
	session.reset()
	_clock = 0.0
	gameover_label.text = ""
	_draw_dragon()
	_draw_rival()
	_draw_food()

var switch = false;
func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS:
		_clock -= TICK_SECONDS
		session.tick()
		_draw_food()
		_draw_rival()
		_draw_dragon()
		
		kills_label.text = "Rivals Slain: %d" % session.slain

		if session.dragon.lost:
			draw_lose_screen()
	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while playersegments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		playersegments.append(segment)
	var placed := Kit.layout(body)
	for i in playersegments.size():
		var segment := playersegments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2

func _draw_rival() -> void:
	##print("drawing rival now")
	var body := session.rival.body
	while rivalsegments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		rivalsegments.append(segment)
	var placed := Kit.layout(body)
	for i in rivalsegments.size():
		var segment := rivalsegments[i]
		segment.visible = i < body.size()
		##print("rival dead in main is: " + str(session.rival.dead))
		if session.rival.dead && (session.rival.justdied == false):
			segment.visible = false;
		if not segment.visible:
			##print("rival is dead: continue")
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		if(session.rival.justdied):
			print("exploding now");
			##segment.mesh = meshes[Kit.Piece.keys()[4].to_lower()]
			session.rival.justdied = false;
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2


func _draw_food() -> void:
	var cell := session.food.position
	food_object.visible = not session.board.is_solid(cell)
	food_object.position = _center(cell) + Vector3.UP * 0.35
	point_label.text = "Prey Consumed: %d" % session.score


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


func _draw_food_dis() -> void:
	food_object.mesh = meshes["food"]
	add_child(food_object)

	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(point_label)
	point_label.position = Vector2(16, 12)
	point_label.add_theme_font_size_override("font_size", 22)
	point_label.add_theme_constant_override("outline_size", 8)

	hud.add_child(kills_label)
	kills_label.position = Vector2(16, 36)
	kills_label.add_theme_font_size_override("font_size", 22)
	kills_label.add_theme_constant_override("outline_size", 8)


func draw_lose_screen() -> void:
	gameover_label.text = "GAME OVER: You Lost :3 \n Press R to reset!"


func instantiate_lose_screen() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	hud.add_child(gameover_label)
	gameover_label.position = Vector2(150, 100)
	gameover_label.add_theme_font_size_override("font_size", 64)
	gameover_label.add_theme_constant_override("outline_size", 20)
