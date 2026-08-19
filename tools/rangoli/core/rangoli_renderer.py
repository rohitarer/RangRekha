"""
RangRekha — Production Rangoli Renderer
=======================================

File:
    tools/rangoli/core/rangoli_renderer.py

Purpose
-------

This renderer converts canonical RangoliDesign geometry into production
artwork.

It DOES NOT invent geometry.

The canonical RangoliDesign remains the single source of truth:

    RangoliDesign
        |
        +----> reference PNG
        |
        +----> blueprint PNG
        |
        +----> thumbnail PNG
        |
        +----> future Flutter JSON/SVG export

Production rule
---------------

If a stroke, bindu, ring, fill, petal, or decorative mark is visible in the
finished reference, it must already exist in RangoliDesign.

The renderer may change only MATERIAL APPEARANCE:

    - powder texture
    - rice-flour grain
    - wet rice-paste softness
    - flower-petal texture
    - colored-powder grain
    - tiny hand-made irregularity

It must never change the intended topology.

Background policy
-----------------

Reference PNGs are transparent by default.

For Level 001 specifically:

    - white rice-flour Rangoli
    - transparent background
    - no forced colored background
    - no colored fill unless the canonical Level 001 design explicitly
      contains one

The app itself can place the transparent asset over any preview surface.

Pixel-detail strategy
---------------------

The renderer uses supersampling.

Example:

    requested output:
        2048 x 2048

    supersample:
        3

    internal rendering:
        6144 x 6144

    final:
        downsampled to 2048 x 2048 using LANCZOS

This gives:

    - smoother curves
    - cleaner diagonals
    - better powder particles
    - subpixel-looking edge variation
    - better transparency edges

Material behavior
-----------------

RICE_FLOUR
    Dry white powder.
    Granular edges.
    Small disconnected particles.
    Slight gaps and flour accumulation.

RICE_PASTE
    Smoother white material.
    Denser.
    Less grain.
    Slightly soft wet edge.

COLORED_POWDER
    Dense colored base.
    Fine pigment grains.
    Edge scatter.
    Slight brightness variation.

FLOWER_PETALS
    Region is built using many small petal-like particles.

WHITE_ON_GERU
    White material rendering.
    Background remains transparent unless another layer explicitly supplies
    the geru surface. This project currently keeps Rangoli assets backgroundless.

Blueprint behavior
------------------

Blueprints intentionally contain no material texture.

They show:

    - exact canonical paths
    - visible gameplay dots
    - start candidates
    - optional control points
    - optional fill-region outlines
    - optional construction guides

This makes blueprint/reference comparison reliable.
"""

from __future__ import annotations

from dataclasses import dataclass
from math import atan2, cos, hypot, pi, sin
from pathlib import Path
import random
from typing import Iterable, Sequence

from PIL import (
    Image,
    ImageChops,
    ImageDraw,
    ImageFilter,
)

try:
    from .rangoli_design import (
        MarkType,
        PathPurpose,
        PointRole,
        RangoliColor,
        RangoliDesign,
        RangoliFillRegion,
        RangoliMark,
        RangoliMaterialStyle,
        RangoliPath,
        StrokeRole,
    )
except ImportError:
    # Allows the file to work when core/ is placed directly on sys.path.
    from tools.rangoli.core.rangoli_design import (
        MarkType,
        PathPurpose,
        PointRole,
        RangoliColor,
        RangoliDesign,
        RangoliFillRegion,
        RangoliMark,
        RangoliMaterialStyle,
        RangoliPath,
        StrokeRole,
    )


# =============================================================================
# TYPE ALIASES
# =============================================================================

RGBA = tuple[int, int, int, int]

PixelPoint = tuple[float, float]

NormalizedPoint = tuple[float, float]


# =============================================================================
# PRODUCTION COLORS
# =============================================================================

# Slightly warm rather than digital pure white.
RICE_WHITE: RGBA = (
    248,
    244,
    236,
    255,
)

RICE_HIGHLIGHT: RGBA = (
    255,
    252,
    245,
    255,
)

RICE_SHADOW: RGBA = (
    221,
    215,
    204,
    120,
)

# Blueprint only.
BLUEPRINT_PRIMARY: RGBA = (
    74,
    43,
    140,
    255,
)

BLUEPRINT_SECONDARY: RGBA = (
    217,
    76,
    142,
    255,
)

BLUEPRINT_DOT: RGBA = (
    246,
    183,
    60,
    255,
)

BLUEPRINT_UNUSED_DOT: RGBA = (
    119,
    109,
    130,
    130,
)

BLUEPRINT_CONTROL: RGBA = (
    32,
    199,
    201,
    220,
)

BLUEPRINT_FILL: RGBA = (
    217,
    76,
    142,
    95,
)

BLUEPRINT_GUIDE: RGBA = (
    74,
    43,
    140,
    42,
)

TRANSPARENT: RGBA = (
    0,
    0,
    0,
    0,
)


# =============================================================================
# RENDER CONFIGURATION
# =============================================================================


@dataclass(frozen=True, slots=True)
class RenderConfig:
    """
    Renderer-level production configuration.

    output_size
        Final square PNG size.

    supersample
        Internal render multiplier.

        3 gives excellent production quality without becoming absurdly
        expensive.

        For final store assets you can temporarily use 4.

    transparent_background
        Keep true for RangRekha production Rangoli assets.

    reference_margin
        Protect geometry from touching image edges.

        This does not alter canonical coordinates. It only controls optional
        crop behavior.

    curve_steps
        Sampling resolution for Bézier segments.

    seed_offset
        Keeps procedural material variation deterministic while allowing a
        different material sample if intentionally changed.

    blueprint_show_guides
        Show faint guide grid.

    blueprint_show_controls
        Show Bézier control geometry.

        Usually False for normal blueprint exports and True only while
        debugging a design.

    blueprint_show_fill_regions
        Show fill polygons.

    enable_material_texture
        Disable only for geometry debugging.

    enable_edge_dust
        Enables powder outside the mathematical centerline.

    enable_micro_gaps
        Creates tiny flour gaps in dry powder strokes.

    thumbnail_size
        Default level-selection thumbnail.
    """

    output_size: int = 2048

    supersample: int = 3

    transparent_background: bool = True

    reference_margin: float = 0.04

    curve_steps: int = 42

    seed_offset: int = 0

    blueprint_show_guides: bool = True

    blueprint_show_controls: bool = False

    blueprint_show_fill_regions: bool = True

    enable_material_texture: bool = True

    enable_edge_dust: bool = True

    enable_micro_gaps: bool = True

    thumbnail_size: int = 512

    def __post_init__(self) -> None:
        if self.output_size < 128:
            raise ValueError(
                "output_size should be at least 128 pixels."
            )

        if not 1 <= self.supersample <= 6:
            raise ValueError(
                "supersample must be between 1 and 6."
            )

        if not 0.0 <= self.reference_margin < 0.25:
            raise ValueError(
                "reference_margin must be in 0..0.25."
            )

        if self.curve_steps < 8:
            raise ValueError(
                "curve_steps should be >= 8."
            )

        if self.thumbnail_size < 32:
            raise ValueError(
                "thumbnail_size should be >= 32."
            )


