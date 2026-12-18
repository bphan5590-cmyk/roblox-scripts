"""
============================================================
🎯 AIM (MỤC ĐÍCH) CỦA CODE:
1. NHẢY CAO: lực nhảy cố định cao (base_jump=20),
   KHÔNG boost khi bay.
2. CHẠY NHANH: tốc độ chạy chỉnh được runtime (↑↓),
   giới hạn speed_min ↔ speed_max.
3. BAY XA + LƯỚT: chiêu xa (F) → bay + dash + glide.
4. TÊN NGƯỜI CHƠI: hiển thị HUD + watermark.
5. GIẢM CHUYỂN ĐỘNG: tắt vệt hiệu ứng khi cần.
============================================================
"""

import pygame
import sys

pygame.init()

# ============================================================
# 🎯 AIM: CẤU HÌNH CHỈNH TỐC ĐỘ CHẠY + NHẢY CAO
# ============================================================

WIDTH, HEIGHT = 960, 540
FPS = 60

CONFIG = {
    # 🎯 AIM 1: CHẠY NHANH — tốc độ chỉnh được
    "base_speed":  5.0,    # tốc độ chạy gốc
    "speed_min":   2.0,    # giới hạn dưới khi chỉnh (↓)
    "speed_max":   20.0,   # giới hạn trên khi chỉnh (↑)
    "speed_step":  1.0,    # bước nhảy mỗi lần ↑↓

    # 🎯 AIM 2: NHẢY CAO — cố định, không boost khi bay
    "base_jump":        20.0,  # lực nhảy cao
    "flight_jump_mult": 1.0,   # KHÔNG boost khi bay

    "gravity": 0.8,

    # 🎯 AIM 3: BAY XA + LƯỚT
    "flight_duration":     5.0,
    "flight_speed_mult":   2.2,
    "flight_gravity_mult": 0.15,
    "dash_speed":          34.0,
    "dash_decay":          0.94,
    "air_dash_speed":      24.0,
    "air_dash_cooldown":   0.8,
    "glide_gravity_mult":  0.06,
    "glide_max_time":      4.0,
    "glide_speed_bonus":   1.3,

    # 🎯 AIM 4: HIỂN THỊ
    "show_names":     True,
    "show_player":    True,
    "reduced_motion": False,
    "show_trails":    True,
}

PLAYER = "Người Chơi 1"
AUTHOR = "Nguyễn Văn A"

screen = pygame.display.set_mode((WIDTH, HEIGHT))
pygame.display.set_caption("GAME — Nhảy cao + Chạy nhanh chỉnh tốc độ")
clock = pygame.time.Clock()
font = pygame.font.SysFont("consolas", 17, bold=True)
font_small = pygame.font.SysFont("consolas", 14)
font_aim = pygame.font.SysFont("consolas", 15, bold=True)

# ============================================================
# 🎯 AIM HIỂN THỊ TRÊN HUD
# ============================================================

AIM_HUD = [
    "🎯 AIM 1: CHẠY NHANH — ↑↓ chỉnh tốc độ runtime",
    "🎯 AIM 2: NHẢY CAO — SPACE, cố định (không boost khi bay)",
    "🎯 AIM 3: BAY + LƯỚT — F chiêu xa, SHIFT air-dash",
]


# ============================================================
# HÀM GAME
# ============================================================

