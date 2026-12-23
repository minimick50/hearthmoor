// Hearthmoor's rooms. Friends who have the same code are passed each other's steps, clothes and words, and that is all it does.
// Nothing is written down: a room is gone when the last person leaves it. Nobody is told anybody else's address.
import { DurableObject } from "cloudflare:workers";
import { clean, cleanHello, CODE } from "./clean.js";

const PROTOCOL = 1;
const ROOM_FOR = 8;
// The game says something at least every forty seconds, unless it is in a tab that nobody is looking at.
const STALE = 150 * 1000;
const LOOK = 60 * 1000;
// Why a door was shut. The game has a sentence for each.
const NOBODY = 4001, FULL = 4002, TAKEN = 4003, OLD = 4004, NOISY = 4005, RUDE = 4006, ELSEWHERE = 4007, SILENT = 4008;

function allowed(request, env) {
	const from = request.headers.get("Origin");
	// The downloaded game says nothing about where it comes from. A page always does, and only the game's own page may come in.
	if (from === null) return true;
	return (env.PAGES || "").split(" ").includes(from);
}

export default {
	async fetch(request, env) {
		const url = new URL(request.url);
		const m = url.pathname.match(/^\/room\/([A-Z0-9]+)$/);
		if (!m) return new Response(url.pathname === "/" ? "The rooms are open.\n" : "There is nothing here.\n", { status: url.pathname === "/" ? 200 : 404 });
		if (request.headers.get("Upgrade") !== "websocket") return new Response("This door is for the game.\n", { status: 426 });
		if (!allowed(request, env)) return new Response("This door is for the game.\n", { status: 403 });
		if (!CODE.test(m[1])) return new Response("That is not a room.\n", { status: 400 });
		return env.ROOMS.get(env.ROOMS.idFromName(m[1])).fetch(request);
	},
};

