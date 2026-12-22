/* Explore boxes: small tap-through activities, one per <div class="lab" data-lab="..."> */
(function () {
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const base = document.body.dataset.rel || '';
  const table = (cols, rows, cls = () => '', types) => `<table><thead><tr>${cols.map((c, j) => `<th>${esc(c)}${types ? `<small>&lt;${types[j]}&gt;</small>` : ''}</th>`).join('')}</tr></thead><tbody>${rows.map((r, i) => `<tr>${r.map((v, j) => `<td class="${v === null ? 'na ' : ''}${cls(i, j, v)}">${v === null ? 'NA' : esc(v)}</td>`).join('')}</tr>`).join('')}</tbody></table>`;
  const frame = (el, title, intro) => { el.innerHTML = `<h4>${title}</h4><p>${intro}</p><div class="b"></div><p class="say" aria-live="polite"></p>`; return [el.querySelector('.b'), t => { el.querySelector('.say').innerHTML = t; }]; };
  const chips = (list, cur, mono) => `<div class="chips">${list.map((t, i) => `<button data-i="${i}" class="${mono ? 'mono' : ''}" aria-pressed="${[].concat(cur).includes(i)}">${esc(t)}</button>`).join('')}</div>`;
  const onTap = (b, fn) => b.addEventListener('click', e => { const t = e.target.closest('button'); if (t && !t.disabled) fn(t); });
  // redraw without losing keyboard focus
  const keep = (b, draw) => { const all = () => [...b.querySelectorAll('button')], k = all().indexOf(document.activeElement); draw(); if (k >= 0 && all()[k]) all()[k].focus({ preventScroll: true }); };

  const L = {
    memory(el) {
      const [b, say] = frame(el, 'What does R remember?', 'Before each tap, predict two things: will anything print, and what will be stored?');
      const S = [['sleep <- 7', { sleep: 7 }, '', 'Stored. Nothing prints.'], ['sleep + 1', { sleep: 7 }, '[1] 8', 'It prints 8, but <code>sleep</code> is still 7. There is no arrow, so nothing was stored.'], ['sleep <- sleep + 1', { sleep: 8 }, '', 'Now it is stored: <code>sleep</code> is 8.'], ['mins <- sleep * 60', { sleep: 8, mins: 480 }, '', 'A second object, made from the first.'], ['sleep <- 5', { sleep: 5, mins: 480 }, '', 'Did you expect <code>mins</code> to change? It doesn\'t. R stored the number 480, not the recipe.'], ['mins', { sleep: 5, mins: 480 }, '[1] 480', 'To update it, run the <code>mins</code> line again.']];
      let n = 0;
      const draw = () => { const env = n ? S[n - 1][1] : {};
        b.innerHTML = `<pre>${S.map((s, i) => `<span class="${i === n - 1 ? 'on' : i >= n ? 'off' : ''}">${esc(s[0])}</span>${i < n && s[2] ? '\n' + s[2] : ''}`).join('\n')}</pre><p class="cap">Environment</p>${Object.keys(env).length ? table(['Name', 'Value'], Object.entries(env)) : '<p>(empty)</p>'}<div class="chips"><button class="go">${n < S.length ? 'Run the next line' : 'Start over'}</button></div>`;
        say(n ? S[n - 1][3] : ''); };
      onTap(b, () => { n = n < S.length ? n + 1 : 0; keep(b, draw); }); draw();
    },
    anatomy(el) {
      const [b, say] = frame(el, 'Take a line apart', 'Tap every piece to see what it does. Then read the whole line in plain English.');
      const S = [[[['sleep', 'A name you choose. The result will be stored under it.'], ['<-', 'The arrow, read as "gets." It stores what\'s on the right under the name on the left.'], ['7.5', 'The value being stored: a number, so no quotes.']], 'Sleep gets 7.5.'],
        [[['round', 'A function: the action to do.'], ['(', 'Opens the function. What it needs starts here.'], ['7.456', 'The first argument: the number to work on.'], [',', 'Separates one argument from the next.'], ['digits', 'The name of an argument: a setting this function has.'], ['=', 'Gives that setting its value.'], ['1', 'The value of the setting: keep 1 digit.'], [')', 'Closes the function. Every ( needs one.']], 'Round 7.456 to 1 digit.'],
        [[['avg', 'The name to store the result under.'], ['<-', '"Gets."'], ['mean', 'A function: work out the average.'], ['(', 'Opens the function.'], ['hours', 'An object made earlier. No quotes, because it\'s a name and not text.'], [',', 'Next argument coming.'], ['na.rm', 'A setting, short for "NA remove."'], ['=', 'Gives the setting its value.'], ['TRUE', 'Yes: skip the missing values.'], [')', 'Closes the function.']], 'Avg gets the average of hours, skipping missing values.'],
        [[['students', 'The table to start from.'], ['%>%', 'The pipe: "and then." You\'ll learn it in Chapter 2.'], ['filter', 'A function: keep only some rows.'], ['(', 'Opens the function.'], ['city', 'A column in the table. No quotes.'], ['==', 'A question: is it equal to?'], ['"Salinas"', 'Text to compare with. Text always has quotes.'], [')', 'Closes the function.']], 'Take students, and then keep the rows where city is Salinas.']];
      let n = 0, seen = {}, cur = -1;
      const draw = () => { const P = S[n][0], left = P.length - Object.keys(seen).length;
        b.innerHTML = `<p class="cap">Line ${n + 1} of ${S.length}</p><div class="chips" style="gap:5px">${P.map((p, i) => `<button class="tok${seen[i] ? ' seen' : ''}" data-i="${i}" aria-pressed="${i === cur}">${esc(p[0])}</button>`).join('')}</div>${left ? '' : `<p><b>In plain English:</b> ${S[n][1]}</p><div class="chips"><button class="go" data-n="1">${n < S.length - 1 ? 'Next line' : 'Start over'}</button></div>`}`;
        say(cur >= 0 ? `<code>${esc(P[cur][0])}</code> ${esc(P[cur][1])}${left ? ` <span class="cap">(${left} left)</span>` : ''}` : ''); };
      onTap(b, t => { if (t.dataset.n) { n = (n + 1) % S.length; seen = {}; cur = -1; } else { cur = +t.dataset.i; seen[cur] = 1; } keep(b, draw); }); draw();
    },
    bugs(el) {
      const [b, say] = frame(el, 'Spot the bug', 'Each line has one mistake. Tap the piece where it goes wrong.');
      const S = [[['mean', '[', 'hours', ']'], [1, 3], 'Functions run with parentheses: <code>mean(hours)</code>.'], [['c(', '6', ',', '7', '8', ')'], [3, 4], 'There is a comma missing between 7 and 8.'], [['school', '<-', 'Lincoln'], [2], 'Text needs quotes: <code>"Lincoln"</code>. Without them, R looks for an object.'], [['sleep', '=', '7', '&', 'stress', '>', '5'], [1], 'To ask a question, use two: <code>sleep == 7</code>.'], [['Round', '(', '7.46', ',', '1', ')'], [0], 'Capitals count. The function is <code>round()</code>.'], [['x', '%>%', 'sum()', '%>%', 'sqrt()', '%>%'], [5], 'Nothing comes after the last pipe, so R would sit and wait. The last step has no <code>%&gt;%</code>.']];
      let n = 0, ok = false;
      const draw = () => { b.innerHTML = `<p class="cap">${n + 1} of ${S.length}</p><div class="chips" style="gap:4px">${S[n][0].map((t, i) => `<button class="tok" data-i="${i}">${esc(t)}</button>`).join('')}</div>${ok ? `<div class="chips"><button class="go" data-n="1">${n < S.length - 1 ? 'Next line' : 'Start over'}</button></div>` : ''}`; };
      onTap(b, t => { if (t.dataset.n) { n = (n + 1) % S.length; ok = false; say(''); return draw(); } if (ok) return; if (S[n][1].includes(+t.dataset.i)) { ok = true; draw(); say('✓ ' + S[n][2]); } else say('That part is fine. Look again.'); }); draw();
    },
    pipe(el) {
      const [b, say] = frame(el, 'Walk down a pipe', 'Tap to send the values through one step at a time.');
      const S = [['c(16, 4, 5)', '16  4  5', 'Three values go in.'], ['  sort()', '4  5  16', '…and then put them in order.'], ['  sum()', '25', '…and then add them up.'], ['  sqrt()', '5', '…and then take the square root. That\'s the answer.']];
      let n = 0, nest = false;
      const draw = () => { b.innerHTML = `<pre>${nest ? 'sqrt(sum(sort(c(16, 4, 5))))' : S.map((s, i) => `<span class="${i === n ? 'on' : i > n ? 'off' : ''}">${esc(s[0])}${i < 3 ? ' %>%' : ''}</span>`).join('\n')}</pre><p class="cap">What's in the pipe right now</p><pre><b>${S[n][1]}</b></pre><div class="chips"><button class="go">${n < 3 ? 'Next step' : 'Start over'}</button><button data-t="1" aria-pressed="${nest}">Show it nested</button></div>`; say(nest ? 'Same steps, but you have to read from the inside out.' : S[n][2]); };
      onTap(b, t => { if (t.dataset.t) nest = !nest; else n = (n + 1) % 4; keep(b, draw); }); draw();
    },
    order(el) {
      const [b, say] = frame(el, 'Put the pipe together', 'Goal: the names of 7th graders, from least sleep to most. Tap the lines in the order they should run.');
      const S = ['students %>%', '  filter(grade == 7) %>%', '  arrange(sleep) %>%', '  select(name)'], M = [2, 0, 3, 1];
      let done = [];
      const draw = () => { b.innerHTML = `<pre>${done.length ? done.map(i => esc(S[i])).join('\n') : '<span class="off">your pipe appears here</span>'}</pre><div class="chips">${M.filter(i => !done.includes(i)).map(i => `<button class="mono" data-i="${i}">${esc(S[i].trim())}</button>`).join('')}${done.length ? '<button data-r="1">Start over</button>' : ''}</div>`; };
      onTap(b, t => {
        if (t.dataset.r) { done = []; say(''); return keep(b, draw); }
        const i = +t.dataset.i;
        if (!done.length && i !== 0) return say('Start with the data. Every step needs something to work on.');
        if (i === 3 && done.length < 3) return say(done.includes(2) ? 'Too early. <code>select(name)</code> drops the grade column, and <code>filter()</code> still needs it.' : 'Too early. <code>select(name)</code> drops the other columns, and a later step still needs them. It also has no pipe after it, so it has to be last.');
        done.push(i); keep(b, draw);
        say(done.length === 4 ? '<b>✓ One piece of code, four lines.</b> ' + (done[1] === 2 ? 'Sorting before filtering works too. Filtering first just leaves less to sort.' : 'Take the students, and then keep 7th grade, and then sort by sleep, and then show the names.') : i === 0 ? 'Good. Now, which step comes next?' : 'That works. What comes next?');
      }); draw();
    },
    subset(el) {
      const [b, say] = frame(el, 'Which cells do you get?', 'Pick a line of code. Guess which cells it keeps, then see them light up.');
      const C = ['name', 'grade', 'sleep'], R = [['Ana', 7, 7], ['Luis', 8, 5.5], ['Mei', 6, 8], ['Omar', 7, 6]];
      const X = [['students[2, 3]', (i, j) => i === 1 && j === 2, 'Row 2, column 3.'], ['students[2, ]', i => i === 1, 'All of row 2. Blank after the comma means every column.'], ['students$sleep', (i, j) => j === 2, 'One whole column.'], ['filter(students, sleep < 7)', i => R[i][2] < 7, 'Rows where the answer is TRUE.'], ['select(students, name, sleep)', (i, j) => j !== 1, 'Two columns, every row.'], ['students[students$grade == 7, "name"]', (i, j) => R[i][1] === 7 && j === 0, 'Rows for grade 7, and only the name.']];
      let k = -1; const draw = () => { b.innerHTML = chips(X.map(x => x[0]), k, true) + table(C, R, (i, j) => k >= 0 && X[k][1](i, j) ? 'hl' : ''); say(k >= 0 ? X[k][2] : ''); };
      onTap(b, t => { k = +t.dataset.i; keep(b, draw); }); draw();
    },
    detective(el) {
      const [b, say] = frame(el, 'Data detective', 'Eight cells here will cause trouble. Tap the ones you suspect.');
      const C = ['ID', 'School', 'Grade', 'Sleep', 'Stress'], R = [['S001', 'Lincoln Middle', '7', '7.5', '6'], ['s002', 'Sunset Middle', '7th', '8', '4'], ['S003', 'lincoln middle', '8', '7 hrs', '5'], ['S004', 'Sunset Middle', '6', '75', '7'], ['S005', 'Lincoln  Middle', '8', '6.5', '-99'], ['TEST1', 'Sunset Middle', '6', '8', '77']];
      const W = { '1,0': 'A lowercase ID won\'t match S002.', '1,2': '"7th" turns the whole column into text.', '2,1': 'Different capitals make a different school.', '2,3': 'The word "hrs" makes this text, not a number.', '3,3': 'Nobody sleeps 75 hours a night.', '4,1': 'Look closely: there are two spaces.', '4,4': '-99 is a code for "missing," not a stress score.', '5,0': 'A test entry, not a student.', '5,4': 'Stress only goes up to 10.' };
      const need = Object.keys(W).length, f = {};
      el.querySelector('p').textContent = `${need === 9 ? 'Nine' : need} cells here will cause trouble. Tap the ones you suspect.`;
      const draw = () => { b.innerHTML = `<table><thead><tr>${C.map(c => `<th>${c}</th>`).join('')}</tr></thead><tbody>${R.map((r, i) => `<tr>${r.map((v, j) => `<td><button data-c="${i},${j}" class="${f[i + ',' + j] || ''}">${esc(v)}</button></td>`).join('')}</tr>`).join('')}</tbody></table>`; };
      onTap(b, t => { const c = t.dataset.c; f[c] = W[c] ? 'ok' : 'no'; keep(b, draw); const n = Object.values(f).filter(x => x === 'ok').length; say(W[c] ? `✓ ${W[c]} (${n} of ${need})${n === need ? ' <b>Case closed.</b> You\'ll fix every one of these in Chapter 5.' : ''}` : 'That one looks fine.'); }); draw();
    },
    clean(el) {
      const [b, say] = frame(el, 'The cleaning bench', 'Six messy rows, four real students. Tap a tool to use it. Try them in any order and see what happens. The goal is 4 clean rows.');
      const start = () => [['S001', 'Lincoln Middle', '7', '7.5'], ['s002', 'lincoln  middle', '7th', '8 hrs'], ['S002', 'Lincoln Middle', '7', '8'], ['S003', 'Sunset Middle', '8', '-99'], ['S003', 'Sunset Middle', '8', '-99'], ['S004', 'SUNSET MIDDLE', 'Grade 6', '75']];
      let R = start(), num = false, hist = [], ch = new Set(), msg = '';
      const T = [['Fix IDs', 'mutate(id = str_to_upper(id))', () => map(0, v => v.toUpperCase())], ['Fix text', 'mutate(school = str_to_title(str_squish(school)))', () => map(1, v => v.replace(/\s+/g, ' ').trim().toLowerCase().replace(/\b\w/g, m => m.toUpperCase()))],
      ['Fix numbers', 'mutate(across(c(grade, sleep), parse_number))', () => { if (num) return 'Those columns are numbers already.'; num = true; const p = v => v === null ? v : parseFloat(String(v).match(/-?[\d.]+/)[0]); map(2, p); map(3, p); return 'Look at the types above: &lt;chr&gt; became &lt;dbl&gt;.'; }],
      ['Mark missing', null, () => map(3, v => v !== null && +v === -99 ? null : v)],
      ['Remove impossible', 'mutate(sleep = if_else(sleep > 24, NA, sleep))', () => { if (!num) return 'STOP<code>sleep</code> is still text, so R can\'t compare it with 24. Fix the numbers first.'; map(3, v => v !== null && v > 24 ? null : v); }],
      ['Drop duplicates', 'distinct()', () => { const n = R.length, s = new Set(); R = R.filter(r => { const k = JSON.stringify(r); return s.has(k) ? false : s.add(k); }); return n === R.length ? 'No two rows match exactly right now, so nothing was dropped.' : `${n - R.length} dropped.`; }]];
      const map = (j, fn) => { R.forEach((r, i) => { const v = fn(r[j]); if (v !== r[j]) { r[j] = v; ch.add(i + ',' + j); } }); };
      const finished = () => num && R.length === 4 && R.every(r => /^S/.test(r[0]) && /^[A-Z][a-z]+ Middle$/.test(r[1]) && (r[3] === null || (r[3] > 0 && r[3] <= 24)));
      const draw = () => { b.innerHTML = `<div class="chips">${T.map((t, i) => `<button data-i="${i}">${t[0]}</button>`).join('')}<button data-r="1">Start over</button></div><p class="cap">${R.length} rows</p>${table(['id', 'school', 'grade', 'sleep'], R, (i, j) => ch.has(i + ',' + j) ? 'ok' : '', ['chr', 'chr', num ? 'dbl' : 'chr', num ? 'dbl' : 'chr'])}<pre>survey %>%${hist.length ? '\n  ' + hist.map(esc).join(' %>%\n  ') : '\n  <span class="off">your steps appear here</span>'}</pre>`; say(msg); };
      onTap(b, t => { ch = new Set(); if (t.dataset.r) { R = start(); num = false; hist = []; msg = ''; return keep(b, draw); }
        const x = T[+t.dataset.i]; const code = x[1] || (num ? 'mutate(sleep = na_if(sleep, -99))' : 'mutate(sleep = na_if(sleep, "-99"))'), m = x[2]() || '';
        if (m.startsWith('STOP')) { msg = m.slice(4); return keep(b, draw); }
        hist.push(code); msg = m || (ch.size ? `${ch.size} ${ch.size === 1 ? 'cell' : 'cells'} changed.` : 'Nothing left for this tool to change.');
        if (finished()) msg = '<b>✓ Clean!</b> Four students, four rows. ' + (hist.filter(h => h === 'distinct()').length > 1 ? 'You needed distinct() twice, because S002 only became a duplicate after the other fixes. That\'s why we drop duplicates last.' : 'Dropping duplicates after the other fixes caught all of them in one go.');
        keep(b, draw); }); draw();
    },
    verbs(el) {
      const [b, say] = frame(el, 'Build a pipe', 'Turn verbs on and off, and watch the code and the table change together.');
      const V = ['filter', 'mutate', 'summarise', 'arrange', 'select']; let on = [];
      const draw = () => { const has = v => on.includes(V.indexOf(v)); let C = ['name', 'grade', 'sleep', 'stress'], R = [['Ana', 7, 6, 8], ['Luis', 8, 5.5, 9], ['Mei', 6, 8, 3], ['Omar', 7, 7.5, 5], ['Kai', 8, 8.5, 3], ['Nina', 6, 6.5, 7]], code = [], note = 'Six students, straight from the table.';
        if (has('filter')) { R = R.filter(r => r[2] < 7); code.push('filter(sleep < 7)'); note = 'Fewer rows. The columns stay the same.'; }
        if (has('mutate')) { C = [...C, 'gap']; R = R.map(r => [...r, 8 - r[2]]); code.push('mutate(gap = 8 - sleep)'); note = 'One more column: hours short of 8. Negative means more than 8.'; }
        if (has('summarise')) { const g = [...new Set(R.map(r => r[1]))]; R = g.map(k => { const s = R.filter(r => r[1] === k).map(r => r[3]); return [k, s.length, s.reduce((a, x) => a + x, 0) / s.length]; }); C = ['grade', 'students', 'stress']; code.push('summarise(students = n(), stress = mean(stress), .by = grade)'); note = 'One row per grade. The students themselves are gone.' + (has('mutate') ? ' So is <code>gap</code>, because we didn\'t summarise it.' : ''); }
        if (has('arrange')) { const j = C.indexOf('stress'); R = [...R].sort((a, x) => x[j] - a[j]); code.push('arrange(desc(stress))'); note += ' Sorted, highest stress first.'; }
        if (has('select')) { const k = has('summarise') ? ['grade', 'stress'] : ['name', 'stress'], ix = k.map(c => C.indexOf(c)); R = R.map(r => ix.map(i => r[i])); C = k; code.push(`select(${k.join(', ')})`); note += ' Only two columns kept.'; }
        b.innerHTML = chips(V.map(v => v + '()'), on, true) + `<pre>students${code.map(c => ' %>%\n  ' + esc(c)).join('')}</pre>` + table(C, R); say(note); };
      onTap(b, t => { const i = +t.dataset.i; on = on.includes(i) ? on.filter(x => x !== i) : [...on, i]; keep(b, draw); }); draw();
    },
    joins(el) {
      const [b, say] = frame(el, 'Who survives the join?', 'Cedar isn\'t in the schools table, and Harbor has no students. Predict who stays, then tap.');
      const A = [['Ana', 'Lincoln'], ['Luis', 'Sunset'], ['Mei', 'Cedar']], B = [['Lincoln', 'Salinas'], ['Sunset', 'Seaside'], ['Harbor', 'Marina']];
      const J = [['left_join', [['Ana', 'Lincoln', 'Salinas'], ['Luis', 'Sunset', 'Seaside'], ['Mei', 'Cedar', null]], 'Every student stays. Mei has no match, so her city is NA.'], ['inner_join', [['Ana', 'Lincoln', 'Salinas'], ['Luis', 'Sunset', 'Seaside']], 'Only matches. Mei disappeared, and R didn\'t say a word.'], ['full_join', [['Ana', 'Lincoln', 'Salinas'], ['Luis', 'Sunset', 'Seaside'], ['Mei', 'Cedar', null], [null, 'Harbor', 'Marina']], 'Everything from both sides, with NA in the gaps.'], ['anti_join', [['Mei', 'Cedar']], 'Only students with <b>no</b> match. This is your checking tool.']];
      let k = -1; const m = s => s === 'Lincoln' ? 'k1' : s === 'Sunset' ? 'k2' : '';
      const draw = () => { b.innerHTML = `<div class="cols"><div><p class="cap">students</p>${table(['name', 'school'], A, (i, j) => j === 1 ? m(A[i][1]) : '')}</div><div><p class="cap">schools</p>${table(['school', 'city'], B, (i, j) => j === 0 ? m(B[i][0]) : '')}</div></div>` + chips(J.map(x => x[0] + '()'), k, true) + (k >= 0 ? `<pre>students %>%\n  ${J[k][0]}(schools, by = "school")</pre>` + table(k === 3 ? ['name', 'school'] : ['name', 'school', 'city'], J[k][1], (i, j) => j === 1 ? m(J[k][1][i][1]) : '') : ''); say(k >= 0 ? J[k][2] : ''); };
      onTap(b, t => { k = +t.dataset.i; keep(b, draw); }); draw();
    },
    pivot(el) {
      const [b, say] = frame(el, 'Follow one number', 'The same six scores, in two shapes. Tap a score in either table to find it in the other.');
      const W = [['Ana', 7, 6], ['Luis', 9, 5], ['Mei', 4, 3]], S = ['fall', 'spring']; let k = null;
      const cell = (i, s, v) => `<td class="${k && k[0] === i && k[1] === s ? 'hl' : ''}"><button data-i="${i}" data-s="${s}" aria-label="${W[i][0]}, ${S[s]}, ${v}">${v}</button></td>`;
      const draw = () => { b.innerHTML = `<div class="cols"><div><p class="cap">Wide: 3 rows</p><table><thead><tr><th>name</th><th>fall</th><th>spring</th></tr></thead><tbody>${W.map((r, i) => `<tr><td>${r[0]}</td>${[0, 1].map(s => cell(i, s, r[s + 1])).join('')}</tr>`).join('')}</tbody></table></div><div><p class="cap">Long: 6 rows</p><table><thead><tr><th>name</th><th>season</th><th>stress</th></tr></thead><tbody>${W.flatMap((r, i) => [0, 1].map(s => `<tr><td>${r[0]}</td><td>${S[s]}</td>${cell(i, s, r[s + 1])}</tr>`)).join('')}</tbody></table></div></div>`; say(k ? `${W[k[0]][0]}'s ${S[k[1]]} score. In the wide table, "${S[k[1]]}" is a <b>column name</b>. In the long table, it's a <b>value</b> in the season column.` : ''); };
      onTap(b, t => { k = [+t.dataset.i, +t.dataset.s]; keep(b, draw); }); draw();
    },
    apa(el) {
      const [b, say] = frame(el, 'Rescue this table', 'This is how a table often looks when it\'s pasted from software. Tap each fix and watch it turn into APA style.');
      const F = [['Add number and title', 'Number in bold, then the title in italics on its own line, with Major Words Capitalized. Both sit above the table, on the left.'], ['Remove the grid', 'No vertical lines and no shading. Three horizontal lines are enough: top, under the headings, and bottom.'], ['Use real words', 'Readers don\'t know your variable names. Write labels a stranger would understand.'], ['Fix the symbols', 'Statistical symbols are italic: <i>n</i>, <i>M</i>, <i>SD</i>.'], ['Round the numbers', 'Two decimals, the same in every row, so the column lines up.'], ['Add a note', 'It starts with <i>Note.</i> in italics and explains anything the reader needs, such as abbreviations and scale ranges.']]; let on = [], last = -1;
      const draw = () => { const h = i => on.includes(i), R = [['stress_fall', 'Fall stress', 238, '6.2100840', '1.6089100'], ['sleep_hours', 'Sleep (hours)', 228, '7.6118421', '0.9898116'], ['gpa', 'GPA', 232, '3.0556034', '0.5549849']];
        const D = R;
        b.innerHTML = `<div class="chips">${F.map((f, i) => `<button data-i="${i}" aria-pressed="${h(i)}">${f[0]}</button>`).join('')}</div><div class="apa ${h(1) ? '' : 'grid shade'}">${h(0) ? '<p><b>Table 1</b></p><p><i>Descriptive Statistics for Student Wellness Measures</i></p>' : ''}<table><thead><tr><th>${h(2) ? 'Measure' : 'variable'}</th>${h(3) ? '<th><i>n</i></th><th><i>M</i></th><th><i>SD</i></th>' : '<th>N_valid</th><th>mean</th><th>std.dev</th>'}</tr></thead><tbody>${D.map(r => `<tr><td>${h(2) ? r[1] : r[0]}</td><td>${r[2]}</td>${[3, 4].map(j => `<td>${h(4) ? (+r[j]).toFixed(2) : r[j]}</td>`).join('')}</tr>`).join('')}</tbody></table>${h(5) ? '<p><i>Note.</i> Stress was rated from 1 (<i>low</i>) to 10 (<i>high</i>). GPA = grade point average.</p>' : ''}</div>`;
        say(on.length === F.length ? '<b>✓ That\'s an APA table.</b> Now let\'s make R do it.' : last >= 0 ? F[last][1] : ''); };
      onTap(b, t => { const i = +t.dataset.i; if (on.includes(i)) { on = on.filter(x => x !== i); last = -1; } else { on = [...on, i]; last = i; } keep(b, draw); }); draw();
    },
    graph(el) {
      const [b, say] = frame(el, 'Graph builder', 'Choose what to draw and watch which line of code changes. These are real ggplot2 graphs of the survey.');
      const G = ['Histogram', 'Boxplot', 'Scatterplot', 'Bar chart'], N = ['One number: how is sleep spread out?', 'A number across groups: does stress differ by grade?', 'Two numbers: do screens and sleep move together?', 'Counts of a category: how many students per school?']; let g = 0, c = 0, f = 0, D = null;
      const draw = () => { const x = D && D[`${g}${c}${f}`]; b.innerHTML = chips(G, g) + `<div class="chips"><button data-t="c" aria-pressed="${!!c}">Color by program</button><button data-t="f" aria-pressed="${!!f}">Facet by program</button></div>` + (x ? `<img src="${base}figures/lab-${g}${c}${f}.png" alt="${G[g]} of the survey${c ? ', colored by program' : ''}${f ? ', one panel per program group' : ''}"><pre>${esc(x)}</pre>` : ''); say(N[g]); };
      onTap(b, t => { if (t.dataset.t === 'c') c = 1 - c; else if (t.dataset.t === 'f') f = 1 - f; else g = +t.dataset.i; keep(b, draw); });
      fetch(base + 'assets/graphs.json').then(r => r.json()).then(d => { D = d; draw(); }).catch(() => say('The graphs could not load.')); draw();
    }
  };
  document.querySelectorAll('.lab').forEach(el => L[el.dataset.lab] && L[el.dataset.lab](el));
})();

