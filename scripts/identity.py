"""Generate the build identity from the checked-out revision and the original logo."""
import base64
import hashlib
import os
import pathlib
import re
import subprocess
import sys

root = pathlib.Path(__file__).resolve().parents[1]
commit = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
if not re.fullmatch(r"[0-9a-f]{40}", commit) or os.getenv("GITHUB_SHA", commit) != commit:
    raise SystemExit("Checkout and requested revision differ")
logo = (root / "assets/VT14.jpg").read_bytes()
digest = hashlib.sha256(logo).hexdigest()
if digest != "7e519dc1192ea845b5d3dfbbec4b095b0b5c9f768d9861c89e8ffbb0e01a2fdb":
    raise SystemExit("Unexpected VT14 logo")
encoded = base64.b64encode(logo).decode("ascii")
assert base64.b64decode(encoded, validate=True) == logo
chunks = ['"' + encoded[i:i+1000] + '"' for i in range(0, len(encoded), 1000)]
header = f'#define P14_COMMIT "{commit}"\nstatic NSString *const P14IconBase64 = @' + '\n'.join(chunks) + ';\n'
face = base64.b64encode((root / "assets/Fonts/Electrolize-Regular.ttf").read_bytes()).decode()
header += 'static NSString *const P14Electrolize = @' + '\n'.join(
    '"' + face[i:i+1000] + '"' for i in range(0, len(face), 1000)) + ';\n'
pathlib.Path(sys.argv[1]).write_text(header)
