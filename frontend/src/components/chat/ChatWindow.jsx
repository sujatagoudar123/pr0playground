import React, { useRef, useEffect } from 'react';
import useStore from '../../store/appStore.js';
import MessageBubble from './MessageBubble.jsx';
import WelcomeScreen from './WelcomeScreen.jsx';

export default function ChatWindow() {
  const { messages, isStreaming } = useStore();
  const endRef = useRef(null);
  useEffect(() => { endRef.current?.scrollIntoView({ behavior: 'smooth' }); }, [messages]);

  return (
    <div className="chat-area">
      {messages.length === 0 ? <WelcomeScreen /> : (
        <>
          {messages.map((m, i) => <MessageBubble key={i} message={m} isLast={i === messages.length - 1} />)}
          {isStreaming && messages[messages.length - 1]?.role !== 'assistant' && (
            <div className="message msg-ai">
              <div className="msg-avatar">AI</div>
              <div className="msg-content"><div className="msg-bubble"><div className="typing-indicator"><span className="typing-dot"/><span className="typing-dot"/><span className="typing-dot"/></div></div></div>
            </div>
          )}
        </>
      )}
      <div ref={endRef} />
    </div>
  );
}