# =============================================================================
# OUTPUT RESULT
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliRenderOutput:
    """
    Paths created by save_all().
    """

    reference: Path
    blueprint: Path
    thumbnail: Path


# =============================================================================
# COLOR HELPERS
# =============================================================================


def argb_to_rgba(
    value: int,
) -> RGBA:
    """
    Convert Flutter-style 0xAARRGGBB integer to Pillow RGBA.
    """

    alpha = (
        value >> 24
    ) & 0xFF

    red = (
        value >> 16
    ) & 0xFF

    green = (
        value >> 8
    ) & 0xFF

    blue = value & 0xFF

    return (
        red,
        green,
        blue,
        alpha,
    )


def with_alpha(
    color: RGBA,
    alpha: int,
) -> RGBA:
    return (
        color[0],
        color[1],
        color[2],
        max(
            0,
            min(
                255,
                alpha,
            ),
        ),
    )


def shift_rgb(
    color: RGBA,
    amount: int,
    *,
    alpha: int | None = None,
) -> RGBA:
    """
    Brighten/darken one RGBA color.
    """

    return (
        max(
            0,
            min(
                255,
                color[0] + amount,
            ),
        ),
        max(
            0,
            min(
                255,
                color[1] + amount,
            ),
        ),
        max(
            0,
            min(
                255,
                color[2] + amount,
            ),
        ),
        (
            color[3]
            if alpha is None
            else max(
                0,
                min(
                    255,
                    alpha,
                ),
            )
        ),
    )


# =============================================================================
# GEOMETRY HELPERS
# =============================================================================


def lerp(
    a: float,
    b: float,
    t: float,
) -> float:
    return a + (
        (
            b - a
        )
        * t
    )


def lerp_point(
    a: PixelPoint,
    b: PixelPoint,
    t: float,
) -> PixelPoint:
    return (
        lerp(
            a[0],
            b[0],
            t,
        ),
        lerp(
            a[1],
            b[1],
            t,
        ),
    )


def polyline_length(
    points: Sequence[PixelPoint],
) -> float:
    total = 0.0

    for a, b in zip(
        points,
        points[1:],
    ):
        total += hypot(
            b[0] - a[0],
            b[1] - a[1],
        )

    return total


def point_on_polyline(
    points: Sequence[PixelPoint],
    distance: float,
) -> tuple[
    PixelPoint,
    PixelPoint,
]:
    """
    Returns:

        point
        tangent

    at the requested distance along a polyline.
    """

    if len(points) < 2:
        raise ValueError(
            "Polyline needs at least two points."
        )

    remaining = max(
        0.0,
        distance,
    )

    for a, b in zip(
        points,
        points[1:],
    ):
        dx = b[0] - a[0]
        dy = b[1] - a[1]

        length = hypot(
            dx,
            dy,
        )

        if length <= 1e-8:
            continue

        if remaining <= length:
            t = remaining / length

            point = lerp_point(
                a,
                b,
                t,
            )

            tangent = (
                dx / length,
                dy / length,
            )

            return (
                point,
                tangent,
            )

        remaining -= length

    a = points[-2]
    b = points[-1]

    dx = b[0] - a[0]
    dy = b[1] - a[1]

    length = max(
        1e-8,
        hypot(
            dx,
            dy,
        ),
    )

    return (
        b,
        (
            dx / length,
            dy / length,
        ),
    )


# =============================================================================
# RENDERER
# =============================================================================


