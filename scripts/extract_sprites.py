#!/usr/bin/env python3
"""Extract individual sprites from sprite sheets into organized folders."""
import os
from PIL import Image

ASSETS = "/Users/rybosafar/love-game/assets/sprites"

def extract_grid(src, dst_folder, cols, rows, names):
    """Extract a grid-based sprite sheet into individual images."""
    os.makedirs(dst_folder, exist_ok=True)
    img = Image.open(src)
    w, h = img.size
    cell_w = w // cols
    cell_h = h // rows
    
    idx = 0
    for row in range(rows):
        for col in range(cols):
            if idx < len(names) and names[idx]:
                x1, y1 = col * cell_w, row * cell_h
                x2, y2 = x1 + cell_w, y1 + cell_h
                cell = img.crop((x1, y1, x2, y2))
                out_path = os.path.join(dst_folder, f"{names[idx]}.png")
                cell.save(out_path)
                print(f"  Extracted: {names[idx]}.png ({cell_w}x{cell_h})")
            idx += 1

# ============ TILESET (6x6 grid) ============
print("=== Tileset ===")
tileset_names = [
    # Row 0: terrain
    "grass", "dark_grass", "park_grass", "path", "stone_path", "sand",
    # Row 1: roads
    "road", "road_line", "crossing", "sidewalk", "curb", "road_edge",
    # Row 2: buildings
    "wall", "building", "door_open", "door_closed", "window", "roof",
    # Row 3: nature
    "tree_oak", "tree_pine", "bush", "water", "water_edge", "lily_pad",
    # Row 4: furniture/decor
    "bench", "lamp", "fence", "fence_corner", "flower_bed_roses", "flower_bed_tulips",
    # Row 5: special
    "basketball_court", "running_track", "garden", "bridge", "fountain", "special",
]
extract_grid(f"{ASSETS}/tileset.png", f"{ASSETS}/tiles", 6, 6, tileset_names)

# ============ NPCs (assume 4x4 grid = 16 NPCs, 160x160 each) ============
print("\n=== NPCs ===")
npc_names = [
    # Row 0
    "npc_luna", "npc_dev", "npc_sol", "npc_kai",
    # Row 1
    "npc_mira", "npc_hidden1", "npc_hidden2", "npc_hidden3",
    # Row 2
    "npc_extra1", "npc_extra2", "npc_extra3", "npc_extra4",
    # Row 3
    "npc_extra5", "npc_extra6", "npc_extra7", "npc_extra8",
]
extract_grid(f"{ASSETS}/npcs.png", f"{ASSETS}/npcs_individual", 4, 4, npc_names)

# ============ VEHICLES (4x4 grid) ============
print("\n=== Vehicles ===")
vehicle_names = [
    # Row 0
    "car_red", "car_blue", "car_green", "car_yellow",
    # Row 1
    "car_purple", "car_orange", "truck", "bus",
    # Row 2
    "taxi", "police", "ambulance", "van",
    # Row 3
    "vehicle_extra1", "vehicle_extra2", "vehicle_extra3", "vehicle_extra4",
]
extract_grid(f"{ASSETS}/vehicles.png", f"{ASSETS}/vehicles_individual", 4, 4, vehicle_names)

# ============ ITEMS UI (4x4 grid) ============
print("\n=== Items UI ===")
item_names = [
    # Row 0
    "item_flower", "item_umbrella", "item_letter", "item_basketball",
    # Row 1
    "item_book", "item_paintbrush", "item_heart", "item_star",
    # Row 2
    "item_key", "item_coin", "item_potion", "item_scroll",
    # Row 3
    "item_extra1", "item_extra2", "item_extra3", "item_extra4",
]
extract_grid(f"{ASSETS}/items_ui.png", f"{ASSETS}/items_individual", 4, 4, item_names)

# ============ MINIGAMES BG (2x2 grid) ============
print("\n=== Minigame Backgrounds ===")
mg_names = [
    "bg_basketball", "bg_balloon_pop",
    "bg_runner", "bg_crossing",
]
extract_grid(f"{ASSETS}/minigames_bg.png", f"{ASSETS}/minigame_bg", 2, 2, mg_names)

# ============ TITLE/ENDING (2x1 or 1x2) ============
print("\n=== Title & Ending ===")
title_names = ["title_screen", "ending_screen"]
extract_grid(f"{ASSETS}/title_ending.png", f"{ASSETS}/screens", 2, 1, title_names)

print("\n✅ All sprites extracted!")
