import {DatabaseSync} from "node:sqlite";import fs from "node:fs";import assert from "node:assert";
const w=(await import("./worker.mjs")).default;
const db=new DatabaseSync(":memory:");db.exec("PRAGMA foreign_keys=ON");
db.exec(`CREATE TABLE posts (seq INTEGER PRIMARY KEY AUTOINCREMENT,id TEXT NOT NULL UNIQUE,title TEXT NOT NULL,description TEXT NOT NULL,author TEXT NOT NULL,author_id TEXT NOT NULL,category TEXT NOT NULL CHECK (category IN ('theme','config')),image TEXT NOT NULL DEFAULT '',payload TEXT NOT NULL,created_at TEXT NOT NULL);
CREATE TABLE publish_limits (key TEXT PRIMARY KEY, window_start INTEGER NOT NULL, count INTEGER NOT NULL);CREATE TABLE post_likes (post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE, user_id TEXT NOT NULL, PRIMARY KEY (post_id, user_id));CREATE TABLE post_owner_tokens (post_id TEXT PRIMARY KEY REFERENCES posts(id) ON DELETE CASCADE, token_hash TEXT NOT NULL);CREATE TABLE post_applies (post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE, user_id TEXT NOT NULL, PRIMARY KEY(post_id,user_id));CREATE TABLE post_reports (post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE, user_id TEXT NOT NULL, reason TEXT NOT NULL, created_at TEXT NOT NULL, PRIMARY KEY(post_id,user_id));CREATE TABLE post_moderation (post_id TEXT PRIMARY KEY REFERENCES posts(id) ON DELETE CASCADE, hidden INTEGER NOT NULL DEFAULT 0, baseline INTEGER NOT NULL DEFAULT 0)`);
db.exec(fs.readFileSync("migracion_2026-12-23.sql","utf8"));
const st=(sql,a=[])=>({bind:(...x)=>st(sql,x),first:async()=>db.prepare(sql).get(...a)??null,all:async()=>({results:db.prepare(sql).all(...a)}),run:async()=>({meta:{changes:Number(db.prepare(sql).run(...a).changes)}}),_r(){const s=db.prepare(sql);return {meta:{changes:Number(s.run(...a).changes)}}}});
const env={ADMIN_SECRET:"x",DB:{prepare:s=>st(s),batch:async l=>{db.exec("BEGIN");try{const r=l.map(q=>q._r());db.exec("COMMIT");return r}catch(e){db.exec("ROLLBACK");throw e}}}};
globalThis.fetch=async u=>u.endsWith("/404")?{status:404,ok:false}:u.endsWith("/500")?{status:500,ok:false}:{status:200,ok:true,json:async()=>({name:"Real"+u.split("/").pop(),isBanned:false,description:globalThis.bio||""})};
const c=async(m,p,b,ip="1.1.1.1",h={})=>{const r=await w.fetch(new Request("https://x"+p,{method:m,headers:{"cf-connecting-ip":ip,...h},body:b?JSON.stringify(b):undefined}),env);return [r.status,await r.json()]};
const pub=(id,a="Falso")=>c("POST","/posts",{title:"t",description:"d",author:a,authorId:id,category:"theme",image:"",data:{a:1}});
let r=await pub("7");assert.equal(r[0],201);const P=r[1].id,tok=r[1].ownerToken;
assert.equal((await c("GET","/posts"))[1].posts[0].author,"Real7");assert.equal((await pub("404"))[0],400);assert.equal((await pub("500","Nombre"))[0],201);
// 10 ID falsos, misma conexion
for(let i=1;i<=10;i++)await c("POST",`/posts/${P}/report`,{userId:""+i,reason:"r"});
assert.equal((await c("GET","/posts"))[1].posts.length,2);assert.equal((await c("POST",`/posts/${P}/report`,{userId:"1",reason:"r"}))[1].duplicate,true);
let L;for(let i=1;i<=10;i++)L=await c("PUT",`/posts/${P}/like`,{userId:""+i,liked:true},"2.2.2.2");assert.equal(L[0],429);
r=await c("PUT",`/posts/${P}/like`,{userId:"1",liked:false},"2.2.2.2");assert.deepEqual(r[1],{likes:4,liked:false});r=await c("PUT",`/posts/${P}/like`,{userId:"1",liked:true},"2.2.2.2");assert.equal(r[1].likes,5);
r=await c("PUT",`/posts/${P}/like`,{userId:"99",liked:true},"3.3.3.3");assert.deepEqual(r[1],{likes:6,liked:true});
for(let i=1;i<=10;i++)r=await c("POST",`/posts/${P}/apply`,{userId:""+i},"4.4.4.4");assert.deepEqual(r,[200,{applies:5}]);
// ipv6 misma /64
for(let i=21;i<=25;i++)r=await c("POST",`/posts/${P}/report`,{userId:""+i,reason:"r"},"2001:db8:0:1::"+i);assert.equal((await c("GET","/posts"))[1].posts.length,2);
// 5 conexiones distintas si ocultan
for(let i=31;i<=33;i++)await c("POST",`/posts/${P}/report`,{userId:""+i,reason:"r"},"9.9.9."+i);assert.equal((await c("GET","/posts"))[1].posts.length,1);
r=await c("POST",`/posts/${P}/restore`,{},"8.8.8.8",{authorization:"Bearer x"});assert.equal(r[1].restored,true);assert.equal((await c("GET","/posts"))[1].posts.length,2);
db.exec("UPDATE post_moderation SET exempt=1");for(let i=41;i<=49;i++)await c("POST",`/posts/${P}/report`,{userId:""+i,reason:"r"},"7.7.7."+i);assert.equal((await c("GET","/posts"))[1].posts.length,2);
for(let i=0;i<70;i++)r=await c("PUT",`/posts/${P}/like`,{userId:"5",liked:i%2==0},"6.6.6.6");assert.equal(r[0],429);
assert.equal((await c("POST",`/posts/00000000-0000-0000-0000-000000000000/apply`,{userId:"1"},"5.5.5.5"))[0],404);
assert.equal((await c("DELETE","/posts/"+P,null,"1.1.1.1",{"x-yin-owner-token":tok}))[1].deleted,true);assert.equal(db.prepare("select count(*) c from action_ips").get().c,0);

