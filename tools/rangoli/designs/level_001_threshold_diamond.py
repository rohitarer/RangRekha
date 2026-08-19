"""
RangRekha
Level 001 — Threshold Diamond
=============================

File:
    tools/rangoli/designs/level_001_threshold_diamond.py

This is the first PRODUCTION Rangoli design.

It replaces the old experimental Level 001 geometry.

Design goals
------------

Level 001 should already look like a small complete Rangoli.

It must NOT feel like:

    "draw a diamond as a tutorial"

Instead, it is a compact threshold Rangoli consisting of:

    - central closed diamond
    - north directional chevron
    - east directional chevron
    - south directional chevron
    - west directional chevron
    - four small corner rice-flour rings
    - one small central rice-flour ring

Gameplay difficulty remains Beginner because:

    - all ten paths are short
    - geometry is strongly symmetrical
    - reverse drawing is allowed
    - snapping/validation can remain forgiving
    - hidden gameplay anchors can be revealed temporarily by Flutter guidance

Cultural positioning
--------------------

This is a tradition-grounded threshold Rangoli adaptation.

It must NOT be presented as:

    - one canonical pan-Indian historic pattern
    - an ancient named design
    - a universally prescribed threshold motif

It uses broadly recognizable auspicious threshold floor-art geometry while
remaining an original RangRekha gameplay composition.

Material
--------

White dry rice-flour only.

The PNG itself has:

    - NO background
    - NO brown floor
    - NO black surface
    - NO forced geru
    - NO colored fill

The app may place the transparent image over a preview surface.

Single-source-of-truth rule
---------------------------

Everything visible is represented here.

The renderer is not allowed to invent:

    - extra petals
    - extra dots
    - extra rings
    - additional arrows
    - decorative color
    - extra flour strokes

Outputs
-------

Running this file generates:

    assets/images/rangoli/references/
        level_001_threshold_diamond.png

    assets/images/rangoli/blueprints/
        level_001_threshold_diamond_blueprint.png

    assets/images/rangoli/thumbnails/
        level_001_threshold_diamond_thumbnail.png

and:

    tools/rangoli/output/json/
        level_001_threshold_diamond.json
"""

from __future__ import annotations

import json
import sys
from pathlib import Path


# =============================================================================
# PROJECT PATH
# =============================================================================

SCRIPT_PATH = Path(__file__).resolve()

# Expected location:
#
# project/
#   tools/
#     rangoli/
#       designs/
#         level_001_threshold_diamond.py
#
# parents[0] = designs
# parents[1] = rangoli
# parents[2] = tools
# parents[3] = project root

PROJECT_ROOT = SCRIPT_PATH.parents[3]

TOOLS_ROOT = PROJECT_ROOT / "tools"


# Make:
#
#     rangoli.core.rangoli_design
#
# importable when this script is executed directly from the project root.

if str(TOOLS_ROOT) not in sys.path:
    sys.path.insert(
        0,
        str(TOOLS_ROOT),
    )


# =============================================================================
# RANGOLI CORE
# =============================================================================

from rangoli.core.rangoli_design import (  # noqa: E402
    ColorRole,
    EvidenceLevel,
    PathPurpose,
    RangoliColor,
    RangoliCulturalContext,
    RangoliDesign,
    RangoliDifficulty,
    RangoliMaterialStyle,
    RangoliPath,
    RangoliRenderProfile,
    RangoliSegment,
    StrokeRole,
    anchor_point,
    control_point,
    cubic_circle_segments,
    line_path,
    make_visible_dot_grid,
)

from rangoli.core.rangoli_renderer import (  # noqa: E402
    RangoliRenderer,
    RenderConfig,
)


# =============================================================================
# DESIGN CONSTANTS
# =============================================================================

LEVEL_ID = 1

SLUG = "threshold_diamond"

NAME = "Threshold Diamond"


# =============================================================================
# COLORS
# =============================================================================

# Level 001 intentionally stays white.
#
# Slight warmth prevents the finished artwork from feeling like a vector
# painted with pure #FFFFFF.

RICE_WHITE = 0xFFF8F4EC


# =============================================================================
# 3×3 GAMEPLAY DOT SYSTEM
# =============================================================================

