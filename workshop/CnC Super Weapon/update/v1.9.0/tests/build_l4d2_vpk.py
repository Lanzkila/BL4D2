#!/usr/bin/env python3
"""Source 1 single-file VPK v1 writer and independent reader/CRC verifier."""
import binascii
from collections import defaultdict
from pathlib import Path
import struct
import sys

def build(source, destination):
    groups = defaultdict(lambda: defaultdict(list))
    source = Path(source)
    for path in sorted(source.rglob("*")):
        if not path.is_file():
            continue
        relative = path.relative_to(source)
        groups[path.suffix[1:] or " "][relative.parent.as_posix() if relative.parent.as_posix() != "." else " "].append((path.stem, path.read_bytes()))
    tree, payload = bytearray(), bytearray()
    for extension, directories in sorted(groups.items()):
        tree.extend(extension.encode() + b"\0")
        for directory, files in sorted(directories.items()):
            tree.extend(directory.encode() + b"\0")
            for stem, data in files:
                tree.extend(stem.encode() + b"\0")
                tree.extend(struct.pack("<IHHIIH", binascii.crc32(data) & 0xFFFFFFFF, 0, 0x7FFF, len(payload), len(data), 0xFFFF))
                payload.extend(data)
            tree.extend(b"\0")
        tree.extend(b"\0")
    tree.extend(b"\0")
    destination = Path(destination)
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(struct.pack("<III", 0x55AA1234, 1, len(tree)) + tree + payload)
    actual = read(destination)
    expected = {p.relative_to(source).as_posix(): p.read_bytes() for p in source.rglob("*") if p.is_file()}
    if actual != expected:
        raise ValueError("VPK contents differ from source")
    print(f"PASS VPK bytes/CRC: {len(actual)} files, {destination.stat().st_size} bytes")

def read(path):
    data = Path(path).read_bytes()
    signature, version, length = struct.unpack_from("<III", data)
    if signature != 0x55AA1234 or version != 1:
        raise ValueError("Unsupported VPK header")
    position, tree_end, output = 12, 12 + length, {}
    def string():
        nonlocal position
        end = data.index(0, position, tree_end)
        value = data[position:end].decode()
        position = end + 1
        return value
    while extension := string():
        while directory := string():
            while stem := string():
                crc, preload, archive, offset, size, terminator = struct.unpack_from("<IHHIIH", data, position)
                position += 18
                if archive != 0x7FFF or terminator != 0xFFFF:
                    raise ValueError("Invalid single-file entry")
                head = data[position:position + preload]
                position += preload
                contents = head + data[tree_end + offset:tree_end + offset + size]
                if len(contents) != preload + size or binascii.crc32(contents) & 0xFFFFFFFF != crc:
                    raise ValueError("Invalid entry bytes or CRC")
                name = ("" if directory == " " else directory + "/") + stem + ("" if extension == " " else "." + extension)
                if name in output:
                    raise ValueError("Duplicate entry")
                output[name] = contents
    if position != tree_end:
        raise ValueError("Invalid tree boundary")
    return output

if __name__ == "__main__":
    build(sys.argv[1], sys.argv[2])
