# Modified embeddings.py - Removed annoy dependency
import numpy as np
from sentence_transformers import SentenceTransformer

# Load the model
try:
    model = SentenceTransformer('all-MiniLM-L6-v2')
except Exception as e:
    print("Error loading SentenceTransformer:", e)
    model = None

def embed_texts(texts):
    if model is None:
        return np.zeros((len(texts), 384))
    return model.encode(texts, show_progress_bar=True)

def embed_query(query):
    if model is None:
        return np.zeros(384)
    return model.encode(query)

def build_annoy_index(embeddings):
    # Annoy is disabled because Visual C++ Build Tools are missing
    pass

def load_annoy_index(dimension):
    # Returns None so that retriever.py automatically uses the Numpy fallback
    return None