class RangoliRenderer:
    """
    Production renderer for a single canonical RangoliDesign.

    One instance should normally render:

        reference
        blueprint
        thumbnail

    from the exact same design object.
    """

    def __init__(
        self,
        design: RangoliDesign,
        config: RenderConfig | None = None,
    ) -> None:
        self.design = design

        self.config = (
            config
            if config is not None
            else RenderConfig()
        )

        self.work_size = (
            self.config.output_size
            * self.config.supersample
        )

        # Deterministic visual texture.
        #
        # Running the generator twice gives the same flour grains.
        self.base_seed = (
            (
                design.level_id
                * 1_000_003
            )
            + self.config.seed_offset
        )

    # =========================================================================
    # COORDINATES
    # =========================================================================

    def normalized_to_pixel(
        self,
        point: NormalizedPoint,
    ) -> PixelPoint:
        return (
            point[0]
            * self.work_size,
            point[1]
            * self.work_size,
        )

    def point_pixel(
        self,
        point_id: str,
    ) -> PixelPoint:
        point = self.design.point(
            point_id
        )

        return self.normalized_to_pixel(
            (
                point.x,
                point.y,
            )
        )

    # =========================================================================
    # CANVAS
    # =========================================================================

    def _new_canvas(
        self,
    ) -> Image.Image:
        """
        Production assets currently remain transparent.
        """

        return Image.new(
            "RGBA",
            (
                self.work_size,
                self.work_size,
            ),
            TRANSPARENT,
        )

    def _new_mask(
        self,
    ) -> Image.Image:
        return Image.new(
            "L",
            (
                self.work_size,
                self.work_size,
            ),
            0,
        )

    # =========================================================================
    # MAIN REFERENCE
    # =========================================================================

    def render_reference(
        self,
    ) -> Image.Image:
        """
        Render the finished Rangoli artwork.

        Order:

            1. fill regions
            2. linework
            3. explicit marks
            4. downsample

        No renderer-invented decorations are permitted.
        """

        canvas = self._new_canvas()

        # ---------------------------------------------------------------------
        # COLOR / MATERIAL FILLS
        # ---------------------------------------------------------------------

        for region in sorted(
            self.design.fill_regions,
            key=lambda item: (
                item.fill_order,
                item.id,
            ),
        ):
            self._render_fill_region(
                canvas,
                region,
            )

        # ---------------------------------------------------------------------
        # CANONICAL VISIBLE PATHS
        # ---------------------------------------------------------------------

        for path in self.design.reference_paths:
            self._render_reference_path(
                canvas,
                path,
            )

        # ---------------------------------------------------------------------
        # EXPLICIT STATIC MARKS
        # ---------------------------------------------------------------------

        for mark in sorted(
            self.design.marks,
            key=lambda item: (
                item.draw_order,
                item.id,
            ),
        ):
            self._render_reference_mark(
                canvas,
                mark,
            )

        return self._downsample(
            canvas
        )

    # =========================================================================
    # PATH SAMPLING
    # =========================================================================

    def _sample_path_pixels(
        self,
        path: RangoliPath,
    ) -> list[PixelPoint]:
        normalized = path.sampled_points(
            self.design.point_map,
            steps_per_segment=(
                self.config.curve_steps
            ),
        )

        return [
            self.normalized_to_pixel(
                point
            )
            for point in normalized
        ]

    # =========================================================================
    # STROKE WIDTH
    # =========================================================================

    def _stroke_width_normalized(
        self,
        role: StrokeRole,
    ) -> float:
        profile = (
            self.design.render_profile
        )

        if role is StrokeRole.PRIMARY:
            return (
                profile.primary_stroke_width
            )

        if role is StrokeRole.SECONDARY:
            return (
                profile.secondary_stroke_width
            )

        if role is StrokeRole.DETAIL:
            return (
                profile.detail_stroke_width
            )

        return (
            profile.detail_stroke_width
        )

    def _stroke_width_px(
        self,
        role: StrokeRole,
    ) -> int:
        normalized = (
            self._stroke_width_normalized(
                role
            )
        )

        return max(
            2,
            round(
                normalized
                * self.work_size
            ),
        )

    # =========================================================================
    # DEFAULT LINE COLOR
    # =========================================================================

    def _find_palette_color(
        self,
        *,
        preferred_names: Iterable[str] = (),
    ) -> RGBA | None:
        wanted = {
            name.lower()
            for name in preferred_names
        }

        for color in self.design.palette:
            if (
                color.name.lower()
                in wanted
            ):
                return argb_to_rgba(
                    color.value
                )

        return None

    def _default_path_color(
        self,
    ) -> RGBA:
        material = (
            self.design.material_style
        )

        if material in (
            RangoliMaterialStyle.RICE_FLOUR,
            RangoliMaterialStyle.RICE_PASTE,
            RangoliMaterialStyle.WHITE_ON_GERU,
        ):
            return RICE_WHITE

        # Pookkalam linework normally should not pretend to be a rice-flour
        # outline. Prefer an authored palette color.
        if material is RangoliMaterialStyle.FLOWER_PETALS:
            if self.design.palette:
                return argb_to_rgba(
                    self.design.palette[0].value
                )

            return (
                246,
                183,
                60,
                255,
            )

        # Colored powder.
        if self.design.palette:
            return argb_to_rgba(
                self.design.palette[0].value
            )

        # Safe fallback.
        return RICE_WHITE

    # =========================================================================
    # PATH MATERIAL RENDERING
    # =========================================================================

    def _render_reference_path(
        self,
        canvas: Image.Image,
        path: RangoliPath,
    ) -> None:
        points = (
            self._sample_path_pixels(
                path
            )
        )

        if len(points) < 2:
            return

        width = self._stroke_width_px(
            path.stroke_role
        )

        material = (
            self.design.material_style
        )

        if not self.config.enable_material_texture:
            self._paint_clean_path(
                canvas,
                points,
                self._default_path_color(),
                width,
            )

            return

        if material is RangoliMaterialStyle.RICE_FLOUR:
            self._paint_rice_flour_path(
                canvas,
                points,
                width,
                seed=(
                    self.base_seed
                    + path.id * 1009
                ),
            )

            return

        if material is RangoliMaterialStyle.RICE_PASTE:
            self._paint_rice_paste_path(
                canvas,
                points,
                width,
                seed=(
                    self.base_seed
                    + path.id * 1013
                ),
            )

            return

        if material is RangoliMaterialStyle.WHITE_ON_GERU:
            # Background remains transparent.
            #
            # The physical "geru" surface can be supplied by the game UI if
            # desired, but the asset itself remains backgroundless.
            self._paint_rice_paste_path(
                canvas,
                points,
                width,
                seed=(
                    self.base_seed
                    + path.id * 1019
                ),
                color=RICE_WHITE,
            )

            return

        if material is RangoliMaterialStyle.COLORED_POWDER:
            self._paint_colored_powder_path(
                canvas,
                points,
                width,
                color=self._default_path_color(),
                seed=(
                    self.base_seed
                    + path.id * 1021
                ),
            )

            return

        if material is RangoliMaterialStyle.FLOWER_PETALS:
            self._paint_flower_path(
                canvas,
                points,
                width,
                color=self._default_path_color(),
                seed=(
                    self.base_seed
                    + path.id * 1031
                ),
            )

            return

        self._paint_clean_path(
            canvas,
            points,
            self._default_path_color(),
            width,
        )

    # =========================================================================
    # CLEAN VECTOR PATH
    # =========================================================================

    def _paint_clean_path(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        color: RGBA,
        width: int,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        draw.line(
            points,
            fill=color,
            width=width,
            joint="curve",
        )

    # =========================================================================
    # PATH MASK
    # =========================================================================

    def _build_path_mask(
        self,
        points: Sequence[PixelPoint],
        width: int,
    ) -> Image.Image:
        mask = self._new_mask()

        draw = ImageDraw.Draw(
            mask
        )

        draw.line(
            points,
            fill=255,
            width=width,
            joint="curve",
        )

        return mask

    # =========================================================================
    # MASK COMPOSITING
    # =========================================================================

    def _composite_color_mask(
        self,
        canvas: Image.Image,
        color: RGBA,
        mask: Image.Image,
        *,
        opacity: float = 1.0,
    ) -> None:
        opacity = max(
            0.0,
            min(
                1.0,
                opacity,
            ),
        )

        layer = Image.new(
            "RGBA",
            canvas.size,
            color,
        )

        if opacity < 1.0:
            mask = mask.point(
                lambda value: round(
                    value
                    * opacity
                )
            )

        # Respect source alpha as well.
        if color[3] < 255:
            source_alpha = (
                color[3]
                / 255.0
            )

            mask = mask.point(
                lambda value: round(
                    value
                    * source_alpha
                )
            )

        layer.putalpha(
            mask
        )

        canvas.alpha_composite(
            layer
        )

    # =========================================================================
    # DRY RICE FLOUR
    # =========================================================================

    def _paint_rice_flour_path(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        width: int,
        *,
        seed: int,
    ) -> None:
        """
        High-detail dry rice-flour stroke.

        This is particularly important for Level 001.

        Visual construction:

            blurred powder footprint
                +
            dense central flour line
                +
            tiny negative gaps
                +
            bright flour clumps
                +
            edge particles
                +
            very faint outside dust

        The mathematical path remains unchanged.
        """

        rng = random.Random(
            seed
        )

        profile = (
            self.design.render_profile
        )

        # ---------------------------------------------------------------------
        # 1. Main mask
        # ---------------------------------------------------------------------

        main_mask = self._build_path_mask(
            points,
            width,
        )

        # ---------------------------------------------------------------------
        # 2. Very subtle powder footprint
        # ---------------------------------------------------------------------

        softness_px = max(
            1.0,
            width
            * (
                0.035
                + (
                    profile.edge_softness
                    * 0.07
                )
            ),
        )

        halo_mask = main_mask.filter(
            ImageFilter.GaussianBlur(
                radius=softness_px
            )
        )

        self._composite_color_mask(
            canvas,
            with_alpha(
                RICE_SHADOW,
                45,
            ),
            halo_mask,
            opacity=0.42,
        )

        # ---------------------------------------------------------------------
        # 3. Micro gaps
        # ---------------------------------------------------------------------

        if (
            self.config.enable_micro_gaps
            and profile.organic_irregularity > 0
        ):
            gap_draw = ImageDraw.Draw(
                main_mask
            )

            length = polyline_length(
                points
            )

            gap_count = int(
                length
                * (
                    0.002
                    + (
                        profile.organic_irregularity
                        * 0.004
                    )
                )
            )

            gap_count = min(
                gap_count,
                900,
            )

            for _ in range(
                gap_count
            ):
                distance = rng.uniform(
                    0.0,
                    max(
                        0.1,
                        length,
                    ),
                )

                (
                    position,
                    tangent,
                ) = point_on_polyline(
                    points,
                    distance,
                )

                normal = (
                    -tangent[1],
                    tangent[0],
                )

                offset = rng.gauss(
                    0.0,
                    width * 0.18,
                )

                x = (
                    position[0]
                    + normal[0]
                    * offset
                )

                y = (
                    position[1]
                    + normal[1]
                    * offset
                )

                radius = rng.uniform(
                    max(
                        0.7,
                        self.config.supersample
                        * 0.35,
                    ),
                    max(
                        1.2,
                        self.config.supersample
                        * 1.6,
                    ),
                )

                # Most gaps are partial, not transparent holes.
                darkness = rng.randint(
                    30,
                    150,
                )

                gap_draw.ellipse(
                    (
                        x - radius,
                        y - radius,
                        x + radius,
                        y + radius,
                    ),
                    fill=darkness,
                )

        # ---------------------------------------------------------------------
        # 4. Dense flour body
        # ---------------------------------------------------------------------

        self._composite_color_mask(
            canvas,
            RICE_WHITE,
            main_mask,
            opacity=0.97,
        )

        # ---------------------------------------------------------------------
        # 5. Fine flour grains
        # ---------------------------------------------------------------------

        self._scatter_path_particles(
            canvas,
            points,
            width,
            seed=seed + 17,
            base_color=RICE_WHITE,
            highlight_color=RICE_HIGHLIGHT,
            density=(
                0.50
                + profile.grain_density
                * 0.85
            ),
            outer_spread=0.72,
            min_radius=0.30,
            max_radius=1.70,
            min_alpha=38,
            max_alpha=185,
        )

        # ---------------------------------------------------------------------
        # 6. Larger flour clumps
        # ---------------------------------------------------------------------

        self._scatter_path_particles(
            canvas,
            points,
            width,
            seed=seed + 31,
            base_color=RICE_WHITE,
            highlight_color=RICE_HIGHLIGHT,
            density=0.12,
            outer_spread=0.38,
            min_radius=1.0,
            max_radius=3.2,
            min_alpha=45,
            max_alpha=145,
        )

        # ---------------------------------------------------------------------
        # 7. Outside edge dust
        # ---------------------------------------------------------------------

        if self.config.enable_edge_dust:
            self._scatter_path_particles(
                canvas,
                points,
                width,
                seed=seed + 43,
                base_color=RICE_WHITE,
                highlight_color=RICE_WHITE,
                density=0.11,
                outer_spread=1.35,
                min_radius=0.25,
                max_radius=1.10,
                min_alpha=18,
                max_alpha=78,
            )

    # =========================================================================
    # RICE PASTE
    # =========================================================================

    def _paint_rice_paste_path(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        width: int,
        *,
        seed: int,
        color: RGBA = RICE_WHITE,
    ) -> None:
        """
        Wet rice paste is smoother and denser than dry rice flour.
        """

        mask = self._build_path_mask(
            points,
            width,
        )

        soft = mask.filter(
            ImageFilter.GaussianBlur(
                radius=max(
                    1.0,
                    width * 0.055,
                )
            )
        )

        self._composite_color_mask(
            canvas,
            with_alpha(
                color,
                95,
            ),
            soft,
            opacity=0.32,
        )

        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.98,
        )

        # Very restrained paste irregularity.
        self._scatter_path_particles(
            canvas,
            points,
            width,
            seed=seed,
            base_color=color,
            highlight_color=shift_rgb(
                color,
                7,
            ),
            density=0.12,
            outer_spread=0.34,
            min_radius=0.35,
            max_radius=1.30,
            min_alpha=22,
            max_alpha=95,
        )

    # =========================================================================
    # COLORED POWDER PATH
    # =========================================================================

    def _paint_colored_powder_path(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        width: int,
        *,
        color: RGBA,
        seed: int,
    ) -> None:
        mask = self._build_path_mask(
            points,
            width,
        )

        soft = mask.filter(
            ImageFilter.GaussianBlur(
                radius=max(
                    1.0,
                    width * 0.045,
                )
            )
        )

        self._composite_color_mask(
            canvas,
            with_alpha(
                color,
                90,
            ),
            soft,
            opacity=0.35,
        )

        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.96,
        )

        self._scatter_path_particles(
            canvas,
            points,
            width,
            seed=seed,
            base_color=shift_rgb(
                color,
                -10,
            ),
            highlight_color=shift_rgb(
                color,
                14,
            ),
            density=0.55,
            outer_spread=0.86,
            min_radius=0.28,
            max_radius=1.60,
            min_alpha=30,
            max_alpha=160,
        )

    # =========================================================================
    # FLOWER PATH
    # =========================================================================

    def _paint_flower_path(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        width: int,
        *,
        color: RGBA,
        seed: int,
    ) -> None:
        """
        Pookkalam should not look like painted powder.

        For line-like floral geometry, place overlapping tiny petal marks
        along the authored path.
        """

        rng = random.Random(
            seed
        )

        total = polyline_length(
            points
        )

        spacing = max(
            3.0 * self.config.supersample,
            width * 0.26,
        )

        count = max(
            2,
            int(
                total / spacing
            ),
        )

        for index in range(
            count + 1
        ):
            distance = (
                total
                * index
                / max(
                    1,
                    count,
                )
            )

            (
                position,
                tangent,
            ) = point_on_polyline(
                points,
                distance,
            )

            angle = atan2(
                tangent[1],
                tangent[0],
            )

            angle += rng.uniform(
                -0.18,
                0.18,
            )

            self._draw_petal_stamp(
                canvas,
                center=position,
                angle=angle,
                color=(
                    shift_rgb(
                        color,
                        rng.randint(
                            -8,
                            8,
                        ),
                    )
                ),
                length=max(
                    4,
                    width * 0.54,
                ),
                width=max(
                    3,
                    width * 0.29,
                ),
                alpha=rng.randint(
                    190,
                    255,
                ),
            )

    # =========================================================================
    # PATH PARTICLE FIELD
    # =========================================================================

    def _scatter_path_particles(
        self,
        canvas: Image.Image,
        points: Sequence[PixelPoint],
        width: int,
        *,
        seed: int,
        base_color: RGBA,
        highlight_color: RGBA,
        density: float,
        outer_spread: float,
        min_radius: float,
        max_radius: float,
        min_alpha: int,
        max_alpha: int,
    ) -> None:
        if len(points) < 2:
            return

        rng = random.Random(
            seed
        )

        total = polyline_length(
            points
        )

        # Pixel-aware particle amount.
        #
        # At 2048px final / 3x supersampling this creates hundreds to thousands
        # of tiny grains depending on the stroke length.
        count = int(
            total
            * density
            * 0.13
        )

        count = max(
            12,
            min(
                count,
                9000,
            ),
        )

        draw = ImageDraw.Draw(
            canvas
        )

        unit = (
            self.config.supersample
        )

        for _ in range(
            count
        ):
            distance = rng.uniform(
                0.0,
                max(
                    total,
                    0.01,
                ),
            )

            (
                position,
                tangent,
            ) = point_on_polyline(
                points,
                distance,
            )

            normal = (
                -tangent[1],
                tangent[0],
            )

            spread = (
                width
                * outer_spread
            )

            offset = rng.gauss(
                0.0,
                spread * 0.34,
            )

            x = (
                position[0]
                + normal[0]
                * offset
            )

            y = (
                position[1]
                + normal[1]
                * offset
            )

            radius = rng.uniform(
                min_radius * unit,
                max_radius * unit,
            )

            color_mix = rng.random()

            if color_mix < 0.22:
                source = (
                    highlight_color
                )
            else:
                source = (
                    base_color
                )

            alpha = rng.randint(
                min_alpha,
                max_alpha,
            )

            particle_color = (
                source[0],
                source[1],
                source[2],
                alpha,
            )

            draw.ellipse(
                (
                    x - radius,
                    y - radius,
                    x + radius,
                    y + radius,
                ),
                fill=particle_color,
            )

    # =========================================================================
    # FILL REGION MASK
    # =========================================================================

    def _build_fill_mask(
        self,
        region: RangoliFillRegion,
    ) -> Image.Image:
        mask = self._new_mask()

        draw = ImageDraw.Draw(
            mask
        )

        outer = [
            self.point_pixel(
                point_id
            )
            for point_id
            in region.outer_boundary
        ]

        draw.polygon(
            outer,
            fill=255,
        )

        for hole in region.holes:
            hole_points = [
                self.point_pixel(
                    point_id
                )
                for point_id
                in hole
            ]

            draw.polygon(
                hole_points,
                fill=0,
            )

        return mask

    # =========================================================================
    # FILL REGION RENDERING
    # =========================================================================

    def _render_fill_region(
        self,
        canvas: Image.Image,
        region: RangoliFillRegion,
    ) -> None:
        material = (
            self.design.material_style
        )

        color = argb_to_rgba(
            region.target_color
        )

        mask = self._build_fill_mask(
            region
        )

        seed = (
            self.base_seed
            + region.id * 8191
        )

        if not self.config.enable_material_texture:
            self._composite_color_mask(
                canvas,
                color,
                mask,
                opacity=0.95,
            )

            return

        if material is RangoliMaterialStyle.COLORED_POWDER:
            self._paint_colored_powder_fill(
                canvas,
                mask,
                color,
                seed=seed,
            )

            return

        if material is RangoliMaterialStyle.FLOWER_PETALS:
            self._paint_flower_fill(
                canvas,
                mask,
                color,
                seed=seed,
            )

            return

        if material is RangoliMaterialStyle.RICE_PASTE:
            self._paint_rice_paste_fill(
                canvas,
                mask,
                color,
                seed=seed,
            )

            return

        if material is RangoliMaterialStyle.RICE_FLOUR:
            self._paint_rice_flour_fill(
                canvas,
                mask,
                color,
                seed=seed,
            )

            return

        if material is RangoliMaterialStyle.WHITE_ON_GERU:
            self._paint_rice_paste_fill(
                canvas,
                mask,
                RICE_WHITE,
                seed=seed,
            )

            return

        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.95,
        )

    # =========================================================================
    # COLORED POWDER FILL
    # =========================================================================

    def _paint_colored_powder_fill(
        self,
        canvas: Image.Image,
        mask: Image.Image,
        color: RGBA,
        *,
        seed: int,
    ) -> None:
        """
        Dense colored powder region.

        Designed to remain vivid when scaled down inside the app.
        """

        # Soft pigment footprint.
        soft = mask.filter(
            ImageFilter.GaussianBlur(
                radius=(
                    1.8
                    * self.config.supersample
                )
            )
        )

        self._composite_color_mask(
            canvas,
            with_alpha(
                color,
                80,
            ),
            soft,
            opacity=0.30,
        )

        # Dense base.
        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.92,
        )

        # Pigment texture.
        self._scatter_inside_mask(
            canvas,
            mask,
            seed=seed,
            base_color=shift_rgb(
                color,
                -14,
            ),
            highlight_color=shift_rgb(
                color,
                16,
            ),
            density=1.0,
            min_radius=0.30,
            max_radius=1.70,
            min_alpha=24,
            max_alpha=145,
        )

    # =========================================================================
    # RICE FLOUR FILL
    # =========================================================================

    def _paint_rice_flour_fill(
        self,
        canvas: Image.Image,
        mask: Image.Image,
        color: RGBA,
        *,
        seed: int,
    ) -> None:
        base = (
            RICE_WHITE
            if color[3] == 0
            else color
        )

        self._composite_color_mask(
            canvas,
            base,
            mask,
            opacity=0.88,
        )

        self._scatter_inside_mask(
            canvas,
            mask,
            seed=seed,
            base_color=RICE_WHITE,
            highlight_color=RICE_HIGHLIGHT,
            density=0.65,
            min_radius=0.25,
            max_radius=1.50,
            min_alpha=22,
            max_alpha=130,
        )

    # =========================================================================
    # RICE PASTE FILL
    # =========================================================================

    def _paint_rice_paste_fill(
        self,
        canvas: Image.Image,
        mask: Image.Image,
        color: RGBA,
        *,
        seed: int,
    ) -> None:
        soft = mask.filter(
            ImageFilter.GaussianBlur(
                radius=(
                    1.1
                    * self.config.supersample
                )
            )
        )

        self._composite_color_mask(
            canvas,
            with_alpha(
                color,
                100,
            ),
            soft,
            opacity=0.22,
        )

        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.94,
        )

        self._scatter_inside_mask(
            canvas,
            mask,
            seed=seed,
            base_color=color,
            highlight_color=shift_rgb(
                color,
                7,
            ),
            density=0.12,
            min_radius=0.25,
            max_radius=1.10,
            min_alpha=16,
            max_alpha=70,
        )

    # =========================================================================
    # FLOWER PETAL FILL
    # =========================================================================

    def _paint_flower_fill(
        self,
        canvas: Image.Image,
        mask: Image.Image,
        color: RGBA,
        *,
        seed: int,
    ) -> None:
        """
        Pookkalam fill.

        Instead of pretending flower petals are colored powder, this places
        overlapping petal stamps inside the canonical fill region.
        """

        rng = random.Random(
            seed
        )

        bbox = mask.getbbox()

        if bbox is None:
            return

        x0, y0, x1, y1 = bbox

        area = max(
            1,
            (
                x1 - x0
            )
            * (
                y1 - y0
            ),
        )

        # Barely visible underlayer prevents accidental transparent holes
        # between petals after downsampling.
        self._composite_color_mask(
            canvas,
            with_alpha(
                color,
                80,
            ),
            mask,
            opacity=0.16,
        )

        petal_area = (
            90
            * (
                self.config.supersample
                ** 2
            )
        )

        desired = int(
            area
            / max(
                1,
                petal_area,
            )
        )

        desired = max(
            120,
            min(
                desired,
                7000,
            ),
        )

        accepted = 0

        attempts = 0

        max_attempts = (
            desired
            * 10
        )

        while (
            accepted < desired
            and attempts < max_attempts
        ):
            attempts += 1

            x = rng.uniform(
                x0,
                x1,
            )

            y = rng.uniform(
                y0,
                y1,
            )

            ix = max(
                0,
                min(
                    self.work_size - 1,
                    int(x),
                ),
            )

            iy = max(
                0,
                min(
                    self.work_size - 1,
                    int(y),
                ),
            )

            if (
                mask.getpixel(
                    (
                        ix,
                        iy,
                    )
                )
                < 150
            ):
                continue

            accepted += 1

            local_color = shift_rgb(
                color,
                rng.randint(
                    -13,
                    13,
                ),
            )

            angle = rng.uniform(
                0.0,
                pi * 2.0,
            )

            unit = (
                self.config.supersample
            )

            length = rng.uniform(
                5.5 * unit,
                10.5 * unit,
            )

            petal_width = rng.uniform(
                2.8 * unit,
                6.2 * unit,
            )

            self._draw_petal_stamp(
                canvas,
                center=(
                    x,
                    y,
                ),
                angle=angle,
                color=local_color,
                length=length,
                width=petal_width,
                alpha=rng.randint(
                    175,
                    255,
                ),
                clip_mask=mask,
            )

    # =========================================================================
    # GENERIC MASK PARTICLES
    # =========================================================================

    def _scatter_inside_mask(
        self,
        canvas: Image.Image,
        mask: Image.Image,
        *,
        seed: int,
        base_color: RGBA,
        highlight_color: RGBA,
        density: float,
        min_radius: float,
        max_radius: float,
        min_alpha: int,
        max_alpha: int,
    ) -> None:
        rng = random.Random(
            seed
        )

        bbox = mask.getbbox()

        if bbox is None:
            return

        x0, y0, x1, y1 = bbox

        area = max(
            1,
            (
                x1 - x0
            )
            * (
                y1 - y0
            ),
        )

        count = int(
            area
            * density
            * 0.000065
        )

        count = max(
            30,
            min(
                count,
                12000,
            ),
        )

        draw = ImageDraw.Draw(
            canvas
        )

        accepted = 0
        attempts = 0

        max_attempts = (
            count
            * 12
        )

        unit = (
            self.config.supersample
        )

        while (
            accepted < count
            and attempts < max_attempts
        ):
            attempts += 1

            x = rng.uniform(
                x0,
                x1,
            )

            y = rng.uniform(
                y0,
                y1,
            )

            px = max(
                0,
                min(
                    self.work_size - 1,
                    int(x),
                ),
            )

            py = max(
                0,
                min(
                    self.work_size - 1,
                    int(y),
                ),
            )

            mask_value = mask.getpixel(
                (
                    px,
                    py,
                )
            )

            if mask_value < 100:
                continue

            accepted += 1

            radius = rng.uniform(
                min_radius * unit,
                max_radius * unit,
            )

            source = (
                highlight_color
                if rng.random() < 0.28
                else base_color
            )

            alpha = rng.randint(
                min_alpha,
                max_alpha,
            )

            draw.ellipse(
                (
                    x - radius,
                    y - radius,
                    x + radius,
                    y + radius,
                ),
                fill=(
                    source[0],
                    source[1],
                    source[2],
                    alpha,
                ),
            )

    # =========================================================================
    # PETAL STAMP
    # =========================================================================

    def _draw_petal_stamp(
        self,
        canvas: Image.Image,
        *,
        center: PixelPoint,
        angle: float,
        color: RGBA,
        length: float,
        width: float,
        alpha: int,
        clip_mask: Image.Image | None = None,
    ) -> None:
        """
        Draw one small rotated elliptical/petal particle.

        Used for Pookkalam material rather than generic powder circles.
        """

        padding = 5

        stamp_w = max(
            5,
            int(
                length * 2
                + padding
            ),
        )

        stamp_h = max(
            5,
            int(
                width * 2
                + padding
            ),
        )

        stamp = Image.new(
            "RGBA",
            (
                stamp_w,
                stamp_h,
            ),
            TRANSPARENT,
        )

        draw = ImageDraw.Draw(
            stamp
        )

        cx = stamp_w / 2
        cy = stamp_h / 2

        draw.ellipse(
            (
                cx - length / 2,
                cy - width / 2,
                cx + length / 2,
                cy + width / 2,
            ),
            fill=(
                color[0],
                color[1],
                color[2],
                alpha,
            ),
        )

        # Small central highlight gives organic petal dimension without
        # pretending to be photorealistic.
        highlight = shift_rgb(
            color,
            18,
            alpha=max(
                30,
                alpha // 3,
            ),
        )

        draw.ellipse(
            (
                cx - length * 0.17,
                cy - width * 0.16,
                cx + length * 0.12,
                cy + width * 0.16,
            ),
            fill=highlight,
        )

        rotated = stamp.rotate(
            angle
            * 180.0
            / pi,
            resample=Image.Resampling.BICUBIC,
            expand=True,
        )

        left = int(
            center[0]
            - rotated.width / 2
        )

        top = int(
            center[1]
            - rotated.height / 2
        )

        if clip_mask is None:
            canvas.alpha_composite(
                rotated,
                dest=(
                    left,
                    top,
                ),
            )

            return

        # Create temporary full-size layer so the petal respects the authored
        # fill-region polygon.
        layer = Image.new(
            "RGBA",
            canvas.size,
            TRANSPARENT,
        )

        layer.alpha_composite(
            rotated,
            dest=(
                left,
                top,
            ),
        )

        layer_alpha = layer.getchannel(
            "A"
        )

        clipped_alpha = ImageChops.multiply(
            layer_alpha,
            clip_mask,
        )

        layer.putalpha(
            clipped_alpha
        )

        canvas.alpha_composite(
            layer
        )

    # =========================================================================
    # MARKS
    # =========================================================================

    def _render_reference_mark(
        self,
        canvas: Image.Image,
        mark: RangoliMark,
    ) -> None:
        center = self.point_pixel(
            mark.center
        )

        radius = (
            mark.radius
            * self.work_size
        )

        color = argb_to_rgba(
            mark.color
        )

        if mark.type is MarkType.DOT:
            self._paint_mark_dot(
                canvas,
                center=center,
                radius=radius,
                color=color,
                seed=(
                    self.base_seed
                    + sum(
                        ord(character)
                        for character
                        in mark.id
                    )
                ),
            )

            return

        if mark.type is MarkType.RING:
            assert (
                mark.inner_radius
                is not None
            )

            inner_radius = (
                mark.inner_radius
                * self.work_size
            )

            self._paint_mark_ring(
                canvas,
                center=center,
                outer_radius=radius,
                inner_radius=inner_radius,
                color=color,
                seed=(
                    self.base_seed
                    + sum(
                        ord(character)
                        for character
                        in mark.id
                    )
                    + 97
                ),
            )

    def _paint_mark_dot(
        self,
        canvas: Image.Image,
        *,
        center: PixelPoint,
        radius: float,
        color: RGBA,
        seed: int,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        x, y = center

        draw.ellipse(
            (
                x - radius,
                y - radius,
                x + radius,
                y + radius,
            ),
            fill=color,
        )

        # Tiny texture so dots do not look like UI circles.
        rng = random.Random(
            seed
        )

        for _ in range(
            max(
                8,
                int(
                    radius * 0.7
                ),
            )
        ):
            angle = rng.uniform(
                0,
                2 * pi,
            )

            distance = (
                radius
                * (
                    rng.random()
                    ** 0.5
                )
            )

            px = (
                x
                + cos(angle)
                * distance
            )

            py = (
                y
                + sin(angle)
                * distance
            )

            r = rng.uniform(
                0.25,
                1.0,
            ) * self.config.supersample

            local = shift_rgb(
                color,
                rng.randint(
                    -12,
                    12,
                ),
                alpha=rng.randint(
                    30,
                    120,
                ),
            )

            draw.ellipse(
                (
                    px - r,
                    py - r,
                    px + r,
                    py + r,
                ),
                fill=local,
            )

    def _paint_mark_ring(
        self,
        canvas: Image.Image,
        *,
        center: PixelPoint,
        outer_radius: float,
        inner_radius: float,
        color: RGBA,
        seed: int,
    ) -> None:
        mask = self._new_mask()

        draw = ImageDraw.Draw(
            mask
        )

        x, y = center

        draw.ellipse(
            (
                x - outer_radius,
                y - outer_radius,
                x + outer_radius,
                y + outer_radius,
            ),
            fill=255,
        )

        draw.ellipse(
            (
                x - inner_radius,
                y - inner_radius,
                x + inner_radius,
                y + inner_radius,
            ),
            fill=0,
        )

        if (
            self.design.material_style
            is RangoliMaterialStyle.RICE_FLOUR
        ):
            self._composite_color_mask(
                canvas,
                RICE_WHITE,
                mask,
                opacity=0.96,
            )

            # Ring grains.
            rng = random.Random(
                seed
            )

            particle_draw = ImageDraw.Draw(
                canvas
            )

            average_radius = (
                outer_radius
                + inner_radius
            ) / 2

            count = max(
                20,
                int(
                    average_radius
                    * 0.65
                ),
            )

            for _ in range(
                count
            ):
                angle = rng.uniform(
                    0,
                    2 * pi,
                )

                radial = rng.gauss(
                    average_radius,
                    (
                        outer_radius
                        - inner_radius
                    )
                    * 0.35,
                )

                px = (
                    x
                    + cos(angle)
                    * radial
                )

                py = (
                    y
                    + sin(angle)
                    * radial
                )

                r = rng.uniform(
                    0.25,
                    1.15,
                ) * self.config.supersample

                particle_draw.ellipse(
                    (
                        px - r,
                        py - r,
                        px + r,
                        py + r,
                    ),
                    fill=(
                        RICE_WHITE[0],
                        RICE_WHITE[1],
                        RICE_WHITE[2],
                        rng.randint(
                            25,
                            125,
                        ),
                    ),
                )

            return

        self._composite_color_mask(
            canvas,
            color,
            mask,
            opacity=0.96,
        )

    # =========================================================================
    # BLUEPRINT
    # =========================================================================

    def render_blueprint(
        self,
        *,
        show_guides: bool | None = None,
        show_controls: bool | None = None,
        show_fill_regions: bool | None = None,
    ) -> Image.Image:
        """
        Render exact transparent development blueprint.
        """

        if show_guides is None:
            show_guides = (
                self.config.blueprint_show_guides
            )

        if show_controls is None:
            show_controls = (
                self.config.blueprint_show_controls
            )

        if show_fill_regions is None:
            show_fill_regions = (
                self.config.blueprint_show_fill_regions
            )

        canvas = self._new_canvas()

        if show_guides:
            self._draw_blueprint_guides(
                canvas
            )

        if show_fill_regions:
            self._draw_blueprint_fill_regions(
                canvas
            )

        self._draw_blueprint_paths(
            canvas
        )

        self._draw_blueprint_visible_dots(
            canvas
        )

        if show_controls:
            self._draw_blueprint_controls(
                canvas
            )

        return self._downsample(
            canvas
        )

    # =========================================================================
    # BLUEPRINT GUIDES
    # =========================================================================

    def _draw_blueprint_guides(
        self,
        canvas: Image.Image,
    ) -> None:
        """
        Build guide lines from actual visible-dot coordinates.

        This is better than assuming every design uses the entire regular grid.
        """

        visible = (
            self.design.visible_dots
        )

        if not visible:
            return

        xs = sorted(
            {
                round(
                    point.x,
                    8,
                )
                for point in visible
            }
        )

        ys = sorted(
            {
                round(
                    point.y,
                    8,
                )
                for point in visible
            }
        )

        draw = ImageDraw.Draw(
            canvas
        )

        width = max(
            1,
            round(
                1.15
                * self.config.supersample
            ),
        )

        min_x = min(
            point.x
            for point in visible
        )

        max_x = max(
            point.x
            for point in visible
        )

        min_y = min(
            point.y
            for point in visible
        )

        max_y = max(
            point.y
            for point in visible
        )

        for x in xs:
            draw.line(
                [
                    self.normalized_to_pixel(
                        (
                            x,
                            min_y,
                        )
                    ),
                    self.normalized_to_pixel(
                        (
                            x,
                            max_y,
                        )
                    ),
                ],
                fill=BLUEPRINT_GUIDE,
                width=width,
            )

        for y in ys:
            draw.line(
                [
                    self.normalized_to_pixel(
                        (
                            min_x,
                            y,
                        )
                    ),
                    self.normalized_to_pixel(
                        (
                            max_x,
                            y,
                        )
                    ),
                ],
                fill=BLUEPRINT_GUIDE,
                width=width,
            )

    # =========================================================================
    # BLUEPRINT PATHS
    # =========================================================================

    def _draw_blueprint_paths(
        self,
        canvas: Image.Image,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        for path in self.design.paths:
            points = (
                self._sample_path_pixels(
                    path
                )
            )

            if len(points) < 2:
                continue

            if (
                path.purpose
                is PathPurpose.GAMEPLAY
            ):
                color = (
                    BLUEPRINT_PRIMARY
                )
            elif (
                path.purpose
                is PathPurpose.STATIC_LINEWORK
            ):
                color = (
                    BLUEPRINT_SECONDARY
                )
            else:
                color = (
                    BLUEPRINT_GUIDE
                )

            width = max(
                2,
                round(
                    (
                        4.0
                        if (
                            path.stroke_role
                            is StrokeRole.PRIMARY
                        )
                        else 2.5
                    )
                    * self.config.supersample
                ),
            )

            draw.line(
                points,
                fill=color,
                width=width,
                joint="curve",
            )

    # =========================================================================
    # BLUEPRINT DOTS
    # =========================================================================

    def _draw_blueprint_visible_dots(
        self,
        canvas: Image.Image,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        base_radius = (
            5.0
            * self.config.supersample
        )

        anchor_radius = (
            8.0
            * self.config.supersample
        )

        for point in self.design.visible_dots:
            center = self.point_pixel(
                point.id
            )

            x, y = center

            draw.ellipse(
                (
                    x - base_radius,
                    y - base_radius,
                    x + base_radius,
                    y + base_radius,
                ),
                fill=(
                    BLUEPRINT_DOT
                    if point.interactive
                    else BLUEPRINT_UNUSED_DOT
                ),
            )

            if point.start_candidate:
                draw.ellipse(
                    (
                        x - anchor_radius,
                        y - anchor_radius,
                        x + anchor_radius,
                        y + anchor_radius,
                    ),
                    outline=(
                        BLUEPRINT_SECONDARY
                    ),
                    width=max(
                        2,
                        round(
                            2.0
                            * self.config.supersample
                        ),
                    ),
                )

    # =========================================================================
    # BLUEPRINT CONTROL POINTS
    # =========================================================================

    def _draw_blueprint_controls(
        self,
        canvas: Image.Image,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        radius = (
            3.5
            * self.config.supersample
        )

        for point in self.design.control_points:
            x, y = self.point_pixel(
                point.id
            )

            draw.ellipse(
                (
                    x - radius,
                    y - radius,
                    x + radius,
                    y + radius,
                ),
                fill=BLUEPRINT_CONTROL,
            )

        # Draw Bézier handle relationships.
        for path in self.design.paths:
            for segment in path.segments:
                start = self.point_pixel(
                    segment.start
                )

                end = self.point_pixel(
                    segment.end
                )

                if segment.control1 is not None:
                    c1 = self.point_pixel(
                        segment.control1
                    )

                    draw.line(
                        [
                            start,
                            c1,
                        ],
                        fill=with_alpha(
                            BLUEPRINT_CONTROL,
                            100,
                        ),
                        width=max(
                            1,
                            self.config.supersample,
                        ),
                    )

                if segment.control2 is not None:
                    c2 = self.point_pixel(
                        segment.control2
                    )

                    draw.line(
                        [
                            c2,
                            end,
                        ],
                        fill=with_alpha(
                            BLUEPRINT_CONTROL,
                            100,
                        ),
                        width=max(
                            1,
                            self.config.supersample,
                        ),
                    )

    # =========================================================================
    # BLUEPRINT FILL REGIONS
    # =========================================================================

    def _draw_blueprint_fill_regions(
        self,
        canvas: Image.Image,
    ) -> None:
        draw = ImageDraw.Draw(
            canvas
        )

        width = max(
            1,
            round(
                1.8
                * self.config.supersample
            ),
        )

        for region in self.design.fill_regions:
            outer = [
                self.point_pixel(
                    point_id
                )
                for point_id
                in region.outer_boundary
            ]

            if outer:
                draw.line(
                    [
                        *outer,
                        outer[0],
                    ],
                    fill=BLUEPRINT_FILL,
                    width=width,
                    joint="curve",
                )

            for hole in region.holes:
                points = [
                    self.point_pixel(
                        point_id
                    )
                    for point_id
                    in hole
                ]

                if points:
                    draw.line(
                        [
                            *points,
                            points[0],
                        ],
                        fill=BLUEPRINT_FILL,
                        width=width,
                        joint="curve",
                    )

    # =========================================================================
    # DOWNSAMPLING
    # =========================================================================

    def _downsample(
        self,
        image: Image.Image,
    ) -> Image.Image:
        if self.config.supersample == 1:
            return image

        return image.resize(
            (
                self.config.output_size,
                self.config.output_size,
            ),
            Image.Resampling.LANCZOS,
        )

    # =========================================================================
    # THUMBNAIL
    # =========================================================================

    def render_thumbnail(
        self,
        *,
        size: int | None = None,
    ) -> Image.Image:
        """
        Generate thumbnail from the actual reference.

        Never independently redraw thumbnail geometry.
        """

        if size is None:
            size = (
                self.config.thumbnail_size
            )

        reference = (
            self.render_reference()
        )

        return reference.resize(
            (
                size,
                size,
            ),
            Image.Resampling.LANCZOS,
        )

    # =========================================================================
    # SAVE HELPERS
    # =========================================================================

    @property
    def output_stem(
        self,
    ) -> str:
        return (
            f"level_"
            f"{self.design.level_id:03d}_"
            f"{self.design.slug}"
        )

    def save_reference(
        self,
        path: str | Path,
    ) -> Path:
        output = Path(
            path
        )

        output.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

        image = (
            self.render_reference()
        )

        image.save(
            output,
            format="PNG",
            optimize=True,
        )

        return output

    def save_blueprint(
        self,
        path: str | Path,
        *,
        show_controls: bool | None = None,
    ) -> Path:
        output = Path(
            path
        )

        output.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

        image = (
            self.render_blueprint(
                show_controls=(
                    show_controls
                ),
            )
        )

        image.save(
            output,
            format="PNG",
            optimize=True,
        )

        return output

    def save_thumbnail(
        self,
        path: str | Path,
        *,
        size: int | None = None,
    ) -> Path:
        output = Path(
            path
        )

        output.parent.mkdir(
            parents=True,
            exist_ok=True,
        )

        image = (
            self.render_thumbnail(
                size=size
            )
        )

        image.save(
            output,
            format="PNG",
            optimize=True,
        )

        return output

    def save_all(
        self,
        project_root: str | Path,
    ) -> RangoliRenderOutput:
        """
        Save into RangRekha's production asset directories.

        Generates:

            assets/images/rangoli/references/
            assets/images/rangoli/blueprints/
            assets/images/rangoli/thumbnails/
        """

        root = Path(
            project_root
        )

        reference = (
            root
            / "assets"
            / "images"
            / "rangoli"
            / "references"
            / f"{self.output_stem}.png"
        )

        blueprint = (
            root
            / "assets"
            / "images"
            / "rangoli"
            / "blueprints"
            / f"{self.output_stem}_blueprint.png"
        )

        thumbnail = (
            root
            / "assets"
            / "images"
            / "rangoli"
            / "thumbnails"
            / f"{self.output_stem}_thumbnail.png"
        )

        self.save_reference(
            reference
        )

        self.save_blueprint(
            blueprint
        )

        self.save_thumbnail(
            thumbnail
        )

        return RangoliRenderOutput(
            reference=reference,
            blueprint=blueprint,
            thumbnail=thumbnail,
        )


# =============================================================================
# CONVENIENCE FUNCTION
# =============================================================================


def render_design(
    design: RangoliDesign,
    project_root: str | Path,
    *,
    output_size: int = 2048,
    supersample: int = 3,
    debug_controls: bool = False,
) -> RangoliRenderOutput:
    """
    Simple production entry point.

    Example:

        output = render_design(
            design,
            project_root=PROJECT_ROOT,
        )

        print(output.reference)
        print(output.blueprint)
        print(output.thumbnail)
    """

    renderer = RangoliRenderer(
        design,
        RenderConfig(
            output_size=output_size,
            supersample=supersample,
            blueprint_show_controls=(
                debug_controls
            ),
        ),
    )

    return renderer.save_all(
        project_root
    )


# =============================================================================
# PUBLIC API
# =============================================================================

__all__ = [
    "RenderConfig",
    "RangoliRenderOutput",
    "RangoliRenderer",
    "render_design",
    "argb_to_rgba",
    "RICE_WHITE",
]