export class Room extends DurableObject {
	constructor(ctx, env) {
		super(ctx, env);
		// The game says "ping" to keep the line open. That is answered without waking the room up.
		ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair("ping", "pong"));
		this.pace = new Map();
	}

	// Everybody who has come in and said hello.
	people() {
		return this.ctx.getWebSockets().map((ws) => [ws, ws.deserializeAttachment()]).filter(([ws, a]) => a && a.hi && ws.readyState === WebSocket.OPEN);
	}

	fetch(request) {
		const url = new URL(request.url);
		const { 0: client, 1: server } = new WebSocketPair();
		const how = url.searchParams.get("how");
		const key = (url.searchParams.get("key") || "").slice(0, 32);
		// Which world their game has. Two that are not the same would not agree about who is standing where.
		const world = (url.searchParams.get("w") || "").slice(0, 16);
		this.sweep();
		// The same person again, after a bad line: the old one goes, quietly.
		for (const ws of this.ctx.getWebSockets()) {
			const a = ws.deserializeAttachment();
			if (key !== "" && a && a.key === key) this.dismiss(ws, ELSEWHERE, "elsewhere");
		}
		const here = this.ctx.getWebSockets().filter((ws) => ws.readyState === WebSocket.OPEN && !(ws.deserializeAttachment() || {}).gone);
		let no = 0;
		if (url.searchParams.get("v") !== String(PROTOCOL)) no = OLD;
		else if (how !== "new" && here.some((ws) => (ws.deserializeAttachment() || {}).world !== world)) no = OLD;
		else if (how === "new" && here.length > 0) no = TAKEN;
		else if (how === "join" && here.length === 0) no = NOBODY;
		else if (here.length >= ROOM_FOR) no = FULL;
		if (no) {
			// Said in words as well, because a door that shuts at once does not always say why.
			server.accept();
			server.send(JSON.stringify({ t: "no", why: no }));
			server.close(no, "no");
		} else {
			this.ctx.acceptWebSocket(server);
			const used = new Set(here.map((ws) => (ws.deserializeAttachment() || {}).id));
			let id = 1;
			while (used.has(id)) id++;
			server.serializeAttachment({ id, key, world, since: Date.now() });
		}
		return new Response(null, { status: 101, webSocket: client });
	}

	// A line that has gone silent is let go, so that nobody is left standing about after their computer has been shut. The game comes back by itself if it can.
	// So is somebody who has stood in the door for half a minute without a hello.
	sweep() {
		const now = Date.now();
		for (const ws of this.ctx.getWebSockets()) {
			const a = ws.deserializeAttachment() || {};
			const last = this.ctx.getWebSocketAutoResponseTimestamp(ws);
			if (!a.gone && !a.hi && now - (a.since || 0) > 30000) this.dismiss(ws, RUDE, "no hello");
			else if (!a.gone && now - Math.max(a.since || 0, a.heard || 0, last ? last.getTime() : 0) > (Number(this.env.STALE) || STALE)) this.dismiss(ws, SILENT, "silent");
		}
	}

	// Looks round once a minute, for as long as there is somebody to see a ghost.
	async alarm() {
		this.sweep();
		if (this.people().length > 1) await this.ctx.storage.setAlarm(Date.now() + (Number(this.env.LOOK) || LOOK));
	}

	dismiss(ws, code, why) {
		const a = ws.deserializeAttachment() || {};
		ws.serializeAttachment({ gone: true });
		try { ws.close(code, why); } catch {}
		this.pace.delete(ws);
		if (a.hi) this.tell({ t: "out", id: a.id }, ws);
	}

	tell(message, except) {
		const text = JSON.stringify(message);
		for (const [ws] of this.people()) if (ws !== except) { try { ws.send(text); } catch {} }
	}

	// Eight messages a second is more than the game ever sends. Somebody who keeps on beyond that is shown out.
	tooFast(ws) {
		const now = Date.now();
		const p = this.pace.get(ws) || { left: 30, at: now, over: 0 };
		p.left = Math.min(30, p.left + ((now - p.at) / 1000) * 8);
		p.at = now;
		this.pace.set(ws, p);
		if (p.left < 1) { p.over++; return true; }
		p.left -= 1;
		return false;
	}

	async webSocketMessage(ws, data) {
		const a = ws.deserializeAttachment();
		if (!a || a.gone) return;
		if (this.tooFast(ws)) {
			if (this.pace.get(ws).over > 60) this.dismiss(ws, NOISY, "too much");
			return;
		}
		if (typeof data !== "string" || data.length > 5000) return this.dismiss(ws, RUDE, "too long");
		let m;
		try { m = JSON.parse(data); } catch { return this.dismiss(ws, RUDE, "nonsense"); }
		const now = Date.now();
		if (!a.hi) {
			const hi = m && m.t === "hi" ? cleanHello(m) : null;
			if (!hi) return this.dismiss(ws, RUDE, "no hello");
			const who = this.people().map(([, b]) => ({ id: b.id, ...b.hi, ...b.now }));
			ws.serializeAttachment({ ...a, hi, now: {}, heard: now });
			ws.send(JSON.stringify({ t: "you", id: a.id, who, co: 1 }));
			this.tell({ t: "in", id: a.id, ...hi }, ws);
			if (who.length > 0 && (await this.ctx.storage.getAlarm()) === null) await this.ctx.storage.setAlarm(now + (Number(this.env.LOOK) || LOOK));
			return;
		}
		const c = clean(m);
		if (!c) return;
		// What somebody who comes in later will need to know.
		if (c.t === "s") {
			if (c.m) a.now.at = c.m[c.m.length - 1];
			for (const k of ["at", "l", "w", "f", "b"]) if (k in c) a.now[k] = c[k];
		} else if (c.t === "gear") { a.hi.look = c.look; a.hi.gear = c.gear; }
		a.heard = now;
		ws.serializeAttachment(a);
		this.tell({ ...c, id: a.id }, ws);
	}

	webSocketClose(ws) { this.left(ws); }
	webSocketError(ws) { this.left(ws); }
	left(ws) {
		const a = ws.deserializeAttachment() || {};
		if (!a.gone) this.dismiss(ws, 1000, "bye");
	}
}