GRID_ROWS = 3
GRID_COLUMNS = 3

# A relatively compact grid leaves enough outside space for the four
# directional chevrons.
#
# Grid layout:
#
#       dot_01       dot_02       dot_03
#
#
#       dot_04       dot_05       dot_06
#
#
#       dot_07       dot_08       dot_09
#
#
# In the Rangoli:
#
# dot_02 = north diamond vertex
# dot_06 = east diamond vertex
# dot_08 = south diamond vertex
# dot_04 = west diamond vertex
#
# dot_01 / 03 / 07 / 09 become centers of corner ring motifs.
#
# dot_05 establishes the center.

GRID_PADDING = 0.28


# =============================================================================
# CIRCLE CONSTANT
# =============================================================================

# Cubic Bézier approximation constant for one quarter of a circle.

KAPPA = 0.5522847498307936


# =============================================================================
# HELPER — GAMEPLAY RING
# =============================================================================


def make_gameplay_ring_geometry(
    *,
    prefix: str,
    path_id: int,
    cx: float,
    cy: float,
    radius: float,
    draw_order: int,
    stroke_role: StrokeRole = StrokeRole.DETAIL,
) -> tuple[
    tuple,
    RangoliPath,
]:
    """
    Construct one closed player-drawable ring using four cubic Bézier segments.

    The four cardinal ring anchors are interactive but remain hidden from the
    permanent 3×3 visible-dot scaffold. Flutter can reveal them temporarily for
    Beginner guidance without cluttering the board.
    """

    r = radius

    kr = (
        radius
        * KAPPA
    )

    # -------------------------------------------------------------------------
    # Cardinal anchors
    # -------------------------------------------------------------------------

    top_id = f"{prefix}_top"
    right_id = f"{prefix}_right"
    bottom_id = f"{prefix}_bottom"
    left_id = f"{prefix}_left"

    points = [
        anchor_point(
            top_id,
            cx,
            cy - r,
            interactive=True,
            start_candidate=True,
            label=f"{prefix} top",
        ),
        anchor_point(
            right_id,
            cx + r,
            cy,
            interactive=True,
            label=f"{prefix} right",
        ),
        anchor_point(
            bottom_id,
            cx,
            cy + r,
            interactive=True,
            label=f"{prefix} bottom",
        ),
        anchor_point(
            left_id,
            cx - r,
            cy,
            interactive=True,
            label=f"{prefix} left",
        ),
    ]

    # -------------------------------------------------------------------------
    # Top → right controls
    # -------------------------------------------------------------------------

    tr_c1 = f"{prefix}_tr_c1"
    tr_c2 = f"{prefix}_tr_c2"

    points.extend(
        [
            control_point(
                tr_c1,
                cx + kr,
                cy - r,
            ),
            control_point(
                tr_c2,
                cx + r,
                cy - kr,
            ),
        ]
    )

    # -------------------------------------------------------------------------
    # Right → bottom controls
    # -------------------------------------------------------------------------

    rb_c1 = f"{prefix}_rb_c1"
    rb_c2 = f"{prefix}_rb_c2"

    points.extend(
        [
            control_point(
                rb_c1,
                cx + r,
                cy + kr,
            ),
            control_point(
                rb_c2,
                cx + kr,
                cy + r,
            ),
        ]
    )

    # -------------------------------------------------------------------------
    # Bottom → left controls
    # -------------------------------------------------------------------------

    bl_c1 = f"{prefix}_bl_c1"
    bl_c2 = f"{prefix}_bl_c2"

    points.extend(
        [
            control_point(
                bl_c1,
                cx - kr,
                cy + r,
            ),
            control_point(
                bl_c2,
                cx - r,
                cy + kr,
            ),
        ]
    )

    # -------------------------------------------------------------------------
    # Left → top controls
    # -------------------------------------------------------------------------

    lt_c1 = f"{prefix}_lt_c1"
    lt_c2 = f"{prefix}_lt_c2"

    points.extend(
        [
            control_point(
                lt_c1,
                cx - r,
                cy - kr,
            ),
            control_point(
                lt_c2,
                cx - kr,
                cy - r,
            ),
        ]
    )

    # -------------------------------------------------------------------------
    # Canonical circle
    # -------------------------------------------------------------------------

    segments = cubic_circle_segments(
        top=top_id,
        right=right_id,
        bottom=bottom_id,
        left=left_id,

        top_right_c1=tr_c1,
        top_right_c2=tr_c2,

        right_bottom_c1=rb_c1,
        right_bottom_c2=rb_c2,

        bottom_left_c1=bl_c1,
        bottom_left_c2=bl_c2,

        left_top_c1=lt_c1,
        left_top_c2=lt_c2,
    )

    path = RangoliPath(
        id=path_id,
        segments=segments,
        closed=True,
        purpose=PathPurpose.GAMEPLAY,
        required=True,
        reverse_allowed=True,
        stroke_role=stroke_role,
        draw_order=draw_order,
        label=f"{prefix} rice-flour ring",
    )

    return (
        tuple(points),
        path,
    )


