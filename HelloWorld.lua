"""
============================================================
AIM (PURPOSE):
- Phân tích lag chuỗi thời gian (2 lag + ACF).
- Giảm 50% đồ họa (chỉ 2 lag, layout 1x3).
- Giảm chuyển động (render tĩnh, không animation).
- Hiển thị tên người khác (credit + watermark).
- Menu tương tác để chọn chức năng.
============================================================
"""

import matplotlib.pyplot as plt
import numpy as np
from statsmodels.graphics.tsaplots import plot_acf

# ===== Giảm chuyển động =====
plt.rcParams['figure.dpi'] = 100
plt.rcParams['animation.html'] = 'none'
plt.rcParams['animation.embed_limit'] = 0
plt.rcParams['axes.grid'] = True
plt.rcParams['grid.alpha'] = 0.35
plt.rcParams['grid.linestyle'] = '--'
plt.rcParams['patch.antialiased'] = False

# ===== Tên người khác =====
AUTHOR = "Nguyễn Văn A"
REVIEWER = "Trần Thị B"
SOURCE = "Nguồn: dữ liệu nội bộ"
SHOW_NAMES = True

# ===== Dữ liệu giả lập =====
np.random.seed(42)
n = 200
t = np.arange(n)
values = 50 + 0.15 * t + 8 * np.sin(2 * np.pi * t / 24) + np.random.normal(0, 3, n)

# ============================================================
# CÁC HÀM CHỨC NĂNG
# ============================================================

def draw_lag_plot(lags=(1, 2)):
    """Vẽ lag plot + ACF (giảm 50% đồ họa)."""
    fig = plt.figure(figsize=(14, 5))
    gs = fig.add_gridspec(1, 3, width_ratios=[1, 1, 1.2])

    for i, lag in enumerate(lags):
        ax = fig.add_subplot(gs[0, i])
        ax.scatter(values[:-lag], values[lag:], alpha=0.6,
                   color='steelblue', edgecolors='navy', s=22)
        ax.set_xlabel(f'y(t-{lag})', fontsize=10)
        ax.set_ylabel(f'y(t)', fontsize=10)
        ax.set_title(f'Lag {lag}', fontsize=12, fontweight='bold')
        lo, hi = values.min(), values.max()
        ax.plot([lo, hi], [lo, hi], 'r--', alpha=0.5, linewidth=1)
        if SHOW_NAMES:
            ax.text(0.02, 0.97, f"👤 {AUTHOR}", transform=ax.transAxes,
                    fontsize=8, va='top', ha='left', color='gray', alpha=0.8)

    ax_acf = fig.add_subplot(gs[0, 2])
    plot_acf(values, lags=30, ax=ax_acf, color='darkorange')
    ax_acf.set_title('ACF', fontsize=12, fontweight='bold')
    if SHOW_NAMES:
        ax_acf.text(0.02, 0.97, f"👤 {REVIEWER}", transform=ax_acf.transAxes,
                    fontsize=8, va='top', ha='left', color='gray', alpha=0.8)

    if SHOW_NAMES:
        fig.text(0.99, 0.01, f"Code: {AUTHOR} | Review: {REVIEWER} | {SOURCE}",
                 fontsize=8, color='gray', ha='right', va='bottom', alpha=0.7)

    plt.suptitle('Lag Plot (giảm 50% lag + reduced motion) & ACF',
                 fontsize=14, fontweight='bold', y=1.02)
    plt.ioff()
    plt.tight_layout(rect=[0, 0.03, 1, 1])
    fig.canvas.draw()
    plt.show()


def draw_time_series():
    """Vẽ chuỗi thời gian gốc."""
    fig, ax = plt.subplots(figsize=(12, 4))
    ax.plot(t, values, color='darkorange', linewidth=1.8, marker='o', markersize=3)
    ax.set_xlabel('Thời gian (t)')
    ax.set_ylabel('Giá trị')
    ax.set_title('Chuỗi thời gian gốc', fontweight='bold')
    if SHOW_NAMES:
        ax.text(0.02, 0.97, f"👤 {AUTHOR}", transform=ax.transAxes,
                fontsize=8, va='top', ha='left', color='gray', alpha=0.8)
    plt.tight_layout()
    plt.show()


def show_stats():
    """In thống kê cơ bản."""
    print("\n📊 THỐNG KÊ CHUỖI THỜI GIAN")
    print(f"  Số điểm     : {len(values)}")
    print(f"  Min / Max   : {values.min():.2f} / {values.max():.2f}")
    print(f"  Mean / Std  : {values.mean():.2f} / {values.std():.2f}")
    for lag in (1, 2, 3):
        corr = np.corrcoef(values[:-lag], values[lag:])[0, 1]
        print(f"  Tự tương quan lag {lag}: {corr:.3f}")


def toggle_names():
    """Bật/tắt hiển thị tên người khác."""
    global SHOW_NAMES
    SHOW_NAMES = not SHOW_NAMES
    print(f"👤 Hiển thị tên: {'BẬT' if SHOW_NAMES else 'TẮT'}")


# ============================================================
# MENU TƯƠNG TÁC
# ============================================================

MENU = """
╔══════════════════════════════════════════╗
║        MENU PHÂN TÍCH LAG               ║
╠══════════════════════════════════════════╣
║  1. Vẽ Lag Plot + ACF (giảm 50% đồ họa)  ║
║  2. Vẽ chuỗi thời gian gốc               ║
║  3. Xem thống kê                         ║
║  4. Bật/tắt hiển thị tên người khác      ║
║  0. Thoát                                ║
╚══════════════════════════════════════════╝
"""

def main():
    while True:
        print(MENU)
        choice = input("👉 Chọn chức năng (0-4): ").strip()

        if choice == '1':
            draw_lag_plot()
        elif choice == '2':
            draw_time_series()
        elif choice == '3':
            show_stats()
        elif choice == '4':
            toggle_names()
        elif choice == '0':
            print("👋 Thoát chương trình.")
            break
        else:
            print("⚠️  Lựa chọn không hợp lệ, thử lại.")


if __name__ == "__main__":
    main()
