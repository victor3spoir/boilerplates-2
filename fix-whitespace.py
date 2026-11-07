#!/usr/bin/env python3

import pathlib
import re
import sys

for filename in sys.argv[1:]:
    path = pathlib.Path(filename)

    if not path.is_file():
        continue

    original = path.read_bytes()
    newline = b"\r\n" if b"\r\n" in original else b"\n"

    fixed = re.sub(rb"[ \t]+(?=\r?$)", b"", original, flags=re.M)
    fixed = fixed.rstrip(b"\r\n") + newline

    if fixed != original:
        path.write_bytes(fixed)
        print(f"Fixed: {filename}")
