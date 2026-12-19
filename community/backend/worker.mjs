const JSON_HEADERS = { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", "access-control-allow-origin": "*" };
const json = (body, status = 200) => new Response(JSON.stringify(body), { status, headers: JSON_HEADERS });
const fail = (status, message) => json({ error: message }, status);

async function limitedBody(request, max) {
  if (Number(request.headers.get("content-length") || 0) > max) throw new Error("too_large");
  if (!request.body) return "";
  const reader = request.body.getReader();
  const chunks = [];
  let size = 0;
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    size += value.byteLength;
    if (size > max) { await reader.cancel(); throw new Error("too_large"); }
    chunks.push(value);
  }
  const result = new Uint8Array(size);
  let at = 0;
  for (const chunk of chunks) { result.set(chunk, at); at += chunk.byteLength; }
  return new TextDecoder("utf-8", { fatal: true }).decode(result);
}

function validImage(value) {
  if (value === "") return true;
  if (/^\d{1,20}$/.test(value)) return true;
  try {
    const u = new URL(value);
    return u.protocol === "https:" && u.hostname === "raw.githubusercontent.com" &&
      !u.username && !u.password && !u.port && !u.search && !u.hash &&
      /\.(png|jpe?g|webp)$/i.test(u.pathname) && u.pathname.split("/").length >= 5;
  } catch { return false; }
}
const cleanText = (s, max) => typeof s === "string" && s.length <= max && !/[\u0000-\u001f\u007f]/.test(s) ? s.trim() : null;
function validate(body) {
  if (!body || typeof body !== "object" || Array.isArray(body)) return null;
  const title = cleanText(body.title, 60), description = cleanText(body.description, 240);
  const author = cleanText(body.author, 32), authorId = cleanText(String(body.authorId ?? ""), 20);
  const image = cleanText(body.image ?? "", 500), category = body.category;
  if (!title || description === null || !author || !/^\d{1,20}$/.test(authorId || "") ||
      image === null || !validImage(image) || !["theme", "config", "toggle", "other"].includes(category)) return null;
  if (!body.data || typeof body.data !== "object" || Array.isArray(body.data)) return null;
  if (category === "toggle") {
    const d = body.data, a = d.action;
    if (d.kind !== "toggle" || d.version !== 1 || !d.design || typeof d.design !== "object" || (Array.isArray(d.design) && d.design.length !== 0) || !a || typeof a !== "object" || Array.isArray(a)) return null;
    if (a.type === "builtin") {
      if (typeof a.id !== "string" || a.id.length < 1 || a.id.length > 200 || /[\u0000-\u001f\u007f]/.test(a.id)) return null;
    } else if (a.type === "code") {
      if (typeof a.code !== "string" || a.code.length < 1 || a.code.length > 8000 || a.code.includes("\u0000")) return null;
    } else if (a.type !== "visual") return null;
  } else if (category === "other") {
    if (body.data.kind !== "other" || body.data.version !== 1) return null;
  } else if (body.data.kind === "toggle" || body.data.kind === "other") return null;
  const data = JSON.stringify(body.data);
  if (new TextEncoder().encode(data).length > 16000) return null;
  return { title, description, author, authorId, image, category: (category === "toggle" || category === "other") ? "config" : category, data };
}
async function equalSecret(a, b) {
  if (!a || !b) return false;
  const enc = new TextEncoder();
  const [x, y] = await Promise.all([crypto.subtle.digest("SHA-256", enc.encode(a)), crypto.subtle.digest("SHA-256", enc.encode(b))]);
  const p = new Uint8Array(x), q = new Uint8Array(y);
  let diff = 0;
  for (let i = 0; i < p.length; i++) diff |= p[i] ^ q[i];
  return diff === 0;
}

