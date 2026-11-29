#!/usr/bin/env python3
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from viz_base import Visualization


class DayViz(Visualization):
    def __init__(self, data):
        super().__init__(width=256, height=256, title="Day X")
        self.data = data
        # TODO: parse data and setup state

    def update(self):
        # TODO: update logic each frame
        pass

    def draw(self):
        import pyxel
        pyxel.cls(0)
        # TODO: draw visualization


if __name__ == '__main__':
    input_file = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] != "--export" else Path(__file__).parent / "input.txt"
    data = Path(input_file).read_text()
    viz = DayViz(data)
    export = "--export" in sys.argv
    viz.run(output_path="viz.mp4" if export else None)
