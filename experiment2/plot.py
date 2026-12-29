import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
from matplotlib.lines import Line2D

markdown = """
| Compiler | Backend | Flags | Compile (s) | Compile Mem (MB) | Run (s) | Geomean per test | Mean per test | Correctness |
|----------|---------|-------|-------------|------------------|---------|------------------|---------------|-------------|
| gcc | - | -O0 | 0.7492 | 104.6 | 132.3243 | ×2.390 | ×2.662 | OK |
| gcc | - | -O1 | 1.9179 | 126.6 | 57.1304 | ×1.117 | ×1.138 | OK |
| gcc | - | -O2 | 3.6376 | 162.8 | 52.0876 | ×1.036 | ×1.043 | OK |
| gcc | - | -O3 | 4.7691 | 188.6 | 50.558 | ×1.000 | ×1.000 | OK |
| clang | LLVM | -O0 | 0.2342 | 109.5 | 142.2197 | ×2.542 | ×2.882 | OK |
| clang | LLVM | -O1 | 1.1315 | 117.0 | 54.4601 | ×1.057 | ×1.081 | OK |
| clang | LLVM | -O2 | 1.3818 | 119.7 | 51.2017 | ×0.993 | ×1.008 | OK |
| clang | LLVM | -O3 | 1.4313 | 121.3 | 51.0458 | ×0.990 | ×1.004 | OK |
| zig-cc | LLVM | -O3 | 2.9824 | 254.5 | 53.6665 | ×1.033 | ×1.057 | OK |
| tcc | - | (default) | 0.0211 | 6.3 | 147.156 | ×2.593 | ×2.981 | OK |
| cproc | QBE | (default) | 0.2177 | 26.2 | 89.5862 | ×1.547 | ×1.778 | OK |
| antcc | - | -O0 | 0.1145 | 41.4 | 130.4531 | ×2.335 | ×2.630 | OK |
| antcc | - | -O3 | 0.0876 | 10.6 | 73.1984 | ×1.398 | ×1.501 | OK |
| madc | MIR | -O0 | 0.7024 | 145.7 | 119.7528 | ×1.990 | ×2.438 | OK |
| madc | MIR | -O1 | 0.627 | 144.2 | 104.3269 | ×1.706 | ×2.128 | OK |
| madc | MIR | -O2 | 0.7061 | 147.4 | 94.5544 | ×1.501 | ×1.926 | OK |
| mucc | - | -O0 | 0.1731 | 46.4 | 223.9667 | ×3.775 | ×4.530 | OK |
| cppgm | GM | -O0 | 0.1319 | 30.7 | 136.7631 | ×2.302 | ×2.776 | OK |
| cppgm | GM | -O1 | 0.3026 | 33.2 | 56.8982 | ×1.111 | ×1.126 | OK |
| cppgm | GM | -O2 | 0.3634 | 33.0 | 54.2373 | ×1.060 | ×1.076 | OK |
| cppgm | GM | -O3 | 0.4137 | 33.1 | 51.1315 | ×0.981 | ×1.009 | OK |
| ftlc | - | -O0 | 0.0392 | 52.5 | 137.3646 | ×2.363 | ×2.784 | OK |
| ftlc | - | -O3 | 0.0734 | 81.0 | 50.7022 | ×0.955 | ×1.015 | OK |
| badc | - | -O0 | 0.1901 | 55.4 | 136.3844 | ×2.401 | ×2.764 | OK |
| badc | - | -O3 | 0.4873 | 70.2 | 64.6972 | ×1.253 | ×1.296 | OK |
| rcc | - | -O0 | 0.1412 | 99.2 | 227.1628 | ×3.591 | ×4.570 | OK |
| rcc | - | -O1 | 0.1488 | 99.4 | 233.2049 | ×3.689 | ×4.688 | OK |
| rcc | - | -O2 | 0.2837 | 110.1 | 99.9825 | ×1.549 | ×2.047 | OK |
| rcc | - | -O3 | 0.2846 | 110.2 | 100.3506 | ×1.555 | ×2.053 | OK |
| mycc | LLVM | (default) | 0.9879 | 135.1 | 60.6444 | ×1.187 | ×1.217 | OK |
| mycc | LLVM | --final | 1.7765 | 142.0 | 51.9199 | ×1.012 | ×1.029 | OK |
| mycc | C | (default) | 1.5583 | 161.6 | 57.0642 | ×1.095 | ×1.129 | OK |
| mycc | C | --final | 2.0829 | 162.4 | 52.4593 | ×1.011 | ×1.030 | OK |
| mycc | GM | (default) | 0.6089 | 113.1 | 57.9551 | ×1.128 | ×1.145 | OK |
| mycc | GM | --final | 0.7101 | 113.7 | 52.5146 | ×1.007 | ×1.035 | OK |
| mycc | QBE | (default) | 0.5858 | 102.9 | 78.2696 | ×1.461 | ×1.572 | OK |
"""

