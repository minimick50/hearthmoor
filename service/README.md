# The rooms

A small Cloudflare Worker that lets friends see each other in Hearthmoor. The game itself does not need it: without it, or when it is down, everybody plays on alone.

Somebody makes a room and gets a code of six letters and numbers. Whoever has the code can come in, up to eight people at once. Each room is one Durable Object. It passes on steps, clothes, movements, words, and what happens to the creatures and things around them, and it is gone when the last person leaves. What happens in the world travels as short rows of numbers and names; only the game knows what they mean (`scripts/core/company.gd`).

**What it knows.** A name that the player typed into the game, what their character wears, where it is on the map, how healthy it is, and what they say while they say it. None of it is stored, logged or shown to anybody outside the room, and nobody in a room is told anybody else's address.

**What it does not trust.** Everything that comes in is built again from the parts that the game knows (`src/clean.js`), and the game looks at it again on arrival (`scripts/core/together.gd`). Only the game's own page, or a downloaded game, can open a connection. More than eight messages a second is ignored, and somebody who keeps it up is shown out.

## Putting it on Cloudflare

GitHub does it, whenever `main` changes (`.github/workflows/rooms.yml` and `put_up.js`). It needs a Cloudflare API token that may edit Workers scripts and read the account, kept in the repository's secrets as `CLOUDFLARE_API_TOKEN`. The free plan is enough: Durable Objects of this kind are on it.

The address that Cloudflare gives it goes into `WHERE` in `scripts/core/together.gd`, with `wss://` in front. Until there is one, the game does not mention friends at all.

If the game moves to another page, that page goes into `PAGES` in `wrangler.toml`.

## Trying it here

    cd service
    npm install
    npm run dev        # the rooms, on port 8799
    npm test           # in another window

A game started with `-- --rooms=ws://127.0.0.1:8799` uses these, and so does the browser version when it is opened from `localhost:8766`.
