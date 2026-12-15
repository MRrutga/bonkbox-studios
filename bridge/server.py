from http.server import BaseHTTPRequestHandler, HTTPServer
import json, secrets, time, threading
HOST, PORT = "127.0.0.1", 3210
QUEUE, SESSIONS, LOCK = [], {}, threading.Lock()
PAIR_CODE = str(secrets.randbelow(900000) + 100000)
class Handler(BaseHTTPRequestHandler):
 def log_message(self, fmt, *args): print("[StudioForge]", fmt % args)
 def send_json(self, status, data):
  body=json.dumps(data).encode(); self.send_response(status); self.send_header("Content-Type","application/json"); self.send_header("Access-Control-Allow-Origin","*"); self.send_header("Access-Control-Allow-Methods","GET, POST, OPTIONS"); self.send_header("Access-Control-Allow-Headers","Content-Type, X-StudioForge-Session"); self.send_header("Cache-Control","no-store"); self.end_headers(); self.wfile.write(body)
 def do_OPTIONS(self): self.send_json(200, {"ok":True})
 def body(self):
  n=min(int(self.headers.get("Content-Length","0")),20000); return json.loads(self.rfile.read(n) or b"{}")
 def do_GET(self):
  p=self.path.split("?")[0]
  if p=="/api/status":
   with LOCK: ss=[{"sessionId":k,"online":time.time()-v["seen"]<15,"placeId":v["placeId"],"username":"Roblox Studio"} for k,v in SESSIONS.items()]
   return self.send_json(200,{"ok":True,"sessions":ss,"pairCode":PAIR_CODE})
  if p=="/api/next":
   sid=self.headers.get("X-StudioForge-Session","")
   with LOCK:
    if sid not in SESSIONS: return self.send_json(401,{"error":"Not paired"})
    SESSIONS[sid]["seen"]=time.time(); job=next((x for x in QUEUE if x["status"]=="queued"),None)
    if job: job["status"]="running"
   return self.send_json(200,{"job":job})
  return self.send_json(404,{"error":"Not found"})
 def do_POST(self):
  try: d=self.body()
  except Exception: return self.send_json(400,{"error":"Invalid JSON"})
  if self.path=="/api/pair":
   if str(d.get("pairCode",""))!=PAIR_CODE: return self.send_json(403,{"error":"Wrong pairing code"})
   sid=secrets.token_urlsafe(18)
   with LOCK: SESSIONS[sid]={"seen":time.time(),"placeId":str(d.get("placeId","unknown"))}
   return self.send_json(200,{"ok":True,"sessionId":sid})
  if self.path=="/api/build":
   prompt=str(d.get("prompt","")).strip()
   if not prompt or len(prompt)>6000: return self.send_json(400,{"error":"Prompt must be 1–6000 characters"})
   with LOCK:
    if not any(time.time()-v["seen"]<15 for v in SESSIONS.values()): return self.send_json(409,{"error":"No paired Studio plugin online"})
    job={"jobId":secrets.token_hex(6),"status":"queued","title":str(d.get("title",""))[:80],"gameType":str(d.get("gameType","")),"prompt":prompt}; QUEUE.append(job)
   return self.send_json(202,{"ok":True,"jobId":job["jobId"],"status":"queued"})
  if self.path=="/api/complete":
   with LOCK:
    job=next((x for x in QUEUE if x["jobId"]==str(d.get("jobId",""))),None)
    if job: job["status"]="completed" if d.get("ok") else "failed"; job["message"]=str(d.get("message",""))[:500]
   return self.send_json(200,{"ok":bool(job)})
  return self.send_json(404,{"error":"Not found"})
if __name__=="__main__":
 print("StudioForge local bridge. Pairing code:",PAIR_CODE)
 print("Keep this window open. Listening only on http://127.0.0.1:3210")
 HTTPServer((HOST,PORT),Handler).serve_forever()