const F={"Yin_Yang_Config.txt":"ttheme:Navidad|ñ","yyc/p.bin":"x{}"};
r=await c("POST","/config/status",{userId:"50"});assert.deepEqual(r[1],{exists:false,owner:false});
r=await c("POST","/config/save",{userId:"50",files:F,options:12});assert.equal(r[0],201);const K=r[1].key;assert.match(K,/^YIN-(.{4}-){2}.{4}$/);
r=await c("POST","/config/save",{userId:"50",files:F});assert.equal(r[0],403);assert.equal(r[1].needKey,true);
r=await c("POST","/config/load",{userId:"50",key:"YIN-0000-0000-0000"});assert.equal(r[0],403);assert.equal(r[1].files,undefined);
r=await c("POST","/config/load",{userId:"51",key:K});assert.equal(r[0],404);
r=await c("POST","/config/load",{userId:"50",key:" "+K.toLowerCase().replace(/-/g," ").replace(/0/g,"o").replace(/1/g,"l")});assert.deepEqual(r[1].files,F);
r=await c("POST","/config/save",{userId:"50",key:K,files:{a:"t1"},options:1});assert.equal(r[0],200);assert.equal(r[1].key,undefined);
r=await c("POST","/config/status",{userId:"50",key:K});assert.equal(r[1].owner,true);assert.equal(r[1].options,1);
r=await c("POST","/config/status",{userId:"50"});assert.equal(r[1].updatedAt,undefined);
for(const bad of [{"../x":"t"},{"/etc":"t"},{a:1},{},[], {"a\\b":"t"}]){r=await c("POST","/config/save",{userId:"60",files:bad},"20.0.0.1");assert.equal(r[0],400,JSON.stringify(bad))}
r=await c("POST","/config/save",{userId:"60",files:{a:"t"+"z".repeat(210000)}},"20.0.0.1");assert.equal(r[0],413);
r=await c("POST","/config/save",{userId:"60",files:{a:"t"+"z".repeat(500000)}},"20.0.0.1");assert.equal(r[0],413);
r=await c("POST","/config/save",{userId:"60",files:{a:"t"+"z".repeat(190000)}},"20.0.0.1");assert.equal(r[0],201);
// recuperar por perfil
r=await c("POST","/config/recover",{userId:"50"});const A=r[1];assert.equal(A.phrase.split(" ").length,6);
const X=(await c("POST","/config/recover",{userId:"50"},"30.0.0.1"))[1];
r=await c("POST","/config/recover/check",{userId:"50",nonce:A.nonce});assert.deepEqual(r[1],{verified:false});
globalThis.bio="Hola!\n"+A.phrase.toUpperCase()+".";
r=await c("POST","/config/recover/check",{userId:"50",nonce:X.nonce},"30.0.0.1");assert.equal(r[1].verified,false);
r=await c("POST","/config/recover/check",{userId:"50",nonce:"0".repeat(64)});assert.equal(r[0],410);
r=await c("POST","/config/recover/check",{userId:"50",nonce:A.nonce});assert.equal(r[1].verified,true);const K2=r[1].key;
assert.equal((await c("POST","/config/load",{userId:"50",key:K}))[0],403);assert.deepEqual((await c("POST","/config/load",{userId:"50",key:K2}))[1].files,{a:"t1"});
assert.equal((await c("POST","/config/recover/check",{userId:"50",nonce:A.nonce}))[0],410);
assert.equal((await c("POST","/config/delete",{userId:"50",key:K}))[0],403);assert.equal((await c("POST","/config/delete",{userId:"50",key:K2}))[1].deleted,true);assert.equal((await c("POST","/config/load",{userId:"50",key:K2}))[0],404);
for(let i=0;i<45;i++)r=await c("POST","/config/status",{userId:"50"},"40.0.0.1");assert.equal(r[0],429);assert.equal((await c("GET","/config/load"))[0],404);
console.log("TODO OK");
