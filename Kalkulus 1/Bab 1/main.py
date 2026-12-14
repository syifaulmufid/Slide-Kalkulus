from manim import *
from pathlib import Path
import sys

# Tambahkan root proyek ke import path
PROJECT_ROOT = Path(__file__).resolve().parents[2]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

# Komponen bersama
from config import Slide, apply_manim_config
from intro import titlePage

class Bab1(Slide):
    """Slide presentasi Bab 1: Bilangan Real."""

    def construct(self):
        # ==========================================
        # Slide 1: Halaman Judul
        # ==========================================
        titlePage(self, "Bab 1: Bilangan Real", "Tetew Heroez")

        # ==========================================
        # Slide 2: (Template untuk konten berikutnya)
        # ==========================================
        # Tambahkan slide konten di sini.
        # Contoh pattern:
        #
        # judul = Text("Sub-Topik", font_size=40, color=TEXT_COLOR)
        # judul.to_edge(UP)
        # self.play(Write(judul))
        # self.next_slide()
        #
        # self.play(FadeOut(judul))
