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


// Anti-trampa: el ID de usuario lo manda el cliente y se puede inventar, así que cada acción se cuenta por conexión.
const MAX_IDS_PER_IP = 5;      // likes o usos de una misma publicación desde una misma conexión
const MAX_ACTIONS = 60;        // likes, usos y reportes por conexión cada 10 minutos
async function ipKey(request, env) {
  let ip = request.headers.get("cf-connecting-ip") || "";
  if (!ip || ip.length > 100) return null;
  if (ip.includes(":")) {
    const [a, b] = ip.toLowerCase().split("::"), x = a ? a.split(":") : [], y = b ? b.split(":") : [];
    const full = b === undefined ? x : [...x, ...Array(Math.max(0, 8 - x.length - y.length)).fill("0"), ...y];
    ip = full.slice(0, 4).map(h => h.replace(/^0+(?=.)/, "")).join(":");
  }
  return hashToken((env.ADMIN_SECRET || "") + "|" + ip);
}
async function canAct(key, db, max = MAX_ACTIONS) {
  const now = Math.floor(Date.now() / 1000), cutoff = now - 600;
  const row = await db.prepare(`INSERT INTO publish_limits (key, window_start, count) VALUES (?, ?, 1)
    ON CONFLICT(key) DO UPDATE SET count = CASE WHEN window_start <= ? THEN 1 ELSE count + 1 END,
      window_start = CASE WHEN window_start <= ? THEN ? ELSE window_start END
    WHERE window_start <= ? OR count < ? RETURNING count`).bind("a:" + key, now, cutoff, cutoff, now, cutoff, max).first();
  return !!row;
}
// Anota like/uso si esta conexión no llegó al tope de cuentas en la publicación. Devuelve si quedó anotado.
async function noteAction(db, kind, id, userId, key) {
  const r = await db.prepare(`INSERT OR IGNORE INTO action_ips(post_id,kind,user_id,ip) SELECT id,?,?,? FROM posts WHERE id=?
    AND (SELECT COUNT(*) FROM action_ips WHERE post_id=? AND kind=? AND ip=?) < ?`).bind(kind, userId, key, id, id, kind, key, MAX_IDS_PER_IP).run();
  if (r.meta?.changes) return true;
  return !!await db.prepare("SELECT 1 AS x FROM action_ips WHERE post_id=? AND kind=? AND user_id=?").bind(id, kind, userId).first();
}
// Nombre real de Roblox para ese ID: string, false (no existe) o null (Roblox no respondió)
async function robloxName(id) {
  try {
    const r = await fetch("https://users.roblox.com/v1/users/" + id, { signal: AbortSignal.timeout(4000) });
    if (r.status === 404 || r.status === 400) return false;
    if (!r.ok) return null;
    const u = await r.json();
    return u.isBanned ? false : cleanText(u.name, 32) || null;
  } catch { return null; }
}
const userIdValid = v => typeof v === "string" && /^\d{1,20}$/.test(v);
const hex = bytes => Array.from(new Uint8Array(bytes), x => x.toString(16).padStart(2, "0")).join("");
const hashToken = async token => hex(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(token)));
const tokenNew = () => hex(crypto.getRandomValues(new Uint8Array(32)));
const adminOK = async (request, env) => {
  const a = request.headers.get("authorization") || "";
  return !!env.ADMIN_SECRET && equalSecret(a.startsWith("Bearer ") ? a.slice(7) : "", env.ADMIN_SECRET);
};
const cursorEncode = (sort, score, seq) => btoa(JSON.stringify([sort, score, seq])).replace(/\+/g,"-").replace(/\//g,"_").replace(/=+$/,"");
function cursorDecode(raw, sort) {
  if (!raw) return null;
  if (sort === "new") return /^\d{1,16}$/.test(raw) ? {seq:Number(raw)} : false;
  try {
    const c = JSON.parse(atob(raw.replace(/-/g,"+").replace(/_/g,"/")));
    if (!Array.isArray(c) || c.length !== 3 || c[0] !== sort || !Number.isSafeInteger(c[1]) || c[1] < 0 || !Number.isSafeInteger(c[2]) || c[2] < 1) return false;
    return {score:c[1],seq:c[2]};
  } catch { return false; }
}
async function listPosts(request, env, url) {
  const category = url.searchParams.get("category");
  if (category && !["theme","config","toggle","other"].includes(category)) return fail(400,"Categoría inválida");
  const sort = url.searchParams.get("sort") || "new";
  if (!["new","likes","applies"].includes(sort)) return fail(400,"Orden inválido");
  const rawCursor = url.searchParams.get("before") || "";
  let cursor = cursorDecode(rawCursor,sort);
  if (cursor === false) return fail(400,"Cursor inválido");
  const query = (url.searchParams.get("q") || "").trim().toLocaleLowerCase("und");
  if (query.length > 200) return fail(400,"Búsqueda demasiado larga");
  const limit = Math.max(1, Math.min(30, Number(url.searchParams.get("limit")) || 20));
  const viewer = request.headers.get("x-yin-user-id") || "";
  const validViewer = userIdValid(viewer) ? viewer : "0";
  const scoreExpr = sort === "likes" ? "(SELECT COUNT(*) FROM post_likes l WHERE l.post_id=p.id)" : sort === "applies" ? "(SELECT COUNT(*) FROM post_applies a WHERE a.post_id=p.id)" : "p.seq";
  const selected=[];
  let exhausted=false;
  // Search in bounded pages so Unicode case folding works for pre-existing posts too.
  while (selected.length < limit + 1 && !exhausted) {
    let conditions=["NOT EXISTS (SELECT 1 FROM post_moderation m WHERE m.post_id=p.id AND m.hidden=1)"];
    let args=[validViewer];
    if (category) {
      conditions.push("p.category = ?"); args.push(category === "toggle" || category === "other" ? "config" : category);
      if (category === "config") conditions.push("json_extract(p.payload,'$.kind') IS NOT 'toggle' AND json_extract(p.payload,'$.kind') IS NOT 'other'");
      if (category === "toggle" || category === "other") { conditions.push("json_extract(p.payload,'$.kind') = ?"); args.push(category); }
    }
    if (cursor) {
      if (sort === "new") { conditions.push("p.seq < ?"); args.push(cursor.seq); }
      else { conditions.push(`(${scoreExpr} < ? OR (${scoreExpr} = ? AND p.seq < ?))`); args.push(cursor.score,cursor.score,cursor.seq); }
    }
    const sql=`SELECT p.seq,p.id,p.title,p.description,p.author,p.author_id AS authorId,p.category,p.image,p.payload,p.created_at AS createdAt,
      (SELECT COUNT(*) FROM post_likes l WHERE l.post_id=p.id) AS likes,
      EXISTS(SELECT 1 FROM post_likes l WHERE l.post_id=p.id AND l.user_id=?) AS liked,
      (SELECT COUNT(*) FROM post_applies a WHERE a.post_id=p.id) AS applies,
      ${scoreExpr} AS sortScore FROM posts p WHERE ${conditions.join(" AND ")} ORDER BY sortScore DESC,p.seq DESC LIMIT 100`;
    const rows=(await env.DB.prepare(sql).bind(...args).all()).results;
    exhausted=rows.length<100;
    for (const row of rows) {
      cursor={score:row.sortScore,seq:row.seq};
      if (query && ![row.title,row.description,row.author].some(x => x.toLocaleLowerCase("und").includes(query))) continue;
      selected.push(row);
      if (selected.length === limit+1) break;
    }
    if (!rows.length) break;
  }
  const more=selected.length>limit;
  if (more) selected.pop();
  const last=selected[selected.length-1];
  const nextCursor=more && last ? (sort === "new" ? String(last.seq) : cursorEncode(sort,last.sortScore,last.seq)) : null;
  return json({posts:selected.map(({payload,sortScore,...row}) => {const data=JSON.parse(payload); return {...row,category:row.category === "config" && (data.kind === "toggle" || data.kind === "other") ? data.kind : row.category,data,liked:row.liked === 1};}),nextCursor});
}
async function readAction(request) {
  try { const body=JSON.parse(await limitedBody(request,2048)); return body && typeof body === "object" && !Array.isArray(body) ? body : null; } catch { return null; }
}

// ===== CONFIGURACIÓN EN LA NUBE =====
// Una copia por usuario de Roblox. El ID lo manda el cliente y no prueba nada, así que cada copia tiene un código secreto
// (se guarda solo su hash). Sin el código se recupera demostrando que la cuenta es propia: una frase en el perfil de Roblox.
const CFG_MAX = 200000, CODE_ABC = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";
const codeNew = () => { const c = Array.from(crypto.getRandomValues(new Uint8Array(12)), x => CODE_ABC[x & 31]).join(""); return "YIN-" + c.match(/.{4}/g).join("-"); };
function codeHash(raw) {
  if (typeof raw !== "string" || raw.length > 40) return null;
  let c = raw.toUpperCase().replace(/[^0-9A-Z]/g, "");
  if (c.length === 15 && c.startsWith("YIN")) c = c.slice(3);
  c = c.replace(/O/g, "0").replace(/[IL]/g, "1");
  return /^[0-9A-HJKMNP-TV-Z]{12}$/.test(c) ? hashToken("cfg|" + c) : null;
}
const PHRASE = "apple bird blue boat book bread bridge castle chair cloud coffee corn desert door drum eagle earth field fire fish flower forest garden glass gold grape green guitar house island jungle lake lamp leaf lemon lion metal milk moon mountain ocean orange paper pencil piano planet rain river road rock rocket salt silver sky snow star stone summer sun table tiger tree water window".split(" ");
const phraseNew = () => Array.from(crypto.getRandomValues(new Uint8Array(6)), x => PHRASE[x & 63]).join(" ");
const flat = s => String(s || "").toLowerCase().replace(/[^a-z]+/g, " ").trim();
function cfgFiles(v) {
  if (!v || typeof v !== "object" || Array.isArray(v)) return null;
  const names = Object.keys(v);
  if (!names.length || names.length > 60) return null;
  for (const n of names) if (!/^[\w][\w .\/-]{0,79}$/.test(n) || n.includes("..") || typeof v[n] !== "string" || !v[n]) return null;
  const s = JSON.stringify(v);
  return new TextEncoder().encode(s).length <= CFG_MAX ? s : null;
}
async function cloudConfig(request, env, action) {
  const db = env.DB, ipk = await ipKey(request, env), now = Math.floor(Date.now() / 1000);
  const slow = action === "recover" || action === "recover/check";
  if (!ipk || !await canAct("c:" + (slow ? "r:" : "") + ipk, db, slow ? 20 : 40)) return fail(429, "Demasiados intentos; esperá unos minutos");
  let b;
  try { b = JSON.parse(await limitedBody(request, action === "save" ? 460000 : 2048)); } catch (e) { return e?.message === "too_large" ? fail(413, "Configuración demasiado grande") : fail(400, "Solicitud inválida"); }
  if (!b || typeof b !== "object" || !userIdValid(b.userId)) return fail(400, "Usuario inválido");
  const uid = b.userId, row = await db.prepare("SELECT key_hash,size,options,updated_at AS updatedAt FROM cloud_configs WHERE user_id=?").bind(uid).first();
  const given = b.key ? await codeHash(b.key) : null, owner = !!row && !!given && await equalSecret(given, row.key_hash);
  if (action === "status") return json(owner ? { exists: true, owner, size: row.size, options: row.options, updatedAt: row.updatedAt } : { exists: !!row, owner });
  if (action === "save") {
    const files = cfgFiles(b.files);
    if (!files) return fail(b.files && JSON.stringify(b.files).length > CFG_MAX * .9 ? 413 : 400, "Configuración inválida o demasiado grande");
    if (row && !owner) return json({ error: "Hace falta el código", needKey: true }, 403);
    const options = Number.isSafeInteger(b.options) && b.options >= 0 && b.options < 100000 ? b.options : 0, size = files.length;
    if (row) {
      await db.prepare("UPDATE cloud_configs SET data=?,size=?,options=?,updated_at=? WHERE user_id=? AND key_hash=?").bind(files, size, options, now, uid, row.key_hash).run();
      return json({ saved: true, size, options, updatedAt: now });
    }
    const key = codeNew();
    const r = await db.prepare("INSERT OR IGNORE INTO cloud_configs(user_id,key_hash,data,size,options,created_at,updated_at) VALUES(?,?,?,?,?,?,?)").bind(uid, await codeHash(key), files, size, options, now, now).run();
    if (!r.meta?.changes) return json({ error: "Hace falta el código", needKey: true }, 403);
    return json({ saved: true, key, size, options, updatedAt: now }, 201);
  }
  if (!row) return fail(404, "No hay configuración guardada");
  if (action === "recover") {
    const nonce = tokenNew(), phrase = phraseNew();
    await db.prepare("DELETE FROM cloud_recover WHERE expires<?").bind(now).run();
    await db.prepare("INSERT INTO cloud_recover(nonce_hash,user_id,phrase,expires) VALUES(?,?,?,?)").bind(await hashToken(nonce), uid, phrase, now + 1200).run();
    return json({ nonce, phrase, minutes: 20 });
  }
  if (action === "recover/check") {
    const nh = typeof b.nonce === "string" && /^[0-9a-f]{64}$/.test(b.nonce) ? await hashToken(b.nonce) : "";
    const rec = await db.prepare("SELECT phrase FROM cloud_recover WHERE nonce_hash=? AND user_id=? AND expires>=?").bind(nh, uid, now).first();
    if (!rec) return fail(410, "La frase venció; pedí otra");
    let about;
    try {
      const r = await fetch("https://users.roblox.com/v1/users/" + uid, { signal: AbortSignal.timeout(6000), cf: { cacheTtl: 0 } });
      if (!r.ok) throw 0;
      about = (await r.json()).description;
    } catch { return fail(502, "Roblox no respondió; probá de nuevo"); }
    if (!(" " + flat(about) + " ").includes(" " + rec.phrase + " ")) return json({ verified: false });
    const key = codeNew();
    await db.batch([
      db.prepare("UPDATE cloud_configs SET key_hash=? WHERE user_id=?").bind(await codeHash(key), uid),
      db.prepare("DELETE FROM cloud_recover WHERE user_id=?").bind(uid)
    ]);
    return json({ verified: true, key });
  }
  if (!owner) return json({ error: "Código incorrecto", needKey: true }, 403);
  if (action === "load") {
    const d = await db.prepare("SELECT data FROM cloud_configs WHERE user_id=?").bind(uid).first();
    return json({ files: JSON.parse(d.data), size: row.size, options: row.options, updatedAt: row.updatedAt });
  }
  await db.prepare("DELETE FROM cloud_configs WHERE user_id=? AND key_hash=?").bind(uid, row.key_hash).run();
  return json({ deleted: true });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: { ...JSON_HEADERS, "access-control-allow-methods": "GET, POST, PUT, DELETE, OPTIONS", "access-control-allow-headers": "content-type, authorization, x-yin-user-id, x-yin-owner-token" } });
    if (url.pathname === "/health" && request.method === "GET") return json({ ok: true, version: 2 });
    const cfg = url.pathname.match(/^\/config\/(status|save|load|delete|recover|recover\/check)$/);
    if (cfg && request.method === "POST") return cloudConfig(request, env, cfg[1]);
    if (url.pathname === "/posts" && request.method === "GET") return listPosts(request, env, url);
    if (url.pathname === "/posts" && request.method === "POST") {
      let parsed;
      try { parsed = JSON.parse(await limitedBody(request, 20000)); } catch { return fail(400, "Solicitud inválida o demasiado grande"); }
      const post = validate(parsed);
      if (!post) return fail(400, "Publicación inválida");
      if (!await canPublish(request, env.DB)) return fail(429, "Demasiadas publicaciones; intentá más tarde");
      const realName = await robloxName(post.authorId);
      if (realName === false) return fail(400, "Usuario inválido");
      if (realName) post.author = realName;
      const id = crypto.randomUUID(), createdAt = new Date().toISOString();
      const ownerToken = tokenNew(), ownerHash = await hashToken(ownerToken);
      await env.DB.batch([
        env.DB.prepare("INSERT INTO posts (id, title, description, author, author_id, category, image, payload, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)")
          .bind(id, post.title, post.description, post.author, post.authorId, post.category, post.image, post.data, createdAt),
        env.DB.prepare("INSERT INTO post_owner_tokens (post_id, token_hash) VALUES (?, ?)").bind(id, ownerHash)
      ]);
      return json({ id, createdAt, ownerToken }, 201);
    }
    const like = url.pathname.match(/^\/posts\/([0-9a-f-]{36})\/like$/i);
    if (like && request.method === "PUT") {
      let body;
      try { body = JSON.parse(await limitedBody(request, 256)); } catch { return fail(400, "Solicitud inválida"); }
      const userId = typeof body?.userId === "string" ? body.userId : "";
      if (!/^\d{1,20}$/.test(userId) || typeof body?.liked !== "boolean") return fail(400, "Like inválido");
      const exists = await env.DB.prepare("SELECT id FROM posts WHERE id = ?").bind(like[1]).first();
      if (!exists) return fail(404, "Publicación no encontrada");
      const ipk = await ipKey(request, env);
      if (!ipk || !await canAct(ipk, env.DB)) return fail(429, "Demasiadas acciones; intentá más tarde");
      if (body.liked && !await env.DB.prepare("SELECT 1 AS x FROM post_likes WHERE post_id=? AND user_id=?").bind(like[1], userId).first()
        && !await noteAction(env.DB, "like", like[1], userId, ipk)) return fail(429, "Demasiados likes desde esta conexión");
      if (!body.liked) await env.DB.prepare("DELETE FROM action_ips WHERE post_id=? AND kind='like' AND user_id=?").bind(like[1], userId).run();
      if (body.liked) await env.DB.prepare("INSERT OR IGNORE INTO post_likes (post_id, user_id) SELECT id, ? FROM posts WHERE id = ?").bind(userId, like[1]).run();
      else await env.DB.prepare("DELETE FROM post_likes WHERE post_id = ? AND user_id = ?").bind(like[1], userId).run();
      const count = await env.DB.prepare("SELECT COUNT(*) AS likes, COALESCE(MAX(user_id = ?), 0) AS liked FROM post_likes WHERE post_id = ?").bind(userId, like[1]).first();
      return json({likes:count.likes, liked:count.liked === 1});
    }

    const action=url.pathname.match(/^\/posts\/([0-9a-f-]{36})\/(apply|report|restore)$/i);
    if (action && request.method === "POST") {
      const id=action[1], kind=action[2].toLowerCase();
      if (kind === "restore") {
        if (!env.ADMIN_SECRET) return fail(503,"Administración no configurada");
        if (!await adminOK(request,env)) return fail(403,"Acceso denegado");
        if (!await env.DB.prepare("SELECT id FROM posts WHERE id=?").bind(id).first()) return fail(404,"Publicación no encontrada");
        // Preserve report history while counting only reports added after this restore.
        await env.DB.prepare(`INSERT INTO post_moderation (post_id,hidden,baseline) VALUES (?,0,(SELECT COUNT(*) FROM action_ips WHERE post_id=? AND kind='report'))
          ON CONFLICT(post_id) DO UPDATE SET hidden=0,baseline=(SELECT COUNT(*) FROM action_ips WHERE post_id=excluded.post_id AND kind='report')`).bind(id,id).run();
        return json({restored:true});
      }
      const body=await readAction(request);
      if (!body || !userIdValid(body.userId)) return fail(400,"Usuario inválido");
      const ipk = await ipKey(request, env);
      if (!ipk || !await canAct(ipk, env.DB)) return fail(429, "Demasiadas acciones; intentá más tarde");
      if (kind === "apply") {
        if (!await env.DB.prepare("SELECT 1 AS x FROM post_applies WHERE post_id=? AND user_id=?").bind(id, body.userId).first()
          && !await noteAction(env.DB, "apply", id, body.userId, ipk)) {
          if (!await env.DB.prepare("SELECT id FROM posts WHERE id=?").bind(id).first()) return fail(404,"Publicación no encontrada");
          const n = await env.DB.prepare("SELECT COUNT(*) AS applies FROM post_applies WHERE post_id=?").bind(id).first();
          return json({applies:n.applies});
        }
        const result=await env.DB.prepare("INSERT OR IGNORE INTO post_applies(post_id,user_id) SELECT id,? FROM posts WHERE id=?").bind(body.userId,id).run();
        if (!result.meta?.changes && !await env.DB.prepare("SELECT id FROM posts WHERE id=?").bind(id).first()) return fail(404,"Publicación no encontrada");
        const row=await env.DB.prepare("SELECT COUNT(*) AS applies FROM post_applies WHERE post_id=?").bind(id).first();
        return json({applies:row.applies});
      }
      const reason=cleanText(body.reason,200);
      if (!reason) return fail(400,"Motivo inválido");
      if (!await env.DB.prepare("SELECT id FROM posts WHERE id=?").bind(id).first()) return fail(404,"Publicación no encontrada");
      const results=await env.DB.batch([
        // Un solo reporte por conexión en cada publicación, aunque cambie el ID de usuario
        env.DB.prepare(`INSERT OR IGNORE INTO action_ips(post_id,kind,user_id,ip) SELECT id,'report',?,? FROM posts WHERE id=?
          AND NOT EXISTS (SELECT 1 FROM action_ips WHERE post_id=? AND kind='report' AND ip=?)
          AND NOT EXISTS (SELECT 1 FROM post_reports WHERE post_id=? AND user_id=?)`).bind(body.userId,ipk,id,id,ipk,id,body.userId),
        env.DB.prepare(`INSERT OR IGNORE INTO post_reports(post_id,user_id,reason,created_at) SELECT id,?,?,? FROM posts WHERE id=?
          AND EXISTS (SELECT 1 FROM action_ips WHERE post_id=? AND kind='report' AND user_id=?)`).bind(body.userId,reason,new Date().toISOString(),id,id,body.userId),
        env.DB.prepare(`INSERT INTO post_moderation(post_id,hidden,baseline)
          SELECT id,CASE WHEN (SELECT COUNT(*) FROM action_ips WHERE post_id=posts.id AND kind='report')>=5 THEN 1 ELSE 0 END,0 FROM posts WHERE id=?
          ON CONFLICT(post_id) DO UPDATE SET hidden=CASE WHEN post_moderation.exempt=0 AND (SELECT COUNT(*) FROM action_ips WHERE post_id=excluded.post_id AND kind='report')-post_moderation.baseline>=5 THEN 1 ELSE post_moderation.hidden END`).bind(id)
      ]);
      return json({reported:true,duplicate:!(results[1].meta?.changes)});
    }
    if (url.pathname === "/reports" && request.method === "GET") {
      if (!env.ADMIN_SECRET) return fail(503,"Administración no configurada");
      if (!await adminOK(request,env)) return fail(403,"Acceso denegado");
      const rows=(await env.DB.prepare(`SELECT p.id,p.seq,p.title,p.author,p.author_id AS authorId,COALESCE(m.hidden,0) AS hidden,
        r.user_id AS userId,r.reason,r.created_at AS createdAt FROM post_reports r JOIN posts p ON p.id=r.post_id
        LEFT JOIN post_moderation m ON m.post_id=p.id ORDER BY p.seq DESC,r.created_at ASC`).all()).results;
      const grouped=new Map();
      for (const r of rows) {
        if (!grouped.has(r.id)) grouped.set(r.id,{id:r.id,seq:r.seq,title:r.title,author:r.author,authorId:r.authorId,hidden:r.hidden===1,reports:[]});
        grouped.get(r.id).reports.push({userId:r.userId,reason:r.reason,createdAt:r.createdAt});
      }
      return json({posts:Array.from(grouped.values())});
    }
    const item = url.pathname.match(/^\/posts\/([0-9a-f-]{36})$/i);
    if (item && request.method === "DELETE") {
      const admin = await adminOK(request,env);
      let owner=false;
      const token=request.headers.get("x-yin-owner-token") || "";
      if (!admin && /^[0-9a-f]{64}$/.test(token)) {
        const row=await env.DB.prepare("SELECT token_hash FROM post_owner_tokens WHERE post_id=?").bind(item[1]).first();
        owner=!!row && await equalSecret(await hashToken(token),row.token_hash);
      }
      if (!admin && !owner) return fail(403,"Acceso denegado");
      const result = await env.DB.prepare("DELETE FROM posts WHERE id = ?").bind(item[1]).run();
      return json({ deleted: (result.meta?.changes || 0) > 0 });
    }
    return fail(404, "No encontrado");
  }
};
