#!/usr/bin/env python3
import gi
gi.require_version('Rsvg', '2.0')
from gi.repository import Rsvg
import cairo

OUT = "/home/jefferson/Desktop/projects/Alinix/assets/plymouth/alinix"

# --- Render logo SVG to PNG ---
def render_logo(size):
    handle = Rsvg.Handle.new_from_file(f"{OUT}/logo-white.svg")
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surface)
    ctx.scale(size / 512.0, size / 512.0)
    handle.render_cairo(ctx)
    surface.write_to_png(f"{OUT}/logo.png")
    print(f"logo.png {size}x{size}")

render_logo(300)

# --- Progress bar background (track) ---
def rounded_rect(ctx, x, y, w, h, r):
    import math
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi/2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi/2)
    ctx.arc(x + r, y + h - r, r, math.pi/2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3*math.pi/2)
    ctx.close_path()

def bar(name, w, h, rgba):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    ctx = cairo.Context(surface)
    rounded_rect(ctx, 0, 0, w, h, h/2.0)
    ctx.set_source_rgba(*rgba)
    ctx.fill()
    surface.write_to_png(f"{OUT}/{name}.png")
    print(f"{name}.png {w}x{h}")

BAR_W = 400
BAR_H = 6
# Track: subtle dark grey
bar("progress_box", BAR_W, BAR_H, (1, 1, 1, 0.12))
# Fill: white. 1px wide, stretched by the script.
bar("progress_bar", 1, BAR_H, (1, 1, 1, 0.9))

print("done")
