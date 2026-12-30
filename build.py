"""Build the uncompressed WH3 Mod packs (PFH5, single file)."""
from pathlib import Path
from struct import pack, unpack_from

name = "archaon_endtimes_devastation_fix"
path = Path("script/campaign/mod", name + ".lua")
source = path.read_bytes().replace(b"\r\n", b"\n")
assert source.startswith(b"local audit_only = false\n")
output = Path("dist")
output.mkdir(exist_ok=True)
for suffix, flag in [("", None), ("_audit", b"audit_only"), ("_lite", b"automatic_only")]:
    payload = source.replace(flag + b" = false", flag + b" = true", 1) if flag else source
    assert not flag or payload != source
    index = pack("<IB", len(payload), 0) + str(path).replace("/", "\\").encode() + b"\0"
    header = pack("<4s6I", b"PFH5", 3, 0, 0, 1, len(index), 0)
    target = output / (name + suffix + ".pack")
    target.write_bytes(header + index + payload)
    data = target.read_bytes()
    end = 28 + unpack_from("<I", data, 20)[0]
    assert data[33:end].rstrip(b"\0").replace(b"\\", b"/") == path.as_posix().encode()
    assert data[end:] == payload and unpack_from("<I", data, 28)[0] == len(payload)
    print(target, len(data))
