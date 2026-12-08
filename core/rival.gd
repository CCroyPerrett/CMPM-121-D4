## The dragon's rules on the grid: no Nodes, no engine callbacks, testable headless.
class_name Rival
extends RefCounted

const MAX_QUEUED_TURNS := 2

var size: Vector2i
var body: Array[Vector2i] = []  # head first
var heading := Vector2i.RIGHT
var dead: bool
var justdied: bool
var _turns: Array[Vector2i] = []  # turns wait here until the next tick (Command)


func _init(grid_size: Vector2i, length := 4) -> void:
	size = grid_size
	dead = false
	justdied = false
	@warning_ignore("integer_division")  # the middle cell, rounded down, on purpose

	var start: Vector2i
	if randf() < 0.5:
		start = Vector2i(0, randi_range(0, grid_size.y - 1))
		heading = Vector2i.RIGHT
	else:
		start = Vector2i(randi_range(0, grid_size.x - 1), 0)
		heading = Vector2i.DOWN

	for i in length:
		body.append(start - heading * i)


## Queue a turn. Ignored if it would reverse into the neck or repeat the last turn,
## so two quick key presses within one tick still behave.
func turn(direction: Vector2i) -> void:
	var last: Vector2i = heading if _turns.is_empty() else _turns.back()
	if direction == last or direction == -last or _turns.size() >= MAX_QUEUED_TURNS:
		return
	_turns.append(direction)


func tick() -> void:
	print("rival dead is: " + str(dead))
	if dead:
		return
	print("rival position is: x: " + str(body[0].x) + ", y: " + str(body[0].y))
	if not _turns.is_empty():
		heading = _turns.pop_front()
	for bodypart in body:
		if bodypart == body[0] + heading:
			dead = true
	if dead == false:
		var head := body[0] + heading
		body.push_front(Vector2i(posmod(head.x, size.x), posmod(head.y, size.y)))
		body.pop_back()


func checkcollision(otherbody: Array[Vector2i]) -> bool:
	for bodypart in otherbody:
		if bodypart == body[0] + heading:
			return true
	return false
