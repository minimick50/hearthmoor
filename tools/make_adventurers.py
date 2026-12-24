"""Writes data/adventurers.json: names and chat lines for the simulated adventurers. Checks them first.
Run: python3 tools/make_adventurers.py ."""
import json, re, sys, os

NAMES = """
Aldwen|Corrin Vale|Brindle|Tamsin Fen|Orlaith|Hob Nettle|Wilmot|Sefa|Petrok|Ysolt|Garrow|Fennimore|Idris Oak|Maewyn|Tolliver|Quill
Rosamund|Dunstan|Elspet|Percy Ash|Kestra|Linnet|Merrick|Nessa Reed|Osric|Pim|Ragna|Sorrel|Thistlewood|Ulf Tanner|Vesper|Winna
Yannick|Ansel Crow|Birch Lowe|Cass Harrow|Dilys|Edda Stone|Faron|Greta Moss|Hale|Isolde Wyn|Jory|Kerensa|Lowen|Morwenna|Nye|Ottoline
Pascoe|Rowan Tice|Saskia|Tegan|Ursa Lane|Vaughn|Wystan|Denzil|Eartha|Jago|Loveday|Silas Mott|Barnaby Fog|Clem|Effie Marsh|Gideon Hay
Hettie|Ivo|Juniper|Lettice|Mossy Tom|Tin Kettle|Wet Boots|Copperknee|Soot Fox|Nettle Soup|Old Lantern|Bent Nail|Rusty Ladle|Damp Sock
Sir Crumpet|Lady Gravel|Count Turnip|Dr Bramble|Capt Puddle|Baron Crumb|Miss Flint|Lord Oats|Unc Haddock|Aunt Pebble|Big Radish|Tiny Anvil
Loud Heron|Shy Badger|Odd Parsnip|Grim Muffin|Brave Leek|Slow Otter|Fast Snail|Angry Goose|Calm Hornet|Lost Compass|Half Loaf|Left Boot
Third Sock|Last Candle|First Frost|Cold Pie|Warm Cider|Burnt Toast|Stale Bun|Hot Cobbles|Peg Hollis|Moon Barrow|Star Thimble|Rain Barrel
Fog Lantern|Dusk Weaver|Dawn Plough|Stormcrumb|Thunderpear|Snowdrift|Frostfern|Emberly|Cinderpaw|Ashbucket|Smokejack|Kilnheart|Forgeworn
Anvilina|Hammerdown|Nailbiter|Bellows|Tongs|Ingot Jones|Bartle Stoop|Agnes Rook|Tam Quarrel|Wat Sallow|Old Mabbit|Pickled Axe|Axe Kindly|Hester Lum
Dob Fallow|Jenny Wether|Crispin Ley|Barking Mad|Twiggy Stu|Splinters|Sapling Sue|Stumped|Ada Thrup|Hal Bracken|Ma Teasel|Willow Wisp
Ned Furlong|Isa Whin|Col Barley|Elder Berry|Sukey Marl|Codswallop|Gib Harrier|Fen Alder|Dorcas Pell|Hook Line|Rafe Sedge|Lame Watkin
Shrimply|Bess Yarrow|Crabapple|Gilly Wet|Tackle Box|Olly Drake|Kit Hawthorn|Ambry Coil|Tib Larkin|Barnacle Bea|Joss Heath|Ship Biscuit|Nan Culver
Abel Stile|Bilge Rat|Merry Coot|Simon Ditch|Tidewrack|Saltmarsh|Driftwood|Harbour Hal|Hob Lantern|Tamsyn Rye|Jorvik Kell|Moss Ferrier|Perkin Fold|Kip Dunnock
Nell Tarn|Dax Ember|Noll Ridley|Bex Harrow|Wulf Garth|Pippa Loam|Grub Hodge|Zeb Orchard|Bram Tansley|Thorn Avery|Tinker Jess|Ferry Moll|Odo Thatch|Ivy Lost|Gil Farthing
Mungo Reed|Tilda Bray|Cuddy Nock|Una Motley|Hew Coppice|Sal Crockett|Dickon Vole|Wynn Tarry|Lob Hollow|Ketty Sands|Elias Fogg|Mabel Tew|Rufus Bell|Wren Attwood
Rob Dawdle|Phoebe Knapp|Jem Lockett|Gaffer Low|Bea Strand|Grandad Al|Gran Oakes|Nan Ferrous|Will Pease|Solo Sal|Quiet Kim|Watt Pease|Tess Collier
Sword Fern|Mild Percy|Bo Fletcher|Ellis Bruise|Maid Marrow|Quin Arrowby|String Bean|Feather Dan|Wanderlass|Fletch Reeve|Harp Annis|Trudy Hatch
Robin Weft|Staffa Lowe|Potion Pete|Bella Scrive|Herb Garden|Basil Thyme|Dill Pickle|Parsley Ann|Hex Mallory|Violet Phial|Compost Ron|Turnip Time
Chivers Tun|Spud Muffin|Leek Week|Cowbell Cora|Hen Party|Will Docken|Woolly Jim|Beetie Clamp|Rab Tupper|Ewan Shaw|Shep Lucken|Crumbs|Upper Crust
Bread Winner|Rolling Pin|Doughy Joey|Half Baked|Marigold Bo|Pie Hannah|Jam First|Cream First|Butter Side|Brick Layla|Magnus Cake|Scone Annie
Loose Hinge|Polly Nayler|Chisel Chin|Gemma Stone|Jade Vine
"""