def run_game():
    global PLAYER

    px, py = WIDTH // 2, HEIGHT - 120
    pw, ph = 40, 60
    vx = vy = 0.0
    on_ground = True
    facing = 1

    speed_mult = 1.0
    flight_time = 0.0
    dash_velocity = 0.0
    glide_time = 0.0
    gliding = False
    air_dash_cd = 0.0
    flight_distance = 0.0

    def get_speed():
        """🎯 AIM 1: tốc độ chạy hiệu dụng (chỉnh được)."""
        s = CONFIG["base_speed"] * speed_mult
        if flight_time > 0:
            s *= CONFIG["flight_speed_mult"]
        if gliding:
            s *= CONFIG["glide_speed_bonus"]
        return s

    def get_jump():
        """🎯 AIM 2: lực nhảy cao CỐ ĐỊNH (không phụ thuộc bay)."""
        return CONFIG["base_jump"] * CONFIG["flight_jump_mult"]  # mult=1.0

    def trigger_flight():
        nonlocal flight_time, vy, dash_velocity, flight_distance
        flight_time = CONFIG["flight_duration"]
        vy = -get_jump() * 1.2
        dash_velocity = CONFIG["dash_speed"] * facing
        flight_distance = 0.0

    def trigger_air_dash():
        nonlocal dash_velocity, air_dash_cd
        if air_dash_cd <= 0 and not on_ground:
            dash_velocity = CONFIG["air_dash_speed"] * facing
            air_dash_cd = CONFIG["air_dash_cooldown"]

    running = True
    while running:
        dt = clock.tick(FPS) / 1000.0
        for e in pygame.event.get():
            if e.type == pygame.QUIT:
                running = False
            if e.type == pygame.KEYDOWN:
                if e.key == pygame.K_ESCAPE:
                    running = False
                elif e.key == pygame.K_f:
                    trigger_flight()
                elif e.key == pygame.K_SPACE and on_ground:
                    vy = -get_jump()           # 🎯 AIM 2: nhảy cao
                    on_ground = False
                elif e.key in (pygame.K_LSHIFT, pygame.K_RSHIFT):
                    trigger_air_dash()
                elif e.key == pygame.K_r:
                    px, py = WIDTH // 2, HEIGHT - 120
                    vx = vy = 0.0
                    flight_time = 0.0
                    dash_velocity = 0.0
                    glide_time = 0.0
                    air_dash_cd = 0.0
                    on_ground = True

        keys = pygame.key.get_pressed()

        # 🎯 AIM 1: CHỈNH TỐC ĐỘ CHẠY BẰNG ↑↓
        if keys[pygame.K_UP]:
            speed_mult = min(CONFIG["speed_max"],
                             speed_mult + CONFIG["speed_step"] * dt * 5)
        if keys[pygame.K_DOWN]:
            speed_mult = max(CONFIG["speed_min"],
                             speed_mult - CONFIG["speed_step"] * dt * 5)

        spd = get_speed()
        vx = 0.0
        if keys[pygame.K_LEFT]:
            vx = -spd; facing = -1
        if keys[pygame.K_RIGHT]:
            vx = spd; facing = 1

        want_glide = (
            flight_time > 0
            and keys[pygame.K_SPACE]
            and vy > 0
            and glide_time < CONFIG["glide_max_time"]
            and not on_ground
        )
        if want_glide:
            gliding = True
            glide_time += dt
        else:
            gliding = False

        move = vx + dash_velocity
        px += move
        if flight_time > 0:
            flight_distance += abs(move)
        dash_velocity *= CONFIG["dash_decay"]
        if abs(dash_velocity) < 0.1:
            dash_velocity = 0.0
        px = max(0, min(WIDTH - pw, px))

        if flight_time > 0:
            flight_time -= dt
            if flight_time <= 0:
                flight_time = 0.0
            g = CONFIG["gravity"] * CONFIG["flight_gravity_mult"]
            if gliding:
                g = CONFIG["gravity"] * CONFIG["glide_gravity_mult"]
            vy += g
        else:
            vy += CONFIG["gravity"]
        py += vy

        if py + ph >= HEIGHT:
            py = HEIGHT - ph
            vy = 0.0
            on_ground = True
            glide_time = 0.0
        else:
            on_ground = False

        if air_dash_cd > 0:
            air_dash_cd = max(0, air_dash_cd - dt)

        # ===== VẼ =====
        screen.fill((18, 18, 28))
        for y in range(0, HEIGHT, 4):
            c = 30 + int(40 * y / HEIGHT)
            pygame.draw.line(screen, (c, c, c + 20), (0, y), (WIDTH, y))
        pygame.draw.rect(screen, (50, 120, 50), (0, HEIGHT - 40, WIDTH, 40))
        pygame.draw.line(screen, (80, 200, 80), (0, HEIGHT - 40),
                         (WIDTH, HEIGHT - 40), 2)

        if CONFIG["show_trails"] and not CONFIG["reduced_motion"]:
            if dash_velocity != 0:
                trail_len = int(abs(dash_velocity) * 3)
                trail_x = px - trail_len if facing > 0 else px + pw
                for i in range(6):
                    alpha = 200 - i * 30
                    x = trail_x - i * 8 if facing > 0 else trail_x + i * 8
                    pygame.draw.rect(screen, (100, 220, 255, alpha),
                                     (x, py, 5, ph))
            if gliding:
                for i in range(8):
                    yy = py + ph + i * 5
                    pygame.draw.ellipse(screen, (150, 200, 255, 90),
                                        (px - 14, yy, pw + 28, 5))

        color = (100, 220, 255) if flight_time > 0 else (255, 180, 80)
        pygame.draw.rect(screen, color, (px, py, pw, ph), border_radius=8)
        eye_x = int(px + pw - 12) if facing > 0 else int(px + 12)
        pygame.draw.circle(screen, (20, 20, 20), (eye_x, int(py + 18)), 4)

        # ===== 🎯 AIM HIỂN THỊ TRÊN HUD =====
        for i, aim_txt in enumerate(AIM_HUD):
            surface = font_aim.render(aim_txt, True, (255, 220, 100))
            screen.blit(surface, (WIDTH - surface.get_width() - 10, 60 + i * 20))

        # ===== HUD THÔNG SỐ =====
        lines = [
            (f"⚡ Tốc độ chỉnh: x{speed_mult:.1f}  (↑↓)", (255, 255, 100)),
            (f"🏃 Chạy hiệu dụng: {get_speed():.1f}", (200, 200, 255)),
            (f"🦘 Nhảy: {get_jump():.1f}  (cao cố định)", (180, 255, 180)),
            (f"✈️  Bay: {'BẬT ' + f'{flight_time:.1f}s' if flight_time > 0 else 'TẮT'}",
             (100, 220, 255) if flight_time > 0 else (150, 150, 150)),
            (f"💨 Dash: {dash_velocity:+.1f}  CD:{air_dash_cd:.1f}",
             (255, 180, 100) if abs(dash_velocity) > 0.5 else (150, 150, 150)),
            (f"🪂 Glide: {'BẬT ' + f'{glide_time:.1f}s' if gliding else 'TẮT'}",
             (150, 220, 255) if gliding else (150, 150, 150)),
            (f"📏 Quãng bay: {flight_distance:.0f}px", (255, 220, 150)),
        ]
        for i, (txt, col) in enumerate(lines):
            screen.blit(font.render(txt, True, col), (10, 10 + i * 23))

        if CONFIG["show_player"]:
            p = font.render(f"🎮 {PLAYER}", True, (100, 255, 200))
            screen.blit(p, (WIDTH - p.get_width() - 10, 10))
        if CONFIG["show_names"]:
            wm = font_small.render(f"Code: {AUTHOR} | ESC: menu",
                                    True, (120, 120, 120))
            screen.blit(wm, (WIDTH - wm.get_width() - 10, HEIGHT - 50))
        if CONFIG["reduced_motion"]:
            rm = font_small.render("🎬 Reduced motion: ON", True, (255, 180, 100))
            screen.blit(rm, (WIDTH - rm.get_width() - 10, 40))

        guide = ("F: chiêu xa | SPACE: nhảy cao | SHIFT: air-dash | "
                 "←→: đi | ↑↓: CHỈNH TỐC ĐỘ | R: reset | ESC: menu")
        gsurf = font_small.render(guide, True, (180, 180, 180))
        screen.blit(gsurf, (WIDTH - gsurf.get_width() - 10, HEIGHT - 24))

        pygame.display.flip()


