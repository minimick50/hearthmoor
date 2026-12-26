# Hearthmoor

A single-player game about a small town on a wide moor, and about getting good at things. Chop, brew, bake, sail, poke about under the ground, build a bridge with your own hands, and get to know the people, most of whom are in the middle of something.

It is drawn like a storybook, in ink and dusk, and its pages are stitched out of felt. Every model, picture, tune, map and line was made for it, in Godot 4.8 and Blender.

## Play

**[Play in your browser](https://minimick50.github.io/hearthmoor/)**. Nothing to download. Best on a computer with a mouse or a controller.

Or download one, unzip it and run it. You do not need Godot.

| Computer | Download | Then |
|---|---|---|
| Windows | [hearthmoor-windows.zip](https://github.com/minimick50/hearthmoor/raw/downloads/hearthmoor-windows.zip) | Run `Hearthmoor.exe`. If Windows warns about an unknown publisher, choose **More info**, then **Run anyway** |
| Linux | [hearthmoor-linux.zip](https://github.com/minimick50/hearthmoor/raw/downloads/hearthmoor-linux.zip) | Run `Hearthmoor.x86_64` |
| Browser | [hearthmoor-web.zip](https://github.com/minimick50/hearthmoor/raw/downloads/hearthmoor-web.zip) | In the unzipped folder run `python -m http.server`, then open `http://localhost:8000` |

To make your own builds, open the project in Godot and choose **Project > Export**. The three presets are already set up. The downloads above use a smaller Godot, without the parts that the game never touches: `tools/engine/build.sh` makes it. For the browser version, also copy each `assets/audio/music_<name>.ogg` to `music/<name>.ogg` next to `index.html`; the game fetches each piece when it is first wanted.

## Open it in Godot

1. Install Godot 4.8 or newer (the standard version, not .NET).
2. In the Project Manager choose **Import** and pick `project.godot`.
3. Press **F5** to play.

## Controls

| Action | Control |
|---|---|
| Walk, use, attack | Left-click |
| Everything else you could do there | Right-click |
| Turn the camera | Arrow keys, WASD, or drag with the middle mouse button |
| Zoom | Mouse wheel |
| Run or walk | R, or the lowest thread on your name card |
| Which way is what | The strip along the top. Click it to face north |
| Steer your boat | Left-click the water or the sea chart |
| Trim the sails in a gust | Space, or the button in the sailing panel |
| Answer a heavy blow: brace, step aside, strike first | Q, E, F, or the buttons that come up |
| A good stroke, while you work | Space, as the ring closes |
| Flourish, if your weapon has one | X |
| The map | M. Drag it to move, use the wheel to zoom. N puts a little one under your name |
| Your belt | Drag things from the satchel on to it. Keys 1 to 8 |
| What an item does | Rest the mouse on it |
| Buy and sell | Click a price tag in a shop, or something in your satchel while the shop is open. *Take it back* undoes the last sale |
| Left Luggage tabs | Drag an item on to a tab, or right-click it |
| Bigger writing, no ink lines, no night | The last ribbon, then *More settings* |
| The pages at the side | The ribbons on the right, or F1 to F8. The same ribbon again shuts it |
| What just happened | It fades away at the bottom left. The patch beside it has the whole day |
| Close a window | Escape |

On a phone or tablet, turn it sideways. Tap to walk or use something, press and hold for the menu that a right-click gives, drag to turn the camera, and pinch to zoom. Items, lists and the map can be dragged with one finger. The writing starts out bigger on a phone, and *More settings* can change that.

### Steam Deck, or any controller

Press a button and the game changes over to the controller. A mouse, the trackpads and the touch screen go on working at the same time.

| Action | Button |
|---|---|
| Walk | Left stick. Press it in to run or walk |
| Look round | Right stick. Press it in to face north |
| Zoom | D-pad up and down |
| Use what has the ring round it: talk, chop, fight, pick up | A |
| Everything else you could do there | X |
| Pick out something else | L1 and R1 |
| Stop, or go back | B |
| Your satchel and the other pages | Y. L1 and R1 turn the page, B comes back |
| Your belt | Hold L2, and press the button that's drawn on the loop |
| Flourish, if your weapon has one | R2 |
| Answer a heavy blow: brace, step aside, strike first | X, B, A |
| A good stroke while you work, and trimming the sails | A, as the ring closes |
| The map | View. The stick moves it, L2 and R2 zoom |
| What to do next | D-pad left |
| Talk to your friends | D-pad right. Letters come up to choose from |
| Settings | Menu |
| In a window | The left stick or the D-pad goes from one thing to the next. A chooses, X is its menu, the right stick scrolls, Y is the search box, R1 goes over to the satchel and back |

On a Steam Deck: go to Desktop Mode, download and unzip the Linux version, right-click `Hearthmoor.x86_64` and choose **Add to Steam**. Then start it from Gaming Mode. If the sticks do nothing, open its controller settings and choose the layout called **Gamepad with Mouse Trackpad**.

The game saves every 30 seconds, when you quit, and when the window loses focus.

## First ten minutes

1. Talk to Warden Tobin, just south of where you start, and to Wilf Tallow, who is standing by a cold fireplace.
2. Chop a tree, then click the tinderbox and the logs to light a fire.
3. Net some mudlings at Saltwhistle Docks, south of town, and cook them on the fire.
4. Mine copper and tin at Ironback Mine in the north-east. Smelt them in the forge in town, then hammer the bars at the anvil.
5. Ask Baker Marla about her cake. That is the first quest.
6. Find Pip in the square, ask Tansy about the goose, and buy or find a spade. If something drops a shiny scrap, read it.
7. With 2 favours, ask Warden Tobin what is past the beach. A road floods and dries with the tide, and at the other end is Tallowgate, the candle city.
8. South of Tallowgate is the Sallowfen. It wants level 20 Building and Woodcraft to get in, and there is something under the water.

After that the world opens up in several directions, and you can take them in any order your levels allow:

| Place | How to get there | Good from |
|---|---|---|
| Greyoak Forest, Snibtown and the Rootcellar | West of Hearthmoor | The start |
| Ironback Deep | Under the mine, in the north-east | Level 20 or so |
| The Kettle Hills | The road east of Tallowgate | Level 35 |
| The Long Dry, a desert with the city of Tamarisk | A ship from Saltwhistle Docks | Level 30 |
| The Verge, a jungle | The same ship, or on foot from the desert | Level 45 |
| The Glassmoor and the Inverted Tower | South of the Kettle Hills, or a causeway from the Sallowfen | Level 60 |
| The Roof, snowy mountains | On foot from the south of the jungle, or by ship | Level 40 |
| The Forfeit, where the story ends | South-east of the Kettle Hills, or Crispin's coach from Tallowgate | Level 80 |
| The Southern Deep | Your own boat, and a deck gun | Level 55 Seafaring |
| The Laurels, where heroes retire | Crabtree's mate, on Saltwhistle Docks, your own boat, or the Viaduct once you have built it | Level 75 and up |

The journal puts quests in order of difficulty, and Warden Tobin will suggest one that suits you. Anybody whose quest you finish owes you a favour, and means it: once a day you can ask (right-click them), and they do whatever they would be good at. Marla bakes, Old Pike has a fish, and Captain Rhea has a word about your left. The journal has a list of who can be asked.

### The Unders

Eighteen dungeons, one for every five renown from 15 to 100. Each has its own monsters, a puzzle that opens the last door, a boss with a trick, and something to keep. Orla Tench, by Patch and Thread in Hearthmoor, has the list, knows which one suits you next and gives advice about it. The level is on every door. Once you have beaten a boss, its puzzle stays solved.

Each has its own way in, which says something about what is under it, and Orla's board beside it with the number on. The last one is the door with eighteen lamps, behind the houses south of the square. A lamp lights for every dungeon that you have beaten.

Four quests go with them. Orla has lost her brother down there, and when he is back he has something to say about the stairs. After the last dungeon, talk to him again.

### Old Jack's Yard

Go through the frozen gate at the north-east corner of Hearthmoor, by the river, at any level. Old Jack is February, and a giant, and he sits down in the snow because he is cold. You and five others knit him a cardigan. Shear the four coloured sheep, and knit on the four frames: the ball on top of a frame is the colour that it wants next. He sneezes, so pick up the stitches when they run, carve another needle when one snaps, and wrap up anybody who freezes. When the last row is done, find the buttons in the snow and sew them on. It pays in Handcraft, Growing and Whittling, and Bridie swaps snowflakes for things to wear.

The journal lists 30 first things to do, which lead you through most of the skills. Next to them are the quilts: one for every place, with a patch for each thing worth doing there. Sew them on in any order. A quilt pays by how many it has.

### Number Thirteen

In Chandlers' Row, in Tallowgate, there is a house that is only there some of the time. Mr. Crimp, the lodger, stands outside it. You go in with three adventurers, for renown of about 40, 70 or 100. There are five rooms, picked from eight and never in the same order: some want a fight, and some want you to cook, stoke, garden, burgle or read. Then there is the Landlady. When she says LISTEN, stop fighting. Falling over costs points and nothing else. At the end you can open the lost property, which holds some of the best things in the game.

### The Runaway Kettle

Dolly is a kettle the size of a shed, and somebody has put her on wheels. Every half an hour or so she gets away and goes down one of the five roads out of Hearthmoor, because she has never been anywhere. Bartleby Spout, south of the square, shouts about it, and he will let her go if you ask him. Keep her hot with logs, knock her dents out, clear whatever is lying in the road ahead, and keep off the snibs, who have only got the one pot and want a bigger one. If she goes cold, you can push.

It takes about six minutes alone at any level, and less with friends, who all have the same Dolly. It trains Kindling, Smithing, Mining, Woodcraft, Building and Strength. At the end of the road there are tea chests, with teacups in them, and the clothes of a stoker, and sometimes something that goes toot.

### The Big Ones

Every half an hour or so something enormous turns up somewhere: a goose, a crab, a hog, a boiler with legs, and two more far from home. Hattie Bellows, in Hearthmoor's square, shouts about it, a red mark shows it on the map, and other adventurers come running. Anybody can join in. It goes easy on low levels, and if you cannot hit it you can feed the people who can. Everybody who helps gets a sack. If you would rather not wait, ask Nettie to wake one up.

## The Hearth

There is a fireplace in the middle of Hearthmoor's square. The town is named after it, and it has been out for eighty years. Wilf Tallow is its Keeper, and he will tell you why.

Once it is lit, everything you do feeds it. The first few turns at something make it leap up, and by the hundredth it is only being polite, so it does best on a day with a bit of everything in it. Quests, new levels and enormous things falling over count for a lot.

- **The town grows with it.** Each time the fire grows, the town wants to make something, and you choose what: a long table, lanterns over the square, a bandstand, an oven that never burns anything, a clock tower and more, twelve in all. Each one is really built, stays there, and is good for something. Bring what it needs, or send for it.
- **Sit by it once a day.** A day lasts forty minutes. Tell the fire about yours, and it picks a few skills that you have been neglecting. You learn those faster until the next day.
- **In the evening** people come out and sit round it, and what they talk about is you.

- **Other towns want one too.** When the Hearth has become a good fire, Wilf will give you an ember in a pot. Carry it to the cold hearthstone in Tallowgate, Kettlebeck, Tamarisk, Eaveswick or Camp Nearly. You have a quarter of an hour, less in the rain, and a teleport blows it out. Each fire grows on whatever you do in its own land: lanterns and soup first, then something that the town is proud of, a little more XP there, and a road through the smoke from one fire to the next.

- **And why did it go out?** Everybody in Hearthmoor knows: something came down off the moor and ate it. When the Hearth has become a good fire again, there are footprints round it in the mornings. Talk to Wilf. (Renown 35.)

The quest list shows how the fire is doing.

## The hours and the weather

A day lasts forty minutes, and most of them are spent in the hours that look best. The little sky at the end of the strip along the top shows where the sun is and what is coming down. Rest the mouse on it to see what the weather is good for: fish bite better in the rain, spells hit harder in a storm, and nobody sees your hands in the mist. It snows in the cold places, and the desert has its own ideas.

Some things only happen at certain times:

- **At first light** there is dew on the grass. Bring an empty vial. Drink it, or pour it over something that is growing.
- **At dusk** people come out to sit by the Hearth.
- **After dark** there are moths, all over the moor, and somebody has been stealing the lamplight in Hearthmoor. Silas Sconce, at the corner of the square, would like to know who. (Level 5 Coaxing, and a butterfly net.)

People do something about it. When it rains, umbrellas go up, or whatever was nearest. After dark there are lanterns, and in the snow there are scarves. Rain leaves puddles, snow and sand keep your footprints for a while, there are butterflies by day and fireflies by night, and sparrows get out of your way.

Day, night, weather and lightning can each be turned off in the settings. Whatever only happens after dark still happens, even if you never see the dark.

## Working

No tree and no rock is locked. The level beside its name is where it stops being hard work, and below that it goes slower and slower. Each blow takes a bit off, the cut is still there if you go away, and when enough has gone the tree comes down (or the rock falls open) and everything in it is yours at once. Catch the ring just before a tree goes and you get a clean fall, with an extra log. Half way through a rock there is a crack to hit.

While you chop, dig, fish, forge, cook and so on, a ring closes round what you are doing every ten or fifteen seconds. Press **Space** (or tap the patch) just as it shuts, and you get an extra go straight away. Five in a row is three extra goes. If you miss one, or never look, nothing is lost. It can be turned off in the settings.

## Fighting

There are no lessons to pick. **You get better at what you do.** Something light teaches Swordplay, something heavy teaches Brawn, a lid on your arm teaches Guard, and so does everything that misses you while you are in the fight. Being hit teaches Heart.

What you do pick, on the *How You Fight* page, is **how you feel about it**: level-headed (you aim better, and have longer to answer a heavy blow), cross (you hit harder, and forget to look after yourself), stubborn (things bounce off you, and you don't hit as hard) or showing off (good answers count twice, and one wrong one loses the lot).

Whatever you use for long enough begins to **fit your hand**, and then you aim better with it. It goes by the kind of thing, so a new carver in a better metal fits just as well as the old one.

Nobody in Hearthmoor ever made a sword. Smiths make things for kitchens, and make them big: paring knives (quick), carvers, cleavers (never a light blow), bread knives (they go there and back), skewers to throw, and pot lids.

Three things that match, on your head, your body and your legs, make a **set**, and a set does something extra, all the time. Any weapon goes with any set. There are 25 of them, and each piece says what its set does. The first few:

| Metal | | Hide | | Robes | |
|---|---|---|---|---|---|
| Bronze | You mend faster | Leather | 1 shot in 5 uses nothing up | Apprentice | 1 spell in 5 uses no motes |
| Iron | Hits on you are 5% softer | Riveted | You aim 5% better | Silkweave | You hit 5% harder |
| Steel | You hit 5% harder | Wolfhide | You shoot 2 paces further | Owlfeather | 1 blow in 10 lands twice |
| Dusksteel | 1 hit in 10 misses you | Drakehide | 1 hit in 10 misses you | Duskweave | Hits on you are 15% softer |

You hit back by yourself, and that will do for small things. Anything bigger draws back now and then for a **heavy blow**. A ring closes round it, and you have time for one answer:

| Answer | Key | Good for |
|---|---|---|
| Brace | Q | Blades, teeth and claws |
| Step aside | E | Arrows and spells. It costs breath |
| Strike first | F | A gamble: hit first, and you may spoil it |

The later you answer, the better it works, and just in time it takes nothing at all and leaves them open. A run of good answers puts you in the swing of it: the five beads over your belt fill up, your blows get heavier, and at five the next one cannot miss. If you would rather not, there is a button on the *How You Fight* page that shrugs them off for you, and fights are no harder than they need to be.

A **vow** is a promise. The Vow of the Ox makes you hit harder for as long as you don't eat, and the Vow of Stone hardens your skin for as long as you don't run. Break one and it goes out, and takes a bit of your candle with it. A few only hold while something is so: the Kestrel wants you to travel light, and the Lantern wants you to wear nothing that clanks. **Wards** ask for nothing, and cost nothing until they have to stop a blow.

## Getting better

- **What next?** At the top of the quest list, and Warden Tobin will tell you as well. It looks at how you are getting on, and suggests things that suit you: rewards that are waiting, crops that are ready, the next quest and dungeon, and a good way to train whatever is lagging behind.
- **Where to train.** Click any skill on the *What You Know* page, then press *Where to train*. It lists every way to train that skill, the level for it, and where it is.
- **The Trades Cellar.** Down the steps on the west side of the square. Martha Rule has orders for sixteen skills (chop this, cook that), paid in experience, coins and chits. Chits buy carriers that hold what you gather, working clothes, tree seeds and more. There are orders boards in six towns.
- **Things to do in the Cellar.** The Rungs train Footwork and the Serjeant's drill floor trains five combat skills. Hob pays for repairs in the towns (Building). The charm bench turns jewellery into charms (Motecraft).
- **Things to do outside.** Raise timber and fruit trees (they have names, and now and then they want something: a prop, a drink, a scarf or some company), hang up birdhouses (birds rent them, and leave a review), tend eight wayside shrines, burn charcoal, make fireworks, wash lucky dirt, pick locked tins, and weigh your biggest fish.
- **The monster book.** In the journal's log, on the Lore page, or right-click a creature and choose *Look-up*. Each creature has a page that fills in as you beat more of them: what it is weak to, what it carries, and the odds of getting it. New ranks give Lore experience, presents, and a little more damage against that creature. Kills from older saves count.
- **The Viaduct.** From level 60 in Delving, Kindling and Building (and 50 in Footwork, Motecraft and Vows), talk to Isolde Marl on the east coast of the Kettle Hills. Cut stone, burn lime, shape beams, and build eight arches across the sea to the Laurels. Each one stays where you put it, and at the end you can walk across. After that the weather cracks an arch now and then, and Isolde pays for repairs.
- **Hedge magic.** From level 45 Spellwork, talk to the woman in the hedge at Millbrook Farm. There are twelve more spells to learn, which burn over time, slow a creature down, spread to its friends, or give some of the damage back to you as Health. The Spells page has a part for them, and one each for fighting, travelling and everything else.
- **Garden beds.** They sleep three. Put something different in each row, and find out who gets on with whom: good neighbours give more, and now and then they leave a seed between them of something better than either. Some of them can't stand each other. The bed will say so.
- **Courses.** Take what's on a course in any order you like, each thing once, and that's a lap. The best you've ever done goes round with you as a ghost. The closer you keep to it the more you learn, and most of all when you get in front.
- **Growing into things.** Nobody stops you from putting anything on. If it's made for a stronger arm than yours, it only does a part of what it could until you've grown into it. At an anvil, what you have already can be made over into the next metal, for fewer bars than a new one, and it still knows your hand.
- **Stalls.** Take something, and leave something of yours in its place. The more alike they are, the less likely it is that anybody notices. Bread for a cake is a good bet. A bone for a ruby isn't.
- **Fishing.** There's one fish on the line at a time, and you bring it in. You can try for any of them, but a fish that's stronger than you comes in slowly, and may get away. Now and then something bigger takes hold of the one you've got. Catch the ring, hold on, and it comes straight in.
- **Graves.** Bones of a kind go in one grave together, and it stays there for a while with a marker on it. Stand by it and your candle burns up again, until there's no more light in it. Every name goes in a book, and with an altar in your own house you can read them out.
- **Staves.** A staff that looks after breeze motes wants them back. Whatever you've thrown at something flies home to the staff when it goes down. Spells that aren't thrown at anybody don't take any.
- **Four kinds of weather.** Breeze spells are quick. Rill soaks whatever it hits, and it hits you softer for a while. Loam is slow and heavy. Ember goes on burning for a moment. Muddle turns a thing into some other thing, worth about as much, and Kettle Breath does what a fire does, wherever you are.
- **Captain Rhea's pages.** She doesn't want creatures counted, she wants to know about them. Pick one of three, and find out what it's like close to, how many there are, what it does when it means it, and what it has on it. Two things are enough to hand in, and four are better.
- **Flourishes.** Some weapons can do something special. Landing blows winds it up, and the *How You Fight* page says how many more it wants.
- **Pockets.** A hand goes deeper into a pocket for as long as you leave it there. The deeper it is, the better the things it finds, and the likelier somebody is to notice. Take it out in time, and it's all yours.
- **Weaknesses.** Most creatures dislike one kind of spell. Wolves and spiders hate ember spells, drakes and golems hate rill, skeletons hate loam, and crabs hate breeze. The right spell hits more often, and harder.
- **Knacks.** Every skill has one: more accurate blows, a second log, a faster boat. You get a point to spend at levels 20, 40, 60, 80 and 100 in each skill. The button is at the bottom of the *What You Know* page.
- **Mastery.** Past 100, a skill goes on for another twenty steps, with more points on the way.
- **The Long Cape.** Madame Selvedge, by the market in Hearthmoor, makes one cape and never stops. Every skill that you bring to 100 is another band on it, in its own colour, until it touches the floor. While you wear it, the knack of every skill in it is two ranks better.
- **The Pegboard.** In Hearthmoor's square, and in Tallowgate and Tamarisk. Write on a note what you want or what you have, and hang it on one of four pegs. Somebody comes along, sooner if the price is kind. There is only so much of anything about each day, and more when the sun comes up.
- **If you fall over** you wake up by the Hearth in everything you had on. Your satchel stays where you dropped it, with a mark on the map and the compass. If you have not fetched it in 15 minutes, somebody kind hands it in at Left Luggage. Nothing is ever lost.
- **Odd corners.** Twenty-seven small scenes out where there used to be nothing but grass, each with something to look at. The Log counts the ones you have found.
- **Three metals after steel.** Dusksteel, nightsteel and sunsteel: steel that was left out for the evening, all night, or until the sun came up.
- **Contracts.** The board by Left Luggage asks you to beat bosses again: twice, against the clock, or without eating. It also keeps your best time against each of them.
- **Duchess's scraps.** She's a magpie, and she drops things. Read a scrap, and she comes down to see who has it, and then shows you where she got it from, a hop at a time. Now and then the scrap says who to show it to, or where she's gone. At the end is one of her stashes. The harder two kinds come from strong monsters and bosses, and only send you to places that you have already been to. Somebody else may be following her as well.
- **The Long Stair.** Next to the empty house in Hearthmoor, a way down with no bottom. Every floor is harder than the last, and every door wants a different skill. You cannot lose anything down there.

## Other adventurers

You can play Hearthmoor alone, or with friends (see below). The other adventurers you meet are simulated: they train, put things by, chat, trade and can join you in a fight, but nobody is controlling them. Settings, then More settings, changes how many there are, or turns them off.

## Playing with friends

Press **G**, or the button in the settings, and make a room. It has a code of six letters and numbers, and a link that has the code in it. Up to eight people who have the code can come in. You see each other walk, work, fight, sail and wave, and you can talk: press **Enter** or tap the line at the bottom left, type, and press Enter or **Send**. A green mark on the compass is a friend.

**You share a world.** The monsters are the same ones for all of you, with one row of hitpoints, and they can turn on anybody. Everybody who has had a hand in a kill gets the kill, the experience for their own blows, and things of their own from it, so nobody has to race for them. With a boss it is enough to be there. A tree that somebody cuts down is down for everybody, a fire that somebody lights is there to cook on, and it is the same time of day and the same weather. The made-up adventurers stay at home while you have company.

**You can help each other.** Your friends' health is under your own name. Click somebody there, or right-click them, to feed them, give them something from your satchel, or follow them. With a friend beside you, you learn a tenth more from everything. If a friend is a long way off, **Catch-up** gets you a cart to them, as long as you have been there before.

**Some things are made for company.** There is one Big One and one Dolly for everybody in the room, and whoever comes late can still join in. In the Unders, a door that one of you opens is open for all of you, the boss is the same boss, and where it marks the ground it is hot for everybody. When one of you knocks at Number Thirteen, the others are asked along, wherever they are, and take the places of the adventurers. All of you work on the same rooms, the Landlady is there for all of you, and there is a chest each. If the one who knocked has to go home, the rest carry on. Right-click the ground and choose **Point here** to show the others something: an arrow with your name on it stands there for ten seconds.

**Spar** is a friendly fight. Both have to say yes, nobody loses anything, and afterwards you are both as healthy as you were before.

**What is yours stays yours.** Quests, levels, Left Luggage, house and shops are each player's own. Nobody can take anything from you: things can only be given, and something that does not arrive comes back. Races are still run by each of you alone.

The others see the name you typed in, what your character wears, where it is, how healthy it is, and what you say. None of it is kept, and nobody is shown anybody's address. A room is only as private as its code, so give it to people you know. How the rooms work is in [service/README.md](service/README.md).

## Building, Coaxing, Noticing and Seafaring

**Building**
1. Take logs and some coins to the Timber Yard, north of the chapel. Click the sawmill to make planks.
2. Buy a hammer, a saw and nails from Bram, who stands beside it.
3. Click the boarded front door of the big house next to the yard. It costs 1,000 coins.
4. Look at the plans by the front door. Make something, put it wherever you like, and move it later if you change your mind. Things that go together, like a chair by the fire next to a bookcase, make a corner that does something for you.
5. Knock through to the other rooms, with planks to hold the ceiling up.

**Coaxing**
1. Talk to Sable at the camp west of the forge. Ask to be taught and you get a free bird table.
2. Set the bird table out near the red finches just south of the camp, and sit down close by.
3. Wait. When a finch comes to it, greet it. Animals come because they want to, and they leave a feather, a bit of fluff or something shiny behind.

**Noticing**
1. Look closely at anything that you have never looked at before. The first time always teaches you something.
2. Watch the ground when you walk. Small things glint in the grass, and there are 36 that somebody lost.
3. Play I spy with Iris Peep, on the south road out of Hearthmoor. She says what a thing is like and where it is, and you go and look at it.

**Seafaring**
1. Talk to Merrin at Saltwhistle Docks and take the free raft.
2. Click the mooring at the end of the dock, then click the water to sail. Gull Rock is due east.
3. Use the task board at each port to carry cargo, and sail up to the green rings to chart them.
4. Merrin builds bigger boats, faster sails and a grapnel for wrecks.

## Crabs

- **Sand crabs** live on Pincer Beach, south of Willow Pond. They look like sandcastles until you are close. **Rock crabs** live on the shore east of the mine and on Gull Rock, and look like cairns.
- They look like rocks until you stand next to them. Stand in the middle of four and they all attack.
- They hit softly and have plenty of Health, so they are good for training. After ten minutes they get used to you. Walk well away and come back to stir them up again.

## Where things are

| Folder | What is in it |
|---|---|
| `scripts/core/db.gd` | Almost all the numbers: trees, rocks, fish, crops, spells, prayers, monsters, drops, shops, recipes, quests |
| `scripts/core/house.gd` | Rooms, furniture and what each piece does |
| `scripts/core/hunter.gd` | Coaxing: what each animal likes, and how it comes |
| `scripts/content/notice/` | Noticing: first looks, small lost things, and I spy |
| `scripts/core/sea.gd` | Ports, sea areas, charting spots, wrecks, races and boat parts |
| `scripts/core/sailing.gd`, `scripts/world/boat.gd` | Port tasks, salvage, the shipyard, and how the boat moves |
| `scripts/core/` | Skills, combat, farming, conversations, the exchange, saving |
| `scripts/world/map_data.gd` | The map: the main island, the four small islands, buildings, trees, monsters |
| `scripts/world/` | Pathfinding, movement, monsters, the world scene |
| `scripts/ui/` | The name card, compass, pages, belt, speech bubbles and windows. The felt comes from `tools/make_felt.py` |
| `data/items.json` | Every item. Made by `tools/gen_items.py` |
| `tools/` | The Blender, item and sound scripts |
| `assets_src/` | Blender files for the characters and scenery |
| `docs/` | The plan, and how to add content |
| `scripts/content/` | Add-on packs for new lands, people and quests. See `docs/content-packs.md` |
| `tests/` | The automatic tests |

## Tests

```bash
godot --headless --path . -- --test
```

```bash
godot --path . -- --clicks
```

Add names to run only some parts, such as `--test skills,sailing` or `--clicks build`.

The first plays every skill, recipe, monster, quest and shop without a screen. The second plays with real mouse clicks and needs a screen.

## Licence notes

The two fonts, Jersey 10 and Jersey 15, use the SIL Open Font Licence. The licence files are in `assets/fonts`. The game runs on the Godot Engine, which uses the MIT licence. `LICENCES.txt` has the full texts, and belongs with any copy you share.