# {you} the player, {name} another adventurer, {skill} {level} {goal} {left} about the speaker, {item} {price} {n} for trades and gear.
LINES = {
# ---- at work
"chop": ["Third axe handle this week.", "Every tree I like falls over.", "This tree owes me money.", "Logs are heavier than they look. So am I.", "I count the rings. This one is older than my gran.", "Anyone else dream about sawdust?", "Mind your toes. I swing wide.", "The birds have started to recognise me.", "One more log, then lunch. I said that yesterday.", "{level} Woodcraft, and still getting splinters.", "Bram says my logs are bent. His face is bent.", "It's peaceful out here. Apart from all the chopping.", "I talk to them first. Seems polite.", "Does anyone actually sharpen these things?", "You take that one, I'll take this one.", "I had a favourite tree. Past tense."],
"mine": ["My ears are still ringing from yesterday.", "That rock was ready a second ago, I swear.", "Coal dust gets everywhere. Everywhere.", "I hit my thumb more than the ore.", "Somebody had that vein before I blinked.", "The ogres down the hill snore. You can feel it.", "I've named this rock Gerald. Gerald gives nothing.", "{level} Delving. My arms know about it.", "Listen for the dull sound. That's the good stuff. Or a gap.", "Tin again. My whole life is tin.", "Bring a lunch. It's a long walk back for a pie.", "Swing, clink, swing, clink. It's practically a song.", "Found a gem once. Talked about it for a year.", "Who left a pick stuck in the wall?", "The chest here saves my knees.", "Don't stand behind me. I've had complaints."],
"fish": ["Shh. They can hear boots.", "That wasn't a bite, that was a hello.", "I've been outsmarted by a buttonfish.", "Old Pike says patience. Old Pike sells the bait.", "Something down there has my good hook.", "Caught a boot. It's my size, though.", "The big ones wait until you look away.", "{level} Angling. I smell like it, too.", "Gulls have had two of mine already.", "My arms say bellclaw, my bag says mudling.", "Everything tastes better when you didn't pay for it.", "The tide's turning. Or I'm leaning.", "No splashing on my side, please.", "I throw the small ones back. They never write.", "Could do this all day. Have done this all day.", "If I fall in, tell people I dived."],
"cook": ["It's not burnt, it's seasoned.", "Don't touch anything on the left. It's all mine.", "Low heat, they said. What heat is that?", "Marla watches this oven like a hawk.", "Another one for the gulls.", "{level} Cookery, and I still don't own a plate.", "If you smell smoke, that's normal.", "Is it done? It's making a noise.", "Taste this. Actually, don't.", "The secret is butter. The other secret is also butter."],
"smith": ["Garrick says hit it like you mean it. I always mean it.", "That's going to be a carver. Or a very long spoon.", "Mind the sparks.", "I've lost all feeling in this hand. Good progress.", "Bars in, nails out. Very glamorous.", "{level} Forging, and no eyebrows.", "Strike while it's hot. It's always hot.", "Coal, coal, always more coal.", "This was meant to be a pot lid. It's a very good hat.", "Somebody turn the forge down. I'm melting too."],
"burn": ["Stand back. Further.", "Somebody told me this was a skill.", "One in the middle, one each side. It's called composition.", "Free fires! Cook what you like.", "I gather logs and set fire to them. No questions, please.", "That one caught first time. Put it in the records.", "Warden Tobin says it's a fire hazard. I said, that's the idea.", "{level} Kindling. The trees are nervous."],
"lap": ["Lap number I've lost count.", "The dresser gets everyone in the end.", "Fenn says I land like a wardrobe.", "Don't look down. Don't look up either.", "My legs have stopped sending messages.", "The carpet's fine if you breathe out.", "{level} Footwork. I took the stairs two at a time today.", "That sofa moved. You all saw it move.", "I came here to save my legs. Nobody explained.", "Race you to the chandelier. No, not up it. To it.", "Fenn never sweats. It isn't right.", "If I fall, say I jumped."],
"fight": ["Behind you! No, the other behind.", "That one's mine.", "Nobody told me they bite.", "Anyone got spare bread?", "I had him. He had me first.", "Left a bit. No, their left.", "{level} {skill} and it still blocked me.", "Bones, bones, bones. Where's the treasure?", "They come back, you know. Every time.", "Boots off, bread knife out. Wrong way round. Hang on.", "Is it resting or is it dead?", "My pot lid has a dent shaped like a snib.", "I'm only here for the bones.", "Rhea would call that sloppy."],
"rune": ["The stones hum if you stand still.", "Do your teeth itch here, or just mine?", "In with the rocks, out with the motes.", "Maelis made it look easy. Maelis lied.", "Long walk, short spell. Story of my life.", "I felt that one in my elbows.", "{level} Motecraft. My hair won't lie flat.", "Carry rocks, they said. See the world, they said."],
"pray": ["Just lighting mine again.", "Quiet in here. Good.", "Father Aldous hums when he thinks nobody's in.", "I buried forty sets of bones today. I need a sit-down.", "Say one for my knees."],
"full": ["Bags are full. Back in a bit.", "That's me, off to Left Luggage.", "Can't carry another thing. Not even a grudge.", "Save my spot.", "Thirty of everything, as usual.", "Left Luggage run. Nobody touch my things.", "My bag has a bag in it now.", "Full up. Why do I always work so far from Left Luggage?", "Time to go and stand in a queue.", "Right, legs. Left Luggage."],
# ---- in town
"bank": ["What did I come in here for?", "Who organised Left Luggage? Oh. Nobody.", "I have nine hundred logs and no plan.", "Does anyone remember a system? I had a system.", "The porter knows me by my sighs.", "Put it in, take it out, put it in again.", "I'm not hoarding. I'm collecting.", "Where do all these buckets come from?", "Found a ring in Left Luggage. No memory of it.", "I should sell some of this. I won't.", "One day all of this will be sunsteel. Today it's mostly spoons.", "Just counting. Don't mind me.", "Somebody's bread knife is in my ribs.", "Down to forty coins. Rich in spirit.", "There's a potato in here from last year.", "Left Luggage first, then lunch, then greatness."],
"square": ["Anybody going to the docks?", "That fountain never gets any warmer.", "Is it me, or does the bakery smell even better today?", "I was going to train. Then I sat down.", "Someone's chicken is loose again.", "Selling advice. First one's free: bring food.", "Which way is the mine? I've been pointing at it wrong.", "I've walked in a circle. A good circle, though.", "The guards look bored. That's usually good.", "Who keeps throwing coins in the fountain? And who's taking them out?", "Did anyone else hear the bell last night?", "I like it here. Nothing bites.", "Standing about is a skill. They just don't count it.", "New boots. Nobody's said anything. New boots.", "You ever just look at a lamp post?", "My friend found a shortcut over the river. He's still wet.", "I'm waiting for someone. Not sure who.", "Father Aldous looks worried. More than usual.", "Lovely day for doing nothing.", "Five more minutes, then I'll be useful.", "Somebody was selling silk. Now nobody is selling silk.", "I saw a butterfly the colour of hot coals.", "What does a Reeve even do?", "Does anyone want nineteen onions?", "I could eat. I could always eat.", "Every road here goes past a snib eventually.", "My carver's in Left Luggage. My pot lid's in Left Luggage. I'm in the square.", "Tobin gave me a look. I was only leaning.", "If you're new, talk to Tobin. If you're old, also talk to Tobin.", "This is the exact spot where I dropped a pie. Moment of silence."],
"market": ["Selling {item}, {price} each. Fair price!", "Buying {item}. Not fussy about dents.", "{item} going cheap. Carried it all this way.", "Anyone got {item}? Paying {price}.", "Last lot of {item}. Well, last until tomorrow.", "Will swap {item} for conversation.", "Who's buying up all the {item}?", "{price} for {item}? It was less yesterday.", "Clerk says wait. I've been waiting since breakfast.", "Put my offer in. Now I stare at it.", "Prices are up. Or my money is down.", "Selling {item}. Only slightly chewed.", "Buy high, sell low. That's my whole method.", "I'd sell you {item}, but then I'd have to get more."],
"rumour": ["Something hums under the graveyard. I don't go near it.", "They say the Hollow King was buried with his favourite sword.", "There's a chest deep in the crypt. It needs nimble fingers.", "A sailor told me there's a rock out there that sings.", "The range golems sit on the best ore. Of course they do.", "The drake under the hill never blinks. I didn't stay to check twice.", "If your bird table falls over, something clever lives nearby.", "Old Cole moved to a volcano for some quiet. Some people.", "Chart the whole sea and they give you a cape. That's a lot of sea.", "The smugglers on Coconut Key swear the crates were open when they got there.", "Captain Rhea has a scar for every rank. Count them quietly.", "Snibs like paper. Ask Odile.", "The Reeve's cake was meant to serve twelve.", "Frost wolves hunt in pairs. The second one is behind you.", "There's a shortcut over the river, if you're light on your feet.", "Bones offered at a good altar are worth more than bones in the ground.", "Ember newts nap in lava. I can't even nap in a chair.", "The wrecks up north are frozen solid. The cargo isn't.", "Skeletons drop a grey dust. Yarrow won't say what it's for. Not at the table.", "Gems turn up in ordinary rocks now and then. Keep swinging."],
# ---- far places
"gull": ["The gulls know my sandwiches by name.", "Brannick talks to the lighthouse. He says it's a good listener.", "Those wagtails are quicker than they look.", "Rock, gull, rock, gull. Lovely spot."],
"coconut": ["Never sit under the palms. Ask me how I know.", "Hoppers. Soft, then loud.", "Teva climbs faster than I fall.", "Those smugglers waved at me. With knives."],
"frost": ["I can't feel my face. How's it looking?", "Sigrun sold me a hat. I'm wearing four.", "Everything here's bigger. Except the daylight.", "My breath fell on the floor and broke."],
"cinder": ["My boots are melting. Slowly, but still.", "Old Cole waved me away. That's the friendliest he's been.", "Best ore on the map and nowhere to sit.", "If the ground moves, move."],
"depths": ["Did the torch just go out, or did I?", "Something's breathing. I hope it's you.", "Stay by the wall. No, not that wall.", "I came down for grave dust. I'm leaving with a cough.", "The shades don't like noise. Or light. Or me.", "Who builds a throne down here?"],
# ---- moments
"level": ["{level} {skill}!", "Finally. {level} {skill}.", "Did you hear that? {level} {skill}!", "That's {level}. Only the rest to go.", "{level} {skill}. Somebody write it down.", "Yes! {level}!", "{level} {skill} and only three blisters.", "I'd like to thank my legs for {level} {skill}.", "Took all week, but that's {level} {skill}.", "Level {level}. Same face, better {skill}.", "{level} {skill}. Pies are on someone else.", "There it is! {level} {skill}!", "My gran said I'd never see {level} {skill}.", "My {skill} went up. I went up with it."],
"grats": ["Good for you, {name}!", "Well done {name}.", "Nice one!", "Good work {name}.", "Took you long enough, {name}.", "Look at you go.", "Ha! What's next?", "About time!", "Hear hear.", "Onwards!", "Proud of you. Don't make it weird.", "That's higher than mine. Rude.", "You make it look easy, {name}.", "Lovely stuff.", "Another one! Save some for us.", "Nicely done."],
"gear": ["New {item}! Feel the weight of that.", "Spent everything I had on this {item}. Worth it.", "Does this {item} make me look brave?", "{item}. At last. I've been saving for ages.", "Nobody scratch my {item}.", "Look! {item}! No, look properly.", "The old one's going on the wall. The {item} is going on me.", "I can't afford food now, but look at this {item}.", "First day in the new {item}. It squeaks.", "Upgraded. {item}. Snibs beware."],
"hurt": ["Ow. Ow. Ow.", "Eating. Cover me.", "Down to my last loaf.", "That's not supposed to bend.", "I'm fine. I'm not fine.", "Bread, don't fail me.", "Time to be somewhere else.", "One hit left in me. Maybe half."],
"died": ["Well. That was embarrassing.", "Did anyone see that? Good.", "I was winning until the end.", "Right. Where did I leave my boots?", "New plan: don't do that.", "Back in town. Again.", "Nobody pick up my things!", "He cheated. I don't know how, but he cheated."],
"bye": ["That's me done. See you.", "Off for something to eat.", "Later, folks.", "Right, I'm away. Mind the snibs.", "Need some sleep. Bye!", "Enough for one day.", "See you round the fountain."],
"bye_real": ["My kettle's on. Bye all.", "Dog needs walking. Back later.", "Have to go, someone wants the table.", "Back after dinner.", "Work in the morning. Bye all.", "Off to bed, before I fall asleep standing up."],
# ---- about the player
"greet": ["Hello there.", "All right, {you}?", "Oh, hello. Room for one more.", "Don't mind me.", "Hey {you}.", "Good spot, this.", "You look like you know where you're going.", "Haven't seen you here before.", "Nice day for it.", "Good to see a new face."],
"greet_friend": ["{you}! There you are.", "Hello again {you}.", "I saved you a spot.", "How's the training, {you}?", "Look who it is.", "Back for more, {you}?", "I was just talking about you. Nicely. Mostly.", "You still owe me a race.", "Good to see you, {you}.", "Need a hand with anything?"],
"you_level": ["Good for you, {you}!", "Nice, {level} {skill}!", "Well done {you}!", "{level} already? I've been at that for weeks.", "Good going, {you}.", "I saw the sparkles from here!", "{you} is on a roll.", "Keep that up and you'll pass me.", "Lovely. What's next, {you}?", "Somebody's been busy.", "I remember {level} {skill}. Good times. Sore hands.", "There goes my place at the top.", "Don't stop now, {you}!", "Go on, {you}!"],
"you_gear": ["Is that a {item}? Nice.", "That {item} suits you.", "Where did you get the {item}?", "Saving up for a {item} like yours.", "Careful with that {item} near the water.", "I want that {item}. I'm just being honest.", "Very smart, {you}.", "Someone's come up in the world.", "{item}! Give us a twirl.", "You'll need a bigger suitcase, {you}."],
"you_died": ["Ouch. You all right, {you}?", "Happens to all of us.", "Quick, go and get your things!", "Rough luck, {you}.", "I look away for one second.", "That was going so well.", "Run back! It won't wait for ever.", "Bring more food next time. I say that to myself, too."],
"you_quest": ["You finished it? Tell me everything.", "I'm still stuck on that one.", "Word travels. Well done, {you}.", "The whole square heard about that.", "So that's how it ends.", "Nice work, {you}. The town needed that.", "Do you get to keep the reward?", "I'd have got lost at the first step."],
"you_boss": ["You beat the Hollow King? You?", "They'll name a pie after you, {you}.", "I heard the crypt went quiet.", "Take me with you next time. Or don't. Don't.", "That crown must have been freezing.", "Nobody believed me when I said you'd do it.", "{you}, that was incredible.", "Pies for {you}!"],
"you_idle": ["You awake, {you}?", "Deep in thought, that one.", "I do that too. Just stand and think about soup.", "Blink twice if you're listening.", "Gone to make tea, I expect.", "Has {you} moved? I haven't seen {you} move.", "Statue. Very lifelike.", "Somebody poke {you}."],
# ---- answers
"status": ["Working on my {skill}. {left} to go until {goal}.", "{level} {skill} at the moment. Aiming for {goal}.", "Same as ever. {skill}, {skill}, {skill}. Then a pie.", "Trying to get {goal} {skill} before the week's out.", "Filling bags, emptying bags. {goal} {skill} or bust.", "I told someone I'd hit {goal} {skill}. Big mouth.", "{skill}. It's not exciting, but it's honest.", "Chasing {goal} {skill}. It's winning."],
"status_rest": ["Just stretching my legs between trips.", "Nothing at all, and doing it well.", "Having a breather. Then {skill}, probably.", "Deciding. It's an important part of the job.", "Watching the world go by. It's very round today.", "Talking to you. It's going fine so far."],
"join": ["Lead on, {you}.", "I'm in. Let me get my good socks.", "Right behind you.", "Finally, something to do.", "I'll bring the bread.", "You point, I'll hit.", "If we die, it was your idea.", "Been waiting for someone to ask."],
"join_no": ["Too tough for me, sorry.", "Can't, I'm on a roll here.", "Maybe later. My feet hurt.", "I need a bit more practice for that.", "Not with these boots.", "Ask me when my bag's empty."],
"team": ["Keep at it!", "I'll take the left.", "It's slowing down!", "Eat something, {you}!", "Don't let up!", "Why is it looking at me?", "Nearly there!", "Mind the swing!", "On me! No, not on me!", "That hurt it!"],
"team_win": ["We did it!", "Did you see that? Tell me you saw that.", "My hands are shaking. Good shaking.", "That's one for the wall.", "You take it, {you}. I'm just glad to be alive.", "Again? Maybe after a sit-down.", "Nobody will believe this.", "Good team."],
"team_end": ["That's me spent. Thanks, {you}.", "Good run. Same again sometime?", "I'd better get back to it.", "Shout if you need me.", "My bread's gone. So am I.", "Off to tell everyone about this."],
"race_yes": ["You're on.", "Round the course? Easy.", "Loser buys the bread.", "I was born ready. Well, born early.", "Fine, but no shortcuts.", "Fenn, you watching this?"],
"race_won": ["Ha! Fresh legs.", "Good run, {you}. Mine was better.", "And the crowd goes mild.", "I'll take that.", "Want another go?", "You nearly had me at the dresser."],
"race_lost": ["How? How did you do that?", "My lace came undone.", "Best of three?", "Fair's fair. Here's your money.", "You're quicker than you look, {you}.", "I let you have that. I didn't let you have that."],
"sell": ["I've got {n} {item}. {price} each, fresh today.", "{n} {item}, {price} apiece. Saves me the walk.", "Could let you have {n} {item} at {price}.", "Take this {item} off my hands? {price} each."],
"buy": ["I'm after {item}. I'll pay {price} each.", "Got any {item}? {price} a go.", "I need {n} {item}. {price} each, no questions.", "Paying {price} for {item}, if you have any."],
"deal": ["Done. Pleasure.", "Deal!", "Lovely. You've saved my legs.", "Good doing business.", "Shake on it. Ow. Strong grip."],
"no_deal": ["No? No harm done.", "Suit yourself.", "Someone else's luck, then.", "Can't blame me for asking."],
"no_trade": ["Nothing to trade just now.", "Bag's empty, purse is empty, head's empty.", "Catch me after a few more trips.", "We've only just traded. Give me a minute."]}

