extends RefCounted
## What people say round the fire in the evening. It is always about something the player has really done today.

const SAYS := {
	"attack": ["I heard you've been hitting things with a carving knife again. The pointed end, I hope.", "They say your sword arm's coming on. The rest of you just follows it about."],
	"strength": ["You broke something today. I heard it from here.", "My cousin saw you hit something so hard he said sorry to it."],
	"defence": ["Something hit you all day, and you just stood there. I do admire that. I've got a sister like it.", "You're getting hard to knock over."],
	"ranged": ["Arrows, was it, today? One of them's in my roof. Keep it.", "That's a good eye you've got. What's the other one like?"],
	"magic": ["There was a smell of burnt air this afternoon. That'd be you.", "My hair stood up at about four o'clock. Were you doing magic?"],
	"prayer": ["Quiet day, was it? You've the look of somebody who's been buried in bones.", "Father Aldous says you've been very attentive. He looked surprised."],
	"cooking": ["I could smell your cooking from the farms. Most of it was very nice.", "You cooked all THAT? Who's it for?"],
	"woodcutting": ["The forest's a bit thinner on the one side. I'm not saying anything. I'm warm.", "That's your axe I heard, then. All day. TOCK. TOCK. TOCK. No, no, it was lovely."],
	"fishing": ["You smell of fish. I say that as a friend.", "Fishing, all that time? Did you think of anything good?"],
	"mining": ["You've been digging. There's some of it behind your ear.", "They say you've been down the mine. They say the mine's a bit bigger."],
	"smithing": ["Clang, clang, clang. I put my washing out in time to it.", "Garrick says you're getting the hang of it. He said it to the anvil, but I was there."],
	"crafting": ["Is that what you made today? It's... which way up does it go?", "I saw you sewing. You put your tongue out when you concentrate."],
	"fletching": ["There's shavings all the way up the road. I followed them, and here you are.", "Whittling, was it? My uncle whittled. He started with a wardrobe."],
	"herblore": ["You're a bit green about the fingers. Something you brewed?", "What was in that bottle? It's taken the varnish off."],
	"firemaking": ["Lit a few fires, I heard. So did he, over there. He's been very moved by it.", "You've no eyebrows on the one side."],
	"agility": ["I saw you go over a wall that had a gate in it.", "You ran past my window nine times. I waved every time. You waved back once."],
	"thieving": ["I'm not saying it was you. I'm saying I had two gloves.", "Somebody's been in and out of pockets all day. Stand over there, would you?"],
	"farming": ["Your onions are looking very well. I spoke to them while you were out.", "You've soil on your knees. It suits you."],
	"slayer": ["Rhea says you've been working through her list. She nearly smiled. We've written the date down.", "What did they ever do to you? No, don't tell me. I'd rather think it was something."],
	"runecraft": ["Motes all down your front. You look like a night sky that's had its dinner.", "Do they hum, the motes? The whole street hums when you walk down it."],
	"construction": ["I hear you've been building. Is it meant to lean?", "Bram says you've bought every nail in town. He's gone to lie down."],
	"hunter": ["Did it come? What was it? Did it stay for its tea?", "You sat on the grass all day, I'm told, looking at nothing. I'd call that a holiday."],
	"sailing": ["You've got your sea legs on. Mind the bench.", "Out in the boat, were you? I don't hold with the sea. There's nothing under it but more."],
	"noticing": ["You've been looking at things again. I can tell, because now I've been tidying.", "You noticed the new curtain! Nobody noticed the new curtain. It's been up since March."]}
const QUIET := ["Not much doing today, was there? No, nor me. It was grand.", "Sit down, then. It's warmer if you've done something first, but sit down anyway.", "I like the fire best when nobody's saying anything. Well, that's that gone.", "It's been out since before my mother was born, this. She'd have said it was a waste of wood."]
const DAYTIME := ["It'll be better tonight. Everybody comes at dusk.", "I'm only keeping my place.", "Warm, isn't it? I keep forgetting it's there and then remembering. It's lovely every time."]
const FOLK := ["ha_folk_1", "ha_folk_2", "ha_folk_3", "ha_folk_4", "ha_folk_5"]

static func about() -> String:
	var h := Hearth.all()
	var l: Array = h.news.map(func(n: String) -> String: return n)
	for s: String in h.day: if SAYS.has(s) and int(h.day[s]) >= 12: l.append_array(SAYS[s])
	return QUIET.pick_random() if l.is_empty() else l.pick_random()
