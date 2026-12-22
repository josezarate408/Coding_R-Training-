/* R Training: book behaviour (navigation, search, quizzes, live R challenges) */
(function () {
  const $ = id => document.getElementById(id);
  const rel = document.body.dataset.rel || '';
  const chNum = document.body.dataset.ch;
  const store = { get(k, d) { try { const v = localStorage.getItem(k); return v === null ? d : JSON.parse(v); } catch (e) { return d; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { } } };
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  // header buttons (Jupyter Book style)
  const scrim = $('scrim'), nb = $('navbtn'), tb = $('tocbtn'), small = () => window.matchMedia('(max-width: 959px)').matches;
  const closeAll = () => { document.body.classList.remove('nav-open', 'toc-open'); scrim.hidden = true; nb.setAttribute('aria-expanded', !small() && !document.body.classList.contains('sb-hidden')); if (tb) tb.setAttribute('aria-expanded', false); };
  nb.addEventListener('click', () => { if (small()) { const o = !document.body.classList.contains('nav-open'); closeAll(); document.body.classList.toggle('nav-open', o); scrim.hidden = !o; nb.setAttribute('aria-expanded', o); } else { document.body.classList.toggle('sb-hidden'); nb.setAttribute('aria-expanded', !document.body.classList.contains('sb-hidden')); } });
  if (tb) tb.addEventListener('click', () => { const o = !document.body.classList.contains('toc-open'); closeAll(); document.body.classList.toggle('toc-open', o); scrim.hidden = !o; tb.setAttribute('aria-expanded', o); });
  scrim.addEventListener('click', closeAll);
  document.querySelectorAll('#sidebar a, #pagetoc a').forEach(a => a.addEventListener('click', () => { if (small() || document.body.classList.contains('toc-open')) closeAll(); }));
  const on = document.querySelector('#sidebar li.on'); if (on) on.scrollIntoView({ block: 'center' });
  const dl = $('dlbtn');
  if (dl) { const m = dl.nextElementSibling; dl.addEventListener('click', e => { e.stopPropagation(); m.hidden = !m.hidden; dl.setAttribute('aria-expanded', !m.hidden); }); document.addEventListener('click', () => { m.hidden = true; dl.setAttribute('aria-expanded', false); }); }
  const pb = $('printbtn'); if (pb) pb.addEventListener('click', () => { document.querySelectorAll('details').forEach(d => d.open = true); window.print(); });
  $('fullbtn').addEventListener('click', () => { const d = document; if (d.fullscreenElement || d.webkitFullscreenElement) (d.exitFullscreen || d.webkitExitFullscreen).call(d); else { const el = d.documentElement; (el.requestFullscreen || el.webkitRequestFullscreen || (() => { })).call(el); } });

  // theme
  $('themebtn').addEventListener('click', () => { const d = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark'; document.documentElement.dataset.theme = d; try { localStorage.setItem('rt-theme', d); } catch (e) { } });

  // copy buttons on code cells
  document.querySelectorAll('div.sourceCode').forEach(d => { const b = document.createElement('button'); b.className = 'copy'; b.setAttribute('aria-label', 'Copy code'); b.title = 'Copy'; b.onclick = async () => { try { await navigator.clipboard.writeText(d.querySelector('pre').innerText); b.classList.add('done'); } catch (e) { } setTimeout(() => b.classList.remove('done'), 1500); }; d.appendChild(b); });

  // page contents scrollspy
  const links = [...document.querySelectorAll('#pagetoc a')];
  if (links.length && 'IntersectionObserver' in window) {
    const map = new Map(links.map(a => [a.getAttribute('href').slice(1), a]));
    const io = new IntersectionObserver(es => es.forEach(e => { if (e.isIntersecting) { links.forEach(a => a.classList.remove('on')); const a = map.get(e.target.id); if (a) a.classList.add('on'); } }), { rootMargin: '-60px 0px -70% 0px' });
    document.querySelectorAll('.page h2[id], .page h3[id]').forEach(h => io.observe(h));
  }
  
  // search
  let idx = null;
  const sp = $('searchpanel'), sq = $('sq'), sr = $('sres');
  const openS = async () => { sp.hidden = false; sq.focus(); if (!idx) { try { idx = await (await fetch(rel + 'search.json')).json(); } catch (e) { idx = []; sr.innerHTML = '<p>Search is unavailable here.</p>'; } } };
  $('searchbtn').addEventListener('click', openS); $('sbsearch').addEventListener('click', () => { closeAll(); openS(); });
  $('spclose').addEventListener('click', () => { sp.hidden = true; }); sp.addEventListener('click', e => { if (e.target === sp) sp.hidden = true; });
  document.addEventListener('keydown', e => { if ((e.ctrlKey || e.metaKey) && e.key === 'k') { e.preventDefault(); openS(); } if (e.key === 'Escape') { sp.hidden = true; closeAll(); } });
  sq.addEventListener('input', () => {
    const q = sq.value.trim().toLowerCase(); if (!q || !idx) { sr.innerHTML = ''; return; }
    const words = q.split(/\s+/);
    const hits = idx.map(e => { const t = e.t.toLowerCase(), x = e.x.toLowerCase(); let s = 0; for (const w of words) { if (t.includes(w)) s += 5; else if (x.includes(w)) s += 1; else return null; } return [s, e]; }).filter(Boolean).sort((a, b) => b[0] - a[0]).slice(0, 25);
    sr.innerHTML = hits.length ? hits.map(([, e]) => { const x = e.x.toLowerCase(), i = Math.max(0, x.indexOf(words[0]) - 60); let sn = esc(e.x.slice(i, i + 170)); words.forEach(w => { sn = sn.replace(new RegExp('(' + w.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ')', 'ig'), '<mark>$1</mark>'); }); return `<a href="${rel}${e.u}"><b>${esc(e.t)}</b><small>${esc(e.c)}</small>${i ? '…' : ''}${sn}…</a>`; }).join('') : '<p>No matches. Try a shorter word.</p>';
  });

  // progress
  if (chNum) { const p = store.get('rt-prog', {}); p[chNum] = Object.assign({ seen: 1 }, p[chNum] || {}); store.set('rt-prog', p); }
  document.querySelectorAll('.prog[data-ch]').forEach(s => { const p = store.get('rt-prog', {})[s.dataset.ch]; if (p) s.textContent = p.quiz ? `quiz ${p.quiz}` : 'started'; });

  // quiz
  const qd = $('quiz-data');
  if (qd) {
    const Q = JSON.parse(qd.textContent), box = $('quizbox'), key = 'rt-quiz-' + chNum, ans = store.get(key, {});
    box.innerHTML = Q.map((q, i) => `<div class="q" id="q${i}"><p>${i + 1}. ${q.q}</p>${q.o.map((o, j) => `<button class="opt" data-q="${i}" data-o="${j}">${o}</button>`).join('')}<div class="why" aria-live="polite"></div></div>`).join('') + '<p class="score" id="qscore" aria-live="polite"></p>';
    const show = (i, j) => { const q = Q[i], el = $('q' + i); el.querySelectorAll('.opt').forEach((b, k) => { b.classList.toggle('right', k === q.a); b.classList.toggle('wrong', k === j && j !== q.a); }); el.querySelector('.why').innerHTML = (j === q.a ? '<b style="color:var(--ok)">Correct.</b> ' : '<b style="color:var(--bad)">Not quite.</b> ') + (q.w || ''); };
    const score = () => { const n = Object.keys(ans).length, r = Object.entries(ans).filter(([i, j]) => Q[i].a === j).length; $('qscore').textContent = n ? `Score: ${r} of ${n} answered correctly` + (n === Q.length ? (r === Q.length ? '. Perfect!' : '. Review the explanations for the ones you missed, then try the Memory check again.') : '') : ''; if (n === Q.length) { const p = store.get('rt-prog', {}); p[chNum] = Object.assign(p[chNum] || {}, { quiz: `${r}/${Q.length}` }); store.set('rt-prog', p); } };
    Object.entries(ans).forEach(([i, j]) => show(+i, j)); score();
    box.addEventListener('click', e => { const b = e.target.closest('.opt'); if (!b) return; const i = +b.dataset.q, j = +b.dataset.o; ans[i] = j; store.set(key, ans); show(i, j); score(); });
  }

  // live R challenges (webR)
  const cd = $('ch-data');
  if (cd) {
    const C = JSON.parse(cd.textContent), wrap = $('challenges'), key = 'rt-cx-' + chNum, solved = store.get(key, {});
    wrap.innerHTML = C.map((c, k) => `<div class="cx${solved[k] ? ' solved' : ''}" id="cx${k}"><h4>${solved[k] ? '✓ ' : ''}Challenge ${k + 1}: ${c.title}</h4>${c.ask ? `<p>${c.ask}</p>` : ''}${c.task || ''}<label class="vh" for="cxt${k}">Your R code</label><textarea id="cxt${k}" spellcheck="false" autocapitalize="off" autocorrect="off"></textarea><div class="btns"><button class="run" data-a="run" data-k="${k}">Run and check</button><button data-a="hint" data-k="${k}">Hint</button><button data-a="sol" data-k="${k}">Show a solution</button><button data-a="reset" data-k="${k}">Reset</button></div><pre class="out" id="cxo${k}" aria-live="polite">Output appears here.</pre><p class="fb" id="cxf${k}" aria-live="polite"></p><div id="cxh${k}"></div></div>`).join('');
    C.forEach((c, k) => { $('cxt' + k).value = store.get(key + '-' + k, null) || c.starter.trim(); $('cxt' + k).rows = c.starter.trim().split('\n').length + 3; $('cxt' + k).addEventListener('input', e => store.set(key + '-' + k, e.target.value)); });
    let R = null; const pk = {};
    const getR = () => { if (!R) R = (async () => { const m = await import('https://webr.r-wasm.org/latest/webr.mjs'); const r = new m.WebR(); await r.init(); return r; })(); return Promise.race([R, new Promise((_, j) => setTimeout(() => j(new Error('timeout')), 90000))]); };
    wrap.addEventListener('click', async e => {
      const b = e.target.closest('button[data-a]'); if (!b) return;
      const k = +b.dataset.k, c = C[k], ta = $('cxt' + k), out = $('cxo' + k), f = $('cxf' + k), h = $('cxh' + k);
      if (b.dataset.a === 'reset') { ta.value = c.starter.trim(); store.set(key + '-' + k, null); f.textContent = ''; return; }
      if (b.dataset.a === 'hint') { h.innerHTML = `<div class="hint"><b>Hint:</b> ${c.hint}</div>`; return; }
      if (b.dataset.a === 'sol') { h.innerHTML = `<div class="hint"><b>One solution:</b><pre class="out">${esc(c.solution.trim())}</pre><button class="use">Put it in the editor</button></div>`; h.querySelector('.use').onclick = () => { ta.value = c.solution.trim(); }; return; }
      if (/___/.test(ta.value)) { f.style.color = 'var(--bad)'; f.textContent = 'Fill in every ___ first.'; return; }
      f.style.color = 'var(--ink)'; f.textContent = 'Running…'; out.textContent = 'Starting R in your browser (the first run takes 10–30 seconds)…';
      try {
        const r = await getR();
        const need = (c.pkgs || []).filter(p => !pk[p]); if (need.length) { out.textContent = 'Installing ' + need.join(', ') + '…'; await r.installPackages(need, { quiet: true }); need.forEach(p => pk[p] = 1); }
        for (const fl of [].concat(c.data === false ? [] : (c.data || []))) if (!pk['d:' + fl]) { const t = await (await fetch(rel + 'data/' + fl)).text(); if (!pk.dir) { await r.FS.mkdir('/home/web_user/data').catch(() => { }); pk.dir = 1; } await r.FS.writeFile('/home/web_user/data/' + fl, new TextEncoder().encode(t)); pk['d:' + fl] = 1; }
        const sh = await new r.Shelter(), env = await sh.evalR('new.env(parent = globalenv())');
        let res;
        try { res = await sh.captureR(ta.value, { env, withAutoprint: true, captureStreams: true, captureConditions: false, captureGraphics: { width: 640, height: 440 } }); }
        catch (err) { sh.purge(); out.textContent = 'R stopped with an error:\n' + String(err.message || err).replace(/^Error:\s*/, ''); f.style.color = 'var(--bad)'; f.textContent = 'Read the error, fix that line, and run again.'; return; }
        out.textContent = res.output.map(o => o.data).join('\n') || ((res.images || []).length ? '' : '(no output)');
        (res.images || []).forEach(img => { const cv = document.createElement('canvas'); cv.width = img.width; cv.height = img.height; cv.style.cssText = 'max-width:100%;display:block;margin-top:10px;border-radius:8px;background:#fff'; cv.getContext('2d').drawImage(img, 0, 0); out.appendChild(cv); });
        if (res.output.some(o => o.type === 'stderr' && /Error/.test(o.data))) { sh.purge(); f.style.color = 'var(--bad)'; f.textContent = 'R stopped with an error (see the output). Fix that line and run again.'; return; }
        const chk = await sh.captureR(`.ck <- tryCatch({${c.check}}, error = function(e) paste("Something in your code didn't run:", conditionMessage(e))); if (isTRUE(.ck)) cat("__PASS__") else cat(paste(.ck, collapse = " "))`, { env, captureStreams: true, captureConditions: false });
        const msg = chk.output.map(o => o.data).join('').trim(); sh.purge();
        if (msg === '__PASS__') { f.style.color = 'var(--ok)'; f.innerHTML = '✓ ' + (c.win || 'Correct!'); solved[k] = 1; store.set(key, solved); $('cx' + k).classList.add('solved'); }
        else { f.style.color = 'var(--bad)'; f.textContent = msg && msg !== 'FALSE' ? msg : 'Not quite yet. Check your code, or take a hint.'; }
      } catch (err) { out.textContent = 'Live R could not start here. It works on the published website; you can also copy the code into RStudio.'; f.textContent = ''; }
    });
  }
})();
