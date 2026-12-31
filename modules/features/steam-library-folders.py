import re
import sys
from pathlib import Path

import vdf

STEAM = Path.home() / ".local/share/Steam"
LISTS = [STEAM / "config/libraryfolders.vdf", STEAM / "steamapps/libraryfolders.vdf"]


def content_id(library: Path) -> str:
    marker = library / "libraryfolder.vdf"
    if not marker.is_file():
        return ""
    return vdf.loads(marker.read_text())["libraryfolder"].get("contentid", "")


def add_missing(list_file: Path, libraries: list[Path]) -> None:
    data = vdf.loads(list_file.read_text())
    folders = data["libraryfolders"]
    known = {folder["path"] for folder in folders.values()}
    missing = [library for library in libraries if str(library) not in known]
    if not missing:
        return

    next_index = max((int(key) for key in folders if re.fullmatch(r"\d+", key)), default=-1) + 1
    for index, library in enumerate(missing, next_index):
        folders[str(index)] = {
            "path": str(library),
            "label": "",
            "contentid": content_id(library),
            "apps": {},
        }

    updated = list_file.with_suffix(".vdf.new")
    updated.write_text(vdf.dumps(data, pretty=True))
    updated.replace(list_file)
    print(f"{list_file}: added {', '.join(map(str, missing))}")


libraries = [Path(argument) for argument in sys.argv[1:]]
present = [library for library in libraries if (library / "steamapps").is_dir()]
for absent in set(libraries) - set(present):
    print(f"{absent}: no Steam library there, skipped", file=sys.stderr)

for list_file in filter(Path.is_file, LISTS):
    add_missing(list_file, present)
