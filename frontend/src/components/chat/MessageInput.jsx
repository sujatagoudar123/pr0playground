import React, { useState, useRef, useEffect, useCallback } from 'react';
import useStore from '../../store/appStore.js';
import { streamChat } from '../../utils/apiService.js';

const FORMATS = [
  { id: 'chat', label: 'Chat' },
  { id: 'html_report', label: 'HTML Report' },
  { id: 'table_chart', label: 'Table / Chart' },
  { id: 'executive_summary', label: 'Executive Summary' },
  { id: 'press_release', label: 'Press Release' },
  { id: 'pdf_ready', label: 'PDF Ready' },
];

export default function MessageInput() {
  const [text, setText] = useState('');
  const [recording, setRecording] = useState(false);
  const recognitionRef = useRef(null);
  const textareaRef = useRef(null);
  const { format, setFormat, skill, sources, isStreaming, setStreaming, addMessage, updateLastAI, messages } = useStore();

  const send = useCallback(async (msg) => {
    const m = msg || text.trim();
    if (!m || isStreaming) return;
    if (!msg) setText('');
    const activeSources = Object.entries(sources).filter(([,v]) => v).map(([k]) => k);
    const history = messages.map((x) => ({ role: x.role, content: x.content }));
    addMessage({ role: 'user', content: m });
    addMessage({ role: 'assistant', content: '' });
    setStreaming(true);
    try {
      await streamChat(
        { message: m, skill, sources: activeSources, output_format: format, history },
        (token) => updateLastAI(token),
        () => setStreaming(false)
      );
    } catch (e) {
      updateLastAI('\n\n⚠️ Error connecting to API. Check your backend and API keys.');
      setStreaming(false);
    }
  }, [text, isStreaming, format, skill, sources, messages]);

  useEffect(() => {
    const handler = (e) => send(e.detail);
    window.addEventListener('quickPrompt', handler);
    return () => window.removeEventListener('quickPrompt', handler);
  }, [send]);

  const handleKey = (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } };

  const toggleVoice = () => {
    if (!('webkitSpeechRecognition' in window || 'SpeechRecognition' in window)) {
      alert('Speech recognition not supported'); return;
    }
    if (recording) { recognitionRef.current?.stop(); setRecording(false); return; }
    const SR = window.SpeechRecognition || window.webkitSpeechRecognition;
    const r = new SR();
    r.continuous = false; r.interimResults = false; r.lang = 'en-US';
    r.onresult = (e) => { setText((p) => p + e.results[0][0].transcript); setRecording(false); };
    r.onerror = () => setRecording(false);
    r.onend = () => setRecording(false);
    recognitionRef.current = r;
    r.start();
    setRecording(true);
  };

  useEffect(() => {
    if (textareaRef.current) {
      textareaRef.current.style.height = 'auto';
      textareaRef.current.style.height = Math.min(textareaRef.current.scrollHeight, 160) + 'px';
    }
  }, [text]);

  return (
    <div className="input-area">
      <div className="format-pills">
        {FORMATS.map((f) => (
          <button key={f.id} className={`format-pill ${format === f.id ? 'active' : ''}`} onClick={() => setFormat(f.id)}>{f.label}</button>
        ))}
      </div>
      <div className="input-row">
        <div className="input-wrapper">
          <textarea ref={textareaRef} value={text} onChange={(e) => setText(e.target.value)} onKeyDown={handleKey}
            placeholder="Ask about PR Monitoring...  (Shift+Enter for new line)" rows={1} disabled={isStreaming} />
        </div>
        <button className={`voice-btn ${recording ? 'recording' : ''}`} onClick={toggleVoice} title="Voice input">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><path d="M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3z"/><path d="M19 10v2a7 7 0 0 1-14 0v-2"/><line x1="12" y1="19" x2="12" y2="23"/><line x1="8" y1="23" x2="16" y2="23"/></svg>
        </button>
        <button className="send-btn" onClick={() => send()} disabled={isStreaming || !text.trim()} title="Send">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><path d="M2.01 21L23 12 2.01 3 2 10l15 2-15 2z"/></svg>
        </button>
        <button className="settings-btn" title="Settings">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
        </button>
      </div>
    </div>
  );
}
