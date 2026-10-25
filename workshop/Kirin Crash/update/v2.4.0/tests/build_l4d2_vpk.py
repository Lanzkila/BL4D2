#!/usr/bin/env python3
"""Pack a Steam L4D2 Source 1 single-file VPK v1 with data CRC verification."""
from pathlib import Path
import argparse
import binascii
import collections
import struct

MAGIC = 0x55AA1234
INDEX = 0x7FFF

def collect(base):
    items = []
    for path in sorted(base.rglob("*")):
        if not path.is_file() or path.name in (".gitkeep", ".DS_Store") or path.suffix in (".pyc", ".md"):
            continue
        relative = path.relative_to(base).as_posix()
        name = path.name
        stem, ext = name.rsplit(".", 1) if "." in name else (name, " ")
        folder = path.relative_to(base).parent.as_posix()
        if folder == ".":
            folder = " "
        items.append((ext, folder, stem, relative, path.read_bytes()))
    return items

def pack(base, destination):
    assert (base / "addoninfo.txt").is_file(), "AddonInfo missing!"
    groups = collections.defaultdict(lambda: collections.defaultdict(list))
    items = collect(base)
    for ext, folder, stem, rel, payload in items:
        groups[ext][folder].append((stem, rel, payload))
    tree = bytearray()
    chunks = bytearray()
    for ext in sorted(groups):
        tree += ext.encode("utf-8") + b"\x00"
        for folder in sorted(groups[ext]):
            tree += folder.encode("utf-8") + b"\x00"
            for stem, rel, payload in sorted(groups[ext][folder]):
                tree += stem.encode("utf-8") + b"\x00"
                tree += struct.pack("<IHHIIH", binascii.crc32(payload) & 0xFFFFFFFF,
                                    0, INDEX, len(chunks), len(payload), 0xFFFF)
                chunks += payload
            tree += b"\x00"
        tree += b"\x00"
    tree += b"\x00"
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(struct.pack("<III", MAGIC, 1, len(tree)) + tree + chunks)
    verify(destination, {rel: payload for _, _, _, rel, payload in items})

def verify(vpk, expected):
    blob = vpk.read_bytes()
    magic, version, tree_size = struct.unpack_from("<III", blob)
    assert (magic, version) == (MAGIC, 1), "Invalid VPK header"
    tree_end = 12 + tree_size
    pos = 12
    found = set()
    def string():
        nonlocal pos
        end = blob.index(0, pos, tree_end)
        result = blob[pos:end].decode("utf-8")
        pos = end + 1
        return result
    while True:
        ext = string()
        if not ext: break
        while True:
            folder = string()
            if not folder: break
            while True:
                stem = string()
                if not stem: break
                crc, preload, index, off, size, marker = struct.unpack_from("<IHHIIH", blob, pos)
                pos += 18
                assert (preload, index, marker) == (0, INDEX, 0xFFFF)
                rel = ("" if folder == " " else folder + "/") + stem + ("" if ext == " " else "." + ext)
                payload = blob[tree_end+off:tree_end+off+size]
                assert payload == expected[rel], f"VPK file mismatch {rel}"
                assert (binascii.crc32(payload) & 0xFFFFFFFF) == crc, f"Bad CRC {rel}"
                found.add(rel)
    assert found == set(expected) and pos == tree_end, "VPK directory incomplete"
    print(f"Verified {vpk}: {len(found)} files, {len(blob)} bytes, CRC OK")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    pack(args.source, args.destination)

