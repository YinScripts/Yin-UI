import assert from "node:assert/strict";
import app from "./worker.mjs";

const posts = [];
const limits = new Map();
const db = { prepare(sql) { return { bind(...args) { return {
  async run() {
    if (sql.startsWith("DELETE FROM publish_limits")) return { meta: { changes: 0 } };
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
    if (!sql.startsWith("INSERT INTO publish_limits")) throw new Error("unexpected query");
    const [key, now, cutoff] = args;
    let entry = limits.get(key);
    if (!entry || entry.start <= cutoff) entry = {start:now,count:0};
    if (entry.count >= 20) return null;
    entry.count++; limits.set(key, entry); return {count:entry.count};
  },
  async all() {
    const category=sql.includes("category = ?") ? args[1] : null;
    const limit=Number(args[args.length-1]);
    return {results:posts.filter(p=>p.seq < Number(args[0]) && (!category || p.category===category)).slice().reverse().slice(0,limit)};
  }
}; } }; } };
const env={DB:db,ADMIN_SECRET:"local-test-secret"};
const base="https://community.example";
const request=(path,options={})=>app.fetch(new Request(base+path,{...options,headers:{"cf-connecting-ip":"192.0.2.1",...options.headers}}),env);
const good={title:"Mi tema",description:"Azul",author:"Mousoza",authorId:"9549448191",category:"theme",image:"123456",data:{palette:{accent:"#fff"}}};
let r=await request("/posts",{method:"POST",body:JSON.stringify(good)});
assert.equal(r.status,201);const id=(await r.json()).id;assert.ok(id);
r=await request("/posts");let list=await r.json();assert.equal(list.posts.length,1);assert.deepEqual(list.posts[0].data,good.data);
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
console.log("OK: publicación, lectura, filtros, eliminación y límite por conexión");
