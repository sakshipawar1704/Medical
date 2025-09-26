import json
import os
from datetime import datetime
from typing import Dict, Any, List
import logging

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from decouple import config

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Healthcare Chatbot API",
    description="AI-powered healthcare assistance with OpenAI GPT-4",
    version="1.0.0",
    docs_url="/api/docs",
    redoc_url="/api/redoc"
)

# CORS configuration for React frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)

# Try to import and configure OpenAI
try:
    import openai
    openai_client = openai.OpenAI(api_key=config('OPENAI_API_KEY', default=''))
    OPENAI_AVAILABLE = bool(config('OPENAI_API_KEY', default='').strip())
    logger.info(f"OpenAI client initialized. Available: {OPENAI_AVAILABLE}")
except ImportError:
    logger.warning("OpenAI package not installed")
    OPENAI_AVAILABLE = False
    openai_client = None
except Exception as e:
    logger.warning(f"OpenAI initialization failed: {e}")
    OPENAI_AVAILABLE = False
    openai_client = None

# Pydantic models
class SymptomRequest(BaseModel):
    symptoms: str

class DiagnosisResponse(BaseModel):
    advice: str
    severity: str
    timestamp: str
    source: str  # "openai" or "fallback"

class ConversationHistory(BaseModel):
    conversations: List[Dict[str, Any]]

# Healthcare system prompt
SYSTEM_PROMPT = """
You are a helpful healthcare assistant. Analyze the user's symptoms and provide appropriate guidance.

IMPORTANT GUIDELINES:
- You are NOT a doctor and cannot provide medical diagnoses
- Always recommend consulting healthcare professionals for serious concerns
- Provide general health information and first aid guidance only

For MILD symptoms (common cold, minor headaches, small cuts, mild nausea):
- Suggest home remedies and self-care
- Recommend over-the-counter options if appropriate
- Mark severity as "mild"
- Include when to seek medical help if symptoms worsen

For SERIOUS symptoms (chest pain, severe fever >102°F, difficulty breathing, severe bleeding, head injuries):
- Strongly recommend immediate medical attention
- Suggest calling emergency services if urgent
- Mark severity as "serious"
- Do NOT provide home treatment advice

Always include appropriate medical disclaimers.
Be concise, helpful, and safety-focused.
"""

# Fallback responses for when OpenAI is unavailable
FALLBACK_RESPONSES = {
    "fever": {
        "advice": "For mild fever (under 102°F): Rest, stay hydrated, and consider acetaminophen or ibuprofen. Monitor temperature. Seek medical care if fever exceeds 102°F, persists for more than 3 days, or you have severe symptoms like difficulty breathing.",
        "severity": "mild"
    },
    "headache": {
        "advice": "For mild headaches: Try rest, hydration, and over-the-counter pain relievers. Apply cold or warm compress. If severe, sudden, or accompanied by vision changes, confusion, or neck stiffness, seek immediate medical attention.",
        "severity": "mild"
    },
    "cough": {
        "advice": "For dry coughs: Stay hydrated, use honey (if over 1 year old), consider cough drops. For persistent cough over 2 weeks, coughing up blood, or difficulty breathing, consult a healthcare provider immediately.",
        "severity": "mild"
    },
    "chest_pain": {
        "advice": "Chest pain can be serious. If experiencing severe chest pain, pain radiating to arm/jaw, shortness of breath, or sweating, call emergency services immediately. Do not ignore chest pain - seek medical evaluation.",
        "severity": "serious"
    },
    "breathing": {
        "advice": "Difficulty breathing is a medical emergency. Call emergency services immediately. While waiting, sit upright, loosen tight clothing, and try to stay calm. Do not delay seeking emergency medical care.",
        "severity": "serious"
    },
    "default": {
        "advice": "I understand you're experiencing health concerns. While I can provide general information, it's important to consult with a healthcare professional for proper evaluation and treatment. If symptoms are severe or worsening, seek medical attention promptly.",
        "severity": "mild"
    }
}

# Conversations storage
CONVERSATIONS_FILE = "../../conversations.json"

def load_conversations() -> Dict[str, Any]:
    """Load conversation history from JSON file"""
    try:
        if os.path.exists(CONVERSATIONS_FILE):
            with open(CONVERSATIONS_FILE, 'r', encoding='utf-8') as f:
                return json.load(f)
    except Exception as e:
        logger.error(f"Error loading conversations: {e}")
    
    return {"conversations": []}

