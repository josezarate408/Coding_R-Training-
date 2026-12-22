"""Turn each chapter's code into a script for RStudio: scripts/02-syntax.R and so on."""
import textwrap, glob, html, os, re, yaml
B = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(os.path.dirname(B), 'scripts')
T = {c['n']: c['title'] for p in yaml.safe_load(open(f'{B}/toc.yml'))['parts'] for c in p['chapters']}
def bar(t): return f'# {t} ' + '-' * max(4, 70 - len(t))
for f in sorted(glob.glob(f'{B}/src/*.Rmd')):
    name = os.path.basename(f)[:-4]; n = int(name[:2])
    o = [f'# Chapter {n}: {T[n]}', '# Open R-Training.Rproj first, so the paths to the data folder work.',
         '# Run one line at a time with Ctrl + Enter (Mac: Cmd + Return).', '']
    if n > 1: o += ['library(tidyverse)', '']
    box = None; opts = None; buf = []; fence = False
    for l in open(f).read().split('\n'):
        m = re.match(r'```\{r(.*)\}', l)
        if m: opts, buf, fence = m.group(1), [], True; continue
        if fence and l.startswith('```'):
            fence = False
            if 'include=FALSE' in opts: continue
            if 'error=TRUE' in opts: o += ['# This one stops with an error on purpose. Remove the # to try it.'] + ['# ' + x for x in buf]
            elif 'eval=FALSE' in opts: o += ['# ' + x if x else '#' for x in buf]
            else: o += buf
            o.append(''); box = None; continue
        if fence: buf.append(l); continue
        if l.startswith('::: {.box .code}'): box = 1; o.append('# What it does:'); continue
        if box and l.startswith(':::'): box = None; o.append(''); continue
        if box:
            t = re.sub(r'\*\*|`', '', l).strip()
            if t: o += textwrap.wrap(t, 78, initial_indent='#   ', subsequent_indent='#     ' if t[0] in '-123456789' else '#   ')
            continue
        h = re.match(r'(#{2,3}) (.*)', l)
        if h: o += ['', bar(h.group(2).replace('`', '')), '']
    ex = yaml.safe_load(open(f[:-4] + '.extra.yml')).get('challenges') or []
    if ex and n < 10:
        o += ['', bar('Your turn'), '', '# Remove the # signs, fill in each ___, and run it. Solutions are on the website.', '']
        for k, c in enumerate(ex, 1):
            o += [f'# {k}. {c["title"]}: ' + html.unescape(re.sub(r'<[^>]+>', '', c['task']))] + ['# ' + x if x else '#' for x in c['starter'].rstrip().split('\n')] + ['']
    s = re.sub(r'\n{3,}', '\n\n', '\n'.join(o)).rstrip() + '\n'
    open(f'{OUT}/{name}.R', 'w').write(s)
