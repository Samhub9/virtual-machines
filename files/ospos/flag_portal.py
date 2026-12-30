#!/usr/bin/env python3

#OSPOS flag submission portal
import pymysql
import http.server
import urllib.parse

#Database login details
DB_HOST = "localhost"
DB_USER = "flag_tracker_user"
DB_PASS = "__REPLACED_AT_BUILD_TIME__"
DB_NAME = "flag_tracker"

#Address
PORTAL_HOST = "0.0.0.0"
PORTAL_PORT = 8083

FLAGS = [
    ("Negative gift card payment", "CTF{SSamrPd}"),
    ("Bulk edit mass assignment", "CTF{haS32jaRli}"),
    ("Employee with empty password", "CTF{1012}"),
    ("Stored XSS leaks employee data", "CTF{1112AbhishekPallaPkehsihbA2111}"),
    ("IDOR: change another account's password", "CTF{ehcsroP5686363727f605}"),
    ("New admin account creation", "CTF{536b7f6f6974}"),
]

#Connect to the database
def db_query(sql, values=()):
    conn = pymysql.connect(
        host = DB_HOST, user = DB_USER, password = DB_PASS, database = DB_NAME,
        cursorclass = pymysql.cursors.DictCursor, autocommit = True
    )
    with conn.cursor() as cur:
         cur.execute(sql, values)
         rows = cur.fetchall()
    conn.close()
    return rows

#Create flags table and add the flags
def init_db():
    db_query("""
        CREATE TABLE IF NOT EXISTS flags (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            flag_value VARCHAR(255) NOT NULL UNIQUE,
            captured TINYINT(1) NOT NULL DEFAULT 0,
            captured_at DATETIME NULL
            )
    """)

    for name, flag_value in FLAGS:
        db_query(
            "INSERT IGNORE INTO flags (name, flag_value, captured) VALUES (%s, %s, 0)",
                (name, flag_value)
        )

#Check submitted flags and return message
def check_flag(text):
    rows = db_query("SELECT * FROM flags WHERE BINARY flag_value = %s", (text,))
    if not rows:
        return "Invalid flag"

    flag = rows[0]
    if flag["captured"]:
        return f"Already captured: {flag['name']}"

    db_query("UPDATE flags SET captured = 1, captured_at = NOW() WHERE id = %s", (flag["id"],))
    return f"Correct! Flag captured: {flag['name']}"

#Build the web page
def build_page(message=""):
    all_flags = db_query("SELECT * FROM flags ORDER BY id")

    total = len(all_flags)
    captured = sum(f["captured"] for f in all_flags)

    html = f"""<!doctype html>
<title>Flag Tracker</title>
<style>
    body {{ font-family: sans-serif; max-width: 700px; margin: 40px auto; background: #eef4fb; }}
    h2, b {{color: #1a56a0; }}
    button {{ background: #1a56a0; color: white; border: none; padding: 5px 12px; }}
</style>
<h2>Flag tracker</h2>

<form method="post" action="/check">
    <input type="text" name="flag" placeholder="Enter flag" size="50">
    <button type="submit">Submit</button>
</form>
<p>{message}</p>

<p><b>{captured} / {total}</b> flags captured</p>
"""
    return html

#Answer the browser request
class PortalHandler(http.server.BaseHTTPRequestHandler):
    def send_page(self, body, status=200):
        self.send_response(status)
        self.send_header("Content-Type", "text/html")
        self.end_headers()
        self.wfile.write(body.encode())

    def do_GET(self):
        if self.path == '/':
            self.send_page(build_page())
        else :
            self.send_page("not found", status=404)

    def do_POST(self):
        if self.path == '/check':
            length = int(self.headers.get("Content-Length", 0))
            data = self.rfile.read(length).decode()
            form = urllib.parse.parse_qs(data)
            text = form.get("flag", [""])[0].strip()
            self.send_page(build_page(check_flag(text)))
        else:
            self.send_page("not found", status=404)

#Start
if __name__ == "__main__":
    init_db()
    print(f"Flag portal listening on http://{PORTAL_HOST}:{PORTAL_PORT}/")
    http.server.HTTPServer((PORTAL_HOST,PORTAL_PORT), PortalHandler).serve_forever()