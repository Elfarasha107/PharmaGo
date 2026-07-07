from fastapi import FastAPI, UploadFile, File, Query
from fastapi.middleware.cors import CORSMiddleware
import tempfile
import os
import json
import math

from ocr_service import extract_medicines_from_image
from pipeline import RAGPipeline
from fastapi.responses import Response


app = FastAPI(title="Pharmacy Chatbot OCR API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

rag = None


def get_rag():
    global rag
    if rag is None:
        rag = RAGPipeline()
    return rag

def clean_json_value(value):
    try:
        import numpy as np
        import pandas as pd
    except Exception:
        np = None
        pd = None

    if value is None:
        return None

    if isinstance(value, float):
        if math.isnan(value) or math.isinf(value):
            return None
        return value

    if np is not None:
        if isinstance(value, np.integer):
            return int(value)

        if isinstance(value, np.floating):
            value = float(value)
            if math.isnan(value) or math.isinf(value):
                return None
            return value

        if isinstance(value, np.ndarray):
            return clean_json_value(value.tolist())

    if pd is not None:
        try:
            if pd.isna(value):
                return None
        except Exception:
            pass

    if isinstance(value, dict):
        return {
            str(k): clean_json_value(v)
            for k, v in value.items()
        }

    if isinstance(value, list):
        return [clean_json_value(v) for v in value]

    if isinstance(value, tuple):
        return [clean_json_value(v) for v in value]

    if hasattr(value, "to_dict"):
        try:
            return clean_json_value(value.to_dict(orient="records"))
        except Exception:
            return str(value)

    return value


def safe_json_response(data):
    cleaned = clean_json_value(data)
    return Response(
        content=json.dumps(cleaned, ensure_ascii=False, allow_nan=False),
        media_type="application/json"
    )    


@app.get("/")
def home():
    return {
        "message": "Pharmacy Chatbot OCR API is running"
    }


@app.get("/ask")
def ask(query: str = Query(...)):
    try:
        response = get_rag().run(query)
        return safe_json_response({
            "response": response
        })
    except Exception as e:
        return safe_json_response({
            "response": f"حدث خطأ أثناء معالجة الطلب: {str(e)}"
        })


@app.post("/ocr/prescription")
async def ocr_prescription(file: UploadFile = File(...)):
    suffix = os.path.splitext(file.filename)[1] or ".jpg"

    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as tmp:
        content = await file.read()
        tmp.write(content)
        tmp_path = tmp.name

    try:
        raw_text, medicines = extract_medicines_from_image(tmp_path)
    finally:
        try:
            os.remove(tmp_path)
        except Exception:
            pass

    return safe_json_response({
        "raw_text": raw_text,
        "count": len(medicines),
        "medicines": medicines
    })