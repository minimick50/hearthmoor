# Toolbox

What Hearthmoor is built and tested with, for putting the workshop back together on another machine. It isn't part of the game, and nobody needs it to play.

    git clone --depth 1 --branch toolbox https://github.com/minimick50/hearthmoor toolbox
    bash toolbox/setup.sh /some/work/folder

`engine/` has the three small engines that `tools/engine/build.sh` makes, packed. `scripts/` has everything else:

| Script | What it does |
| --- | --- |
| `ck.sh suite...` | Compiles everything, then runs those suites side by side. `packs:vale` is a suite too |
| `full.sh` | Every test, in the background, on a copy. Read `tests.log`, which ends in ALLDONE |
| `ch.sh group...` | Tests with a real mouse: walk, fight, items, people, save, build, hunt, sail, ui, touch, market |
| `lookbook.sh out`, `lookdiff.py before after` | A picture of every person, creature, thing and place, and what has changed since another set, side by side |
| `rooms.sh start`, `pair2.sh`, `same.py`, `rooms.sh stop` | Two games in one room |
| `release.sh` | Builds the browser, Windows and Linux games into `play/` |
| `verify.sh`, `win/go.sh` | Runs those builds, with an old save |
| `push.sh "1.2.3" "words"` | Publishes: `next`, `main`, `downloads` and `gh-pages` |
