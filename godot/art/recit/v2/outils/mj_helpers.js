// Aides à coller dans l'onglet midjourney.com/imagine (javascript_tool), à recharger après chaque rechargement de page.
// Prérequis : outils/recv.py tourne (port 8765) et écrit dans le dossier de sortie donné en argument.
window.mjTa = () => [...document.querySelectorAll('textarea')].find(t => (t.placeholder || '').toLowerCase().includes('imagine'));
window.mjSet = (text) => { const ta = mjTa(); const setter = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value').set; setter.call(ta, text); ta.dispatchEvent(new Event('input', { bubbles: true })); ta.focus(); return ta.value.length; };
// Puis touche « Return » (outil computer). Les prompts à URL sont raccourcis (s.mj.run) : associer les jobs par ordre de soumission.
if (!window.mjHooked) { window.mjMap = window.mjMap || []; const of = window.fetch; window.fetch = async (...a) => { const r = await of(...a); try { if (String(a[0]).includes('/api/submit-jobs')) { r.clone().json().then(j => { for (const s of (j.success || [])) mjMap.push([s.job_id, s.prompt.slice(0, 60)]); }); } } catch (e) {} return r; }; window.mjHooked = true; }
// Rapatrie les 4 vignettes (640 px) d'un job vers recv.py : <tag>_0..3.webp
window.mjPost = async (id, tag) => { for (let i = 0; i < 4; i++) { const b = await (await fetch(`https://cdn.midjourney.com/${id}/0_${i}_640_N.webp?method=shortest`)).blob(); await fetch(`http://127.0.0.1:8765/${tag}_${i}.webp`, { method: 'POST', body: b }); } };
'mj ok';
