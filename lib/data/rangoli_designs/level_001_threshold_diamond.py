from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import math
import random


# =============================================================================
# RangRekha
# Level 001 — Threshold Diamond
#
# SINGLE SOURCE OF TRUTH
#
# This file generates:
#
# 1. Finished transparent Rangoli reference
# 2. Transparent gameplay/construction blueprint
#
# Both outputs are generated from the SAME 3x3 geometry.
# =============================================================================


# =============================================================================
# PROJECT PATHS
# =============================================================================

SCRIPT_PATH = Path(__file__).resolve()

# Expected script location:
#
# tools/
#   rangoli/
#     designs/
#       level_001_threshold_diamond.py
#
# Therefore project root is four levels above the file.
PROJECT_ROOT = SCRIPT_PATH.parents[3]

REFERENCE_DIR = (
    PROJECT_ROOT
    / "assets"
    / "images"
    / "rangoli"
    / "references"
)

BLUEPRINT_DIR = (
    PROJECT_ROOT
    / "assets"
    / "images"
    / "rangoli"
    / "blueprints"
)

REFERENCE_FILE = (
    REFERENCE_DIR
    / "level_001_threshold_diamond.png"
)

BLUEPRINT_FILE = (
    BLUEPRINT_DIR
    / "level_001_threshold_diamond_blueprint.png"
)


# =============================================================================
# EXPORT SETTINGS
# =============================================================================

EXPORT_SIZE = 2048

# Render large and downsample for clean anti-aliasing.
SCALE = 4

CANVAS_SIZE = EXPORT_SIZE * SCALE

W = CANVAS_SIZE
H = CANVAS_SIZE

TRANSPARENT = (0, 0, 0, 0)


# =============================================================================
# REFERENCE COLORS
# =============================================================================

# Soft rice-flour white instead of pure digital white.
RICE_WHITE = (248, 244, 236, 255)

RICE_SOFT = (248, 244, 236, 150)

VERMILION = (198, 66, 51, 255)

TURMERIC = (235, 177, 53, 255)

SAFFRON = (229, 125, 45, 255)


# =============================================================================
# BLUEPRINT COLORS
# =============================================================================

BLUEPRINT_PATH = (74, 43, 140, 255)

BLUEPRINT_DOT = (246, 183, 60, 255)

BLUEPRINT_UNUSED_DOT = (119, 109, 130, 145)

BLUEPRINT_ANCHOR = (217, 76, 142, 255)

BLUEPRINT_GUIDE = (74, 43, 140, 70)


# =============================================================================
# LINE SIZES
# =============================================================================

REFERENCE_MAIN_LINE = 23 * SCALE

REFERENCE_DETAIL_LINE = 11 * SCALE

BLUEPRINT_LINE = 15 * SCALE

BLUEPRINT_GUIDE_LINE = 4 * SCALE

BLUEPRINT_DOT_RADIUS = 15 * SCALE

BLUEPRINT_ANCHOR_RADIUS = 24 * SCALE


# =============================================================================
# LEVEL 001 MASTER GEOMETRY
# =============================================================================

GRID_ROWS = 3
GRID_COLUMNS = 3

# Keep the logical dot grid well inside the canvas.
GRID_PADDING = 0.23


def build_grid_points(
    rows: int,
    columns: int,
    padding: float,
):
    """
    Creates normalized grid points.

    IDs follow the same row-major convention used by Flutter:

        1   2   3
        4   5   6
        7   8   9
    """

    points = {}

    dot_id = 1

    usable_width = 1.0 - (padding * 2.0)
    usable_height = 1.0 - (padding * 2.0)

    for row in range(rows):
        if rows == 1:
            y = 0.5
        else:
            y = padding + (
                usable_height * row / (rows - 1)
            )

        for column in range(columns):
            if columns == 1:
                x = 0.5
            else:
                x = padding + (
                    usable_width
                    * column
                    / (columns - 1)
                )

            points[dot_id] = (x, y)

            dot_id += 1

    return points


DOTS = build_grid_points(
    rows=GRID_ROWS,
    columns=GRID_COLUMNS,
    padding=GRID_PADDING,
)


# -----------------------------------------------------------------------------
# Core gameplay path
#
# Flutter Level 001:
#
# 2 → 6 → 8 → 4 → close
# -----------------------------------------------------------------------------

