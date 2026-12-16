// ゲームの「団の写し」のコード（MITR2F:大きさ~base64url.確かめ）を解いて、ふつうの JS の値にする。
// 中身は Godot の JSON.from_native の形（"s:文字" "i:数" {"type":"Dictionary","args":[...]} など）。

export const TEAM_HEAD = "MITR2F:";
const MAX_RAW = 256 * 1024;

export async function decodeTeamCode(code) {
  if (typeof code !== "string") return null;
  code = code.replace(/\s+/g, "");
  if (!code.startsWith(TEAM_HEAD) || code.length > 64 * 1024) return null;
  const dot = code.lastIndexOf(".");
  if (dot < 0) return null;
  const body = code.slice(TEAM_HEAD.length, dot);
  const tilde = body.indexOf("~");
  if (tilde < 0) return null;
  const size = parseInt(body.slice(0, tilde), 10);
  if (!(size > 0 && size <= MAX_RAW)) return null;
  let b64 = body.slice(tilde + 1).replace(/-/g, "+").replace(/_/g, "/");
  while (b64.length % 4) b64 += "=";
  let bytes;
  try {
    bytes = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  } catch {
    return null;
  }
  let text;
  try {
    const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("deflate"));
    text = await new Response(stream).text();
  } catch {
    return null;
  }
  if (text.length > MAX_RAW) return null;
  let parsed;
  try {
    parsed = JSON.parse(text);
  } catch {
    return null;
  }
  return fromNative(parsed, 0);
}

// Godot の JSON.from_native の形を、ふつうの値に戻す（深すぎるものは捨てる）
export function fromNative(value, depth) {
  if (depth > 24) return null;
  if (typeof value === "string") {
    const colon = value.indexOf(":");
    if (colon < 0) return value;
    const tag = value.slice(0, colon);
    const rest = value.slice(colon + 1);
    if (tag === "s" || tag === "sn") return rest;
    if (tag === "i") return parseInt(rest, 10);
    if (tag === "f") return parseFloat(rest);
    return rest;
  }
  if (Array.isArray(value)) return value.map((v) => fromNative(v, depth + 1));
  if (value && typeof value === "object") {
    if (value.type === "Dictionary" && Array.isArray(value.args)) {
      const out = {};
      for (let i = 0; i + 1 < value.args.length; i += 2) {
        out[String(fromNative(value.args[i], depth + 1))] = fromNative(value.args[i + 1], depth + 1);
      }
      return out;
    }
    if (Array.isArray(value.args)) return value.args.map((v) => fromNative(v, depth + 1));
    return null;
  }
  return value;
}
