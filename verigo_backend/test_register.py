"""Quick test of POST /api/v1/auth/register for Super Admin."""
import urllib.request
import json
import os

url = "http://127.0.0.1:8000/api/v1/auth/register"
data = json.dumps({
    "email": "testadmin@verigo.test",
    "password": os.environ["VERIGO_TEST_PASSWORD"],
    "full_name": "Test Super Admin",
    "role": "SUPER_ADMIN",
}).encode()
req = urllib.request.Request(url, data=data, method="POST", headers={"Content-Type": "application/json"})
try:
    with urllib.request.urlopen(req, timeout=10) as r:
        print("Status:", r.status)
        print("Body:", r.read().decode())
except urllib.error.HTTPError as e:
    print("HTTPError:", e.code)
    print("Body:", e.read().decode())
except Exception as e:
    print("Error:", type(e).__name__, e)