# Two adventurers talking: A, B, A...
PAIRS = [["How far to the mine from here?", "North-east, over the bridge. Follow the noise."], ["Is it worth climbing over all that furniture?", "Ask my knees.", "Your knees don't look happy."], ["Have you seen my bucket?", "Which one?", "The sad one."],
["What's the most useful skill?", "Cooking.", "Everyone says that until the ogres come."], ["You're still here?", "You're still here.", "Fair."], ["I nearly had a sapphire.", "How nearly?", "I saw a picture of one."], ["Is that a new cape?", "It's a tablecloth.", "It suits you."],
["Fancy a trip to the crypt?", "I fancy living.", "So that's a maybe."], ["What are you saving for?", "Dusksteel stovepipes.", "Cold in winter, those."], ["I dreamed I was a chicken.", "How was it?", "Short."], ["Swap you ten logs for a pie.", "What kind of logs?", "What kind of pie?"],
["Do you ever read the signposts?", "There are signposts?"], ["Careful, the guard's watching.", "He's asleep with his eyes open.", "Impressive."], ["How do you get your armour so shiny?", "I never use it."], ["I've got a plan.", "Is it the same plan as yesterday?", "It's louder."],
["Do snibs have kings?", "They have a chair and an argument."], ["How good are you now?", "Better than you.", "You haven't even asked me yet."], ["Who taught you to fish?", "The fish.", "They did a poor job."], ["I'm thinking of buying that big house.", "With what?", "Thinking is free."],
["That's my spot.", "It's a public spot.", "It has my elbow marks in it."], ["Ever been to Frostholm?", "Once. I'm still thawing."], ["Is Merrin's raft safe?", "It floats.", "That isn't what I asked."], ["Why do you carry three hammers?", "In case I lose two."],
["Do you think the Reeve is real?", "Somebody's eating the cake."], ["Lend me a coin?", "What for?", "To throw in the fountain.", "No."], ["What's that smell?", "Adventure.", "It's fish."], ["I could beat a wolf.", "One wolf?", "A small one. Asleep."],
["Did you bury the bones?", "I thought you did.", "Run."], ["Race you to the well.", "I'm at the well.", "Rats."], ["Nice hat.", "Thanks. It's a pot."], ["Is it always this busy?", "This is quiet. You should see cake day."],
["How many onions is too many?", "How many have you got?", "Never mind."], ["I'm retiring.", "You said that last week.", "I was practising."], ["Which is better, a cleaver or a bread knife?", "Depends. Are you a loaf?"], ["Captain Rhea smiled at me.", "Are you sure?", "No."],
["Can you swim?", "In this armour? Briefly."], ["I found a secret passage.", "Where does it go?", "Into a wall."], ["Got any advice for a beginner?", "Bring food.", "And then?", "More food."], ["My boots are haunted.", "They squeak.", "That's how it starts."],
["What did you spend it all on?", "Arrows.", "Where are the arrows?", "In things."], ["How do you know when bread's done?", "When Marla stops shouting."], ["Do you believe in the Hollow King?", "I believe in not going to check."]]

