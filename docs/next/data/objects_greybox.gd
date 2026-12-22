extends RefCounted
## Things the grey boxes need. The models are stand-ins that already exist.
const ROWS := {
	"bell_post": {"name": "Tide bell", "model": "signpost", "opt": ["Ring"], "ex": "It tells you how long you have.", "h": 1.8},
	"manhole": {"name": "Manhole", "model": "trapdoor", "opt": ["Listen"], "ex": "Something down there has better manners than you.", "h": 0.4, "free": true},
	"manhole_down": {"name": "Manhole", "model": "trapdoor", "opt": ["Climb-down"], "ex": "Mind the third rung.", "h": 0.4},
	"works_stairs": {"name": "Works stairs", "model": "trapdoor", "opt": ["Climb-down"], "ex": "Hot air comes up.", "h": 0.4},
	"tower_stairs": {"name": "Way down", "model": "trapdoor", "opt": ["Climb-down"], "ex": "The first floor is at the top. The last is at the bottom.", "h": 0.4},
	"office_stairs": {"name": "A plain door", "model": "house_board", "opt": ["Go-in"], "ex": "Please knock.", "h": 2.0},
	"hot_spring": {"name": "Hot spring", "model": "well", "opt": ["Bathe"], "ex": "Bliss, with a faint smell of eggs.", "h": 1.0},
	"relic_dig": {"name": "Dig site", "model": "rock_empty", "opt": ["Dig"], "ex": "Go gently.", "h": 0.6},
	"petrified_tree": {"name": "Petrified tree", "model": "tree_dead", "opt": ["Chop"], "ex": "It gave up being a tree.", "h": 2.6},
	"port_board_plain": {"name": "Notice board", "model": "port_board", "opt": ["Read"], "ex": "Ships in, ships out, lost cat.", "h": 1.9}}
