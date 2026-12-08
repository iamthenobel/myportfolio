const json=(statusCode,body)=>({statusCode,headers:{'Content-Type':'application/json','Cache-Control':'no-store'},body:JSON.stringify(body)});
export async function handler(event){
 if(event.httpMethod==='OPTIONS')return{statusCode:204,headers:{'Access-Control-Allow-Origin':'https://www.hashee.space','Access-Control-Allow-Methods':'POST, OPTIONS','Access-Control-Allow-Headers':'Content-Type'}};
 if(event.httpMethod!=='POST')return json(405,{error:'Method not allowed'});
 let body;try{body=JSON.parse(event.body||'{}')}catch{return json(400,{error:'Invalid request'})}
 const{name,email,type='contact',message='',service='',budget='',details=''}=body;
 if(typeof name!=='string'||name.trim().length<2||name.length>120||typeof email!=='string'||email.length>254||!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)||!['contact','project_request'].includes(type))return json(400,{error:'Please provide a valid name and email.'});
 const content=type==='project_request'?details:message;if(typeof content!=='string'||content.trim().length<5||content.length>10000)return json(400,{error:'Please add a little more detail.'});
 if(!process.env.RESEND_API_KEY||!process.env.SUPABASE_URL||!process.env.SUPABASE_SERVICE_ROLE_KEY)return json(503,{error:'The contact service is not configured yet.'});
 const text=[`Name: ${name.trim()}`,`Email: ${email.trim()}`,`Type: ${type}`,service&&`Service: ${service}`,budget&&`Budget: ${budget}`,'',content.trim()].filter(Boolean).join('\n');
 try{
  const save=await fetch(`${process.env.SUPABASE_URL}/rest/v1/contact_requests`,{method:'POST',headers:{'Content-Type':'application/json','apikey':process.env.SUPABASE_SERVICE_ROLE_KEY,'Authorization':`Bearer ${process.env.SUPABASE_SERVICE_ROLE_KEY}`,'Prefer':'return=minimal'},body:JSON.stringify({request_type:type,name:name.trim(),email:email.trim(),message:type==='contact'?content.trim():'',service:service||null,budget:budget||null,details:type==='project_request'?content.trim():null})});
  if(!save.ok)throw new Error('Could not save request');
  const mail=await fetch('https://api.resend.com/emails',{method:'POST',headers:{Authorization:`Bearer ${process.env.RESEND_API_KEY}`,'Content-Type':'application/json'},body:JSON.stringify({from:process.env.CONTACT_FROM_EMAIL||'Portfolio <onboarding@resend.dev>',to:['emmanuel@hashee.space'],reply_to:email.trim(),subject:type==='project_request'?'New portfolio project request':'New portfolio contact',text})});
  if(!mail.ok)throw new Error('Could not send email');return json(200,{ok:true});
 }catch(error){console.error('Portfolio contact submission failed',error);return json(502,{error:'Your message could not be delivered. Please email emmanuel@hashee.space directly.'})}
}
