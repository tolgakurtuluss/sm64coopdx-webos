#!/usr/bin/env python3
"""Turns the phone page (webos_transfer_page.html) into a C header.

usage: embed-page.py PAGE.html OUT.h
"""
import sys

src, out = sys.argv[1], sys.argv[2]
html = open(src, encoding="utf-8").read()
lines = []
for line in html.splitlines(keepends=True):
    esc = line.encode("utf-8").decode("latin-1")
    esc = esc.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "")
    # keep "??" from turning into trigraphs
    esc = esc.replace("??", "?\\?")
    lines.append('    "' + "".join(c if 32 <= ord(c) < 127 else "\\%03o" % ord(c) for c in esc) + '"')
with open(out, "w", encoding="ascii") as f:
    f.write("// Generated from webos_transfer_page.html by scripts/embed-page.py. Do not edit.\n")
    f.write("#ifndef WEBOS_TRANSFER_PAGE_H\n#define WEBOS_TRANSFER_PAGE_H\n\n")
    f.write("static const char sWebosTransferPage[] =\n")
    f.write("\n".join(lines) + ";\n\n#endif\n")
