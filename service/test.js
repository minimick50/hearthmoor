// Talks to the rooms as the game does, and as somebody who means no good. Start them first with "npm run dev", then: npm test
import WebSocket from "ws";
import { clean, cleanHello, words } from "./src/clean.js";
const AT = process.env.ROOMS || "ws://127.0.0.1:8799";
const PAGE = "https://minimick50.github.io";
let good = 0, bad = 0;
const check = (ok, what) => { if (ok) good++; else { bad++; console.log("FAIL", what); } };
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
const LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const code = () => Array.from({ length: 6 }, () => LETTERS[Math.floor(Math.random() * LETTERS.length)]).join("");
const all = [];
function come(room, how, { key = Math.random().toString(36).slice(2), v = 1, origin = PAGE, hello = "Ann" } = {}) {
	const ws = new WebSocket(`${AT}/room/${room}?v=${v}&how=${how}&key=${key}`, origin === null ? {} : { origin });
	const p = { ws, got: [], shut: 0, refused: 0, key };
	all.push(p);
	p.done = new Promise((r) => {
		ws.on("open", () => { if (!hello) r(p); else ws.send(JSON.stringify({ t: "hi", name: hello, at: [63, 65], rank: 9, look: { skin: "#d9a679", evil: "<b>" }, gear: { head: "steel_helm", pocket: "x" } })); });
		ws.on("message", (d) => { d = String(d); p.got.push(d === "pong" ? d : JSON.parse(d)); if (p.got[0].t === "no") p.shut = p.got[0].why; if (p.got.length === 1) r(p); });
		ws.on("close", (c) => { if (p.shut && p.shut !== c) console.log("FAIL", "it says one thing and does another", p.shut, c); p.shut = c; r(p); });
		ws.on("unexpected-response", (_q, res) => { p.refused = res.statusCode; r(p); });
		ws.on("error", () => r(p));
	});
	p.send = (m) => ws.send(typeof m === "string" ? m : JSON.stringify(m));
	p.all = (t) => p.got.filter((m) => m.t === t);
	return p.done;
}
// ---------------- what is let through
check(words("  hello \u202e\u0007  there\n ", 40) === "hello there", "words are tidied: " + JSON.stringify(words("  hello \u202e\u0007  there\n ", 40)));
check(words("one\ntwo", 90) === "one two", "a new line is a space"); check(words("x".repeat(500), 90).length === 90, "and cut short");
check(cleanHello({ name: "\u200b", at: [1, 1] }) === null && cleanHello({ name: "A", at: [1, 9999999] }) === null, "no name, or nowhere, is no hello");
check(clean({ t: "s", m: [[1, 2]], l: "../../x", a: "slash", z: 1 }).l === undefined && !("z" in clean({ t: "s", m: [[1, 2]], z: 1 })), "only what is known goes on");
check(clean({ t: "drop_table" }) === null && clean(null) === null && clean([]) === null && clean({ t: "emote", a: "death" }) === null, "and only from the list");
// ---------------- two friends
const r = code();
const lost = await come(code(), "join"); check(lost.shut === 4001, "nobody there: " + lost.shut);
const a = await come(r, "new"); check(a.all("you").length === 1 && a.got[0].who.length === 0, "somebody makes a room");
const twice = await come(r, "new"); check(twice.shut === 4003, "a code is only made once: " + twice.shut);
const b = await come(r, "join", { hello: "Bob" });
check(b.got[0].who.length === 1 && b.got[0].who[0].name === "Ann" && b.got[0].who[0].look.evil === undefined && b.got[0].who[0].gear.pocket === undefined, "a friend comes in and sees who is there, and no more than that");
await wait(100);
check(a.all("in").length === 1 && a.all("in")[0].name === "Bob" && a.all("in")[0].id === b.got[0].id, "and is seen");
check(!JSON.stringify(a.got).includes("127.0.0.1") && !JSON.stringify(a.got).includes(b.key), "no address and no key is passed on");
b.send({ t: "s", m: [[64, 65], [65, 65]], l: "chop", w: ["bronze_axe", ""] }); b.send({ t: "say", s: "hello" }); b.send({ t: "emote", a: "wave" }); await wait(150);
check(a.all("s").length === 1 && a.all("s")[0].m.length === 2 && a.all("s")[0].id === b.got[0].id, "steps go across");
check(a.all("say")[0]?.s === "hello" && a.all("emote")[0]?.a === "wave" && b.all("say").length === 0, "so do words and waves, but not back to whoever sent them");
const c = await come(r, "join", { hello: "Cat", origin: null }); const him = c.got[0].who.find((w) => w.name === "Bob");
check(c.got[0].who.length === 2 && him.at[0] === 65 && him.l === "chop" && him.w[0] === "bronze_axe", "somebody who comes later finds everybody where they are, doing what they are doing");
a.send("ping"); await wait(80); check(a.got.includes("pong"), "the line is kept open");
// ---------------- a bad line
const b2 = await come(r, "back", { key: b.key, hello: "Bob" }); await wait(100);
check(b.shut === 4007 && b2.got[0].who.length === 2 && a.all("out").length === 1 && a.all("in").length === 3, "somebody who comes back is only there once");
// ---------------- the wrong sort of visitor
const evil = await come(r, "join", { origin: "https://example.com" }); check(evil.refused === 403, "another page is not let in: " + evil.refused);
const old = await come(r, "join", { v: 99 }); check(old.shut === 4004, "nor another version: " + old.shut);
const odd = await come("aaaaaa", "join"); check(odd.refused >= 400, "nor a code that could not be one: " + odd.refused);
const mute = await come(r, "join", { hello: "" , key: "m" }); 
const lout = await come(r, "join", { hello: null }); lout.send("not json"); await wait(250); check(lout.shut === 4006 && mute.shut === 0, "nonsense is shown out: " + lout.shut);
const big = await come(r, "join", { hello: "Big" }); big.send({ t: "say", s: "x".repeat(5000) }); await wait(150); check(big.shut === 4006, "so is anything enormous: " + big.shut);
const flood = await come(r, "join", { hello: "Flood" }); const was = a.all("say").length; for (let i = 0; i < 200; i++) if (flood.ws.readyState === 1) flood.send({ t: "say", s: "n" + i }); await wait(500);
check(flood.shut === 4005 && a.all("say").length - was <= 31, `and a flood: ${flood.shut}, ${a.all("say").length - was} got through`);
// ---------------- a full house
const more = []; for (let i = 0; i < 9; i++) more.push(await come(r, "join", { hello: "P" + i }));
check(more.some((p) => p.shut === 4002) && more.filter((p) => p.shut === 0).length <= 6, "eight is enough: " + more.map((p) => p.shut).join(" "));
const ids = [a, b2, c, ...more].filter((p) => p.shut === 0).map((p) => p.got[0].id); check(new Set(ids).size === ids.length, "everybody has a number of their own");
// ---------------- somebody whose computer has been shut (only when the rooms are told not to wait long: STALE and LOOK)
if (process.env.QUICK) {
	const g = code(); const x = await come(g, "new", { hello: "Awake" }); const y = await come(g, "join", { hello: "Ghost" }); y.ws.pause?.();
	for (let i = 0; i < 12; i++) { x.send("ping"); await wait(500); }
	check(x.all("out").length === 1 && x.ws.readyState === 1, "nobody is left standing about: " + JSON.stringify(x.all("out")));
}
// ---------------- the last one out
for (const p of all) p.ws.terminate(); await wait(600);
const after = await come(r, "join"); check(after.shut === 4001, "and when they have all gone, so has the room: " + after.shut);
for (const p of all) p.ws.terminate();
console.log(`${good} passed, ${bad} failed`); process.exit(bad ? 1 : 0);