# =============================================================================
# HELPER — DIRECTIONAL CHEVRON
# =============================================================================


def make_chevron_geometry(
    *,
    prefix: str,
    path_id: int,
    start: tuple[float, float],
    tip: tuple[float, float],
    end: tuple[float, float],
    control_a: tuple[float, float],
    control_b: tuple[float, float],
    draw_order: int,
) -> tuple[
    tuple,
    RangoliPath,
]:
    """
    Build one slightly softened directional chevron.

    It is intentionally not a perfectly mechanical V.

    Quadratic control points introduce a very small curvature.

    Rice-flour texture then gives the final design its hand-made material
    appearance without changing topology.
    """

    start_id = f"{prefix}_start"
    tip_id = f"{prefix}_tip"
    end_id = f"{prefix}_end"

    control_a_id = f"{prefix}_control_a"
    control_b_id = f"{prefix}_control_b"

    points = (
        anchor_point(
            start_id,
            start[0],
            start[1],

            # Invisible, but gameplay may snap to this geometric start zone.
            interactive=True,

            start_candidate=True,

            label=f"{prefix} start",
        ),

        anchor_point(
            tip_id,
            tip[0],
            tip[1],

            interactive=True,

            label=f"{prefix} tip",
        ),

        anchor_point(
            end_id,
            end[0],
            end[1],

            interactive=True,

            label=f"{prefix} end",
        ),

        control_point(
            control_a_id,
            control_a[0],
            control_a[1],

            label=f"{prefix} first curve control",
        ),

        control_point(
            control_b_id,
            control_b[0],
            control_b[1],

            label=f"{prefix} second curve control",
        ),
    )

    path = RangoliPath(
        id=path_id,

        segments=(
            RangoliSegment.quadratic(
                start_id,
                control_a_id,
                tip_id,
            ),

            RangoliSegment.quadratic(
                tip_id,
                control_b_id,
                end_id,
            ),
        ),

        closed=False,

        purpose=PathPurpose.GAMEPLAY,

        required=True,

        reverse_allowed=True,

        stroke_role=StrokeRole.SECONDARY,

        draw_order=draw_order,

        label=f"{prefix} directional chevron",
    )

    return (
        points,
        path,
    )


# =============================================================================
# BUILD LEVEL 001
# =============================================================================