async function canPublish(request, db) {
  const ip = request.headers.get("cf-connecting-ip");
  if (!ip || ip.length > 100) return false;
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(ip));
  const key = Array.from(new Uint8Array(digest), x => x.toString(16).padStart(2, "0")).join("");
  const now = Math.floor(Date.now() / 1000), cutoff = now - 600;
  const sql = `INSERT INTO publish_limits (key, window_start, count) VALUES (?, ?, 1)
    ON CONFLICT(key) DO UPDATE SET
      count = CASE WHEN window_start <= ? THEN 1 ELSE count + 1 END,
      window_start = CASE WHEN window_start <= ? THEN ? ELSE window_start END
    WHERE window_start <= ? OR count < 20 RETURNING count`;
  const row = await db.prepare(sql).bind(key, now, cutoff, cutoff, now, cutoff).first();
  if (Math.random() < 0.01) await db.prepare("DELETE FROM publish_limits WHERE window_start < ?").bind(now - 86400).run();
  return !!row;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: { ...JSON_HEADERS, "access-control-allow-methods": "GET, POST, PUT, DELETE, OPTIONS", "access-control-allow-headers": "content-type, authorization, x-yin-user-id" } });
    if (url.pathname === "/health" && request.method === "GET") return json({ ok: true, version: 1 });
    if (url.pathname === "/posts" && request.method === "GET") {
      const category = url.searchParams.get("category");
      if (category && !["theme", "config", "toggle", "other"].includes(category)) return fail(400, "Categoría inválida");
      const before = url.searchParams.get("before") || "9007199254740991";
      if (!/^\d{1,16}$/.test(before)) return fail(400, "Cursor inválido");
      const limit = Math.max(1, Math.min(30, Number(url.searchParams.get("limit")) || 20));
      const extra = category === "config" ? " AND json_extract(payload, '$.kind') IS NOT 'toggle' AND json_extract(payload, '$.kind') IS NOT 'other'"
        : category === "toggle" ? " AND json_extract(payload, '$.kind') = 'toggle'" : category === "other" ? " AND json_extract(payload, '$.kind') = 'other'" : "";
      const sql = category
        ? "SELECT seq, id, title, description, author, author_id AS authorId, category, image, payload, created_at AS createdAt FROM posts WHERE seq < ? AND category = ?" + extra + " ORDER BY seq DESC LIMIT ?"
        : "SELECT seq, id, title, description, author, author_id AS authorId, category, image, payload, created_at AS createdAt FROM posts WHERE seq < ? ORDER BY seq DESC LIMIT ?";
      const rows = (await (category ? env.DB.prepare(sql).bind(before, (category === "toggle" || category === "other") ? "config" : category, limit) : env.DB.prepare(sql).bind(before, limit)).all()).results;
      const viewer = request.headers.get("x-yin-user-id") || "";
      const validViewer = /^\d{1,20}$/.test(viewer) ? viewer : "0";
      const counts = new Map();
      if (rows.length) {
        const placeholders = rows.map(() => "?").join(",");
        const q = `SELECT post_id, COUNT(*) AS likes, COALESCE(MAX(user_id = ?), 0) AS liked FROM post_likes WHERE post_id IN (${placeholders}) GROUP BY post_id`;
        const likeRows = (await env.DB.prepare(q).bind(validViewer, ...rows.map(r => r.id)).all()).results;
        for (const row of likeRows) counts.set(row.post_id, row);
      }
      return json({ posts: rows.map(({ payload, ...row }) => { const data=JSON.parse(payload);const info=counts.get(row.id);return { ...row, category:row.category === "config" && (data.kind === "toggle" || data.kind === "other") ? data.kind : row.category, data, likes:info?.likes || 0, liked:info?.liked === 1 }; }), nextCursor: rows.length === limit ? String(rows[rows.length - 1].seq) : null });
    }
    if (url.pathname === "/posts" && request.method === "POST") {
      let parsed;
      try { parsed = JSON.parse(await limitedBody(request, 20000)); } catch { return fail(400, "Solicitud inválida o demasiado grande"); }
      const post = validate(parsed);
      if (!post) return fail(400, "Publicación inválida");
      if (!await canPublish(request, env.DB)) return fail(429, "Demasiadas publicaciones; intentá más tarde");
      const id = crypto.randomUUID(), createdAt = new Date().toISOString();
      await env.DB.prepare("INSERT INTO posts (id, title, description, author, author_id, category, image, payload, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)")
        .bind(id, post.title, post.description, post.author, post.authorId, post.category, post.image, post.data, createdAt).run();
      return json({ id, createdAt }, 201);
    }
    const like = url.pathname.match(/^\/posts\/([0-9a-f-]{36})\/like$/i);
    if (like && request.method === "PUT") {
      let body;
      try { body = JSON.parse(await limitedBody(request, 256)); } catch { return fail(400, "Solicitud inválida"); }
      const userId = typeof body?.userId === "string" ? body.userId : "";
      if (!/^\d{1,20}$/.test(userId) || typeof body?.liked !== "boolean") return fail(400, "Like inválido");
      const exists = await env.DB.prepare("SELECT id FROM posts WHERE id = ?").bind(like[1]).first();
      if (!exists) return fail(404, "Publicación no encontrada");
      if (body.liked) await env.DB.prepare("INSERT OR IGNORE INTO post_likes (post_id, user_id) SELECT id, ? FROM posts WHERE id = ?").bind(userId, like[1]).run();
      else await env.DB.prepare("DELETE FROM post_likes WHERE post_id = ? AND user_id = ?").bind(like[1], userId).run();
      const count = await env.DB.prepare("SELECT COUNT(*) AS likes, COALESCE(MAX(user_id = ?), 0) AS liked FROM post_likes WHERE post_id = ?").bind(userId, like[1]).first();
      return json({likes:count.likes, liked:count.liked === 1});
    }
    const item = url.pathname.match(/^\/posts\/([0-9a-f-]{36})$/i);
    if (item && request.method === "DELETE") {
      if (!env.ADMIN_SECRET) return fail(503, "Administración no configurada");
      const auth = request.headers.get("authorization") || "";
      if (!await equalSecret(auth.startsWith("Bearer ") ? auth.slice(7) : "", env.ADMIN_SECRET)) return fail(403, "Acceso denegado");
      const result = await env.DB.prepare("DELETE FROM posts WHERE id = ?").bind(item[1]).run();
      return json({ deleted: (result.meta?.changes || 0) > 0 });
    }
    return fail(404, "No encontrado");
  }
};