# Real directions, checked against the map and the level tables. Used to answer "where should I train?".
TIPS = {
"woodcutting": [[1, "Plain trees. There are plenty past the farm, and more by the Timber Yard."], [15, "Oaks, out west in Greyoak Forest. There's a Left Luggage trunk in there."], [30, "Willows round Willow Pond, south-west. Nice and steady."], [45, "Maples, on the west coast past Greyoak."], [60, "Yews. Two on the west coast, and one by the Timber Yard."], [75, "Elder trees, far north-west. Only two, so be quick."]],
"mining": [[1, "Copper and tin at the Ironback Mine, north-east over the river."], [15, "Iron, in the middle of the mine. Bring a better pick."], [30, "Coal, on the east side of the mine. You'll want lots for steel."], [40, "Gold's on the far east edge of the mine."], [55, "Dusksteel, at the north end of the mine."], [70, "Nightsteel. Under the graveyard with the golems, or on Cinder Isle."], [85, "Sunsteel. One rock in the deep, one on Cinder Isle."]],
"fishing": [[1, "Net mudlings at Saltwhistle Docks, straight south."], [5, "Get a rod and bait from Old Pike and try for buttonfish."], [20, "Fly fishing on the river, by the bridge. Take feathers."], [40, "Bellclaws off the end of the docks. You'll need a pot."], [50, "Needlenose at the docks, with a fish spear."], [76, "Grinners. Same spot as the needlenose, worse temper."]],
"cooking": [[1, "Cook what you catch. The range at the docks is a few steps from the water."], [15, "Trout. Marla's ranges are right by the square."], [40, "Bellclaw, or cakes if you've a cow handy."]],
"smithing": [[1, "Smelt copper and tin in Garrick's forge, then use the anvil. South-west of the square."], [15, "Iron, though half of it crumbles."], [30, "Steel. One iron, two coal."], [50, "Dusksteel bars take four coal each. Start digging."]],
"firemaking": [[1, "Light logs anywhere flat. Burn the best your level allows."]],
"fletching": [[1, "A knife and some logs. Arrow shafts first. Everyone needs arrow shafts."], [20, "Oak hunting bows. String them with spun flax."]],
"crafting": [[1, "Cows. Get the hides to Hesk, and then sew them up."], [20, "Cut gems, if you can find them. It pays."]],
"runecraft": [[1, "Dig motestone, then run it to the breeze well in the south-west."], [9, "The loam well's just over the bridge, south of the road."], [14, "The ember well, past Fenn's course."]],
"agility": [[1, "Fenn's course, over the bridge to the east. Full laps pay best."]],
"thieving": [[1, "Villagers won't miss three coins. Much."], [5, "The baker's stall, when the guards look away."], [40, "Guards carry more, and hit harder."]],
"prayer": [[1, "Bury every bone you see. Ogres leave big ones."]],
"herblore": [[1, "Mossleaf and a spider fang. Yarrow will show you."], [38, "Candle draughts. They need grave dust from the skeletons."]],
"farming": [[1, "Tansy's patches at Millbrook. Potatoes first."], [9, "Herbs. One seed a patch, and hope."]],
"slayer": [[1, "Ask Captain Rhea, north-west of the square."]],
"construction": [[1, "Bram's sawmill, north of the chapel. Planks first."]],
"hunter": [[1, "Sable will start you on finches, west of the forge. You need wheat, and nothing to do."], [23, "Stoats in Greyoak, with a warm stove."], [53, "Sneezers on Coconut Key. Leave the onions at home."]],
"sailing": [[1, "Merrin at the docks gives you a raft for nothing."], [15, "The Palm Strait opens up at 15."], [35, "The Frozen Reach. Wrap up."]],
"attack": [[1, "Chickens and cows at Millbrook. Keep the bones."], [10, "The snib camp, north-west."], [20, "Skeletons in the graveyard, north."], [35, "Ogres below the mine. Long bones, too."]],
"ranged": [[1, "Shoot cows from the fence. Pick up your arrows."], [20, "Wolves in the Ashfields, from a distance."]],
"magic": [[1, "The first few spells, on cows. Maelis sells the motes."], [21, "There's one that turns junk into coins. I've turned some good things into junk first."], [55, "A better one. You'll never sell a cleaver again."]]}

