const BASE = '/api';

export async function streamChat(payload, onToken, onDone) {
  const res = await fetch(`${BASE}/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  const reader = res.body.getReader();
  const dec = new TextDecoder();
  let buf = '';
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    buf += dec.decode(value, { stream: true });
    const lines = buf.split('\n');
    buf = lines.pop();
    for (const line of lines) {
      if (line.startsWith('data: ')) {
        const d = line.slice(6).trim();
        if (d === '[DONE]') { onDone(); return; }
        try { const j = JSON.parse(d); if (j.token) onToken(j.token); } catch {}
      }
    }
  }
  onDone();
}

export async function exportContent(content, format, title) {
  const res = await fetch(`${BASE}/export`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ content, format, title }),
  });
  const blob = await res.blob();
  const ext = format === 'pptx' ? 'pptx' : 'html';
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url; a.download = `${title}.${ext}`; a.click();
  URL.revokeObjectURL(url);
}
