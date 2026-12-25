# Progress

What is being worked on, so that a session that stops half way can be picked up by the next one. `docs/plan.md` says how things are built. This says where they have got to.

## State

**finished** · 6.9.0 is out, and nothing is half done.

(While something is being worked on, this says **working**, what on, what is already committed, and the next step.)

## Every session

1. **Look at the last one first.** Read the state above. `git status`, `git log origin/next -5`, and whether `main` and the live page are the same version. If the state says *working*, or something is uncommitted, that session was cut off: run `ck.sh` on what it touched, mend what is broken, and finish that before anything new.
2. **If the workshop has gone** (no work folder, no `godot`), fetch the `toolbox` branch and run its `setup.sh`. Its README lists the scripts.
3. **Set the state to working**, commit it and push it to `next`.
4. **Choose what needs it most.** Take the top of the list below, or something worse that has turned up. One thing at a time, small enough to finish.
5. **For each thing:** make it, look at it in a picture, write a check for it, run the suites that it touches, commit, push to `next`, tick it off here. Nothing stays uncommitted for long.
6. **Publish** when there is something worth having: bump the version, `full.sh`, mouse tests, two games in a room, `release.sh`, `verify.sh`, `win/go.sh`, `push.sh`, and compare the live page with the build. Only what has passed goes to `main`. Leave time for it.
7. **Space.** There is no limit on how big the game may be, and nothing good gets left out or cut down to save room. Just don't waste any: no dead files, no copies, nothing stored bigger than it needs to be for how it looks and sounds. GitHub refuses any single file over 100 MB, so if a download gets that far, put it up another way.
8. **Finish:** state back to finished, what is next, push.

## Rules that have been settled

- Nothing worn or carried goes by the time of day or the weather, and nobody should ever need several sets of anything.
- Simple and fun beats clever. Keep the quests, the people, the jokes, the places and the names.
- It must not turn back into a copy of the game that it was modelled on.
- The picture in the browser is not made plainer to make it faster. Speed has to come from somewhere else.
- `main` and the published game always work.
- No names, addresses or keys of real people anywhere in here.

## What needs it most

Worst first. Tick things off, and add what turns up.

- [ ] **Play it from the start as somebody new**, up to about level 20, with everything that changed from 6.3 to 6.9. Is it clear what to do? Does anything still tell people the old way (quests, signs, tutorials, the first things to do)? Is the first hour fun?
- [ ] **Every line of help and speech** against how things work now: fishing, felling, beds, graves, staves, swapping, quilts, plans, courses, growing into gear.
- [ ] **Money and experience after so much change.** Measure every skill by the hour at 1, 20, 40, 60, 80 and 99. Look for anything that makes money out of nothing: making over, swapping, seeds from neighbours, thrown motes.
- [ ] **The new windows on a small screen and with fingers:** beds, plans, putting furniture down, swapping, quilts, Rhea's pages.
- [ ] **Sounds for new things.** Falling trees, splitting rocks, a fish on the line, digging a grave, furniture going down and the ghost all borrow sounds from something else.
- [ ] **Faults that only show over time:** long random play, old saves from every version kept, two games in one room for a long while.
- [ ] **Timber and fruit plots** are still planted and left.
- [ ] **The quest list** still ends in points. Find out what favours could be good for.
- [ ] **Look at every town and land again**, by day and by night, and improve whichever looks weakest.
- [ ] **Middle levels, 40 to 70:** is there always something new to do, or a long stretch of the same?
- [ ] **Speed:** time a tick and a frame in the busiest places, and mend whatever is slow without changing the picture.
- [ ] **Things that nobody would find.** Go through what exists and make sure that somebody or something points to it.

## Log

Newest first: the session, what was done, what was published.