def save_conversation(user_input: str, ai_response: str, severity: str, source: str):
    """Save conversation to JSON file"""
    try:
        data = load_conversations()
        conversation = {
            "user": user_input,
            "response": ai_response,
            "severity": severity,
            "source": source,
            "timestamp": datetime.now().isoformat()
        }
        data["conversations"].append(conversation)
        
        with open(CONVERSATIONS_FILE, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        
        logger.info("Conversation saved successfully")
    except Exception as e:
        logger.error(f"Error saving conversation: {e}")

def get_fallback_response(symptoms: str) -> Dict[str, str]:
    """Get fallback response based on keywords in symptoms"""
    symptoms_lower = symptoms.lower()
    
    # Check for serious symptoms first
    if any(keyword in symptoms_lower for keyword in ["chest pain", "heart", "cardiac"]):
        return FALLBACK_RESPONSES["chest_pain"]
    elif any(keyword in symptoms_lower for keyword in ["breathing", "breath", "shortness", "difficulty breathing"]):
        return FALLBACK_RESPONSES["breathing"]
    
    # Check for common symptoms
    elif any(keyword in symptoms_lower for keyword in ["fever", "temperature", "hot"]):
        return FALLBACK_RESPONSES["fever"]
    elif any(keyword in symptoms_lower for keyword in ["headache", "head pain", "migraine"]):
        return FALLBACK_RESPONSES["headache"]
    elif any(keyword in symptoms_lower for keyword in ["cough", "coughing"]):
        return FALLBACK_RESPONSES["cough"]
    
    # Default response
    return FALLBACK_RESPONSES["default"]

async def get_openai_response(symptoms: str) -> Dict[str, str]:
    """Get response from OpenAI GPT-4"""
    try:
        response = openai_client.chat.completions.create(
            model=config('OPENAI_MODEL', default='gpt-4'),
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": f"Symptoms: {symptoms}"}
            ],
            max_tokens=int(config('MAX_TOKENS', default='300')),
            temperature=0.7
        )
        
        ai_response = response.choices[0].message.content.strip()
        
        # Determine severity based on keywords
        serious_keywords = [
            "doctor", "emergency", "hospital", "serious", "severe", 
            "immediate", "urgent", "medical attention", "911", "call emergency"
        ]
        
        severity = "serious" if any(keyword in ai_response.lower() for keyword in serious_keywords) else "mild"
        
        return {"advice": ai_response, "severity": severity}
        
    except Exception as e:
        logger.error(f"OpenAI API error: {e}")
        raise

# API Routes
@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "message": "Healthcare Chatbot API is running",
        "version": "1.0.0",
        "openai_available": OPENAI_AVAILABLE,
        "timestamp": datetime.now().isoformat()
    }

@app.get("/health")
async def health_check():
    """Detailed health check"""
    return {
        "status": "healthy",
        "openai_available": OPENAI_AVAILABLE,
        "conversations_file_exists": os.path.exists(CONVERSATIONS_FILE),
        "timestamp": datetime.now().isoformat()
    }

@app.post("/diagnose", response_model=DiagnosisResponse)
async def diagnose_symptoms(request: SymptomRequest):
    """Analyze symptoms and provide health guidance"""
    if not request.symptoms.strip():
        raise HTTPException(status_code=400, detail="Symptoms cannot be empty")
    
    try:
        # Try OpenAI first if available
        if OPENAI_AVAILABLE and openai_client:
            try:
                result = await get_openai_response(request.symptoms)
                source = "openai"
            except Exception as e:
                logger.warning(f"OpenAI failed, using fallback: {e}")
                result = get_fallback_response(request.symptoms)
                source = "fallback"
        else:
            # Use fallback system
            result = get_fallback_response(request.symptoms)
            source = "fallback"
        
        # Save conversation
        save_conversation(request.symptoms, result["advice"], result["severity"], source)
        
        return DiagnosisResponse(
            advice=result["advice"],
            severity=result["severity"],
            source=source,
            timestamp=datetime.now().isoformat()
        )
        
    except Exception as e:
        logger.error(f"Error processing request: {e}")
        raise HTTPException(status_code=500, detail="Internal server error. Please try again later.")

@app.get("/history", response_model=ConversationHistory)
async def get_conversation_history():
    """Get conversation history"""
    try:
        data = load_conversations()
        return ConversationHistory(conversations=data.get("conversations", []))
    except Exception as e:
        logger.error(f"Error retrieving history: {e}")
        raise HTTPException(status_code=500, detail="Error retrieving conversation history")

@app.delete("/history")
async def clear_conversation_history():
    """Clear all conversation history"""
    try:
        data = {"conversations": []}
        with open(CONVERSATIONS_FILE, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2)
        return {"message": "Conversation history cleared successfully"}
    except Exception as e:
        logger.error(f"Error clearing history: {e}")
        raise HTTPException(status_code=500, detail="Error clearing conversation history")

# Run the server
if __name__ == "__main__":
    import uvicorn
    
    host = config('BACKEND_HOST', default='0.0.0.0')
    port = int(config('BACKEND_PORT', default='8000'))
    
    logger.info(f"Starting server on {host}:{port}")
    logger.info(f"OpenAI integration: {'Enabled' if OPENAI_AVAILABLE else 'Disabled (using fallback)'}")
    
    uvicorn.run(
        "main:app", 
        host=host, 
        port=port, 
        reload=True,
        log_level="info"
    )