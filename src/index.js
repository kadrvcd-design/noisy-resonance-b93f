export default {
 async fetch(request, env) {
  const url = new URL(request.url);
  const reply = (data, status=200) => Response.json(data,{status,headers:{"Cache-Control":"no-store","X-Content-Type-Options":"nosniff"}});
  if (request.method !== "GET") return reply({error:"Method not allowed"},405);
  try {
   if (url.pathname === "/api/health") {
    await env.DB.prepare("SELECT id FROM jobs LIMIT 1").all();
    return reply({ok:true,database:"connected"});
   }
   if (url.pathname !== "/api/jobs") return reply({error:"Not found"},404);
   const conditions=["status = 'approved'","verified = 1","(deadline IS NULL OR deadline >= date('now'))"];
   const args=[];
   for(const key of ["wilaya","sector","category"]) {
    const value=url.searchParams.get(key);
    if(value){conditions.push(key+" = ?");args.push(value);}
   }
   const result=await env.DB.prepare("SELECT id,title,organization,wilaya,sector,category,description,requirements,source,source_url,published_at,deadline FROM jobs WHERE "+conditions.join(" AND ")+" ORDER BY published_at DESC,id DESC LIMIT 100").bind(...args).all();
   return reply({jobs:result.results});
  } catch { return reply({error:"Service unavailable"},503); }
 }
};
