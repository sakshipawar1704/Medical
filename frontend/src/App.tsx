import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import './App.css';

interface Message {
  id: string;
  text: string;
  isUser: boolean;
  timestamp: Date;
  severity?: string;
  source?: string;
}

interface ApiResponse {
  advice: string;
  severity: string;
  timestamp: string;
  source: string;
}

const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:8000';

function App() {
  const [messages, setMessages] = useState<Message[]>([]);
  const [inputValue, setInputValue] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [connectionStatus, setConnectionStatus] = useState<'connected' | 'disconnected' | 'checking'>('checking');
  const messagesEndRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLTextAreaElement>(null);

  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  };

  useEffect(() => {
    scrollToBottom();
  }, [messages]);

  useEffect(() => {
    // Check backend connection
    const checkConnection = async () => {
      try {
        await axios.get(`${API_BASE_URL}/health`);
        setConnectionStatus('connected');
      } catch (error) {
        setConnectionStatus('disconnected');
      }
    };

    checkConnection();
    const interval = setInterval(checkConnection, 30000); // Check every 30 seconds

    return () => clearInterval(interval);
  }, []);

  useEffect(() => {
    // Add welcome message
    const welcomeMessage: Message = {
      id: 'welcome',
      text: 'Hello! I\'m your healthcare assistant. Please describe your symptoms, and I\'ll provide some guidance. Remember, this is for informational purposes only and doesn\'t replace professional medical advice.',
      isUser: false,
      timestamp: new Date(),
      severity: 'mild',
      source: 'system'
    };
    setMessages([welcomeMessage]);
  }, []);

  const sendMessage = async () => {
    if (!inputValue.trim() || isLoading) return;

    const userMessage: Message = {
      id: Date.now().toString(),
      text: inputValue,
      isUser: true,
      timestamp: new Date()
    };

    setMessages(prev => [...prev, userMessage]);
    const currentInput = inputValue;
    setInputValue('');
    setIsLoading(true);

    try {
      const response = await axios.post<ApiResponse>(`${API_BASE_URL}/diagnose`, {
        symptoms: currentInput
      }, {
        timeout: 30000 // 30 second timeout
      });

      const botMessage: Message = {
        id: (Date.now() + 1).toString(),
        text: response.data.advice,
        isUser: false,
        timestamp: new Date(),
        severity: response.data.severity,
        source: response.data.source
      };

      setMessages(prev => [...prev, botMessage]);
      setConnectionStatus('connected');
      
    } catch (error: any) {
      console.error('API Error:', error);
      
      let errorMessage = 'I\'m having trouble connecting to the server. Please check that the backend is running and try again.';
      
      if (error.response) {
        // Server responded with error
        errorMessage = error.response.data?.detail || 'Server error occurred. Please try again.';
      } else if (error.request) {
        // Network error
        errorMessage = 'Unable to connect to the healthcare service. Please ensure the backend server is running on port 8000.';
        setConnectionStatus('disconnected');
      }

      const errorMsg: Message = {
        id: (Date.now() + 1).toString(),
        text: errorMessage,
        isUser: false,
        timestamp: new Date(),
        severity: 'serious',
        source: 'error'
      };
      setMessages(prev => [...prev, errorMsg]);
    } finally {
      setIsLoading(false);
      // Focus back on input
      setTimeout(() => inputRef.current?.focus(), 100);
    }
  };

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      sendMessage();
    }
  };

  const clearHistory = () => {
    const welcomeMessage: Message = {
      id: 'welcome-' + Date.now(),
      text: 'Hello! I\'m your healthcare assistant. How can I help you today?',
      isUser: false,
      timestamp: new Date(),
      severity: 'mild',
      source: 'system'
    };
    setMessages([welcomeMessage]);
  };

  return (
    <div className="App">
      <div className="chat-container">
        <div className="chat-header">
          <h1>🩺 Healthcare Assistant</h1>
          <p>Get guidance for your health concerns</p>
          <div className={`connection-status ${connectionStatus}`}>
            <span className="status-dot"></span>
            {connectionStatus === 'connected' && 'Connected'}
            {connectionStatus === 'disconnected' && 'Disconnected'}
            {connectionStatus === 'checking' && 'Connecting...'}
          </div>
        </div>
        
        <div className="chat-messages">
          {messages.map((message) => (
            <div
              key={message.id}
              className={`message ${
                message.isUser ? 'user-message' : 'bot-message'
              } ${
                message.severity === 'serious' ? 'serious-message' : ''
              }`}
            >
              <div className="message-content">
                <div className="message-text">{message.text}</div>
                <div className="message-meta">
                  <span className="message-timestamp">
                    {message.timestamp.toLocaleTimeString()}
                  </span>
                  {message.source && message.source !== 'system' && (
                    <span className={`message-source source-${message.source}`}>
                      {message.source === 'openai' ? 'AI' : 
                       message.source === 'fallback' ? 'Local' : 'Error'}
                    </span>
                  )}
                </div>
              </div>
            </div>
          ))}
          
          {isLoading && (
            <div className="message bot-message">
              <div className="message-content">
                <div className="typing-indicator">
                  <div className="typing-dot"></div>
                  <div className="typing-dot"></div>
                  <div className="typing-dot"></div>
                </div>
              </div>
            </div>
          )}
          
          <div ref={messagesEndRef} />
        </div>
        
        <div className="chat-input">
          <div className="input-container">
            <textarea
              ref={inputRef}
              value={inputValue}
              onChange={(e) => setInputValue(e.target.value)}
              onKeyDown={handleKeyPress}
              placeholder="Describe your symptoms (e.g., 'I have a fever and cough')..."
              disabled={isLoading}
              rows={1}
              maxLength={500}
            />
            <div className="button-group">
              <button 
                onClick={clearHistory}
                className="clear-button"
                title="Clear conversation"
              >
                🗑️
              </button>
              <button 
                onClick={sendMessage}
                disabled={!inputValue.trim() || isLoading || connectionStatus === 'disconnected'}
                className="send-button"
                title="Send message"
              >
                {isLoading ? '⏳' : '📤'}
              </button>
            </div>
          </div>
          <div className="character-count">
            {inputValue.length}/500
          </div>
        </div>
        
        <div className="disclaimer">
          ⚠️ This chatbot provides general advice only. Always consult a qualified doctor for serious or persistent conditions.
        </div>
      </div>
    </div>
  );
}

export default App;
