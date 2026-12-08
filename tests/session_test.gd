extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))

func test_dragon_runs_into_rival_ends_game() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.dragon.body[0] = Vector2i(4, 4)
	session.dragon.body[0] = Vector2i(4, 3)
	session.dragon.heading = Vector2i.UP;
	session.rival.body[0] = Vector2i(3, 4)
	session.rival.body[0] = Vector2i(2, 4)
	session.rival.heading = Vector2i.RIGHT;
	session.tick()
	assert_true(session.dragon.lost || session.drawrival == false)

func test_rival_runs_into_dragon_defeats_rival() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.rival.body[0] = Vector2i(4, 4)
	session.rival.body[0] = Vector2i(4, 3)
	session.rival.heading = Vector2i.UP;
	session.dragon.body[0] = Vector2i(3, 4)
	session.dragon.body[0] = Vector2i(2, 4)
	session.dragon.heading = Vector2i.RIGHT;
	session.tick()
	assert_true(session.rival.dead || session.drawrival == false)
