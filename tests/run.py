"""Run with python tests/run.py /path/to/WH3-Dump after building."""
import sys
from pathlib import Path
from lupa.lua51 import LuaRuntime

root = Path(sys.argv[1]) / "script/campaign"
for path in sorted(Path("dist").glob("archaon_endtimes_devastation_fix*.pack")):
    lua = LuaRuntime()
    env = lua.globals()
    env.audit = path.stem.endswith("_audit")
    env.campaign = root.as_posix() + "/"
    data = path.read_bytes()
    env.source = data[28 + int.from_bytes(data[20:24], "little"):].decode()
    lua.execute(Path("tests/check.lua").read_text(encoding="utf-8"))
    print(path, "OK")
