// 団の写しの中身を確かめる（「そこそこ」の不正防止：ありえない ID・数・長さをはじく）。
// ゲームの ID の一覧は gamedata.json（tools/export_server_data.gd で書き出す）。
import gamedata from "./gamedata.json";

const sets = {};
for (const key of ["types", "equipment", "supplies", "fittings", "epithets", "origins", "cards"]) {
  sets[key] = new Set(gamedata[key]);
}
export const LIMITS = gamedata.limits;
// 賭け試合・友人戦に持っていけない備品（遺物と呪い）
const banned = new Set(gamedata.banned_supplies ?? []);

// 名前・ひとことに使わせない言葉（仮。運用しながら足す）
const NG_WORDS = ["死ね", "殺す", "fuck", "shit"];

const CARD_LISTS = ["picked_cards", "learned", "innate_cards"];

function chars(text) {
  return [...String(text ?? "")].length;
}

function cardId(value) {
  // pruned などは "res://cards/xxx.tres" の形
  const text = String(value ?? "");
  const m = text.match(/^res:\/\/cards\/([a-z0-9_]+)\.tres$/);
  return m ? m[1] : text;
}

export function hasNgWord(text) {
  const lower = String(text ?? "").toLowerCase();
  return NG_WORDS.some((w) => lower.includes(w.toLowerCase()));
}

// 戻り値：{ ok: true, info } か { ok: false, error }
export function validateTeam(payload) {
  if (!payload || typeof payload !== "object") return fail("broken");
  if (payload.v !== 1) return fail("version");
  const game = String(payload.game ?? "");
  if (!game || chars(game) > 16) return fail("game");
  const team = payload.team;
  if (!team || typeof team !== "object") return fail("broken");
  const name = String(team.name ?? "").trim();
  const owner = String(team.owner ?? "").trim();
  const hitokoto = String(team.hitokoto ?? "").trim();
  if (!name || chars(name) > LIMITS.team_name_max) return fail("name");
  if (chars(owner) > LIMITS.owner_max) return fail("owner");
  if (chars(hitokoto) > LIMITS.hitokoto_max) return fail("hitokoto");
  if ([name, owner, hitokoto].some(hasNgWord)) return fail("ng_word");
  if (!sets.origins.has(String(team.origin ?? ""))) return fail("origin");
  const difficulty = Number(team.difficulty ?? 0);
  if (!Number.isInteger(difficulty) || difficulty < 0 || difficulty > LIMITS.difficulty_max) return fail("difficulty");
  const members = team.members;
  if (!Array.isArray(members) || members.length < 1 || members.length > LIMITS.members_max) return fail("members");
  let power = 0;
  for (const member of members) {
    const error = checkMember(member);
    if (error) return fail(error);
    power += Number(member.tier);
  }
  const relics = team.relics ?? [];
  if (!Array.isArray(relics) || relics.length > LIMITS.relic_max) return fail("relics");
  if (!relics.every((id) => sets.supplies.has(String(id)) && !banned.has(String(id)))) return fail("relics");
  return { ok: true, info: { game, name, owner, hitokoto, power, members: members.length } };
}

function checkMember(member) {
  if (!member || typeof member !== "object") return "member";
  const type = String(member.type_id ?? "");
  if (!sets.types.has(type)) return "member_type";
  const tier = Number(member.tier);
  if (!Number.isInteger(tier) || tier < 1 || tier > LIMITS.tier_max) return "member_tier";
  if (chars(member.name) > 40 || hasNgWord(member.name)) return "member_name";
  const pack = member.pack;
  if (!pack || typeof pack !== "object" || String(pack.type_id ?? "") !== type) return "member_pack";
  for (const slot of ["weapon", "armor_item"]) {
    const id = String(pack[slot] ?? "");
    if (id && !sets.equipment.has(id)) return "member_gear";
  }
  for (const list of CARD_LISTS) {
    const ids = pack[list] ?? [];
    if (!Array.isArray(ids) || ids.length > 80) return "member_cards";
    if (!ids.every((id) => sets.cards.has(cardId(id)))) return "member_cards";
  }
  const fittings = pack.fittings ?? {};
  if (typeof fittings !== "object" || Array.isArray(fittings) || Object.keys(fittings).length > 40) return "member_fittings";
  for (const id of Object.values(fittings)) {
    if (!sets.fittings.has(String(id))) return "member_fittings";
  }
  const epithet = String(pack.epithet ?? "");
  if (epithet && !sets.epithets.has(epithet)) return "member_epithet";
  for (const key of ["bonus_max_hp", "bonus_damage", "bonus_armor"]) {
    const n = Number(pack[key] ?? 0);
    if (!Number.isFinite(n) || n < 0 || n > 200) return "member_bonus";
  }
  return "";
}

function fail(error) {
  return { ok: false, error };
}

// 賭け試合の1回の挑戦で、ありえる稼ぎの上限（配当の最大と12勝のごほうび。少し余裕を持たせる）
export function maxRunGold() {
  let total = 0;
  for (let n = 1; n <= LIMITS.win_cap; n++) total += (150 + 50 * n) * 1.5;
  return Math.ceil((total + 1000) * 1.3);
}
