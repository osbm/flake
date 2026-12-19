#!/usr/bin/env python3
"""List device-tree nodes of a DTB whose driver is not built into a kernel .config.
usage: dt2cfg.py <kernel-src> <dtb> <.config> <dtc>"""
import re, subprocess, sys, os, collections
src, dtb, cfgfile, dtc = sys.argv[1:5]
dts = subprocess.run([dtc, "-I", "dtb", "-O", "dts", "-q", dtb], capture_output=True, text=True).stdout
# --- parse nodes: path, compatible list, status
nodes, stack = [], []
for line in dts.splitlines():
    s = line.strip()
    m = re.match(r'^([\w,.+\-@/]+)\s*\{$', s)
    if m:
        stack.append({"name": m.group(1), "compat": [], "status": "okay"}); continue
    if s == "};":
        if stack:
            n = stack.pop(); n["path"] = "/".join(x["name"] for x in stack[1:] + [n]) if stack else "/"
            n["disabled"] = n["status"] == "disabled" or any(x["status"] == "disabled" for x in stack)
            nodes.append(n)
        continue
    if not stack: continue
    m = re.match(r'^compatible = (.*);$', s)
    if m: stack[-1]["compat"] = re.findall(r'"([^"]+)"', m.group(1))
    m = re.match(r'^status = "([^"]+)";$', s)
    if m: stack[-1]["status"] = m.group(1)
live = [n for n in nodes if n["compat"] and not n["disabled"]]
compats = sorted({c for n in live for c in n["compat"]})
# --- one grep pass for all compatibles
pat = os.path.join(os.path.dirname(cfgfile), "compat.pat")
open(pat, "w").write("".join('"%s"\n' % c for c in compats))
out = subprocess.run(["grep", "-rnoF", "--include=*.c", "-f", pat, "drivers", "sound", "arch/arm64", "net"],
                     cwd=src, capture_output=True, text=True).stdout
files = collections.defaultdict(set)
for l in out.splitlines():
    f, _, c = l.split(":", 2); files[c.strip('"')].add(f)
# --- file -> CONFIG via the directory Makefile
mk_cache = {}
def makefile(d):
    if d not in mk_cache:
        p = os.path.join(src, d, "Makefile")
        t = open(p).read().replace("\\\n", " ") if os.path.exists(p) else ""
        mk_cache[d] = t
    return mk_cache[d]
def configs_for(f, depth=0):
    d, base = os.path.split(f); obj = re.sub(r'\.c$', '.o', base); res = set(); mk = makefile(d)
    for line in mk.splitlines():
        if not re.search(r'(^|[\s/])' + re.escape(obj) + r'(\s|$)', line): continue
        m = re.match(r'^\s*obj-\$\((CONFIG_\w+)\)\s*[+:]?=', line)
        if m: res.add(m.group(1)); continue
        if re.match(r'^\s*obj-y\s*[+:]?=', line): res.add("ALWAYS"); continue
        m = re.match(r'^\s*([\w\-]+)-(?:objs|y)\s*[+:]?=', line) or re.match(r'^\s*([\w\-]+)-\$\((CONFIG_\w+)\)\s*[+:]?=', line)
        if m and depth < 3: res |= configs_for(os.path.join(d, m.group(1) + ".c"), depth + 1)
    return res
cfg = set(re.findall(r'^(CONFIG_\w+)=[ym]', open(cfgfile).read(), re.M))
missing, nodrv = collections.OrderedDict(), []
for n in live:
    cands = None
    for c in n["compat"]:
        if files.get(c):
            cands = set().union(*(configs_for(f) for f in files[c])); used = c; break
    if cands is None: nodrv.append((n["path"], n["compat"][0])); continue
    if not cands or "ALWAYS" in cands or cands & cfg: continue
    missing.setdefault((used, tuple(sorted(cands))), []).append(n["path"])
print("nodes with compatible: %d, no driver in tree: %d, driver not enabled: %d" % (len(live), len(nodrv), len(missing)))
for (c, cands), paths in missing.items():
    print("MISSING %-38s %-60s %s" % (c, " | ".join(cands), paths[0] + (" (+%d)" % (len(paths) - 1) if len(paths) > 1 else "")))
if "-v" in sys.argv:
    for p, c in nodrv: print("NODRV   %-38s %s" % (c, p))
