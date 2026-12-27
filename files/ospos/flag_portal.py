#!/usr/bin/env python3

#OSPOS flag submission portal
import pymysql

#Database login details
DB_HOST = "localhost"
DB_USER = "flag_tracker_user"
DB_PASS = "__REPLACED_AT_BUILD_TIME__"
DB_NAME = "flag_tracker"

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

#Start
if __name__ == "__main__":
    init_db() 
