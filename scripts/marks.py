"""Puts a stopwatch between the big steps of starting up, in a copy of the project. marks.py folder"""
import sys,re
R=sys.argv[1]+"/"
def put(f,pairs):
    s=open(R+f).read()
    for a,b in pairs: assert s.count(a)==1,(f,a,s.count(a)); s=s.replace(a,b)
    open(R+f,"w").write(s)
M=lambda t: 'print("MARK %d '+t+'" % Time.get_ticks_msec()); '
put("scripts/main.gd",[("	world = World.new()\n	add_child(world)\n","	"+M("main begins")+"\n	world = World.new()\n	add_child(world)\n	"+M("world made")+"\n"),
 ("	world.build()\n	hud.setup(self)\n","	"+M("hud made")+"\n	world.build()\n	"+M("world built")+"\n	hud.setup(self)\n	"+M("hud set up")+"\n"),
 ("	hud.show_title()\n","	"+M("before title")+"\n	hud.show_title()\n	"+M("title shown")+"\n	for i in 3: await get_tree().process_frame; "+M("a picture")+"\n") ])
s=open(R+"scripts/core/db.gd").read(); s=s.replace("func _ready() -> void:\n	Packs.load_all()\n","func _ready() -> void:\n	"+M("DB begins")+"\n	Packs.load_all()\n	"+M("packs loaded")+"\n",1); open(R+"scripts/core/db.gd","w").write(s)
put("scripts/core/game.gd",[("func _ready() -> void:\n	rng.randomize()\n","func _ready() -> void:\n	"+M("Game begins")+"\n	rng.randomize()\n")])
put("scripts/world/world.gd",[("	map = MapData.load_or_build()\n	paths.setup(MapData.W, map.steps, map.area_ids)\n","	"+M("  before map")+"\n	map = MapData.load_or_build()\n	"+M("  map")+"\n	paths.setup(MapData.W, map.steps, map.area_ids)\n	"+M("  paths")+"\n"),
 ("	ground = Ground.new(map)\n	_water()\n	_pools()\n	_lamps()\n","	"+M("  light")+"\n	ground = Ground.new(map)\n	"+M("  ground")+"\n	_water()\n	"+M("  water")+"\n	_pools()\n	"+M("  pools")+"\n	_lamps()\n	"+M("  lamps")+"\n"),
 ("	var count := 0\n	for n in map.npcs:","	"+M("  objects")+"\n	var count := 0\n	for n in map.npcs:"),
 ("	player = Player.new()\n	Game.player = player\n","	"+M("  npcs")+"\n	player = Player.new()\n	Game.player = player\n"),
 ("		var grass := Grass.new()\n		surface.add_child(grass)\n		grass.setup(self)\n","		"+M("  player")+"\n		var grass := Grass.new()\n		surface.add_child(grass)\n		grass.setup(self)\n		"+M("  grass")+"\n"),
 ("	region_check(true)\n	finish_drawing()\n	_wake()\n","	region_check(true)\n	"+M("  house and region")+"\n	finish_drawing()\n	"+M("  finish_drawing")+"\n	_wake()\n	"+M("  wake")+"\n")])
put("scripts/core/db.gd",[("	_build_recipes()\n	for p in Packs.all: p.recipes()\n	_over_the_fire()\n	_price()\n","	"+M("items ready")+"\n	_build_recipes()\n	for p in Packs.all: p.recipes()\n	_over_the_fire()\n	"+M("recipes")+"\n	_price()\n	"+M("prices")+"\n")])
