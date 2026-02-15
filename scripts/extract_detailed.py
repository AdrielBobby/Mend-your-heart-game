#!/usr/bin/env python3
"""Extract NPC direction sprites, vehicle sprites, and screen halves into individual files."""
import os
from PIL import Image

ASSETS = "/Users/rybosafar/love-game/assets/sprites"

def extract_cell(img, col, row, cellW, cellH, dst_path):
    """Extract a single cell from a grid and save it."""
    x1, y1 = col * cellW, row * cellH
    x2, y2 = x1 + cellW, y1 + cellH
    cell = img.crop((x1, y1, x2, y2))
    cell.save(dst_path)
    print(f"  -> {os.path.basename(dst_path)} ({cellW}x{cellH})")

# ============ NPCs: 5 cols (down, up, left, right, emotion) x 9 rows ============
print("=== NPCs (per-direction) ===")
NPC_NAMES = ["coach_raj", "lily", "arun", "meera", "dev", "priya", "uncle_mohan", "sam", "dr_asha"]
DIRS = ["down", "up", "left", "right", "emotion"]

img = Image.open(f"{ASSETS}/npcs.png")
w, h = img.size
cellW = w // 5
cellH = h // 9

for row_idx, npc_name in enumerate(NPC_NAMES):
    npc_dir = f"{ASSETS}/npcs_individual/{npc_name}"
    os.makedirs(npc_dir, exist_ok=True)
    for col_idx, direction in enumerate(DIRS):
        out_path = f"{npc_dir}/{direction}.png"
        extract_cell(img, col_idx, row_idx, cellW, cellH, out_path)

# ============ Vehicles: 4 cols x 7 rows (pairs: L/R for each vehicle type) ============
print("\n=== Vehicles (left/right) ===")
VEH_ROWS = [
    ("sedan_red", 0, 0, 1),     # sedan L at (0,0), R at (1,0)
    ("truck_blue", 2, 0, 3),    # truck L at (2,0), R at (3,0)
    ("taxi", 0, 1, 1),
    ("bus", 2, 1, 3),
    ("police", 0, 2, 1),
]

img = Image.open(f"{ASSETS}/vehicles.png")
w, h = img.size
cellW = w // 4
cellH = h // 7

veh_dir = f"{ASSETS}/vehicles_individual"
os.makedirs(veh_dir, exist_ok=True)

for name, lcol, row, rcol in VEH_ROWS:
    extract_cell(img, lcol, row, cellW, cellH, f"{veh_dir}/{name}_left.png")
    extract_cell(img, rcol, row, cellW, cellH, f"{veh_dir}/{name}_right.png")

# ============ Title/Ending split (top half = title, bottom half = ending) ============
print("\n=== Title & Ending (halves) ===")
screens_dir = f"{ASSETS}/screens"
os.makedirs(screens_dir, exist_ok=True)

img = Image.open(f"{ASSETS}/title_ending.png")
w, h = img.size
half_h = h // 2

title = img.crop((0, 0, w, half_h))
title.save(f"{screens_dir}/title.png")
print(f"  -> title.png ({w}x{half_h})")

ending = img.crop((0, half_h, w, h))
ending.save(f"{screens_dir}/ending.png")
print(f"  -> ending.png ({w}x{half_h})")

print("\n✅ Detailed extraction complete!")
