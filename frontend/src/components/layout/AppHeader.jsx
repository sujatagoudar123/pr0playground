import React from 'react';
import useStore from '../../store/appStore.js';

export default function AppHeader() {
  const { provider, setProvider, newChat } = useStore();
  return (
    <div className="header">
      <div className="header-left">
        <div className="logo-badge">PR</div>
        <div><div className="header-title">AlphaMetricx</div><div className="header-sub">PR Intelligence</div></div>
      </div>
      <div className="header-right">
        <div className="status-badge"><span className="status-dot" />Live · AI Powered</div>
        <select className="provider-select" value={provider} onChange={(e) => setProvider(e.target.value)}>
          <option value="anthropic">Claude Sonnet</option>
          <option value="openai">GPT-4o</option>
        </select>
        <button className="new-chat-btn" onClick={newChat}>↻ New Chat</button>
      </div>
    </div>
  );
}
