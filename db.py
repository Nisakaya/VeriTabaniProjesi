import os
import subprocess
import psycopg2

def get_db_host():
    if "WSL_DISTRO_NAME" in os.environ:
        try:
            ip = subprocess.check_output(
                "ip route | awk '/default/ {print $3}'", shell=True
            ).decode().strip()
            if ip:
                return ip
        except Exception:
            pass
    return "localhost"

def get_db_connection():
    conn = psycopg2.connect(
        host=get_db_host(),
        database="otel_rezervasyon_db",
        user="postgres",
        password="3667"
    )
    return conn