names = [n.strip() for n in NAMES.replace("\n", "|").split("|") if n.strip()]
VARS = {"you", "name", "skill", "level", "goal", "left", "item", "price", "n"}
bad = []
def check(ok, what):
    if not ok: bad.append(what)
low = [n.lower() for n in names]
game = sys.argv[1]
npcs = set(re.findall(r'"name": "([^"]+)"', open(os.path.join(game, "scripts/core/db.gd")).read()))
for n in names:
    check(len(n) <= 12, "too long: %s (%d)" % (n, len(n)))
    check(low.count(n.lower()) == 1, "twice: " + n)
    check(re.fullmatch(r"[A-Za-z0-9 ]+", n), "odd letters: " + n)
    check(not any(n.lower() in x.lower().split() or n.lower() == x.lower() for x in npcs), "clashes with a townsperson: " + n)
flat = [(t, l) for t in LINES for l in LINES[t]] + [("pairs", l) for p in PAIRS for l in p] + [("tips", l[1]) for t in TIPS for l in TIPS[t]]
seen = set()
for t, l in flat:
    check(len(l) <= 90, "line too long in %s: %s" % (t, l))
    check(all(v in VARS for v in re.findall(r"\{(\w+)\}", l)), "unknown word in braces: " + l)
    check(l.isascii(), "not plain letters: " + l)
    if t not in ("pairs",): check(l not in seen, "line used twice: " + l)
    seen.add(l)
if bad: print("\n".join(bad)); sys.exit(1)

def block(o, pad):
    return "[\n" + ",\n".join(pad + "\t" + json.dumps(x) for x in o) + "\n" + pad + "]"
rows = [names[i:i+10] for i in range(0, len(names), 10)]
out = "{\n\"names\": [\n" + ",\n".join("\t" + ", ".join(json.dumps(n) for n in r) for r in rows) + "\n],\n\"lines\": {\n"
out += ",\n".join("\t%s: %s" % (json.dumps(t), block(LINES[t], "\t")) for t in LINES) + "\n},\n\"pairs\": " + block(PAIRS, "") + ",\n\"tips\": {\n"
out += ",\n".join("\t%s: %s" % (json.dumps(t), block(TIPS[t], "\t")) for t in TIPS) + "\n}\n}\n"
json.loads(out)
open(os.path.join(game, "data/adventurers.json"), "w").write(out)
print("names", len(names), "| single lines", sum(len(v) for v in LINES.values()), "in", len(LINES), "situations | conversations", len(PAIRS), "with", sum(len(p) for p in PAIRS), "lines | tips", sum(len(v) for v in TIPS.values()), "| all lines", len(flat))
