// Puts the rooms on Cloudflare. Run by GitHub (.github/workflows/rooms.yml), whose logs anybody can read: so nothing about the account is ever printed.
import { spawnSync } from "node:child_process";
const API = process.env.API_BASE || "https://api.cloudflare.com/client/v4";
const hide = (s) => { if (s) console.log(`::add-mask::${s}`); };
async function ask(path, method = "GET", body) {
	const r = await fetch(API + path, { method, headers: { Authorization: `Bearer ${process.env.CLOUDFLARE_API_TOKEN}`, "Content-Type": "application/json" }, body: body && JSON.stringify(body) });
	const j = await r.json().catch(() => ({}));
	return { ok: r.ok && j.success !== false, result: j.result, why: (j.errors || []).map((e) => `${e.code} ${e.message}`).join("; ") || r.status };
}
const stop = (s) => { console.log(`::error::${s}`); process.exit(1); };

const accounts = await ask("/accounts");
if (!accounts.ok) stop(`Cloudflare did not take the key: ${accounts.why}`);
if (accounts.result.length !== 1) stop(accounts.result.length ? "The key opens more than one account. Make one for a single account." : "The key does not open any account.");
const id = accounts.result[0].id;
hide(id); hide(accounts.result[0].name);

// The address has a name in it that belongs to the account, and it is often made from somebody's own. Players can see it, so a plain one is chosen,
// unless something else on the account is using it already.
const have = await ask(`/accounts/${id}/workers/subdomain`);
let name = have.ok && have.result ? have.result.subdomain : "";
hide(name && !name.startsWith("hearthmoor") ? name : "");
if (!name.startsWith("hearthmoor")) {
	const others = await ask(`/accounts/${id}/workers/scripts`);
	if (!others.ok) stop(`The programs on the account could not be listed: ${others.why}`);
	if (name && others.result.some((s) => s.id !== "hearthmoor-rooms")) stop("Something else on this account uses its address, so the address was left alone. Nothing has been put up.");
	name = "";
	for (const n of ["hearthmoor-game", "hearthmoor-moor", "hearthmoor-friends", "hearthmoor-kettle"]) {
		const r = await ask(`/accounts/${id}/workers/subdomain`, "PUT", { subdomain: n });
		if (r.ok) { name = n; break; }
		console.log(`${n} could not be had: ${r.why}`);
	}
	if (!name) stop("No address could be had.");
}
const w = spawnSync("npx", ["wrangler", "deploy"], { stdio: ["ignore", "inherit", "inherit"], env: { ...process.env, CLOUDFLARE_ACCOUNT_ID: id, CI: "1" } });
if (w.status !== 0) stop("Cloudflare did not take the rooms. The reason is above.");
console.log(`THE ROOMS ARE AT wss://hearthmoor-rooms.${name}.workers.dev`);
