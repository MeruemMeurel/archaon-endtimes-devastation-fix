"""Run with python tests/run.py /path/to/WH3-Dump after building."""
import sys
from pathlib import Path
from lupa.lua51 import LuaRuntime

root = Path(sys.argv[1]) / "script/campaign"
episode = (root / "main_warhammer/episodes/episode_vermintide.lua").read_text(encoding="utf-8")
start = episode.index("episode_vermintide.should_region_be_devastated =")
end = episode.index("episode_vermintide.update_province_devastation_for_region =", start)
for suffix in ("", "_audit", "_lite"):
    path = Path("dist", f"archaon_endtimes_devastation_fix{suffix}.pack")
    lua = LuaRuntime()
    env = lua.globals()
    env.audit = path.stem.endswith("_audit")
    env.lite = suffix == "_lite"
    env.campaign = root.as_posix() + "/"
    env.invasion_rule = episode[start:end]
    data = path.read_bytes()
    env.source = data[28 + int.from_bytes(data[20:24], "little"):].decode()
    lua.execute(Path("tests/check.lua").read_text(encoding="utf-8"))
    print(path, "OK")
