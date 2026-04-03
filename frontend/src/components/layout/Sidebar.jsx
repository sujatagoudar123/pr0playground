import React from 'react';
import useStore from '../../store/appStore.js';

const SKILLS = [
  { id: 'pr_monitoring', label: 'PR Monitoring' },
  { id: 'consumer_research', label: 'Consumer Research' },
  { id: 'secondary_research', label: 'Secondary Research' },
  { id: 'media_relations', label: 'Media Relations' },
  { id: 'crisis_communications', label: 'Crisis Communications' },
  { id: 'csr_community', label: 'CSR & Community' },
  { id: 'digital_pr', label: 'Digital PR & Content' },
  { id: 'brand_reputation', label: 'Brand Reputation' },
  { id: 'thought_leadership', label: 'Thought Leadership' },
  { id: 'competitive_intelligence', label: 'Competitive Intelligence' },
  { id: 'stakeholder_analysis', label: 'Stakeholder Analysis' },
];

const SOURCES = [
  { id: 'alphametricx', name: 'AlphaMetricx', desc: 'News · Blogs · Forums · Print' },
  { id: 'web', name: 'Web Search', desc: 'Real-time search' },
  { id: 'social', name: 'Social Media', desc: 'X · Reddit · LinkedIn' },
];

export default function Sidebar() {
  const { skill, setSkill, sources, toggleSource } = useStore();
  return (
    <div className="sidebar">
      <div className="sidebar-section">
        <div className="sidebar-title">PR Skills</div>
        {SKILLS.map((s) => (
          <button key={s.id} className={`skill-item ${skill === s.id ? 'active' : ''}`} onClick={() => setSkill(s.id)}>
            <span className="skill-dot" />
            {s.label}
          </button>
        ))}
      </div>
      <div className="sidebar-section" style={{ borderTop: '1px solid var(--border)' }}>
        <div className="sidebar-title">Data Sources</div>
        {SOURCES.map((s) => (
          <div key={s.id} className="source-toggle">
            <div className="source-info"><span className="source-name">{s.name}</span><span className="source-desc">{s.desc}</span></div>
            <button className={`toggle ${sources[s.id] ? 'on' : 'off'}`} onClick={() => toggleSource(s.id)}>
              <div className="toggle-knob" />
            </button>
          </div>
        ))}
      </div>
    </div>
  );
}