def build_design() -> RangoliDesign:
    """
    Construct the complete canonical Level 001 design.
    """

    # =========================================================================
    # VISIBLE 3×3 DOT SCAFFOLD
    # =========================================================================

    visible_dots = make_visible_dot_grid(
        rows=GRID_ROWS,
        columns=GRID_COLUMNS,

        padding=GRID_PADDING,

        id_prefix="dot",

        # Any cardinal diamond point is an easy valid visual starting area.
        start_candidate_ids=(
            "dot_02",
            "dot_04",
            "dot_06",
            "dot_08",
        ),
    )

    extra_points = []

    paths = []

    # =========================================================================
    # PATH 1 — CENTRAL DIAMOND
    # =========================================================================

    # This is the strongest visual structure.
    #
    # 3×3 relationship:
    #
    #             dot_02
    #
    #
    #     dot_04          dot_06
    #
    #
    #             dot_08
    #
    # It is intentionally straightforward because this is Level 1.
    #
    # The realism comes from the material renderer, not by corrupting the
    # geometry with random wobble.

    diamond = line_path(
        path_id=1,

        point_ids=(
            "dot_02",
            "dot_06",
            "dot_08",
            "dot_04",
        ),

        closed=True,

        purpose=PathPurpose.GAMEPLAY,

        required=True,

        reverse_allowed=True,

        stroke_role=StrokeRole.PRIMARY,

        draw_order=10,

        label="central threshold diamond",
    )

    paths.append(
        diamond
    )

    # =========================================================================
    # PATH 2 — NORTH CHEVRON
    # =========================================================================

    north_points, north_path = (
        make_chevron_geometry(
            prefix="north_chevron",

            path_id=2,

            start=(
                0.425,
                0.185,
            ),

            tip=(
                0.500,
                0.105,
            ),

            end=(
                0.575,
                0.185,
            ),

            # Slight shoulder softness.
            control_a=(
                0.467,
                0.170,
            ),

            control_b=(
                0.533,
                0.170,
            ),

            draw_order=20,
        )
    )

    extra_points.extend(
        north_points
    )

    paths.append(
        north_path
    )

    # =========================================================================
    # PATH 3 — EAST CHEVRON
    # =========================================================================

    east_points, east_path = (
        make_chevron_geometry(
            prefix="east_chevron",

            path_id=3,

            start=(
                0.815,
                0.425,
            ),

            tip=(
                0.895,
                0.500,
            ),

            end=(
                0.815,
                0.575,
            ),

            control_a=(
                0.830,
                0.467,
            ),

            control_b=(
                0.830,
                0.533,
            ),

            draw_order=21,
        )
    )

    extra_points.extend(
        east_points
    )

    paths.append(
        east_path
    )

    # =========================================================================
    # PATH 4 — SOUTH CHEVRON
    # =========================================================================

    south_points, south_path = (
        make_chevron_geometry(
            prefix="south_chevron",

            path_id=4,

            start=(
                0.575,
                0.815,
            ),

            tip=(
                0.500,
                0.895,
            ),

            end=(
                0.425,
                0.815,
            ),

            control_a=(
                0.533,
                0.830,
            ),

            control_b=(
                0.467,
                0.830,
            ),

            draw_order=22,
        )
    )

    extra_points.extend(
        south_points
    )

    paths.append(
        south_path
    )

    # =========================================================================
    # PATH 5 — WEST CHEVRON
    # =========================================================================

    west_points, west_path = (
        make_chevron_geometry(
            prefix="west_chevron",

            path_id=5,

            start=(
                0.185,
                0.575,
            ),

            tip=(
                0.105,
                0.500,
            ),

            end=(
                0.185,
                0.425,
            ),

            control_a=(
                0.170,
                0.533,
            ),

            control_b=(
                0.170,
                0.467,
            ),

            draw_order=23,
        )
    )

    extra_points.extend(
        west_points
    )

    paths.append(
        west_path
    )

    # =========================================================================
    # PATH 6 — NORTH WEST RING
    # =========================================================================

    nw_points, nw_ring = make_gameplay_ring_geometry(
        prefix="north_west_ring",

        path_id=6,

        # Exactly centered around visible dot_01.
        cx=0.28,
        cy=0.28,

        radius=0.040,

        draw_order=30,
    )

    extra_points.extend(
        nw_points
    )

    paths.append(
        nw_ring
    )

    # =========================================================================
    # PATH 7 — NORTH EAST RING
    # =========================================================================

    ne_points, ne_ring = make_gameplay_ring_geometry(
        prefix="north_east_ring",

        path_id=7,

        cx=0.72,
        cy=0.28,

        radius=0.040,

        draw_order=31,
    )

    extra_points.extend(
        ne_points
    )

    paths.append(
        ne_ring
    )

    # =========================================================================
    # PATH 8 — SOUTH EAST RING
    # =========================================================================

    se_points, se_ring = make_gameplay_ring_geometry(
        prefix="south_east_ring",

        path_id=8,

        cx=0.72,
        cy=0.72,

        radius=0.040,

        draw_order=32,
    )

    extra_points.extend(
        se_points
    )

    paths.append(
        se_ring
    )

    # =========================================================================
    # PATH 9 — SOUTH WEST RING
    # =========================================================================

    sw_points, sw_ring = make_gameplay_ring_geometry(
        prefix="south_west_ring",

        path_id=9,

        cx=0.28,
        cy=0.72,

        radius=0.040,

        draw_order=33,
    )

    extra_points.extend(
        sw_points
    )

    paths.append(
        sw_ring
    )

    # =========================================================================
    # PATH 10 — CENTER RING
    # =========================================================================

    center_points, center_ring = make_gameplay_ring_geometry(
        prefix="center_ring",

        path_id=10,

        # Exactly centered around dot_05.
        cx=0.50,
        cy=0.50,

        # Smaller than the corner accents.
        radius=0.025,

        draw_order=40,

        stroke_role=StrokeRole.DETAIL,
    )

    extra_points.extend(
        center_points
    )

    paths.append(
        center_ring
    )

    # =========================================================================
    # DESIGN
    # =========================================================================

    design = RangoliDesign(
        level_id=LEVEL_ID,

        slug=SLUG,

        name=NAME,

        difficulty=RangoliDifficulty.BEGINNER,

        grid_rows=GRID_ROWS,

        grid_columns=GRID_COLUMNS,

        material_style=(
            RangoliMaterialStyle.RICE_FLOUR
        ),

        cultural_context=RangoliCulturalContext(
            region="Pan-India",

            tradition=(
                "Auspicious Threshold Rangoli-Inspired Geometry"
            ),

            evidence=(
                EvidenceLevel.TRADITION_GROUNDED_ADAPTATION
            ),

            occasion=(
                "Threshold / household welcome context"
            ),

            source_notes=(),

            adaptation_notes=(
                "The use of compact symmetrical threshold floor-art geometry "
                "is tradition-grounded, while this exact diamond, directional "
                "chevron, and ring composition is an original RangRekha game "
                "design. It must not be presented as a canonical named "
                "historic Rangoli."
            ),

            player_facing_description=(
                "A small white threshold Rangoli built around a central "
                "diamond, four directional forms, and five rice-flour rings."
            ),
        ),

        points=(
            *visible_dots,
            *extra_points,
        ),

        paths=tuple(
            paths
        ),

        # ---------------------------------------------------------------------
        # NO COLORING ON LEVEL 001
        # ---------------------------------------------------------------------
        #
        # This is intentional.
        #
        # Coloring is a production capability, not a requirement that every
        # Rangoli must become multicolored.
        #
        # Level 001 establishes the dry white rice-flour visual language.

        fill_regions=(),

        # ---------------------------------------------------------------------
        # NO RENDERER-INVENTED MARKS
        # ---------------------------------------------------------------------
        #
        # All visible geometry is represented as canonical paths.

        marks=(),

        # Metadata palette.
        #
        # The rice-flour renderer already knows how to render white material,
        # but preserving the authored color in metadata helps later export.

        palette=(
            RangoliColor(
                name="rice_white",

                value=RICE_WHITE,

                role=ColorRole.OUTLINE,
            ),
        ),

        # ---------------------------------------------------------------------
        # LEVEL 001 MATERIAL DETAIL
        # ---------------------------------------------------------------------

        render_profile=RangoliRenderProfile(
            # Absolutely no baked surface/background.
            transparent_background=True,

            # Strong enough to remain visible in the small in-game reference
            # card without looking like a digital vector border.
            primary_stroke_width=0.0145,

            # Directional chevrons are a little lighter.
            secondary_stroke_width=0.0115,

            # Rings remain delicate.
            detail_stroke_width=0.0072,

            # Material irregularity is deliberately noticeable, but not so
            # strong that the player cannot understand the expected route.
            organic_irregularity=0.42,

            # Dry flour should have soft dusty edge accumulation.
            edge_softness=0.24,

            # High-frequency pixel grain.
            grain_density=0.60,
        ),

        reward_coins=10,

        design_notes=(
            "First production Rangoli. Keep the composition small and "
            "complete. All ten visible canonical paths are player-drawable. "
            "The permanent scaffold remains nine visible dots; ring and "
            "chevron anchors stay hidden until temporary guidance is needed. "
            "Reference, blueprint and gameplay must remain synchronized."
        ),
    )

    return design


