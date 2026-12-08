const allowed = new Set(['P','BR','H2','H3','H4','UL','OL','LI','BLOCKQUOTE','STRONG','B','EM','I','U','A','IMG','HR','CODE','PRE']);
export function sanitizeHtml(input='') {
  const doc=new DOMParser().parseFromString(input,'text/html');
  const walk=(node)=>{for(const child of [...node.childNodes]){if(child.nodeType===Node.ELEMENT_NODE){if(!allowed.has(child.tagName)){child.replaceWith(...child.childNodes);continue;}[...child.attributes].forEach(attr=>{if(child.tagName==='A'&&attr.name==='href'&&/^(https?:|mailto:|\/)/i.test(attr.value))return;if(child.tagName==='IMG'&&['src','alt'].includes(attr.name)&&!(attr.name==='src'&&!/^(https?:|data:image\/)/i.test(attr.value)))return;child.removeAttribute(attr.name);});if(child.tagName==='A'){child.setAttribute('rel','nofollow noopener noreferrer');if(/^https?:/i.test(child.getAttribute('href')||''))child.setAttribute('target','_blank');}if(child.tagName==='IMG')child.setAttribute('loading','lazy');walk(child);}else if(child.nodeType===Node.COMMENT_NODE)child.remove();}};
  walk(doc.body);return doc.body.innerHTML;
}
