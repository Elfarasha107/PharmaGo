import os

DB_API_URL = "http://127.0.0.1:9000/drugs"

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")

if not OPENAI_API_KEY:
    print("خطأ: لم يتم العثور على مفتاح الـ API في متغيرات النظام!")