TRACE_PATH = [2, 6, 8, 4]

TRACE_PATH_CLOSED = True

ANCHOR_DOT_ID = 2


# =============================================================================
# GEOMETRY HELPERS
# =============================================================================

def normalized_to_pixel(point):
    """
    Convert normalized 0..1 coordinates into supersampled pixels.
    """

    x, y = point

    return (
        x * W,
        y * H,
    )


def dot_pixel(dot_id):
    return normalized_to_pixel(
        DOTS[dot_id]
    )


def polar(
    cx,
    cy,
    radius,
    angle_degrees,
):
    radians = math.radians(
        angle_degrees
    )

    return (
        cx + radius * math.cos(radians),
        cy + radius * math.sin(radians),
    )


def draw_dot(
    draw,
    point,
    radius,
    fill,
):
    x, y = point

    draw.ellipse(
        (
            x - radius,
            y - radius,
            x + radius,
            y + radius,
        ),
        fill=fill,
    )


def draw_ring(
    draw,
    point,
    outer_radius,
    inner_radius,
    fill,
):
    x, y = point

    draw.ellipse(
        (
            x - outer_radius,
            y - outer_radius,
            x + outer_radius,
            y + outer_radius,
        ),
        fill=fill,
    )

    draw.ellipse(
        (
            x - inner_radius,
            y - inner_radius,
            x + inner_radius,
            y + inner_radius,
        ),
        fill=TRANSPARENT,
    )


def closed_points_from_dot_ids(
    dot_ids,
):
    points = [
        dot_pixel(dot_id)
        for dot_id in dot_ids
    ]

    if points:
        points.append(points[0])

    return points


def draw_polyline(
    draw,
    points,
    color,
    width,
):
    if len(points) < 2:
        return

    draw.line(
        points,
        fill=color,
        width=width,
        joint="curve",
    )


def point_on_segment(
    a,
    b,
    t,
):
    return (
        a[0] + ((b[0] - a[0]) * t),
        a[1] + ((b[1] - a[1]) * t),
    )


# =============================================================================
# ORIGINAL-STYLE RICE FLOUR EFFECT
# =============================================================================

def draw_rice_flour_path(
    image,
    points,
):
    """
    Draw a clean main line plus subtle deterministic powder irregularity.

    The purpose is to avoid a sterile vector appearance while keeping
    the geometry readable enough for gameplay.
    """

    # -------------------------------------------------------------------------
    # Main crisp stroke
    # -------------------------------------------------------------------------

    main_draw = ImageDraw.Draw(image)

    draw_polyline(
        main_draw,
        points,
        RICE_WHITE,
        REFERENCE_MAIN_LINE,
    )

    # -------------------------------------------------------------------------
    # Subtle soft flour halo
    # -------------------------------------------------------------------------

    soft_layer = Image.new(
        "RGBA",
        (W, H),
        TRANSPARENT,
    )

    soft_draw = ImageDraw.Draw(
        soft_layer
    )

    draw_polyline(
        soft_draw,
        points,
        RICE_SOFT,
        REFERENCE_MAIN_LINE
        + (6 * SCALE),
    )

    soft_layer = soft_layer.filter(
        ImageFilter.GaussianBlur(
            radius=2.2 * SCALE
        )
    )

    image.alpha_composite(
        soft_layer
    )

    # Repaint main stroke after the halo.
    main_draw = ImageDraw.Draw(image)

    draw_polyline(
        main_draw,
        points,
        RICE_WHITE,
        REFERENCE_MAIN_LINE,
    )

    # -------------------------------------------------------------------------
    # Rice-flour grain
    # -------------------------------------------------------------------------

    random.seed(1001)

    grain_draw = ImageDraw.Draw(
        image
    )

    for index in range(
        len(points) - 1
    ):
        start = points[index]
        end = points[index + 1]

        dx = end[0] - start[0]
        dy = end[1] - start[1]

        length = math.hypot(
            dx,
            dy,
        )

        if length <= 0:
            continue

        normal_x = -dy / length
        normal_y = dx / length

        grain_count = max(
            18,
            int(
                length
                / (18 * SCALE)
            ),
        )

        for _ in range(
            grain_count
        ):
            t = random.random()

            px, py = point_on_segment(
                start,
                end,
                t,
            )

            offset = random.uniform(
                -13 * SCALE,
                13 * SCALE,
            )

            px += normal_x * offset
            py += normal_y * offset

            radius = random.uniform(
                0.8 * SCALE,
                2.5 * SCALE,
            )

            alpha = random.randint(
                55,
                155,
            )

            draw_dot(
                grain_draw,
                (px, py),
                radius,
                (
                    RICE_WHITE[0],
                    RICE_WHITE[1],
                    RICE_WHITE[2],
                    alpha,
                ),
            )


