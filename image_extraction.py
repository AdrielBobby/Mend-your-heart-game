#!/usr/bin/env python3
"""
Mend My Heart — Sprite Sheet Extraction Script
Extracts individual sprites from all game sprite sheets with transparent backgrounds.

Sheets handled:
  - tileset.png    (6×6 grid, edge-to-edge tiles)
  - npcs.png       (contour-based per row, skips text labels)
  - vehicles.png   (contour-based per row, 7 rows with gridlines)
  - items_ui.png   (contour-based, mixed sizes)
  - minigames_bg.png (2×2 grid, full scenes — no transparency)
  - title_ending.png (smart split, skips text labels)

Usage:
  python3 image_extraction.py              # Extract all sheets
  python3 image_extraction.py --sheet npcs # Extract a specific sheet
"""

import cv2
import numpy as np
import os
import argparse

ASSETS_DIR = os.path.join(os.path.dirname(__file__), "assets", "sprites")

# ============================================================
# NPC / VEHICLE NAMES
# ============================================================
NPC_NAMES = [
    "coach_raj", "lily", "arun", "meera", "dev",
    "priya", "uncle_mohan", "sam", "dr_asha",
]
NPC_DIRS = ["down", "up", "left", "right", "emotion"]

# Vehicles: 4 cols × 7 rows grid, names for each cell (left-to-right, top-to-bottom)
VEHICLE_NAMES = [
    # Row 0: sedans & trucks
    "sedan_red_left", "sedan_red_right", "truck_blue_left", "truck_blue_right",
    # Row 1: taxi & bus
    "taxi_left", "taxi_right", "bus_left", "bus_right",
    # Row 2: police & motorcycle
    "police_left", "police_right", "motorcycle_left", "motorcycle_right",
    # Row 3: basketballs & hoops
    "basketball1", "basketball2", "basketball3", "hoop_front",
    # Row 4: obstacles
    "barrier1", "barrier2", "gate", "finish_line",
    # Row 5: balloons & effects
    "balloons_cluster", "balloon_orange", "balloon_pair", "balloon_blue",
    # Row 6: traffic & misc
    "traffic_light1", "traffic_light2", "traffic_light3", "road_block",
]

# Tileset: clean 6×6 grid — names match what tilemap.lua expects
TILE_NAMES = [
    "grass", "dark_grass", "park_grass", "path", "stone_path", "sand",
    "road", "road_line", "crossing", "sidewalk", "curb", "road_edge",
    "wall", "building", "door_open", "door_closed", "window", "roof",
    "tree_oak", "tree_pine", "bush", "water", "water_edge", "lily_pad",
    "bench", "lamp", "fence", "fence_corner", "flower_bed_roses", "flower_bed_tulips",
    "basketball_court", "running_track", "garden", "bridge", "fountain", "special",
]

# Items: 6×5 grid — hearts/UI in top rows, game items in lower rows
ITEM_NAMES = [
    # Row 0: hearts
    "heart_full", "heart_piece1", "heart_piece2", "heart_piece3", "heart_piece4", "heart_piece5",
    # Row 1: more hearts
    "heart_half", "heart_glow", "heart_dark1", "heart_dark2", "heart_dark3", "heart_dark4",
    # Row 2: heart effects
    "heart_scatter", "heart_breaking", "heart_breaking_glow", "heart_healed", None, None,
    # Row 3: inventory items
    "rose", "umbrella", "letter", "basketball", "diary", None,
    # Row 4: more items
    "paintbrush", "flower_seeds", "crystal", "locket", "first_aid", None,
    # Row 5: UI elements
    "message_frame", "book", "timer", "press_e_prompt", None, None,
]

MINIGAME_BG_NAMES = [
    "bg_basketball", "bg_balloon_pop",
    "bg_runner", "bg_crossing",
]


# ============================================================
# TRANSPARENCY HELPERS
# ============================================================