/* Tap a function or symbol in any example to see what it means */
(async function () {
  const page = document.querySelector('.page'); if (!page || !document.querySelector('pre.r')) return;
  let D; try { D = await (await fetch((document.body.dataset.rel || '') + 'assets/dictionary.json')).json(); } catch (e) { return; }
  document.querySelectorAll('pre.r span.fu, pre.r span.sc, pre.r span.ot').forEach(s => { if (Object.hasOwn(D, s.textContent)) s.classList.add('def'); });
  const card = document.createElement('div'); card.id = 'defcard'; card.hidden = true; card.setAttribute('role', 'status'); document.body.appendChild(card);
  const hide = () => { card.hidden = true; };
  document.addEventListener('click', e => {
    const s = e.target.closest('.def'); if (!s) { if (!e.target.closest('#defcard') || e.target.closest('button')) hide(); return; }
    const k = s.textContent, [d, x] = D[k]; card.replaceChildren();
    const mk = (t, c, v) => { const n = document.createElement(t); if (c) n.className = c; n.textContent = v; card.appendChild(n); return n; };
    const fn = /^[\w.]+$/.test(k); mk('b', 'mono', fn ? k + '()' : k); const b = mk('button', '', '✕'); b.setAttribute('aria-label', 'Close'); mk('p', '', d); mk('code', '', x); card.hidden = false;
  });
  document.addEventListener('keydown', e => { if (e.key === 'Escape') hide(); });
})();
/* Dictionary page filter */
(function () { const q = document.getElementById('dq'); if (!q) return; q.addEventListener('input', () => { const v = q.value.trim().toLowerCase(); document.querySelectorAll('dl.dict > div').forEach(d => { d.hidden = !d.textContent.toLowerCase().includes(v); }); }); })();

/* Open or close every "What each piece means" on the page, and remember the choice */
(function () {
  const b = document.getElementById('allp'), all = [...document.querySelectorAll('details.pieces')]; if (!b) return; if (!all.length) { b.remove(); return; }
  let on = false; try { on = localStorage.getItem('rt-pieces') === '1'; } catch (e) { }
  const paint = () => { b.textContent = all.every(d => d.open) ? 'Close every code breakdown' : 'Open every code breakdown'; };
  if (on) all.forEach(d => { d.open = true; }); paint();
  b.addEventListener('click', () => { const o = !all.every(d => d.open); all.forEach(d => { d.open = o; }); try { localStorage.setItem('rt-pieces', o ? '1' : '0'); } catch (e) { } paint(); });
  all.forEach(d => d.addEventListener('toggle', paint));
})();
