# AGENTS.md

## Permanent memory (READ THIS FIRST)
Project memory lives in `MEMORY.md` in this directory. Read it at session start.
- Local: C:\Users\G\Documents\Default Project\MEMORY.md
- Repo: https://github.com/kinkinkahou2023/qwen36-13expert-rtx2060/blob/main/MEMORY.md
- Gist: https://gist.github.com/kinkinkahou2023/2ff47dcc27ec0c68463ab8a1bba745de

After ANY config change, update MEMORY.md locally AND push it to the repo (instructions below).

## Git memory read/write (token is on disk, do NOT put it in chat or repo)
Token file: `C:\Users\G\.config\opencode\gh_token.txt` (read it with fs.readFileSync, never echo its value).
Node.js: `C:\Users\G\AppData\Local\node-runtime\node-v22.23.5-win-x64\node.exe` (local PC has no git/python).

READ memory from GitHub (when local MEMORY.md is missing/stale):
```js
const fs=require('fs');
const t=fs.readFileSync('C:\\Users\\G\\.config\\opencode\\gh_token.txt','utf8').trim();
fetch('https://api.github.com/repos/kinkinkahou2023/qwen36-13expert-rtx2060/contents/MEMORY.md',
 {headers:{Authorization:'Bearer '+t,'Accept':'application/vnd.github+json','User-Agent':'mem'}})
 .then(r=>r.json()).then(j=>{fs.writeFileSync('C:\\Users\\G\\Documents\\Default Project\\MEMORY.md',
 Buffer.from(j.content,'base64')); console.log('memory synced');});
```

WRITE memory to GitHub (after updating local MEMORY.md):
```js
const fs=require('fs');
const t=fs.readFileSync('C:\\Users\\G\\.config\\opencode\\gh_token.txt','utf8').trim();
const p='C:\\Users\\G\\Documents\\Default Project\\MEMORY.md';
const c=fs.readFileSync(p,'utf8');
const H={Authorization:'Bearer '+t,'Accept':'application/vnd.github+json','User-Agent':'mem'};
const U='https://api.github.com/repos/kinkinkahou2023/qwen36-13expert-rtx2060/contents/MEMORY.md';
fetch(U,{headers:H}).then(r=>r.json()).then(j=>fetch(U,{method:'PUT',headers:{...H,'Content-Type':'application/json'},
 body:JSON.stringify({message:'update MEMORY.md',content:Buffer.from(c).toString('base64'),branch:'main',sha:j.sha})}))
 .then(r=>console.log('pushed',r.status));
```

Retry on network failure (up to 15×, 3s apart). Never print the token. Update both the repo and, if asked, the Gist.