def remove_white_bg(bgr_img, threshold=220):
    """Convert white/near-white pixels to transparent. Returns BGRA image."""
    if len(bgr_img.shape) < 3 or bgr_img.shape[2] == 1:
        return bgr_img
    if bgr_img.shape[2] == 4:
        return bgr_img

    b, g, r = cv2.split(bgr_img)

    # White mask: all channels above threshold
    white_mask = (
        (r.astype(int) > threshold) &
        (g.astype(int) > threshold) &
        (b.astype(int) > threshold)
    ).astype(np.uint8) * 255

    # Also catch light grays and gridline patterns
    gray = cv2.cvtColor(bgr_img, cv2.COLOR_BGR2GRAY)
    light_mask = (gray > threshold).astype(np.uint8) * 255

    combined_mask = cv2.bitwise_or(white_mask, light_mask)
    alpha = cv2.bitwise_not(combined_mask)

    # Clean up small noise
    kernel = np.ones((2, 2), np.uint8)
    alpha = cv2.morphologyEx(alpha, cv2.MORPH_OPEN, kernel, iterations=1)
    alpha = cv2.morphologyEx(alpha, cv2.MORPH_CLOSE, kernel, iterations=1)

    return cv2.merge([b, g, r, alpha])


def crop_to_content(rgba_img, padding=2):
    """Crop a transparent image to its non-transparent bounding box."""
    if rgba_img.shape[2] < 4:
        return rgba_img
    alpha = rgba_img[:, :, 3]
    coords = cv2.findNonZero(alpha)
    if coords is None:
        return rgba_img
    x, y, w, h = cv2.boundingRect(coords)
    x = max(0, x - padding)
    y = max(0, y - padding)
    w = min(rgba_img.shape[1] - x, w + 2 * padding)
    h = min(rgba_img.shape[0] - y, h + 2 * padding)
    return rgba_img[y:y+h, x:x+w]


