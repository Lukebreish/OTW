import { useEffect, useMemo, useState } from 'react';
import { supabase } from '../lib/supabaseClient.js';
import { HalfWorld } from '../components/ui.jsx';
import Honeypot from '../components/Honeypot.jsx';

// Private link (#edit-dj/<token>, not in nav). One link per DJ. They update their own
// Instagram, mix links and bio on the Artists page. See supabase/migrations/019_dj_edit_links.sql.

const tokenFromHash = () => (window.location.hash.split('/')[1] || '').trim();

export default function EditDj() {
  const token = useMemo(tokenFromHash, []);
  const [state, setState] = useState('checking'); // checking | ok | bad | offline
  const [name, setName] = useState('');
  const [form, setForm] = useState({ instagram: '', soundcloud: '', mixcloud: '', spotify: '', bio: '' });
  const [status, setStatus] = useState('idle');
  const [error, setError] = useState('');
  const [trap, setTrap] = useState('');

  useEffect(() => {
    if (!/^[0-9a-f-]{36}$/i.test(token)) { setState('bad'); return; }
    supabase.rpc('get_dj_for_edit', { p_token: token })
      .then(({ data, error: err }) => {
        if (err) { setState('offline'); return; }
        if (!data) { setState('bad'); return; }
        setName(data.name);
        setForm({
          instagram: data.instagram || '', soundcloud: data.soundcloud || '', mixcloud: data.mixcloud || '',
          spotify: data.spotify || '', bio: data.bio || '',
        });
        setState('ok');
      })
      .catch(() => setState('offline'));
  }, [token]);

  const set = (key) => (e) => setForm({ ...form, [key]: e.target.value });

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    if (trap) { setStatus('sent'); return; }
    setStatus('sending');
    const { error: err } = await supabase.rpc('update_dj_via_edit', { p_token: token, p_data: form });
    if (err) { setStatus('idle'); setError(err.message || "That didn't save. Try again in a moment."); return; }
    setStatus('sent');
  };

  if (state === 'checking') return <div className="wrap status-page label">Loading</div>;

  if (state === 'offline' || state === 'bad') {
    return (
      <section className="section">
        <div className="wrap wrap-narrow">
          <div className="eyebrow label"><HalfWorld size={16} />OTW Artists</div>
          <h1>{state === 'offline' ? "Couldn't connect." : "This link isn't active."}</h1>
          <p className="lead" style={{ marginTop: 'var(--space-5)' }}>
            {state === 'offline' ? 'Check your connection and reload.' : 'Ask whoever sent it for a new one.'}
          </p>
        </div>
      </section>
    );
  }

  if (status === 'sent') {
    return (
      <section className="section">
        <div className="wrap wrap-narrow">
          <div className="eyebrow label"><HalfWorld size={16} />Saved</div>
          <h1>You're updated.</h1>
          <p className="lead" style={{ marginTop: 'var(--space-5)' }}>Your profile on the Artists page now shows your changes.</p>
          <div className="actions"><a className="btn btn-primary" href="#artists">See the roster →</a></div>
        </div>
      </section>
    );
  }

  return (
    <section className="section">
      <div className="wrap wrap-narrow">
        <div className="eyebrow label"><HalfWorld size={16} />OTW Artists · Private link</div>
        <h1>Update your profile, {name}</h1>
        <p className="lead" style={{ marginTop: 'var(--space-5)' }}>
          Add your Instagram and your mixes. They show on your profile on the Artists page. Leave a field empty to hide it.
        </p>

        <form style={{ marginTop: 'var(--space-8)' }} onSubmit={handleSubmit}>
          <div className="field">
            <label className="label label-xs" htmlFor="e-ig">Instagram</label>
            <input id="e-ig" placeholder="@yourname or https://instagram.com/…" value={form.instagram} onChange={set('instagram')} />
          </div>
          <div className="field">
            <label className="label label-xs" htmlFor="e-sc">SoundCloud</label>
            <input id="e-sc" placeholder="https://soundcloud.com/…" value={form.soundcloud} onChange={set('soundcloud')} />
          </div>
          <div className="field">
            <label className="label label-xs" htmlFor="e-mc">Mixcloud</label>
            <input id="e-mc" placeholder="https://www.mixcloud.com/…" value={form.mixcloud} onChange={set('mixcloud')} />
          </div>
          <div className="field">
            <label className="label label-xs" htmlFor="e-sp">Spotify</label>
            <input id="e-sp" placeholder="https://open.spotify.com/…" value={form.spotify} onChange={set('spotify')} />
          </div>
          <div className="field">
            <label className="label label-xs" htmlFor="e-bio">Short bio (optional)</label>
            <textarea id="e-bio" rows={4} maxLength={600} value={form.bio} onChange={set('bio')} />
          </div>

          <Honeypot value={trap} onChange={setTrap} />
          <button className="btn btn-primary" type="submit" disabled={status === 'sending'}>
            {status === 'sending' ? 'Saving' : 'Save'}
          </button>
          {error && <p className="form-status error">{error}</p>}
        </form>
      </div>
    </section>
  );
}
