import React from 'react';
import ReactMarkdown from 'react-markdown';
import remarkGfm from 'remark-gfm';
import { exportContent } from '../../utils/apiService.js';

export default function MessageBubble({ message }) {
  if (message.role === 'user') {
    return <div className="message msg-user"><div className="msg-bubble">{message.content}</div></div>;
  }
  const handleExport = (fmt) => exportContent(message.content, fmt, 'PR_Intelligence_Report');
  return (
    <div className="message msg-ai">
      <div className="msg-avatar">AI</div>
      <div className="msg-content">
        <div className="msg-bubble">
          <ReactMarkdown remarkPlugins={[remarkGfm]}>{message.content}</ReactMarkdown>
        </div>
        {message.content && (
          <div className="msg-actions">
            <button className="msg-action-btn" onClick={() => handleExport('html')}>⬇ HTML</button>
            <button className="msg-action-btn" onClick={() => handleExport('pptx')}>⬇ PPTX</button>
            <button className="msg-action-btn" onClick={() => handleExport('pdf')}>⬇ PDF</button>
            <button className="msg-action-btn" onClick={() => navigator.clipboard.writeText(message.content)}>📋 Copy</button>
          </div>
        )}
      </div>
    </div>
  );
}
