## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var board: Board
var dragon: Dragon
var rival: Rival
var food: Food
var score := 0
var _rng := RandomNumberGenerator.new()
var _grid_size: Vector2i
var _seed: int
var drawrival: bool


func _init(grid_size: Vector2i, rand_seed := 121) -> void:
	_grid_size = grid_size
	_seed = rand_seed
	_start()


func reset(new_seed := -1) -> void:
	_seed = new_seed if new_seed >= 0 else randi()
	_start()


func _start() -> void:
	board = Board.bordered(_grid_size)
	dragon = Dragon.new(_grid_size)
	rival = Rival.new(_grid_size)
	food = Food.new(_grid_size, 4)
	score = 0
	_rng.seed = _seed
	_spawn_food()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if dragon.lost:
		return
	var prev_tail: Vector2i = dragon.body.back()
	dragon.tick()

	if(dragon.checkcollision(rival.body) && rival.dead != true):
		dragon.lost = true;

	if board.is_solid(dragon.body[0]):
		print("GAME OVER: You lost :3 \n Press R to reset!")
		dragon.lost = true
		return
	if dragon.body[0].x == food.position.x && dragon.body[0].y == food.position.y:
		dragon.body.append(prev_tail)
		score += 1
		_spawn_food()

	rival.tick()
	if(rival.checkcollision(dragon.body)):
		rival.dead = true;
		rival.justdied = true;
	if(dragon.body[0] == rival.body[0]):
		dragon.lost = true


func _spawn_food() -> void:
	##print("spawning food")
	var open_cells: Array[Vector2i] = []
	for y in board.size.y:
		for x in board.size.x:
			var cell := Vector2i(x, y)
			if not board.is_solid(cell) and cell not in dragon.body:
				open_cells.append(cell)
	food.position = Vector2i(-1, -1)
	if not open_cells.is_empty():
		food.position = open_cells[_rng.randi_range(0, open_cells.size() - 1)]