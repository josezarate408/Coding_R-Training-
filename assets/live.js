/* R in the browser (webR): shared by the runnable examples and the coding challenges */
(function () {
  const rel = document.body.dataset.rel || '';
  const TV = ['ggplot2', 'dplyr', 'tidyr', 'readr', 'stringr', 'forcats', 'tibble', 'lubridate', 'purrr'];
  const FILES = ['messy_survey.csv', 'messy_survey.xlsx', 'schools.csv', 'counselor_visits.csv', 'clean_survey.csv'];
  const have = {}; let boot = null, files = null, queue = Promise.resolve();
  const start = () => boot || (boot = (async () => {
    const m = await import('https://webr.r-wasm.org/latest/webr.mjs'), r = new m.WebR(); await r.init();
    await r.evalRVoid('options(readr.show_col_types = FALSE, width = 58, pillar.width = 58, cli.num_colors = 1); .live <- new.env(parent = globalenv())');
    return r;
  })().catch(e => { boot = null; throw e; }));
  const getR = () => { let t; return Promise.race([start(), new Promise((_, j) => { t = setTimeout(() => j(new Error('timeout')), 120000); })]).finally(() => clearTimeout(t)); };
  // library(tidyverse) loads its core packages one by one here, because the full bundle is a very large download
  const strip = s => s.replace(/#.*$/gm, '');
  const wants = code => { const s = strip(code), p = new Set(); for (const m of s.matchAll(/library\((\w+)\)|\b(\w+)::/g)) (m[1] || m[2]) === 'tidyverse' ? TV.forEach(x => p.add(x)) : p.add(m[1] || m[2]); return [...p]; };
  const swap = code => code.replace(/^(\s*)library\(tidyverse\)/gm, `$1for (.p in c(${TV.map(x => `"${x}"`).join(', ')})) suppressPackageStartupMessages(library(.p, character.only = TRUE))`);
  const prepare = async (code, say) => {
    say('Starting R in your browser. The first run can take up to a minute…');
    const r = await getR(), need = wants(code).filter(p => !have[p] && !['scales', 'stats', 'utils', 'base'].includes(p));
    if (need.length) { say(`Getting packages: ${need.join(', ')}… (only needed once per page)`); await r.installPackages(need, { quiet: true }); if (!await r.evalRBoolean(`all(vapply(c(${need.map(p => `"${p}"`).join(', ')}), requireNamespace, NA, quietly = TRUE))`)) throw new Error('packages did not download'); need.forEach(p => have[p] = 1); }
    if (/["']data/.test(code) && !files) files = (async () => {
      await r.FS.mkdir('/home/web_user/data').catch(() => { });
      for (const f of FILES) await r.FS.writeFile('/home/web_user/data/' + f, new Uint8Array(await (await fetch(rel + 'data/' + f)).arrayBuffer()));
    })().catch(e => { files = null; throw e; });
    if (files) await files;
    say('Running…'); return r;
  };
  // run code in an R environment; returns {text, images, error}
  const run = async (sh, code, env) => {
    try {
      const res = await sh.captureR(swap(code), { env, withAutoprint: true, captureStreams: true, captureConditions: false, captureGraphics: { width: 640, height: 440 } });
      const text = res.output.map(o => o.data).join('\n');
      return { text, images: res.images || [], error: res.output.some(o => o.type === 'stderr' && /^Error/.test(o.data)) };
    } catch (e) { return { text: 'Error: ' + String(e.message || e).replace(/^Error:\s*/, ''), images: [], error: true }; }
  };
  const show = (out, res) => {
    out.textContent = res.text || (res.images.length ? '' : 'Done. Nothing printed, because this code only stores something.');
    res.images.forEach(img => { const c = document.createElement('canvas'); c.width = img.width; c.height = img.height; c.getContext('2d').drawImage(img, 0, 0); out.appendChild(c); });
  };
  const OFF = 'R could not start in this browser right now. Check your connection and try again, or copy the code into RStudio.';
  const lock = fn => (queue = queue.then(fn, fn));
  window.LiveR = { prepare, run, show, lock, OFF };

  // runnable examples
  const cells = [...document.querySelectorAll('.cell')], done = new Set();
  const code = c => [...c.querySelectorAll('pre.r')].map(p => p.textContent.replace(/\n$/, '')).join('\n');
  const orig = cells.map(code);
  cells.forEach((cell, i) => {
    const b = document.createElement('button'); b.className = 'try'; b.textContent = '▶ Try it: run or change this code'; cell.appendChild(b);
    b.addEventListener('click', () => {
      const p = document.createElement('div'); p.className = 'cx live';
      p.innerHTML = `<label class="vh" for="lv${i}">R code you can change</label><textarea id="lv${i}" spellcheck="false" autocapitalize="off" autocorrect="off"></textarea><div class="btns"><button class="run">▶ Run</button><button class="rs">Reset</button><button class="cl">Close</button></div><pre class="out" aria-live="polite">Change anything you like, then tap Run.</pre>`;
      const ta = p.querySelector('textarea'), out = p.querySelector('.out'), go = p.querySelector('.run');
      ta.value = orig[i]; ta.rows = Math.min(22, orig[i].split('\n').length + 1); b.replaceWith(p);
      p.querySelector('.rs').onclick = () => { ta.value = orig[i]; };
      p.querySelector('.cl').onclick = () => p.replaceWith(b);
      go.onclick = () => { go.disabled = true; lock(async () => {
        try {
          const before = cells.map((_, k) => k).filter(k => k < i && !done.has(k));
          const r = await prepare(before.map(k => orig[k]).concat(ta.value).join('\n'), s => { out.textContent = s; });
          const sh = await new r.Shelter();
          try {
            const env = await sh.evalR('.live');
            if (before.length) out.textContent = 'Running the earlier examples on this page first…';
            for (const k of before) { (await run(sh, orig[k], env)); done.add(k); }
            show(out, await run(sh, ta.value, env)); done.add(i);
          } finally { await sh.purge(); }
        } catch (e) { console.warn(e); out.textContent = OFF; }
        go.disabled = false;
      }); };
    });
  });
})();
