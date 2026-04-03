import { create } from 'zustand';

const useStore = create((set, get) => ({
  skill: 'pr_monitoring',
  setSkill: (s) => set({ skill: s }),
  sources: { alphametricx: true, web: false, social: false },
  toggleSource: (s) => set((st) => ({ sources: { ...st.sources, [s]: !st.sources[s] } })),
  format: 'chat',
  setFormat: (f) => set({ format: f }),
  provider: 'anthropic',
  setProvider: (p) => set({ provider: p }),
  conversations: {},
  activeConv: null,
  messages: [],
  isStreaming: false,
  newChat: () => {
    const id = Date.now().toString(36);
    set((st) => ({ activeConv: id, messages: [], conversations: { ...st.conversations, [id]: [] } }));
  },
  addMessage: (msg) => set((st) => ({ messages: [...st.messages, msg] })),
  updateLastAI: (token) => set((st) => {
    const msgs = [...st.messages];
    const last = msgs[msgs.length - 1];
    if (last && last.role === 'assistant') { last.content += token; }
    return { messages: msgs };
  }),
  setStreaming: (v) => set({ isStreaming: v }),
}));

export default useStore;