# ============================================================
# MENU — mỗi mục có AIM rõ ràng
# ============================================================

MENU = [
    ("1", "Chơi game",
     "NHẢY CAO (SPACE cố định) + CHẠY NHANH (↑↓ chỉnh) + BAY/LƯỚT (F)."),
    ("2", "Đổi tên người chơi", "Cá nhân hóa hiển thị."),
    ("3", "Bật/tắt hiển thị tên", "Ẩn/hiện credit."),
    ("4", "Bật/tắt giảm chuyển động", "Tắt vệt hiệu ứng."),
    ("5", "Chỉnh thông số",
     "Sửa base_speed, speed_max, base_jump, dash_speed..."),
    ("6", "🎯 Xem AIM tổng thể", "In toàn bộ mục đích của game."),
    ("0", "Thoát", "Thoát chương trình."),
]


def print_menu():
    print("\n" + "═" * 64)
    print(f"  🎮 MENU — Người chơi: {PLAYER}")
    print("  🎯 AIM CHÍNH: NHẢY CAO + CHẠY NHANH CHỈNH TỐC ĐỘ + BAY/LƯỚT")
    print("═" * 64)
    for key, name, aim in MENU:
        print(f"  [{key}] {name}")
        print(f"      🎯 AIM: {aim}")
    print("═" * 64)


def change_player():
    global PLAYER
    n = input("  Nhập tên người chơi mới: ").strip()
    if n:
        PLAYER = n
        print(f"  ✅ Đã đổi → {PLAYER}")
        pygame.display.set_caption(f"GAME — {PLAYER}")


