"""Inspect a thin device Mach-O. Verify embedded identity, class definitions and inputs."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import uuid

def inspect(path):
    data = path.read_bytes()
    magic, cpu, _, kind, count, size, _, _ = struct.unpack_from("<8I", data)
    if (magic, cpu, kind) != (0xfeedfacf, 0x0100000c, 6):
        raise ValueError("Expected a thin ARM64 dylib")
    offset = 32
    libs, symbols = [], []
    info = {"architecture": "arm64", "sha256": hashlib.sha256(data).hexdigest()}
    for _ in range(count):
        cmd, length = struct.unpack_from("<II", data, offset)
        if length < 8 or offset+length > 32+size:
            raise ValueError("Invalid load command")
        if cmd == 0x1b:
            info["uuid"] = str(uuid.UUID(bytes=data[offset+8:offset+24])).upper()
        if cmd in (0xd, 0xc, 0x80000018, 0x8000001f):
            start = offset + struct.unpack_from("<I", data, offset+8)[0]
            name = data[start:offset+length].split(b"\0")[0].decode()
            if cmd == 0xd:
                info["install_name"] = name
            else:
                libs.append(name)
        if cmd == 0x32:
            info["platform"] = struct.unpack_from("<I",data,offset+8)[0]
        if cmd == 2:
            symtab, nsyms, strings, _ = struct.unpack_from("<4I",data,offset+8)
            for i in range(nsyms):
                idx, symbol_type = struct.unpack_from("<IB",data,symtab+i*16)
                if symbol_type & 0xe != 0xe:  # N_SECT
                    continue
                start = strings+idx
                name = data[start:data.index(b"\0",start)].decode()
                if name.startswith("_OBJC_CLASS_$_"):
                    symbols.append(name.split("$_",1)[1])
        offset += length
    info["dependencies"] = libs
    info["classes"] = sorted(symbols)
    return info

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("binary", type=Path)
    parser.add_argument("--release", action="store_true")
    args = parser.parse_args()
    result = inspect(args.binary)
    if args.release:
        commit = subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()
        data = args.binary.read_bytes()
        classes = result["classes"]
        assert result["platform"] == 2 and result["install_name"] == "@rpath/P14Menu.dylib"
        assert result["uuid"] and commit.encode()+b"\0" in data
        assert {"VT14V1_P14Menu","VT14V1_P14VTimerCard","VT14V1_P14LiveView","VT14V1_P14FPSView","VT14V1_P14FloatingStopwatch","VT14V1_P14DPadOverlay","VT14V1_P14DPadDrag","VT14V1_P14DPadController"} <= set(classes)
        assert len(classes) == len(set(classes)) and all(c.startswith("VT14V1_") for c in classes)
        result.update(version="1.0", commit=commit)
        result["source_sha256"] = {str(path):hashlib.sha256(path.read_bytes()).hexdigest() for path in
            map(Path, ["P14Menu.m","TitanOne.h","DSDigital.h","assets/VT14.jpg","assets/Fonts/Electrolize-Regular.ttf"])}
    print(json.dumps(result, indent=2))