# =============================================================================
# DECORATIVE REFERENCE DETAILS
# =============================================================================

def draw_center_bindu(
    draw,
):
    center = normalized_to_pixel(
        (0.5, 0.5)
    )

    draw_ring(
        draw,
        center,
        38 * SCALE,
        25 * SCALE,
        RICE_WHITE,
    )

    draw_dot(
        draw,
        center,
        9 * SCALE,
        VERMILION,
    )


def draw_corner_accents(
    draw,
):
    """
    Small isolated accents around the main trace.

    These are decorative finishing marks rather than extra player paths.
    """

    corner_ids = [
        1,
        3,
        7,
        9,
    ]

    corner_colors = [
        TURMERIC,
        VERMILION,
        VERMILION,
        TURMERIC,
    ]

    for dot_id, color in zip(
        corner_ids,
        corner_colors,
    ):
        point = dot_pixel(
            dot_id
        )

        draw_dot(
            draw,
            point,
            9 * SCALE,
            color,
        )

        draw_ring(
            draw,
            point,
            19 * SCALE,
            14 * SCALE,
            RICE_WHITE,
        )


def draw_directional_leaf(
    draw,
    center,
    direction_angle,
):
    """
    Small open rice-flour leaf accent.

    It remains visually secondary so the diamond is still the obvious
    traceable gameplay shape.
    """

    cx, cy = center

    base_radius = 36 * SCALE
    length = 72 * SCALE
    width = 26 * SCALE

    leaf_center = polar(
        cx,
        cy,
        base_radius,
        direction_angle,
    )

    tip = polar(
        leaf_center[0],
        leaf_center[1],
        length,
        direction_angle,
    )

    left = polar(
        leaf_center[0],
        leaf_center[1],
        width,
        direction_angle - 90,
    )

    right = polar(
        leaf_center[0],
        leaf_center[1],
        width,
        direction_angle + 90,
    )

    draw_polyline(
        draw,
        [
            left,
            tip,
            right,
        ],
        RICE_WHITE,
        REFERENCE_DETAIL_LINE,
    )


def draw_outer_leaf_accents(
    draw,
):
    """
    Tiny accents outside the four main diamond vertices.
    """

    # Dot 2 — north
    draw_directional_leaf(
        draw,
        dot_pixel(2),
        -90,
    )

    # Dot 6 — east
    draw_directional_leaf(
        draw,
        dot_pixel(6),
        0,
    )

    # Dot 8 — south
    draw_directional_leaf(
        draw,
        dot_pixel(8),
        90,
    )

    # Dot 4 — west
    draw_directional_leaf(
        draw,
        dot_pixel(4),
        180,
    )


# =============================================================================
# REFERENCE RENDERER
# =============================================================================

def render_reference():
    """
    Render finished transparent Rangoli reference.
    """

    image = Image.new(
        "RGBA",
        (W, H),
        TRANSPARENT,
    )

    # -------------------------------------------------------------------------
    # Main trace path
    # -------------------------------------------------------------------------

    trace_points = closed_points_from_dot_ids(
        TRACE_PATH
    )

    draw_rice_flour_path(
        image,
        trace_points,
    )

    draw = ImageDraw.Draw(
        image
    )

    # -------------------------------------------------------------------------
    # Finishing details
    # -------------------------------------------------------------------------

    draw_center_bindu(
        draw
    )

    draw_corner_accents(
        draw
    )

    draw_outer_leaf_accents(
        draw
    )

    # -------------------------------------------------------------------------
    # Downsample
    # -------------------------------------------------------------------------

    image = image.resize(
        (
            EXPORT_SIZE,
            EXPORT_SIZE,
        ),
        Image.Resampling.LANCZOS,
    )

    return image