def toggle_names():
    CONFIG["show_names"] = not CONFIG["show_names"]
    CONFIG["show_player"] = CONFIG["show_names"]
    print(f"  👤 Tên: {'BẬT' if CONFIG['show_names'] else 'TẮT'}")


def toggle_reduced_motion():
    CONFIG["reduced_motion"] = not CONFIG["reduced_motion"]
    print(f"  🎬 Reduced motion: {'BẬT' if CONFIG['reduced_motion'] else 'TẮT'}")


def edit_config():
    print("\n  ── THÔNG SỐ ──")
    keys = list(CONFIG.keys())
    for i, k in enumerate(keys, 1):
        tag = ""
        if k in ("base_speed", "speed_min", "speed_max", "speed_step"):
            tag = "  ← 🎯 AIM: chạy nhanh"
        elif k in ("base_jump", "flight_jump_mult"):
            tag = "  ← 🎯 AIM: nhảy cao"
        print(f"  [{i:2d}] {k:<22} = {CONFIG[k]}{tag}")
    sel = input("\n  Số thứ tự để sửa (Enter bỏ qua): ").strip()
    if not sel.isdigit():
        return
    idx = int(sel) - 1
    if not (0 <= idx < len(keys)):
        print("  ⚠️  Không hợp lệ."); return
    key = keys[idx]
    val = input(f"  Giá trị mới cho '{key}' (hiện = {CONFIG[key]}): ").strip()
    try:
        if val.lower() in ("true", "false"):
            CONFIG[key] = val.lower() == "true"
        elif "." in val:
            CONFIG[key] = float(val)
        else:
            CONFIG[key] = int(val)
        print(f"  ✅ {key} = {CONFIG[key]}")
    except ValueError:
        print("  ⚠️  Không hợp lệ.")


def show_aim():
    print("""
════════════════════════════════════════════════════════
🎯 AIM TỔNG THỂ CỦA GAME
════════════════════════════════════════════════════════

🎯 AIM 1 — NHẢY CAO:
   - SPACE → nhảy với lực base_jump (mặc định 20.0)
   - CỐ ĐỊNH ở mọi trạng thái (trên đất hay đang bay)
   - flight_jump_mult = 1.0 → KHÔNG boost khi bay
   - Muốn nhảy cao hơn: sửa base_jump (menu 5)

🎯 AIM 2 — CHẠY NHANH CHỈNH TỐC ĐỘ:
   - ↑ : tăng tốc độ (mỗi frame × speed_step)
   - ↓ : giảm tốc độ
   - Giới hạn: speed_min (2.0) ↔ speed_max (20.0)
   - Tốc độ hiệu dụng = base_speed × speed_mult × (bay? ×2.2) × (glide? ×1.3)
   - HUD hiện x{speed_mult} và "Chạy hiệu dụng"

🎯 AIM 3 — BAY XA + LƯỚT:
   - F → chiêu xa: bay 5s + dash 34 px/frame
   - SHIFT → air-dash 24 px/frame (CD 0.8s)
   - Giữ SPACE khi rơi → glide (trọng lực còn 6%)

🎯 AIM 4 — HIỂN THỊ:
   - Tên người chơi trên HUD
   - AIM_HUD hiển thị góc phải trên
   - Watermark tác giả góc dưới

🎯 AIM 5 — GIẢM CHUYỂN ĐỘNG:
   - Bật menu 4 → tắt vệt dash/glide
════════════════════════════════════════════════════════
""")


def main():
    global PLAYER
    print("\n" + "═" * 64)
    print("  🎯 AIM: NHẢY CAO + CHẠY NHANH CHỈNH TỐC ĐỘ + BAY/LƯỚT")
    print("═" * 64)
    n = input("  👉 Tên người chơi (Enter mặc định): ").strip()
    if n:
        PLAYER = n
    pygame.display.set_caption(f"GAME — {PLAYER}")

    while True:
        print_menu()
        c = input("  👉 Chọn (0-6): ").strip()
        if c == "0":
            print(f"  👋 Tạm biệt, 🎮 {PLAYER}!"); break
        elif c == "1":
            print("  🎮 Đang chơi... (ESC về menu)")
            run_game()
            print("  ↩️  Về menu.")
        elif c == "2": change_player()
        elif c == "3": toggle_names()
        elif c == "4": toggle_reduced_motion()
        elif c == "5": edit_config()
        elif c == "6": show_aim()
        else: print("  ⚠️  Không hợp lệ.")

    pygame.quit()
    sys.exit()


if __name__ == "__main__":
    main()
