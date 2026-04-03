import React from 'react';
import Sidebar from './components/layout/Sidebar.jsx';
import AppHeader from './components/layout/AppHeader.jsx';
import ChatWindow from './components/chat/ChatWindow.jsx';
import MessageInput from './components/chat/MessageInput.jsx';

export default function App() {
  return (
    <div className="app">
      <Sidebar />
      <div className="main">
        <AppHeader />
        <ChatWindow />
        <MessageInput />
      </div>
    </div>
  );
}