# =============================================================================
# BLUEPRINT RENDERER
# =============================================================================

def draw_blueprint_guides(
    draw,
):
    """
    Draw very faint 3x3 guide rows and columns.

    These are development guides only.
    """

    # Horizontal guides
    for row in range(
        GRID_ROWS
    ):
        left_id = (
            row * GRID_COLUMNS
        ) + 1

        right_id = (
            row * GRID_COLUMNS
        ) + GRID_COLUMNS

        draw.line(
            [
                dot_pixel(left_id),
                dot_pixel(right_id),
            ],
            fill=BLUEPRINT_GUIDE,
            width=BLUEPRINT_GUIDE_LINE,
        )

    # Vertical guides
    for column in range(
        GRID_COLUMNS
    ):
        top_id = column + 1

        bottom_id = (
            (GRID_ROWS - 1)
            * GRID_COLUMNS
            + column
            + 1
        )

        draw.line(
            [
                dot_pixel(top_id),
                dot_pixel(bottom_id),
            ],
            fill=BLUEPRINT_GUIDE,
            width=BLUEPRINT_GUIDE_LINE,
        )


def draw_blueprint_dots(
    draw,
):
    """
    Draw all nine construction dots.

    Active path dots are gold.
    Unused construction dots are muted.
    Anchor dot 2 receives a magenta ring.
    """

    trace_dot_ids = set(
        TRACE_PATH
    )

    for dot_id, normalized_point in DOTS.items():
        point = normalized_to_pixel(
            normalized_point
        )

        if dot_id in trace_dot_ids:
            color = BLUEPRINT_DOT
        else:
            color = BLUEPRINT_UNUSED_DOT

        draw_dot(
            draw,
            point,
            BLUEPRINT_DOT_RADIUS,
            color,
        )

    # Anchor dot ring.
    anchor = dot_pixel(
        ANCHOR_DOT_ID
    )

    draw_ring(
        draw,
        anchor,
        BLUEPRINT_ANCHOR_RADIUS,
        BLUEPRINT_ANCHOR_RADIUS
        - (5 * SCALE),
        BLUEPRINT_ANCHOR,
    )


def render_blueprint():
    """
    Render clean transparent construction blueprint.

    This is intentionally not textured.
    """

    image = Image.new(
        "RGBA",
        (W, H),
        TRANSPARENT,
    )

    draw = ImageDraw.Draw(
        image
    )

    # -------------------------------------------------------------------------
    # Construction grid
    # -------------------------------------------------------------------------

    draw_blueprint_guides(
        draw
    )

    # -------------------------------------------------------------------------
    # Exact gameplay path
    # -------------------------------------------------------------------------

    trace_points = closed_points_from_dot_ids(
        TRACE_PATH
    )

    draw_polyline(
        draw,
        trace_points,
        BLUEPRINT_PATH,
        BLUEPRINT_LINE,
    )

    # -------------------------------------------------------------------------
    # Construction dots
    # -------------------------------------------------------------------------

    draw_blueprint_dots(
        draw
    )

    # -------------------------------------------------------------------------
    # Downsample
    # -------------------------------------------------------------------------

    image = image.resize(
        (
            EXPORT_SIZE,
            EXPORT_SIZE,
        ),
        Image.Resampling.LANCZOS,
    )

    return image


# =============================================================================
# SAVE
# =============================================================================

def save_outputs():
    REFERENCE_DIR.mkdir(
        parents=True,
        exist_ok=True,
    )

    BLUEPRINT_DIR.mkdir(
        parents=True,
        exist_ok=True,
    )

    reference = render_reference()

    blueprint = render_blueprint()

    reference.save(
        REFERENCE_FILE
    )

    blueprint.save(
        BLUEPRINT_FILE
    )

    print()
    print(
        "RangRekha Level 001 generated successfully."
    )
    print()

    print(
        "Reference:"
    )
    print(
        REFERENCE_FILE
    )

    print()

    print(
        "Blueprint:"
    )
    print(
        BLUEPRINT_FILE
    )

    print()


# =============================================================================
# MAIN
# =============================================================================

if __name__ == "__main__":
    save_outputs()