def find_sprites_in_region(region_img, min_area=400, min_height=15):
    """
    Find individual sprite bounding boxes in a region using contour detection.
    Returns list of (x, y, w, h, cropped_bgr_image) sorted left-to-right.
    """
    gray = cv2.cvtColor(region_img, cv2.COLOR_BGR2GRAY)
    _, binary = cv2.threshold(gray, 230, 255, cv2.THRESH_BINARY_INV)

    kernel = np.ones((5, 5), np.uint8)
    binary = cv2.morphologyEx(binary, cv2.MORPH_CLOSE, kernel, iterations=3)

    dilate_kernel = np.ones((6, 6), np.uint8)
    binary = cv2.dilate(binary, dilate_kernel, iterations=2)

    contours, _ = cv2.findContours(binary, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

    results = []
    for cnt in contours:
        if cv2.contourArea(cnt) < min_area:
            continue
        x, y, w, h = cv2.boundingRect(cnt)
        if h < min_height:
            continue
        sprite = region_img[y:y+h, x:x+w].copy()
        results.append((x, y, w, h, sprite))

    # Sort left-to-right
    results.sort(key=lambda s: s[0])
    return results


# ============================================================
# 1. TILESET EXTRACTION — clean 6×6 grid
# ============================================================

def extract_tileset():
    """Tileset has edge-to-edge tiles, no transparency needed."""
    src = os.path.join(ASSETS_DIR, "tileset.png")
    if not os.path.exists(src):
        print("  ⚠️  tileset.png not found")
        return 0

    img = cv2.imread(src)
    h, w = img.shape[:2]
    cols, rows = 6, 6
    cell_w, cell_h = w // cols, h // rows

    out_dir = os.path.join(ASSETS_DIR, "tiles")
    os.makedirs(out_dir, exist_ok=True)

    count = 0
    for idx, name in enumerate(TILE_NAMES):
        if not name:
            continue
        row, col = divmod(idx, cols)
        x1, y1 = col * cell_w, row * cell_h
        cell = img[y1:y1+cell_h, x1:x1+cell_w].copy()

        # Tiles are edge-to-edge, no transparency
        out_path = os.path.join(out_dir, f"{name}.png")
        cv2.imwrite(out_path, cell)
        count += 1
        print(f"    {name}.png ({cell_w}×{cell_h})")

    return count


# ============================================================
# 2. NPC EXTRACTION — contour-based per row
# ============================================================

def extract_npcs():
    """NPC sheet has text labels on the left, 5 character poses per row."""
    src = os.path.join(ASSETS_DIR, "npcs.png")
    if not os.path.exists(src):
        print("  ⚠️  npcs.png not found")
        return 0

    img = cv2.imread(src)
    h, w = img.shape[:2]
    row_h = h // len(NPC_NAMES)
    label_margin = int(w * 0.18)

    out_base = os.path.join(ASSETS_DIR, "npcs_individual")
    os.makedirs(out_base, exist_ok=True)

    total = 0
    for row_idx, npc_name in enumerate(NPC_NAMES):
        y1 = row_idx * row_h
        y2 = min((row_idx + 1) * row_h, h)
        row_img = img[y1:y2, label_margin:].copy()

        npc_dir = os.path.join(out_base, npc_name)
        os.makedirs(npc_dir, exist_ok=True)

        sprites = find_sprites_in_region(row_img, min_area=600, min_height=25)

        # Filter: tall enough, not too wide (no merged text)
        max_w = int(row_img.shape[1] / 4)
        character_sprites = [s for s in sprites if s[3] >= row_h * 0.35 and s[2] <= max_w]
        character_sprites.sort(key=lambda s: s[0])

        if len(character_sprites) > 5:
            character_sprites.sort(key=lambda s: s[2] * s[3], reverse=True)
            character_sprites = character_sprites[:5]
            character_sprites.sort(key=lambda s: s[0])

        for dir_idx, dir_name in enumerate(NPC_DIRS):
            if dir_idx < len(character_sprites):
                _, _, _, _, sprite_crop = character_sprites[dir_idx]
                sprite_crop = remove_white_bg(sprite_crop)
                sprite_crop = crop_to_content(sprite_crop)

                out_path = os.path.join(npc_dir, f"{dir_name}.png")
                cv2.imwrite(out_path, sprite_crop)
                cw, ch = sprite_crop.shape[1], sprite_crop.shape[0]
                print(f"    {npc_name}/{dir_name}.png ({cw}×{ch})")
                total += 1
            else:
                print(f"    ⚠️  {npc_name}/{dir_name} — not found ({len(character_sprites)} detected)")

    return total


# ============================================================
# 3. VEHICLE EXTRACTION — 4×7 grid with white bg removal
# ============================================================

def extract_vehicles():
    """Vehicle sheet is a clean 4×7 grid with thin gridlines on white."""
    src = os.path.join(ASSETS_DIR, "vehicles.png")
    if not os.path.exists(src):
        print("  ⚠️  vehicles.png not found")
        return 0

    img = cv2.imread(src)
    h, w = img.shape[:2]
    cols, rows = 4, 7
    cell_w, cell_h = w // cols, h // rows

    out_dir = os.path.join(ASSETS_DIR, "vehicles_individual")
    os.makedirs(out_dir, exist_ok=True)

    count = 0
    for idx, name in enumerate(VEHICLE_NAMES):
        if not name:
            continue
        row, col = divmod(idx, cols)
        if row >= rows:
            break
        x1, y1 = col * cell_w, row * cell_h
        cell = img[y1:y1+cell_h, x1:x1+cell_w].copy()

        cell = remove_white_bg(cell)
        cell = crop_to_content(cell, padding=3)

        out_path = os.path.join(out_dir, f"{name}.png")
        cv2.imwrite(out_path, cell)
        cw, ch = cell.shape[1], cell.shape[0]
        print(f"    {name}.png ({cw}×{ch})")
        count += 1

    return count


# ============================================================
# 4. ITEMS EXTRACTION — contour-based (mixed sizes, 6×5-ish grid)
# ============================================================

# ============================================================
# 4. ITEMS EXTRACTION — contour-based (mixed sizes, 6×5-ish grid)
# ============================================================

def extract_items():
    """Items sheet has mixed-size elements with grid background."""
    src = os.path.join(ASSETS_DIR, "items_ui.png")
    if not os.path.exists(src):
        print("  ⚠️  items_ui.png not found")
        return 0

    # Load with alpha if present
    img = cv2.imread(src, cv2.IMREAD_UNCHANGED)
    if img is None:
        return 0

    h, w = img.shape[:2]
    cols, rows = 6, 6
    cell_w, cell_h = w // cols, h // rows

    out_dir = os.path.join(ASSETS_DIR, "items_individual")
    os.makedirs(out_dir, exist_ok=True)

    count = 0
    idx = 0
    for row in range(rows):
        for col in range(cols):
            if idx >= len(ITEM_NAMES) or ITEM_NAMES[idx] is None:
                idx += 1
                continue

            name = ITEM_NAMES[idx]
            x1, y1 = col * cell_w, row * cell_h
            # Crop slightly to avoid grid lines
            pad = 2
            cell = img[y1+pad:y1+cell_h-pad, x1+pad:x1+cell_w-pad].copy()

            # Attempt to find the sprite content
            # If image has alpha, use it. If not, use remove_white_bg logic but tighter.
            if cell.shape[2] == 3:
                # Assuming white/light background
                cell = remove_white_bg(cell, threshold=240)
            
            # Now find contour inside this cell
            # This isolates the item from any remaining noise/lines
            sprites = find_sprites_in_region(cell, min_area=50, min_height=10)
            
            if sprites:
                # Pick the largest sprite in the cell
                sprites.sort(key=lambda s: s[2] * s[3], reverse=True)
                _, _, _, _, sprite_crop = sprites[0]
                cell = sprite_crop

            out_path = os.path.join(out_dir, f"{name}.png")
            cv2.imwrite(out_path, cell)
            cw, ch = cell.shape[1], cell.shape[0]
            print(f"    {name}.png ({cw}×{ch})")
            count += 1
            idx += 1

    return count


# ============================================================
# 5. MINIGAME BACKGROUNDS — 2×2 grid, full scenes (no transparency)
# ============================================================

def extract_minigame_bgs():
    """Minigame backgrounds are full scenes in a 2×2 grid."""
    src = os.path.join(ASSETS_DIR, "minigames_bg.png")
    if not os.path.exists(src):
        print("  ⚠️  minigames_bg.png not found")
        return 0

    img = cv2.imread(src)
    h, w = img.shape[:2]
    half_w, half_h = w // 2, h // 2

    out_dir = os.path.join(ASSETS_DIR, "minigame_bg")
    os.makedirs(out_dir, exist_ok=True)

    positions = [(0, 0), (1, 0), (0, 1), (1, 1)]
    count = 0

    for idx, (col, row) in enumerate(positions):
        if idx >= len(MINIGAME_BG_NAMES):
            break
        name = MINIGAME_BG_NAMES[idx]
        x1, y1 = col * half_w, row * half_h
        cell = img[y1:y1+half_h, x1:x1+half_w].copy()

        out_path = os.path.join(out_dir, f"{name}.png")
        cv2.imwrite(out_path, cell)
        print(f"    {name}.png ({half_w}×{half_h})")
        
        # Analyze Hoop Position for Basketball BG
        if name == "bg_basketball":
            # Search for orange hoop rim
            # Orange is roughly B=0-50, G=50-150, R=200-255
            mask = cv2.inRange(cell, (0, 40, 180), (80, 160, 255))
            moments = cv2.moments(mask)
            if moments["m00"] > 0:
                cx = int(moments["m10"] / moments["m00"])
                cy = int(moments["m01"] / moments["m00"])
                # Scale up coordinates to game resolution (assuming 320x320 -> 800x600?)
                # Actually game usually draws BGs scaled.
                # If game draws 320x320 scaled to 800x600 (2.5x)
                # We need the relative coordinates or scaled ones.
                print(f"    🏀 HOOP FOUND at relative ({cx}, {cy}) inside 320x320 image.")

        count += 1

    return count


# ============================================================
# 6. TITLE / ENDING — split at the dark gap between screens
# ============================================================

def extract_title_ending():
    """
    Title/ending has 2 game screens stacked vertically,
    with small text labels at the very top and between screens.
    We find the darkest horizontal band in the middle third
    (the gap between the two screens) and split there.
    """
    src = os.path.join(ASSETS_DIR, "title_ending.png")
    if not os.path.exists(src):
        print("  ⚠️  title_ending.png not found")
        return 0

    img = cv2.imread(src)
    h, w = img.shape[:2]

    out_dir = os.path.join(ASSETS_DIR, "screens")
    os.makedirs(out_dir, exist_ok=True)

    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    row_brightness = gray.mean(axis=1)

    # Strategy: find the darkest contiguous band in the middle third.
    # The separator between the two screens is a dark gap (brightness <20)
    # with text labels nearby.
    
    # Search the middle third of the image for the darkest band
    search_start = h // 3
    search_end = 2 * h // 3
    
    # Find the row with lowest brightness in the search region
    best_dark_y = search_start
    min_brightness = 999
    for y in range(search_start, search_end):
        if row_brightness[y] < min_brightness:
            min_brightness = row_brightness[y]
            best_dark_y = y
    
    # Expand outward from the darkest row to find the full dark gap
    # (rows with brightness < 25 are part of the gap)
    dark_threshold = max(min_brightness + 10, 22)
    
    gap_start = best_dark_y
    while gap_start > 0 and row_brightness[gap_start - 1] < dark_threshold:
        gap_start -= 1
    
    gap_end = best_dark_y
    while gap_end < h - 1 and row_brightness[gap_end + 1] < dark_threshold:
        gap_end += 1
    gap_end += 1  # exclusive end
    
    print(f"    Dark gap detected: rows {gap_start}–{gap_end} (brightness {min_brightness:.1f})")
    
    # Extend gap_end to skip past any text label band that follows
    # (e.g., "BOTTOM SCREEN – ENDING SCREEN" text right after the dark gap)
    # The text label has higher brightness (>40) than both the dark gap (<22)
    # and the start of the ending art (~15-20). Find where it ends.
    text_label_threshold = 40
    scan_y = gap_end
    found_text = False
    
    # First, skip forward through any remaining low-brightness gap rows
    while scan_y < h - 1 and row_brightness[scan_y] < text_label_threshold:
        scan_y += 1
    
    # Now we should be in the text label band (if it exists)
    if scan_y < h and row_brightness[scan_y] >= text_label_threshold:
        found_text = True
        # Skip through the text label
        while scan_y < h - 1 and row_brightness[scan_y] >= text_label_threshold:
            scan_y += 1
        # Skip through the small dark gap after the text label
        while scan_y < h - 1 and row_brightness[scan_y] < text_label_threshold:
            scan_y += 1
            # But stop if we've gone too far (>40px past end of text)
            if scan_y - gap_end > 80:
                break
    
    if found_text:
        gap_end = scan_y
        print(f"    After skipping text labels: gap extends to row {gap_end}")
    
    # Skip the top text label ("TOP SCREEN – TITLE SCREEN")
    # Simple heuristic: skip the first ~5% of the image
    top_skip = max(1, int(h * 0.05))
    
    # Title: from top_skip to gap_start
    title = img[top_skip:gap_start, :].copy()
    out_path = os.path.join(out_dir, "title.png")
    cv2.imwrite(out_path, title)
    print(f"    title.png ({title.shape[1]}×{title.shape[0]})")
    
    # Ending: from gap_end to bottom
    ending = img[gap_end:, :].copy()
    out_path = os.path.join(out_dir, "ending.png")
    cv2.imwrite(out_path, ending)
    print(f"    ending.png ({ending.shape[1]}×{ending.shape[0]})")
    
    return 2


# ============================================================
# MAIN
# ============================================================

ALL_EXTRACTORS = {
    "tileset": ("tileset.png — 6×6 grid tiles", extract_tileset),
    "npcs": ("npcs.png — contour-based NPC directions", extract_npcs),
    "vehicles": ("vehicles.png — contour-based vehicles", extract_vehicles),
    "items_ui": ("items_ui.png — items & UI elements", extract_items),
    "minigames_bg": ("minigames_bg.png — 2×2 scene backgrounds", extract_minigame_bgs),
    "title_ending": ("title_ending.png — title & ending screens", extract_title_ending),
}


def main():
    parser = argparse.ArgumentParser(description="Mend My Heart — Sprite Sheet Extraction")
    parser.add_argument("--sheet", type=str, default=None,
                        help=f"Extract only a specific sheet: {', '.join(ALL_EXTRACTORS.keys())}")

    args = parser.parse_args()
    total = 0

    if args.sheet:
        if args.sheet not in ALL_EXTRACTORS:
            print(f"❌ Unknown sheet '{args.sheet}'. Available: {', '.join(ALL_EXTRACTORS.keys())}")
            return
        sheets = [args.sheet]
    else:
        sheets = list(ALL_EXTRACTORS.keys())

    for name in sheets:
        desc, extractor = ALL_EXTRACTORS[name]
        print(f"\n{'='*50}")
        print(f"📦 {desc}")
        print(f"{'='*50}")
        count = extractor()
        total += count
        print(f"  ✅ {count} sprites extracted")

    print(f"\n{'='*50}")
    print(f"🔥 Total: {total} sprites extracted into {ASSETS_DIR}/")
    print(f"{'='*50}")


if __name__ == "__main__":
    main()
