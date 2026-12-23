// Nothing that comes in is passed on as it is. Each message is built again from the parts that the game knows, and only if they have the right shape.
export const CODE = /^[A-HJ-NP-Z2-9]{6}$/;
const WORD = /^[a-z0-9_]{1,40}$/;
const COLOUR = /^#[0-9a-f]{6}$/i;
const SLOTS = ["head", "body", "legs", "weapon", "shield", "cape", "feet", "hands", "neck", "ring", "ammo"];
const EMOTES = ["wave", "cheer", "bow_low", "clap", "dance", "nod", "shake", "shrug", "think", "sit"];
const whole = (n, lo, hi) => Number.isInteger(n) && n >= lo && n <= hi;
const tile = (p) => Array.isArray(p) && p.length === 2 && whole(p[0], 0, 4095) && whole(p[1], 0, 4095);

export function words(s, most) {
	if (typeof s !== "string") return "";
	// No control characters, nothing that turns the writing round, and no more than one space at a time.
	return [...s.normalize("NFC").replace(/\s+/g, " ").replace(/[\p{Cc}\p{Cf}\p{Co}\p{Cn}\u2028\u2029]/gu, "").replace(/\p{M}{3,}/gu, "").replace(/\s+/g, " ").trim()].slice(0, most).join("");
}

function look(l) {
	const out = {};
	if (!l || typeof l !== "object" || Array.isArray(l)) return out;
	for (const k of ["skin", "hair", "shirt", "legs", "feet", "trim", "wool"]) if (typeof l[k] === "string" && COLOUR.test(l[k])) out[k] = l[k];
	for (const k of ["style", "top", "bottom", "beard_style"]) if (typeof l[k] === "string" && WORD.test(l[k])) out[k] = l[k];
	if (typeof l.carry === "string" && /^[a-z ]{0,40}$/.test(l.carry)) out.carry = l.carry;
	for (const k of ["beard", "tonsure"]) if (typeof l[k] === "boolean") out[k] = l[k];
	return out;
}

function gear(g) {
	const out = {};
	if (!g || typeof g !== "object" || Array.isArray(g)) return out;
	for (const k of SLOTS) if (typeof g[k] === "string" && WORD.test(g[k])) out[k] = g[k];
	return out;
}

export function cleanHello(m) {
	const name = words(m.name, 14);
	if (name === "" || !tile(m.at)) return null;
	return { name, at: m.at, look: look(m.look), gear: gear(m.gear), rank: whole(m.rank, 1, 200) ? m.rank : 1 };
}

export function clean(m) {
	if (!m || typeof m !== "object") return null;
	switch (m.t) {
		// What somebody did in one tick: walked, turned, started on something, swung at something.
		case "s": {
			const c = { t: "s" };
			if (Array.isArray(m.m) && m.m.length > 0 && m.m.length <= 4 && m.m.every(tile)) c.m = m.m;
			if (tile(m.at)) c.at = m.at;
			if (typeof m.l === "string" && (m.l === "" || WORD.test(m.l))) c.l = m.l;
			if (typeof m.a === "string" && WORD.test(m.a)) c.a = m.a;
			if (whole(m.f, -180, 180)) c.f = m.f;
			if (Array.isArray(m.w) && m.w.length === 2 && m.w.every((w) => typeof w === "string" && (w === "" || WORD.test(w)))) c.w = m.w;
			// A boat: which hull, which sail, where it is in tenths of a tile, and which way it points. An empty list is going ashore.
			if (Array.isArray(m.b) && (m.b.length === 0 || (m.b.length === 5 && whole(m.b[0], 0, 20) && whole(m.b[1], 0, 40) && whole(m.b[2], 0, 40950) && whole(m.b[3], 0, 40950) && whole(m.b[4], -180, 180)))) c.b = m.b;
			return Object.keys(c).length > 1 ? c : null;
		}
		case "gear": return { t: "gear", look: look(m.look), gear: gear(m.gear) };
		case "say": { const s = words(m.s, 90); return s === "" ? null : { t: "say", s }; }
		// What happened in the world that they share: up to ninety short rows, each a letter and then whole numbers or names of things. What they mean is
		// for the game to say, and it looks at them again.
		case "w": {
			if (!Array.isArray(m.e) || m.e.length < 1 || m.e.length > 90) return null;
			const e = m.e.filter((r) => Array.isArray(r) && r.length >= 1 && r.length <= 8 && typeof r[0] === "string" && /^[a-z+-]$/.test(r[0]) && r.slice(1).every((v) => whole(v, -2000000000, 2000000000) || (typeof v === "string" && WORD.test(v))));
			return e.length ? { t: "w", e } : null;
		}
		case "emote": return EMOTES.includes(m.a) ? { t: "emote", a: m.a } : null;
	}
	return null;
}
