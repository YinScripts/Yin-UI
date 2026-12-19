const YOUTUBE = 'https://www.googleapis.com/youtube/v3/';
const HEADERS = {'content-type':'application/json; charset=utf-8','cache-control':'no-store','x-content-type-options':'nosniff'};
function reply(value, status = 200) { return new Response(JSON.stringify(value), {status, headers: HEADERS}); }
async function callYouTube(endpoint, params, key) {
  const url = new URL(endpoint, YOUTUBE);
  for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v);
  const response = await fetch(url, {headers:{'x-goog-api-key':key}});
  if (!response.ok) throw new Error(response.status === 403 || response.status === 429 ? 'quota_or_access' : 'upstream_error');
  return response.json();
}
function seconds(value) {
  const m = /^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/.exec(value || '');
  return m ? (+m[1] || 0)*86400 + (+m[2] || 0)*3600 + (+m[3] || 0)*60 + (+m[4] || 0) : null;
}
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method !== 'GET') return reply({error:'method_not_allowed'},405);
    if (url.pathname === '/health') return reply({ok:true});
    if (url.pathname !== '/search' && url.pathname !== '/audio.mp3') return reply({error:'not_found'},404);
    if (!env.LIMITER) return reply({error:'not_configured'},503);
    const client = request.headers.get('CF-Connecting-IP');
    if (!client) return reply({error:'client_unavailable'},403);
    const {success} = await env.LIMITER.limit({key:client});
    if (!success) return reply({error:'rate_limited'},429);
    if (url.pathname === '/audio.mp3') {
      const id = url.searchParams.get('id') || '';
      if (!/^[A-Za-z0-9_-]{11}$/.test(id)) return reply({error:'invalid_video_id'},400);
      if (!env.BACKEND_TOKEN || !env.BACKEND_URL) return reply({error:'not_configured'},503);
      try {
        const endpoint = new URL('/audio.mp3', env.BACKEND_URL);
        endpoint.searchParams.set('id', id);
        const result = await fetch(endpoint, {headers:{Authorization:'Bearer '+env.BACKEND_TOKEN}});
        if (!result.ok) {
          let code = 'audio_unavailable';
          try { const body = await result.json(); if (['busy','rate_limited','platform_blocked','deadline_exceeded','audio_too_large'].includes(body?.error)) code = body.error; } catch {}
          const headers = new Headers(HEADERS);
          const wait = result.headers.get('retry-after');
          if (wait && /^[0-9]+$/.test(wait)) headers.set('retry-after', wait);
          return new Response(JSON.stringify({error:code}), {status:code === 'busy' ? 503 : result.status === 429 ? 429 : 502, headers});
        }
        const headers = new Headers({'content-type':'audio/mpeg','cache-control':'no-store','x-content-type-options':'nosniff'});
        headers.set('content-disposition', `attachment; filename="youtube-${id}.mp3"`);
        if (result.headers.has('content-length')) headers.set('content-length',result.headers.get('content-length'));
        return new Response(result.body, {status:200,headers});
      } catch { return reply({error:'audio_unavailable'},502); }
    }
    const query = (url.searchParams.get('q') || '').trim();
    if (query.length < 2 || query.length > 150) return reply({error:'invalid_query'},400);
    if (!env.YOUTUBE_API_SECRET) return reply({error:'not_configured'},503);
    try {
      const result = await callYouTube('search',{part:'snippet',type:'video',maxResults:'20',q:query,safeSearch:'strict'},env.YOUTUBE_API_SECRET);
      const items = Array.isArray(result.items) ? result.items : [];
      const ids = items.map(x => x.id?.videoId).filter(id => typeof id === 'string' && /^[\w-]{11}$/.test(id));
      if (!ids.length) return reply({items:[]});
      const details = await callYouTube('videos',{part:'contentDetails',id:ids.join(',')},env.YOUTUBE_API_SECRET);
      const durations = new Map((details.items || []).map(x => [x.id, seconds(x.contentDetails?.duration)]));
      return reply({items:items.filter(x => ids.includes(x.id?.videoId)).map(x => ({id:x.id.videoId,title:x.snippet?.title || '',channel:x.snippet?.channelTitle || '',thumbnail:x.snippet?.thumbnails?.medium?.url || x.snippet?.thumbnails?.default?.url || '',durationSeconds:durations.get(x.id.videoId) ?? null}))});
    } catch (err) { return reply({error:err.message === 'quota_or_access' ? 'youtube_quota_or_access' : 'youtube_unavailable'},502); }
  }
};