# =============================================================================
# JSON EXPORT
# =============================================================================


def save_canonical_json(
    design: RangoliDesign,
) -> Path:
    """
    Save the canonical design JSON.

    This is not yet the final Dart adapter.

    Later:

        flutter_exporter.py

    will transform this master geometry into the exact structure expected by
    RangoliLevel / RangoliPath in Flutter.
    """

    output_dir = (
        PROJECT_ROOT
        / "tools"
        / "rangoli"
        / "output"
        / "json"
    )

    output_dir.mkdir(
        parents=True,
        exist_ok=True,
    )

    output_file = (
        output_dir
        / "level_001_threshold_diamond.json"
    )

    payload = design.to_json(
        # Sampling provides a useful dense geometry representation for:
        #
        # - future Flutter path validation
        # - debugging
        # - curve comparison
        # - renderer verification
        #
        # It does NOT replace the Bézier master geometry.

        include_sampled_paths=True,

        sampled_steps_per_segment=48,
    )

    with output_file.open(
        "w",
        encoding="utf-8",
    ) as file:
        json.dump(
            payload,
            file,

            ensure_ascii=False,

            indent=2,
        )

        file.write(
            "\n"
        )

    return output_file


# =============================================================================
# PRODUCTION RENDER
# =============================================================================


def generate_outputs(
    design: RangoliDesign,
) -> None:
    """
    Generate all production artifacts for Level 001.
    """

    renderer = RangoliRenderer(
        design,

        RenderConfig(
            # -------------------------------------------------------------
            # FINAL REFERENCE SIZE
            # -------------------------------------------------------------

            output_size=2048,

            # -------------------------------------------------------------
            # PIXEL DETAIL
            # -------------------------------------------------------------
            #
            # Internal canvas:
            #
            #     2048 × 4 = 8192
            #
            # So the renderer creates an 8192×8192 working image and then
            # downsamples it to a clean 2048×2048 transparent PNG.
            #
            # This is intentionally high quality for our first approved
            # production Rangoli.

            supersample=4,

            transparent_background=True,

            curve_steps=56,

            # Stable deterministic powder texture.
            seed_offset=0,

            # Blueprint should show the actual 3×3 construction field.
            blueprint_show_guides=True,

            # Normal production blueprint does not need Bézier controls.
            blueprint_show_controls=False,

            blueprint_show_fill_regions=True,

            enable_material_texture=True,

            enable_edge_dust=True,

            enable_micro_gaps=True,

            thumbnail_size=512,
        ),
    )

    output = renderer.save_all(
        PROJECT_ROOT
    )

    json_file = save_canonical_json(
        design
    )

    print()
    print(
        "=" * 72
    )

    print(
        "RangRekha Level 001 generated successfully"
    )

    print(
        "=" * 72
    )

    print()

    print(
        design.summary()
    )

    print()

    print(
        "Generated files:"
    )

    print()

    print(
        f"Reference : {output.reference}"
    )

    print(
        f"Blueprint : {output.blueprint}"
    )

    print(
        f"Thumbnail : {output.thumbnail}"
    )

    print(
        f"JSON      : {json_file}"
    )

    print()

    print(
        "Material:"
    )

    print(
        "  white dry rice flour"
    )

    print()

    print(
        "Background:"
    )

    print(
        "  transparent"
    )

    print()

    print(
        "Required gameplay paths:"
    )

    print(
        f"  {design.required_path_count}"
    )

    print()

    print(
        "Interactive coloring:"
    )

    print(
        "  no — intentionally disabled for Level 001"
    )

    print()

    print(
        "=" * 72
    )

    print()


# =============================================================================
# MAIN
# =============================================================================


def main() -> None:
    design = build_design()

    # RangoliDesign validates itself during construction.
    #
    # Calling validate() again here is intentional: if this file is later
    # edited during production, the execution entry point always performs an
    # explicit final integrity check before generating assets.

    design.validate()

    generate_outputs(
        design
    )


if __name__ == "__main__":
    main()