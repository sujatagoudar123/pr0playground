import React from 'react';
import useStore from '../../store/appStore.js';

const PROMPTS = [
  'Media monitoring report',
  'Brand sentiment analysis',
  'Crisis comms plan',
  'Press release draft',
  'Share of voice analysis',
  'Stakeholder mapping',
  'Competitor PR audit',
  'Thought leadership strategy',
];

export default function WelcomeScreen() {
  const { addMessage } = useStore();
  const handleClick = (p) => {
    addMessage({ role: 'user', content: p });
    // trigger send via custom event
    window.dispatchEvent(new CustomEvent('quickPrompt', { detail: p }));
  };
  return (
    <div className="welcome">
      <div className="welcome-badge">PR</div>
      <h2>PR Intelligence Platform</h2>
      <p>AI-powered PR monitoring, research, and strategy — built on AlphaMetricx data. Ask anything about your brand, competitors, or media landscape.</p>
      <div className="quick-prompts">
        {PROMPTS.map((p) => <button key={p} className="quick-prompt" onClick={() => handleClick(p)}>{p}</button>)}
      </div>
    </div>
  );
}