lines = markdown.strip().split('\n')
data = []
for line in lines[2:]:
    parts = [p.strip() for p in line.split('|') if p.strip()]
    if len(parts) < 6:
        continue
    compiler, backend, flags_str = parts[0], parts[1], parts[2]
    try:
        compile_time = float(parts[3])
        runtime = float(parts[5])
    except ValueError:
        continue
    label_parts = [compiler]
    if backend and backend != '-':
        label_parts.append(backend)
    if flags_str and flags_str != '-':
        label_parts.append(flags_str)
    name = ' '.join(label_parts)
    data.append((name, compile_time, runtime))

def pareto_front(points):
    ordered = sorted(points, key=lambda p: (p[1], p[2]))
    front, best_y = [], float('inf')
    for p in ordered:
        if p[2] < best_y:
            front.append(p)
            best_y = p[2]
    return front

pareto = pareto_front(data)
px = [p[1] for p in pareto]
py = [p[2] for p in pareto]
print('Pareto front:', [n for n, _, _ in pareto])

colors = [
    '#FF6B6B', '#FF8E8E',
    '#FFA07A', '#FFB347',
    '#E74C3C', '#E67E22',
    '#D35400', '#F39C12',
    '#4ECDC4', '#45B7AA',
    '#3AAFA0', '#2E8B7F',
    '#9B59B6', '#A569BD',
    '#B07CC6', '#8E44AD',
    '#2ECC71', '#27AE60',
    '#1ABC9C', '#16A085',
    '#3498DB', '#2980B9',
    '#F1C40F',
]

fig, ax = plt.subplots(figsize=(16, 10), dpi=100)
fig.patch.set_facecolor('#1a1a2e')
ax.set_facecolor('#1a1a2e')

x_coords = [item[1] for item in data]
y_coords = [item[2] for item in data]
labels = [name for name, _, _ in data]

for i, (x, y) in enumerate(zip(x_coords, y_coords)):
    ax.scatter(x, y, c=colors[i % len(colors)], s=110,
               edgecolors='white', linewidth=0.2, zorder=5)

ax.set_yscale('log')

ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda v, _: f'{v:g}'))
ax.yaxis.set_minor_formatter(mticker.NullFormatter())
ax.yaxis.set_major_locator(mticker.FixedLocator([50, 60, 70, 80, 90, 100, 125, 150, 200]))
ax.set_ylim(45, 240)
ax.set_xlim(-0.1, 5)

PARETO_COLOR = '#F1C40F'
ax.plot(px, py, linestyle='--', color=PARETO_COLOR,
        linewidth=1.6, alpha=0.9, zorder=4)
for x, y in zip(px, py):
    ax.scatter(x, y, s=100, facecolors='none',
               edgecolors=PARETO_COLOR, linewidth=2, zorder=5)

for i, (x, y, label) in enumerate(zip(x_coords, y_coords, labels)):
    if i % 4 == 1:
        offset, va = (0, 14), 'bottom'
    else:
        offset, va = (0, -14), 'top'
    ax.annotate(
        label,
        (x, y),
        xytext=offset, textcoords="offset points",
        ha='center', va=va,
        fontsize=8, color='white',
        zorder=6,
    )

ax.set_xlabel('Compile time (seconds)', color='white', fontsize=14)
ax.set_ylabel('Runtime (seconds, log scale)', color='white', fontsize=14)
ax.tick_params(colors='white', labelsize=11)
ax.spines['bottom'].set_color('gray')
ax.spines['left'].set_color('gray')
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.grid(True, alpha=0.15, color='white', which='major')

legend_elements = []
for i, (name, _, _) in enumerate(data):
    legend_elements.append(Line2D([0], [0], marker='o', color='w',
                                  markerfacecolor=colors[i % len(colors)],
                                  markersize=10, label=name))
legend_elements.append(Line2D([0], [0], linestyle='--', color=PARETO_COLOR,
                              linewidth=1.6, label='Pareto front'))

ax.legend(handles=legend_elements, loc='upper right', facecolor='#2d2d44',
          edgecolor='gray', labelcolor='white', fontsize=9, ncol=1)

ax.set_title('C++ compilers on index-cpp benchmark: compile time vs. runtime',
             color='white', fontsize=16, fontweight='bold', pad=25)

plt.tight_layout()
plt.savefig('experiment2_plot1.png', dpi=150, facecolor='#1a1a2e', bbox_inches='tight')
plt.close(fig)