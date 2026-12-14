"""
intro.py - Fungsi reusable untuk halaman judul slide.

Digunakan di setiap main.py per Bab:
    from intro import titlePage
    titlePage(self, "Judul Bab", "Nama Author")
"""

from manim import *
from config import (
    TEXT_COLOR, ACCENT_COLOR, SUBTITLE_COLOR,
    FONT_SIZE_TITLE, FONT_SIZE_SUBTITLE,
    LOGO_ITS_PATH, LOGO_HEIGHT, LOGO_BUFF
)

# Warna untuk kotak judul
TITLE_BOX_FILL = "#ADD8E6"     # Biru muda (light blue)
TITLE_BOX_STROKE = "#1A5276"   # Biru tua (dark blue)


def titlePage(scene, title, author):
    """
    Animasikan halaman judul dengan logo ITS.
    Judul ditampilkan dalam kotak biru muda dengan stroke biru tua.
    Author ditampilkan di bawah kotak.

    Args:
        scene: Instance ManimSlide (self)
        title: Judul slide, misal "Bab 1: Bilangan Real" (str)
        author: Nama pembuat (str)
    """
    # Logo ITS di pojok kiri atas
    logo_its = SVGMobject(LOGO_ITS_PATH, height=LOGO_HEIGHT).to_corner(UL, buff=LOGO_BUFF)

    # Judul teks
    t_obj = Text(
        title,
        font_size=FONT_SIZE_TITLE,
        weight=BOLD
    )
    t_obj.set_color(TEXT_COLOR)

    # Kotak di sekeliling judul (biru muda + stroke biru tua)
    title_box = SurroundingRectangle(
        t_obj,
        buff=0.5,
        corner_radius=0.15,
        color=TITLE_BOX_STROKE,
        fill_color=TITLE_BOX_FILL,
        fill_opacity=0.4,
        stroke_width=3
    )

    # Group judul + kotak
    title_group = VGroup(title_box, t_obj)

    # Subtitle (nama author) — di bawah kotak
    subtitle = Text(author, font_size=FONT_SIZE_SUBTITLE, slant=ITALIC)
    subtitle.set_color(SUBTITLE_COLOR)

    # Susun vertikal: kotak judul di atas, subtitle di bawah
    all_group = VGroup(title_group, subtitle).arrange(DOWN, buff=0.6)
    all_group.center()

    # Animasi masuk
    scene.play(
        FadeIn(title_box),
        Write(t_obj),
        run_time=1.5
    )

    scene.play(
        FadeIn(subtitle, shift=UP * 0.3),
        Write(logo_its),
        run_time=1
    )

    scene.wait(1)

    scene.next_slide(auto_next=True)

    # Animasi keluar
    scene.play(
        FadeOut(all_group),
        Unwrite(logo_its),
        run_time=1
    )