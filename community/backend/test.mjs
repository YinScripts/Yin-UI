import assert from "node:assert/strict";
import app from "./worker.mjs";

const posts = [];
const limits = new Map();
const likes = new Map();
const db = { prepare(sql) { return { bind(...args) { return {
  async run() {
    if (sql.startsWith("DELETE FROM publish_limits")) return { meta: { changes: 0 } };
    if (sql.startsWith("INSERT OR IGNORE INTO post_likes")) { const [u,p]=args; if (posts.some(x=>x.id===p)) { if(!likes.has(p))likes.set(p,new Set());likes.get(p).add(u); } return {meta:{changes:1}}; }
    if (sql.startsWith("DELETE FROM post_likes")) { likes.get(args[0])?.delete(args[1]);return {meta:{changes:1}}; }
    if (sql.startsWith("INSERT")) {
      const [id,title,description,author,authorId,category,image,payload,createdAt]=args;
      posts.push({seq:posts.length+1,id,title,description,author,authorId,category,image,payload,createdAt});
      return { meta: { changes: 1 } };
    }
    const i=posts.findIndex(x=>x.id===args[0]);
    if (i>=0) posts.splice(i,1);
    return { meta: { changes: i>=0 ? 1 : 0 } };
  },
  async first() {
    if (sql.startsWith("SELECT id FROM posts")) return posts.find(p=>p.id===args[0]) || null;
    if (sql.startsWith("SELECT COUNT(*) AS likes")) { const members=likes.get(args[1]) || new Set();return {likes:members.size,liked:members.has(args[0]) ? 1 : 0}; }
    if (!sql.startsWith("INSERT INTO publish_limits")) throw new Error("unexpected query");
    const [key, now, cutoff] = args;
    let entry = limits.get(key);
    if (!entry || entry.start <= cutoff) entry = {start:now,count:0};
    if (entry.count >= 20) return null;
    entry.count++; limits.set(key, entry); return {count:entry.count};
  },
  async all() {
    if (sql.startsWith("SELECT post_id")) return {results:args.slice(1).filter(id=>likes.has(id) && likes.get(id).size).map(id=>({post_id:id,likes:likes.get(id).size,liked:likes.get(id).has(args[0]) ? 1 : 0}))};
    const category=sql.includes("category = ?") ? args[1] : null;
    const limit=Number(args[args.length-1]);
    return {results:posts.filter(p=>p.seq < Number(args[0]) && (!category || p.category===category))
      .filter(p => !sql.includes("json_extract") || (sql.includes("IS NOT 'toggle'") ? !["toggle","other"].includes(JSON.parse(p.payload).kind) : JSON.parse(p.payload).kind === (sql.includes("= 'other'") ? "other" : "toggle")))
      .slice().reverse().slice(0,limit)};
  }
}; } }; } };
const env={DB:db,ADMIN_SECRET:"local-test-secret"};
const base="https://community.example";
const request=(path,options={})=>app.fetch(new Request(base+path,{...options,headers:{"cf-connecting-ip":"192.0.2.1",...options.headers}}),env);
const good={title:"Mi tema",description:"Azul",author:"Mousoza",authorId:"9549448191",category:"theme",image:"123456",data:{palette:{accent:"#fff"}}};
let r=await request("/posts",{method:"POST",body:JSON.stringify(good)});
assert.equal(r.status,201);const id=(await r.json()).id;assert.ok(id);
r=await request("/posts");let list=await r.json();assert.equal(list.posts.length,1);assert.deepEqual(list.posts[0].data,good.data);
r=await request("/posts/"+id+"/like",{method:"PUT",body:JSON.stringify({userId:"123",liked:true})});assert.deepEqual(await r.json(),{likes:1,liked:true});
r=await request("/posts/"+id+"/like",{method:"PUT",body:JSON.stringify({userId:"123",liked:true})});assert.deepEqual(await r.json(),{likes:1,liked:true});
r=await request("/posts/"+id+"/like",{method:"PUT",body:JSON.stringify({userId:"456",liked:true})});assert.deepEqual(await r.json(),{likes:2,liked:true});
r=await request("/posts",{headers:{"x-yin-user-id":"123"}});list=await r.json();assert.equal(list.posts[0].likes,2);assert.equal(list.posts[0].liked,true);
r=await request("/posts/"+id+"/like",{method:"PUT",body:JSON.stringify({userId:"123",liked:false})});assert.deepEqual(await r.json(),{likes:1,liked:false});
r=await request("/posts/"+id+"/like",{method:"PUT",body:JSON.stringify({userId:"invalid",liked:true})});assert.equal(r.status,400);
r=await request("/posts/00000000-0000-0000-0000-000000000000/like",{method:"PUT",body:JSON.stringify({userId:"123",liked:true})});assert.equal(r.status,404);
r=await request("/posts?category=config");assert.equal((await r.json()).posts.length,0);
r=await request("/posts",{method:"POST",body:JSON.stringify({...good,image:"http://bad.test/x.png"})});assert.equal(r.status,400);
r=await request("/posts",{method:"POST",body:JSON.stringify({...good,category:"code"})});assert.equal(r.status,400);
r=await request("/posts",{method:"POST",body:"x".repeat(20001)});assert.equal(r.status,400);
r=await request("/posts/"+id,{method:"DELETE"});assert.equal(r.status,403);
r=await request("/posts/"+id,{method:"DELETE",headers:{authorization:"Bearer local-test-secret"}});assert.equal((await r.json()).deleted,true);
r=await request("/posts");assert.equal((await r.json()).posts.length,0);
for (let i=0;i<19;i++) { r=await request("/posts",{method:"POST",body:JSON.stringify(good)});assert.equal(r.status,201); }
r=await request("/posts",{method:"POST",body:JSON.stringify(good)});assert.equal(r.status,429);
r=await request("/posts",{method:"POST",headers:{"cf-connecting-ip":"192.0.2.2"},body:JSON.stringify(good)});assert.equal(r.status,201);
const toggle={...good,category:"toggle",data:{kind:"toggle",version:1,design:{Shape:"Round"},action:{type:"code",code:"return 42"}}};
r=await request("/posts",{method:"POST",headers:{"cf-connecting-ip":"192.0.2.3"},body:JSON.stringify(toggle)});assert.equal(r.status,201);
r=await request("/posts?category=toggle");let toggles=await r.json();assert.equal(toggles.posts.length,1);assert.equal(toggles.posts[0].category,"toggle");assert.equal(toggles.posts[0].data.action.code,"return 42");
r=await request("/posts?category=config");assert.equal((await r.json()).posts.length,0);
r=await request("/posts",{method:"POST",headers:{"cf-connecting-ip":"192.0.2.4"},body:JSON.stringify({...toggle,data:{...toggle.data,action:{type:"code",code:"x".repeat(8001)}}})});assert.equal(r.status,400);
r=await request("/posts",{method:"POST",body:JSON.stringify({...toggle,category:"config"})});assert.equal(r.status,400);
r=await request("/posts",{method:"POST",headers:{"cf-connecting-ip":"192.0.2.5"},body:JSON.stringify({...toggle,data:{...toggle.data,design:[]}})});assert.equal(r.status,201);
r=await request("/posts",{method:"POST",body:JSON.stringify({...toggle,data:{...toggle.data,design:[1]}})});assert.equal(r.status,400);
const other={...good,category:"other",data:{kind:"other",version:1}};
r=await request("/posts",{method:"POST",headers:{"cf-connecting-ip":"192.0.2.6"},body:JSON.stringify(other)});assert.equal(r.status,201);
r=await request("/posts?category=other");let otherPosts=await r.json();assert.equal(otherPosts.posts.length,1);assert.equal(otherPosts.posts[0].category,"other");
r=await request("/posts?category=config");assert.equal((await r.json()).posts.length,0);
console.log("OK: publicaciones, filtros, límites y toggles como datos");
