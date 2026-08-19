"""
RangRekha — Canonical Rangoli Design Model
==========================================

File:
    tools/rangoli/core/rangoli_design.py

Purpose
-------

This module defines the SINGLE SOURCE OF TRUTH for every production Rangoli
used by RangRekha.

A Rangoli design authored with this model can later generate:

    1. Finished transparent reference PNG
    2. Clean blueprint PNG / SVG
    3. Flutter gameplay JSON
    4. Thumbnails
    5. Debug geometry
    6. Path-validation geometry
    7. Coloring-region geometry

The critical production rule is:

    MASTER GEOMETRY
        |
        +----> Reference
        |
        +----> Blueprint
        |
        +----> Flutter gameplay

The renderer must NEVER independently invent visible linework that is absent
from the canonical design.

If a visible line exists in the finished Rangoli, it must be represented as
either:

    - a drawable RangoliPath
    - an explicitly declared decorative RangoliMark

This distinction prevents reference/gameplay drift.

Coordinate System
-----------------

All canonical geometry uses normalized coordinates:

    x = 0.0 -> left
    x = 1.0 -> right

    y = 0.0 -> top
    y = 1.0 -> bottom

This makes designs independent of:

    - PNG resolution
    - phone screen size
    - Flutter board size
    - SVG viewport size

Curves
------

The model supports:

    - straight line segments
    - quadratic Bézier segments
    - cubic Bézier segments

This is enough to construct:

    - diamonds
    - petals
    - lotus forms
    - vines
    - fish
    - birds
    - peacock bodies
    - Alpana curves
    - Sikku / Kolam loops
    - Aipan geometry
    - Sanjhi silhouettes
    - floral outlines

Circles can be represented using four cubic Bézier segments or by an
explicit decorative mark when the circle is not player-drawable.

Important
---------

This file defines geometry and production metadata.

It does NOT render images.

Rendering belongs in a later file such as:

    tools/rangoli/core/rangoli_renderer.py

Design-specific files belong under:

    tools/rangoli/designs/

Example:

    tools/rangoli/designs/level_001_threshold_diamond.py
"""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
from math import hypot, isfinite
from typing import Any, Iterable, Mapping, Sequence


# =============================================================================
# SCHEMA VERSION
# =============================================================================

RANGOLI_SCHEMA_VERSION = 1


# =============================================================================
# EXCEPTIONS
# =============================================================================


class RangoliDesignError(ValueError):
    """
    Base exception for invalid Rangoli design data.
    """


class RangoliGeometryError(RangoliDesignError):
    """
    Raised when geometric data is malformed.
    """


class RangoliReferenceError(RangoliDesignError):
    """
    Raised when one object refers to a missing point/path/etc.
    """


# =============================================================================
# ENUMS
# =============================================================================


class RangoliMaterialStyle(str, Enum):
    """
    Physical/material language of the finished Rangoli.

    This should affect rendering style.

    Examples
    --------

    RICE_FLOUR
        Kolam, Muggu and related dry white line traditions.

    RICE_PASTE
        Alpana, Aripana, Jhoti/Chita and similar wet rice-paste work.

    COLORED_POWDER
        Festival Rangoli using colored powders.

    FLOWER_PETALS
        Kerala Pookkalam.

    WHITE_ON_GERU
        Aipan / Mandana-like white-on-red/ochre presentation.
    """

    RICE_FLOUR = "riceFlour"
    RICE_PASTE = "ricePaste"
    COLORED_POWDER = "coloredPowder"
    FLOWER_PETALS = "flowerPetals"
    WHITE_ON_GERU = "whiteOnGeru"


class RangoliDifficulty(str, Enum):
    """
    Gameplay difficulty.

    Difficulty is deliberately separate from cultural tradition.
    """

    BEGINNER = "beginner"
    EASY = "easy"
    MEDIUM = "medium"
    HARD = "hard"
    MASTER = "master"


class EvidenceLevel(str, Enum):
    """
    Cultural/research confidence label.

    ATTESTED
        Pattern/form is explicitly documented in a reliable source.

    TRADITION_GROUNDED_ADAPTATION
        Visual vocabulary is documented, but the exact game composition
        is our own.

    UNSPECIFIED_EXACT_SOURCE
        Tradition/context is supported but this exact composition should
        NOT be presented as canonical.
    """

    ATTESTED = "attested"

    TRADITION_GROUNDED_ADAPTATION = (
        "traditionGroundedAdaptation"
    )

    UNSPECIFIED_EXACT_SOURCE = (
        "unspecifiedExactSource"
    )


class PointRole(str, Enum):
    """
    Purpose of a canonical geometry point.

    VISIBLE_DOT
        A dot shown to the player on the gameplay board.

    CONTROL
        Invisible Bézier/control geometry.

    PATH_ANCHOR
        Invisible structural anchor used by paths.

    FILL_VERTEX
        Geometry intended primarily for fill-region boundaries.

    DECORATION_ANCHOR
        Anchor for an explicit decorative mark.
    """

    VISIBLE_DOT = "visibleDot"
    CONTROL = "control"
    PATH_ANCHOR = "pathAnchor"
    FILL_VERTEX = "fillVertex"
    DECORATION_ANCHOR = "decorationAnchor"


class SegmentType(str, Enum):
    """
    Supported canonical path-segment types.
    """

    LINE = "line"
    QUADRATIC = "quadraticBezier"
    CUBIC = "cubicBezier"


class PathPurpose(str, Enum):
    """
    Why a path exists.

    GAMEPLAY
        Player must draw this path.

    STATIC_LINEWORK
        Visible linework that belongs to the final Rangoli but is not
        currently player-drawn.

        Use this sparingly. For RangRekha, most significant linework should
        normally be GAMEPLAY.

    GUIDE
        Development/debug geometry only. Never shown in finished reference.
    """

    GAMEPLAY = "gameplay"
    STATIC_LINEWORK = "staticLinework"
    GUIDE = "guide"


class StrokeRole(str, Enum):
    """
    Semantic visual role of a line.

    Renderers can use this to choose thickness and texture.
    """

    PRIMARY = "primary"
    SECONDARY = "secondary"
    DETAIL = "detail"
    GUIDE = "guide"


class MarkType(str, Enum):
    """
    Explicit non-path decorative marks.

    These are allowed only when intentionally authored.

    Example:
        a central bindu may be a DOT mark.

    Never let the renderer invent marks outside this canonical list.
    """

    DOT = "dot"
    RING = "ring"


class ColorRole(str, Enum):
    """
    Semantic color role.

    The renderer may map a role to a specific authored color.
    """

    PRIMARY = "primary"
    SECONDARY = "secondary"
    ACCENT = "accent"
    RITUAL_ACCENT = "ritualAccent"
    OUTLINE = "outline"


# =============================================================================
# COLOR UTILITIES
# =============================================================================


def validate_argb(value: int) -> int:
    """
    Validate a 32-bit ARGB integer.

    Example:
        0xFFF6B73C
    """

    if not isinstance(value, int):
        raise RangoliDesignError(
            f"ARGB value must be int, got {type(value).__name__}."
        )

    if not 0 <= value <= 0xFFFFFFFF:
        raise RangoliDesignError(
            f"ARGB value out of range: {value!r}"
        )

    return value


def argb_to_hex(value: int) -> str:
    """
    Convert ARGB integer to #AARRGGBB string.
    """

    validate_argb(value)

    return f"#{value:08X}"


# =============================================================================
# POINT
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliPoint:
    """
    One canonical normalized geometry point.

    Parameters
    ----------

    id:
        Unique string identifier within a RangoliDesign.

        Examples:
            "dot_01"
            "lotus_north_tip"
            "petal_01_c1"

    x, y:
        Normalized coordinates in [0, 1].

    role:
        Determines whether the point is visible to the player or exists
        only for geometry.

    interactive:
        Whether gameplay may snap directly to this point.

        Usually True for visible gameplay dots and False for Bézier controls.

    start_candidate:
        Whether this point may be used as a possible gameplay starting anchor.

        This does NOT mean Flutter must automatically reveal it.
        Difficulty rules still determine how guidance is shown.

    label:
        Optional development-friendly label.
    """

    id: str
    x: float
    y: float

    role: PointRole = PointRole.PATH_ANCHOR

    interactive: bool = False
    start_candidate: bool = False

    label: str | None = None

    def __post_init__(self) -> None:
        if not self.id.strip():
            raise RangoliGeometryError(
                "RangoliPoint.id cannot be empty."
            )

        if not isfinite(self.x) or not isfinite(self.y):
            raise RangoliGeometryError(
                f"Point {self.id!r} contains non-finite coordinates."
            )

        if not 0.0 <= self.x <= 1.0:
            raise RangoliGeometryError(
                f"Point {self.id!r} x={self.x} is outside 0..1."
            )

        if not 0.0 <= self.y <= 1.0:
            raise RangoliGeometryError(
                f"Point {self.id!r} y={self.y} is outside 0..1."
            )

        if self.role is PointRole.CONTROL and self.interactive:
            raise RangoliGeometryError(
                f"Control point {self.id!r} cannot be interactive."
            )

    @property
    def position(self) -> tuple[float, float]:
        return self.x, self.y

    def distance_to(
        self,
        other: "RangoliPoint",
    ) -> float:
        return hypot(
            self.x - other.x,
            self.y - other.y,
        )

    def to_json(self) -> dict[str, Any]:
        return {
            "id": self.id,
            "x": self.x,
            "y": self.y,
            "role": self.role.value,
            "interactive": self.interactive,
            "startCandidate": self.start_candidate,
            "label": self.label,
        }


# =============================================================================
# PATH SEGMENT
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliSegment:
    """
    One canonical vector segment.

    Segment references points by ID rather than storing duplicate coordinates.

    LINE
        start -> end

    QUADRATIC
        start -> control1 -> end

    CUBIC
        start -> control1 -> control2 -> end

    This keeps paths editable and allows shared geometry.
    """

    type: SegmentType

    start: str
    end: str

    control1: str | None = None
    control2: str | None = None

    def __post_init__(self) -> None:
        if not self.start.strip():
            raise RangoliGeometryError(
                "Segment start point ID cannot be empty."
            )

        if not self.end.strip():
            raise RangoliGeometryError(
                "Segment end point ID cannot be empty."
            )

        if self.type is SegmentType.LINE:
            if self.control1 is not None or self.control2 is not None:
                raise RangoliGeometryError(
                    "LINE segment cannot contain Bézier controls."
                )

        elif self.type is SegmentType.QUADRATIC:
            if self.control1 is None:
                raise RangoliGeometryError(
                    "QUADRATIC segment requires control1."
                )

            if self.control2 is not None:
                raise RangoliGeometryError(
                    "QUADRATIC segment cannot contain control2."
                )

        elif self.type is SegmentType.CUBIC:
            if self.control1 is None or self.control2 is None:
                raise RangoliGeometryError(
                    "CUBIC segment requires control1 and control2."
                )

    @classmethod
    def line(
        cls,
        start: str,
        end: str,
    ) -> "RangoliSegment":
        return cls(
            type=SegmentType.LINE,
            start=start,
            end=end,
        )

    @classmethod
    def quadratic(
        cls,
        start: str,
        control: str,
        end: str,
    ) -> "RangoliSegment":
        return cls(
            type=SegmentType.QUADRATIC,
            start=start,
            control1=control,
            end=end,
        )

    @classmethod
    def cubic(
        cls,
        start: str,
        control1: str,
        control2: str,
        end: str,
    ) -> "RangoliSegment":
        return cls(
            type=SegmentType.CUBIC,
            start=start,
            control1=control1,
            control2=control2,
            end=end,
        )

    @property
    def referenced_point_ids(self) -> tuple[str, ...]:
        result = [
            self.start,
            self.end,
        ]

        if self.control1 is not None:
            result.append(self.control1)

        if self.control2 is not None:
            result.append(self.control2)

        return tuple(result)

    def point_at(
        self,
        t: float,
        points: Mapping[str, RangoliPoint],
    ) -> tuple[float, float]:
        """
        Evaluate this segment at parameter t in [0, 1].
        """

        if not 0.0 <= t <= 1.0:
            raise RangoliGeometryError(
                f"Segment t must be in 0..1, got {t}."
            )

        p0 = points[self.start]
        p3 = points[self.end]

        if self.type is SegmentType.LINE:
            return (
                p0.x + ((p3.x - p0.x) * t),
                p0.y + ((p3.y - p0.y) * t),
            )

        if self.type is SegmentType.QUADRATIC:
            control = points[self.control1]  # type: ignore[index]

            one_minus_t = 1.0 - t

            x = (
                (one_minus_t * one_minus_t * p0.x)
                + (2.0 * one_minus_t * t * control.x)
                + (t * t * p3.x)
            )

            y = (
                (one_minus_t * one_minus_t * p0.y)
                + (2.0 * one_minus_t * t * control.y)
                + (t * t * p3.y)
            )

            return x, y

        c1 = points[self.control1]  # type: ignore[index]
        c2 = points[self.control2]  # type: ignore[index]

        one_minus_t = 1.0 - t

        x = (
            (one_minus_t**3 * p0.x)
            + (3.0 * one_minus_t**2 * t * c1.x)
            + (3.0 * one_minus_t * t**2 * c2.x)
            + (t**3 * p3.x)
        )

        y = (
            (one_minus_t**3 * p0.y)
            + (3.0 * one_minus_t**2 * t * c1.y)
            + (3.0 * one_minus_t * t**2 * c2.y)
            + (t**3 * p3.y)
        )

        return x, y

    def sampled_points(
        self,
        points: Mapping[str, RangoliPoint],
        steps: int = 24,
        *,
        include_start: bool = True,
    ) -> list[tuple[float, float]]:
        """
        Sample the segment into a polyline.

        Useful for:

            - Pillow rendering
            - debug previews
            - approximate collision corridors
            - future Flutter fallback export
        """

        if steps < 1:
            raise RangoliGeometryError(
                "Segment sampling requires steps >= 1."
            )

        start_index = 0 if include_start else 1

        return [
            self.point_at(
                i / steps,
                points,
            )
            for i in range(
                start_index,
                steps + 1,
            )
        ]

    def approximate_length(
        self,
        points: Mapping[str, RangoliPoint],
        steps: int = 32,
    ) -> float:
        """
        Approximate normalized segment length.
        """

        samples = self.sampled_points(
            points,
            steps=steps,
        )

        total = 0.0

        for a, b in zip(
            samples,
            samples[1:],
        ):
            total += hypot(
                b[0] - a[0],
                b[1] - a[1],
            )

        return total

    def to_json(self) -> dict[str, Any]:
        result: dict[str, Any] = {
            "type": self.type.value,
            "start": self.start,
            "end": self.end,
        }

        if self.control1 is not None:
            result["control1"] = self.control1

        if self.control2 is not None:
            result["control2"] = self.control2

        return result


# =============================================================================
# PATH
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliPath:
    """
    One continuous Rangoli stroke/path.

    A path is intentionally defined as a sequence of connected segments.

    Examples
    --------

    Beginner:
        one small closed petal

    Sikku:
        one very long continuous closed orbit

    Paddy:
        one open stalk

    Mandala:
        one closed ring

    Fields
    ------

    id:
        Unique path identifier.

    segments:
        Ordered vector segments.

    closed:
        Whether the final endpoint returns to the starting point.

        IMPORTANT:
        closed=True does not magically add geometry.
        The path's final endpoint must actually equal the first start ID.

    purpose:
        GAMEPLAY means the player must draw this path.

    required:
        Whether completion of this path is required for level completion.

    reverse_allowed:
        Whether the player may draw the same path in the reverse direction.

    stroke_role:
        Visual hierarchy.

    draw_order:
        Layering order when rendering intersecting paths.

    label:
        Human-readable development label.
    """

    id: int

    segments: tuple[RangoliSegment, ...]

    closed: bool = False

    purpose: PathPurpose = PathPurpose.GAMEPLAY

    required: bool = True

    reverse_allowed: bool = True

    stroke_role: StrokeRole = StrokeRole.PRIMARY

    draw_order: int = 0

    label: str | None = None

    def __post_init__(self) -> None:
        if self.id <= 0:
            raise RangoliGeometryError(
                "RangoliPath.id must be positive."
            )

        if not self.segments:
            raise RangoliGeometryError(
                f"Path {self.id} contains no segments."
            )

        if self.draw_order < 0:
            raise RangoliGeometryError(
                f"Path {self.id} draw_order cannot be negative."
            )

        # Ensure segments form one continuous stroke.
        for current, following in zip(
            self.segments,
            self.segments[1:],
        ):
            if current.end != following.start:
                raise RangoliGeometryError(
                    f"Path {self.id} is discontinuous: "
                    f"{current.end!r} != {following.start!r}."
                )

        if self.closed:
            first_start = self.segments[0].start
            final_end = self.segments[-1].end

            if first_start != final_end:
                raise RangoliGeometryError(
                    f"Closed path {self.id} must explicitly end at "
                    f"its starting point {first_start!r}; "
                    f"got {final_end!r}."
                )

    @property
    def start_point_id(self) -> str:
        return self.segments[0].start

    @property
    def end_point_id(self) -> str:
        return self.segments[-1].end

    @property
    def referenced_point_ids(self) -> set[str]:
        result: set[str] = set()

        for segment in self.segments:
            result.update(
                segment.referenced_point_ids
            )

        return result

    @property
    def anchor_sequence(self) -> tuple[str, ...]:
        """
        Ordered segment endpoint sequence.

        Controls are intentionally omitted.

        Example:
            a -> b -> c -> a
        """

        sequence = [
            self.segments[0].start
        ]

        sequence.extend(
            segment.end
            for segment in self.segments
        )

        return tuple(sequence)

    def sampled_points(
        self,
        points: Mapping[str, RangoliPoint],
        steps_per_segment: int = 24,
    ) -> list[tuple[float, float]]:
        """
        Return one continuous sampled polyline.
        """

        result: list[tuple[float, float]] = []

        for index, segment in enumerate(
            self.segments
        ):
            result.extend(
                segment.sampled_points(
                    points,
                    steps=steps_per_segment,
                    include_start=index == 0,
                )
            )

        return result

    def approximate_length(
        self,
        points: Mapping[str, RangoliPoint],
        steps_per_segment: int = 24,
    ) -> float:
        return sum(
            segment.approximate_length(
                points,
                steps=steps_per_segment,
            )
            for segment in self.segments
        )

    def to_json(self) -> dict[str, Any]:
        return {
            "id": self.id,
            "segments": [
                segment.to_json()
                for segment in self.segments
            ],
            "closed": self.closed,
            "purpose": self.purpose.value,
            "required": self.required,
            "reverseAllowed": self.reverse_allowed,
            "strokeRole": self.stroke_role.value,
            "drawOrder": self.draw_order,
            "label": self.label,
        }


# =============================================================================
# FILL REGION
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliFillRegion:
    """
    Canonical interactive color-fill region.

    For now, fill boundaries are polygons composed of canonical point IDs.

    Curved visual boundaries may later be rendered from surrounding paths,
    but keeping gameplay fill regions polygonal remains robust and fast.

    outer_boundary:
        Ordered point IDs.

    holes:
        Zero or more inner polygons.

    target_color:
        ARGB color integer.

    required:
        Whether this fill is required for level completion.

    fill_order:
        Optional sequence rule.

        0 means no enforced ordering.
    """

    id: int

    outer_boundary: tuple[str, ...]

    target_color: int

    holes: tuple[tuple[str, ...], ...] = ()

    label: str | None = None

    required: bool = True

    fill_order: int = 0

    def __post_init__(self) -> None:
        if self.id <= 0:
            raise RangoliGeometryError(
                "Fill-region ID must be positive."
            )

        if len(self.outer_boundary) < 3:
            raise RangoliGeometryError(
                f"Fill region {self.id} requires "
                "at least three outer vertices."
            )

        for hole_index, hole in enumerate(
            self.holes,
            start=1,
        ):
            if len(hole) < 3:
                raise RangoliGeometryError(
                    f"Fill region {self.id}, hole {hole_index}, "
                    "requires at least three vertices."
                )

        validate_argb(
            self.target_color
        )

        if self.fill_order < 0:
            raise RangoliGeometryError(
                "fill_order cannot be negative."
            )

    @property
    def referenced_point_ids(self) -> set[str]:
        result = set(
            self.outer_boundary
        )

        for hole in self.holes:
            result.update(hole)

        return result

    def to_json(self) -> dict[str, Any]:
        return {
            "id": self.id,
            "outerBoundary": list(
                self.outer_boundary
            ),
            "holes": [
                list(hole)
                for hole in self.holes
            ],
            "targetColorValue": self.target_color,
            "targetColorHex": argb_to_hex(
                self.target_color
            ),
            "label": self.label,
            "isRequired": self.required,
            "fillOrder": self.fill_order,
        }


# =============================================================================
# EXPLICIT DECORATIVE MARK
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliMark:
    """
    Explicit static decorative mark.

    This exists to prevent renderers from adding arbitrary decorations.

    Example:

        central bindu
        ceremonial dot
        tiny ring

    If something is visible in the reference but is NOT player-drawn,
    it should usually be represented here.

    Large visible motifs should generally be RangoliPath objects instead.
    """

    id: str

    type: MarkType

    center: str

    color: int

    radius: float

    inner_radius: float | None = None

    label: str | None = None

    draw_order: int = 0

    def __post_init__(self) -> None:
        if not self.id.strip():
            raise RangoliGeometryError(
                "RangoliMark.id cannot be empty."
            )

        if not self.center.strip():
            raise RangoliGeometryError(
                "RangoliMark.center cannot be empty."
            )

        validate_argb(
            self.color
        )

        if self.radius <= 0:
            raise RangoliGeometryError(
                f"Mark {self.id!r} radius must be > 0."
            )

        if self.radius > 1.0:
            raise RangoliGeometryError(
                f"Mark {self.id!r} radius is normalized "
                "and should normally be <= 1.0."
            )

        if self.type is MarkType.RING:
            if self.inner_radius is None:
                raise RangoliGeometryError(
                    f"Ring {self.id!r} requires inner_radius."
                )

            if not 0 < self.inner_radius < self.radius:
                raise RangoliGeometryError(
                    f"Ring {self.id!r} requires "
                    "0 < inner_radius < radius."
                )

        elif self.inner_radius is not None:
            raise RangoliGeometryError(
                f"Non-ring mark {self.id!r} cannot use inner_radius."
            )

        if self.draw_order < 0:
            raise RangoliGeometryError(
                "Mark draw_order cannot be negative."
            )

    def to_json(self) -> dict[str, Any]:
        return {
            "id": self.id,
            "type": self.type.value,
            "center": self.center,
            "colorValue": self.color,
            "colorHex": argb_to_hex(
                self.color
            ),
            "radius": self.radius,
            "innerRadius": self.inner_radius,
            "label": self.label,
            "drawOrder": self.draw_order,
        }


# =============================================================================
# PALETTE ENTRY
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliColor:
    """
    Named production color.

    Keeping names in the master source makes authored designs much easier
    to understand than scattering raw integers everywhere.
    """

    name: str
    value: int
    role: ColorRole = ColorRole.ACCENT

    def __post_init__(self) -> None:
        if not self.name.strip():
            raise RangoliDesignError(
                "RangoliColor.name cannot be empty."
            )

        validate_argb(
            self.value
        )

    def to_json(self) -> dict[str, Any]:
        return {
            "name": self.name,
            "value": self.value,
            "hex": argb_to_hex(
                self.value
            ),
            "role": self.role.value,
        }


# =============================================================================
# CULTURAL / RESEARCH METADATA
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliCulturalContext:
    """
    Cultural provenance metadata.

    This metadata is extremely important because we do not want our
    production pipeline to silently transform game adaptations into claims
    of canonical traditional patterns.
    """

    region: str
    tradition: str

    evidence: EvidenceLevel

    occasion: str | None = None

    source_notes: tuple[str, ...] = ()

    adaptation_notes: str | None = None

    player_facing_description: str | None = None

    def __post_init__(self) -> None:
        if not self.region.strip():
            raise RangoliDesignError(
                "Cultural region cannot be empty."
            )

        if not self.tradition.strip():
            raise RangoliDesignError(
                "Cultural tradition cannot be empty."
            )

        if (
            self.evidence
            is not EvidenceLevel.ATTESTED
            and not self.adaptation_notes
        ):
            raise RangoliDesignError(
                "Non-attested designs must explain their adaptation."
            )

    def to_json(self) -> dict[str, Any]:
        return {
            "region": self.region,
            "tradition": self.tradition,
            "evidence": self.evidence.value,
            "occasion": self.occasion,
            "sourceNotes": list(
                self.source_notes
            ),
            "adaptationNotes": self.adaptation_notes,
            "playerFacingDescription": (
                self.player_facing_description
            ),
        }


# =============================================================================
# RENDER METADATA
# =============================================================================


@dataclass(frozen=True, slots=True)
class RangoliRenderProfile:
    """
    High-level visual rendering intent.

    Exact texture algorithms belong in the renderer.

    The design only specifies what physical look it wants.
    """

    transparent_background: bool = True

    primary_stroke_width: float = 0.018
    secondary_stroke_width: float = 0.011
    detail_stroke_width: float = 0.007

    organic_irregularity: float = 0.20
    edge_softness: float = 0.15
    grain_density: float = 0.20

    def __post_init__(self) -> None:
        widths = (
            self.primary_stroke_width,
            self.secondary_stroke_width,
            self.detail_stroke_width,
        )

        if any(
            width <= 0
            for width in widths
        ):
            raise RangoliDesignError(
                "Render stroke widths must be positive."
            )

        for name, value in (
            (
                "organic_irregularity",
                self.organic_irregularity,
            ),
            (
                "edge_softness",
                self.edge_softness,
            ),
            (
                "grain_density",
                self.grain_density,
            ),
        ):
            if not 0.0 <= value <= 1.0:
                raise RangoliDesignError(
                    f"{name} must be in 0..1."
                )

    def to_json(self) -> dict[str, Any]:
        return {
            "transparentBackground": (
                self.transparent_background
            ),
            "primaryStrokeWidth": (
                self.primary_stroke_width
            ),
            "secondaryStrokeWidth": (
                self.secondary_stroke_width
            ),
            "detailStrokeWidth": (
                self.detail_stroke_width
            ),
            "organicIrregularity": (
                self.organic_irregularity
            ),
            "edgeSoftness": (
                self.edge_softness
            ),
            "grainDensity": (
                self.grain_density
            ),
        }


# =============================================================================
# MASTER DESIGN
# =============================================================================


@dataclass(slots=True)
class RangoliDesign:
    """
    Complete canonical definition of one RangRekha design.

    This is the object each file under:

        tools/rangoli/designs/

    should create.
    """

    level_id: int

    slug: str
    name: str

    difficulty: RangoliDifficulty

    grid_rows: int
    grid_columns: int

    material_style: RangoliMaterialStyle

    cultural_context: RangoliCulturalContext

    points: tuple[RangoliPoint, ...]

    paths: tuple[RangoliPath, ...]

    fill_regions: tuple[RangoliFillRegion, ...] = ()

    marks: tuple[RangoliMark, ...] = ()

    palette: tuple[RangoliColor, ...] = ()

    render_profile: RangoliRenderProfile = field(
        default_factory=RangoliRenderProfile
    )

    reward_coins: int = 10

    design_notes: str | None = None

    schema_version: int = RANGOLI_SCHEMA_VERSION

    # -------------------------------------------------------------------------
    # PRIVATE CACHES
    # -------------------------------------------------------------------------

    _point_map: dict[str, RangoliPoint] = field(
        init=False,
        repr=False,
        default_factory=dict,
    )

    _path_map: dict[int, RangoliPath] = field(
        init=False,
        repr=False,
        default_factory=dict,
    )

    _fill_map: dict[int, RangoliFillRegion] = field(
        init=False,
        repr=False,
        default_factory=dict,
    )

    def __post_init__(self) -> None:
        self._validate_basic_metadata()

        self._build_indexes()

        self.validate()

    # =========================================================================
    # VALIDATION
    # =========================================================================

    def _validate_basic_metadata(
        self,
    ) -> None:
        if self.level_id <= 0:
            raise RangoliDesignError(
                "level_id must be positive."
            )

        if not self.slug.strip():
            raise RangoliDesignError(
                "slug cannot be empty."
            )

        if not self.name.strip():
            raise RangoliDesignError(
                "name cannot be empty."
            )

        if self.grid_rows < 2:
            raise RangoliDesignError(
                "grid_rows must be >= 2."
            )

        if self.grid_columns < 2:
            raise RangoliDesignError(
                "grid_columns must be >= 2."
            )

        if self.reward_coins < 0:
            raise RangoliDesignError(
                "reward_coins cannot be negative."
            )

    def _build_indexes(
        self,
    ) -> None:
        self._point_map = {}

        for point in self.points:
            if point.id in self._point_map:
                raise RangoliDesignError(
                    f"Duplicate point ID: {point.id!r}"
                )

            self._point_map[point.id] = point

        self._path_map = {}

        for path in self.paths:
            if path.id in self._path_map:
                raise RangoliDesignError(
                    f"Duplicate path ID: {path.id}"
                )

            self._path_map[path.id] = path

        self._fill_map = {}

        for region in self.fill_regions:
            if region.id in self._fill_map:
                raise RangoliDesignError(
                    f"Duplicate fill-region ID: {region.id}"
                )

            self._fill_map[region.id] = region

    def validate(
        self,
    ) -> None:
        """
        Run complete structural validation.

        Raises RangoliDesignError on failure.
        """

        if not self.points:
            raise RangoliDesignError(
                f"Level {self.level_id} has no canonical points."
            )

        if not self.paths:
            raise RangoliDesignError(
                f"Level {self.level_id} has no paths."
            )

        self._validate_path_references()
        self._validate_fill_references()
        self._validate_mark_references()
        self._validate_palette()
        self._validate_gameplay()
        self._validate_geometry_degeneracy()

    def _validate_path_references(
        self,
    ) -> None:
        for path in self.paths:
            for point_id in path.referenced_point_ids:
                if point_id not in self._point_map:
                    raise RangoliReferenceError(
                        f"Path {path.id} references missing "
                        f"point {point_id!r}."
                    )

    def _validate_fill_references(
        self,
    ) -> None:
        for region in self.fill_regions:
            for point_id in region.referenced_point_ids:
                if point_id not in self._point_map:
                    raise RangoliReferenceError(
                        f"Fill region {region.id} references "
                        f"missing point {point_id!r}."
                    )

    def _validate_mark_references(
        self,
    ) -> None:
        seen_mark_ids: set[str] = set()

        for mark in self.marks:
            if mark.id in seen_mark_ids:
                raise RangoliDesignError(
                    f"Duplicate mark ID: {mark.id!r}"
                )

            seen_mark_ids.add(
                mark.id
            )

            if mark.center not in self._point_map:
                raise RangoliReferenceError(
                    f"Mark {mark.id!r} references missing "
                    f"center point {mark.center!r}."
                )

    def _validate_palette(
        self,
    ) -> None:
        palette_values = [
            color.value
            for color in self.palette
        ]

        if len(palette_values) != len(
            set(palette_values)
        ):
            raise RangoliDesignError(
                "Palette contains duplicate ARGB values."
            )

        if self.fill_regions and self.palette:
            palette_set = set(
                palette_values
            )

            for region in self.fill_regions:
                if (
                    region.target_color
                    not in palette_set
                ):
                    raise RangoliDesignError(
                        f"Fill region {region.id} uses "
                        f"{argb_to_hex(region.target_color)}, "
                        "which is not present in palette."
                    )

    def _validate_gameplay(
        self,
    ) -> None:
        gameplay_paths = [
            path
            for path in self.paths
            if path.purpose is PathPurpose.GAMEPLAY
        ]

        if not gameplay_paths:
            raise RangoliDesignError(
                f"Level {self.level_id} has no gameplay paths."
            )

        required_gameplay_paths = [
            path
            for path in gameplay_paths
            if path.required
        ]

        if not required_gameplay_paths:
            raise RangoliDesignError(
                f"Level {self.level_id} has no required gameplay paths."
            )

        interactive_points = [
            point
            for point in self.points
            if point.interactive
        ]

        if not interactive_points:
            raise RangoliDesignError(
                f"Level {self.level_id} has no interactive points."
            )

    def _validate_geometry_degeneracy(
        self,
    ) -> None:
        """
        Prevent accidental zero-length segments.
        """

        for path in self.paths:
            for segment in path.segments:
                start = self.point(
                    segment.start
                )

                end = self.point(
                    segment.end
                )

                if start.distance_to(end) <= 1e-9:
                    raise RangoliGeometryError(
                        f"Path {path.id} contains zero-length "
                        f"segment {segment.start!r} -> "
                        f"{segment.end!r}."
                    )

    # =========================================================================
    # LOOKUPS
    # =========================================================================

    @property
    def point_map(
        self,
    ) -> Mapping[str, RangoliPoint]:
        return self._point_map

    def point(
        self,
        point_id: str,
    ) -> RangoliPoint:
        try:
            return self._point_map[
                point_id
            ]
        except KeyError as error:
            raise RangoliReferenceError(
                f"Unknown point: {point_id!r}"
            ) from error

    def path(
        self,
        path_id: int,
    ) -> RangoliPath:
        try:
            return self._path_map[
                path_id
            ]
        except KeyError as error:
            raise RangoliReferenceError(
                f"Unknown path: {path_id}"
            ) from error

    def fill_region(
        self,
        region_id: int,
    ) -> RangoliFillRegion:
        try:
            return self._fill_map[
                region_id
            ]
        except KeyError as error:
            raise RangoliReferenceError(
                f"Unknown fill region: {region_id}"
            ) from error

    # =========================================================================
    # DERIVED COLLECTIONS
    # =========================================================================

    @property
    def visible_dots(
        self,
    ) -> tuple[RangoliPoint, ...]:
        return tuple(
            point
            for point in self.points
            if point.role is PointRole.VISIBLE_DOT
        )

    @property
    def interactive_points(
        self,
    ) -> tuple[RangoliPoint, ...]:
        return tuple(
            point
            for point in self.points
            if point.interactive
        )

    @property
    def control_points(
        self,
    ) -> tuple[RangoliPoint, ...]:
        return tuple(
            point
            for point in self.points
            if point.role is PointRole.CONTROL
        )

    @property
    def gameplay_paths(
        self,
    ) -> tuple[RangoliPath, ...]:
        return tuple(
            sorted(
                (
                    path
                    for path in self.paths
                    if (
                        path.purpose
                        is PathPurpose.GAMEPLAY
                    )
                ),
                key=lambda path: (
                    path.draw_order,
                    path.id,
                ),
            )
        )

    @property
    def reference_paths(
        self,
    ) -> tuple[RangoliPath, ...]:
        """
        Paths intended to appear in finished artwork.

        GUIDE paths are intentionally excluded.
        """

        return tuple(
            sorted(
                (
                    path
                    for path in self.paths
                    if path.purpose
                    is not PathPurpose.GUIDE
                ),
                key=lambda path: (
                    path.draw_order,
                    path.id,
                ),
            )
        )

    @property
    def required_path_count(
        self,
    ) -> int:
        return sum(
            1
            for path in self.gameplay_paths
            if path.required
        )

    @property
    def required_fill_count(
        self,
    ) -> int:
        return sum(
            1
            for region in self.fill_regions
            if region.required
        )

    @property
    def has_coloring(
        self,
    ) -> bool:
        return bool(
            self.fill_regions
        )

    @property
    def effective_palette_values(
        self,
    ) -> tuple[int, ...]:
        """
        Use explicit authored palette when available.

        Otherwise derive colors from fill regions.
        """

        if self.palette:
            return tuple(
                color.value
                for color in self.palette
            )

        seen: set[int] = set()

        result: list[int] = []

        for region in self.fill_regions:
            if (
                region.target_color
                not in seen
            ):
                seen.add(
                    region.target_color
                )

                result.append(
                    region.target_color
                )

        return tuple(
            result
        )

    # =========================================================================
    # BOUNDS
    # =========================================================================

    def geometry_bounds(
        self,
        *,
        include_controls: bool = True,
    ) -> tuple[
        float,
        float,
        float,
        float,
    ]:
        """
        Return normalized:

            min_x,
            min_y,
            max_x,
            max_y

        Useful for automatically centering/cropping reference exports.
        """

        if include_controls:
            relevant = self.points
        else:
            relevant = tuple(
                point
                for point in self.points
                if (
                    point.role
                    is not PointRole.CONTROL
                )
            )

        if not relevant:
            raise RangoliGeometryError(
                "Cannot compute bounds for empty geometry."
            )

        xs = [
            point.x
            for point in relevant
        ]

        ys = [
            point.y
            for point in relevant
        ]

        return (
            min(xs),
            min(ys),
            max(xs),
            max(ys),
        )

    # =========================================================================
    # PATH SAMPLING
    # =========================================================================

    def sampled_gameplay_paths(
        self,
        *,
        steps_per_segment: int = 24,
    ) -> dict[
        int,
        list[tuple[float, float]],
    ]:
        """
        Sample all gameplay paths.

        Very useful for:

            - rendering
            - hit corridors
            - testing
            - temporary Flutter polyline export
        """

        return {
            path.id: path.sampled_points(
                self._point_map,
                steps_per_segment=steps_per_segment,
            )
            for path in self.gameplay_paths
        }

    # =========================================================================
    # JSON EXPORT
    # =========================================================================

    def to_json(
        self,
        *,
        include_sampled_paths: bool = False,
        sampled_steps_per_segment: int = 24,
    ) -> dict[str, Any]:
        """
        Serialize complete canonical design.

        This is NOT yet the final Flutter adapter.

        The Flutter exporter can transform this canonical representation
        into whatever the Dart runtime model requires.
        """

        result: dict[str, Any] = {
            "schemaVersion": self.schema_version,
            "levelId": self.level_id,
            "slug": self.slug,
            "name": self.name,
            "difficulty": self.difficulty.value,
            "gridRows": self.grid_rows,
            "gridColumns": self.grid_columns,
            "materialStyle": (
                self.material_style.value
            ),
            "culturalContext": (
                self.cultural_context.to_json()
            ),
            "points": [
                point.to_json()
                for point in self.points
            ],
            "paths": [
                path.to_json()
                for path in self.paths
            ],
            "fillRegions": [
                region.to_json()
                for region in self.fill_regions
            ],
            "marks": [
                mark.to_json()
                for mark in self.marks
            ],
            "palette": [
                color.to_json()
                for color in self.palette
            ],
            "allowedColorValues": list(
                self.effective_palette_values
            ),
            "renderProfile": (
                self.render_profile.to_json()
            ),
            "rewardCoins": self.reward_coins,
            "designNotes": self.design_notes,
        }

        if include_sampled_paths:
            result["sampledGameplayPaths"] = {
                str(path_id): [
                    {
                        "x": x,
                        "y": y,
                    }
                    for x, y in samples
                ]
                for path_id, samples in (
                    self.sampled_gameplay_paths(
                        steps_per_segment=(
                            sampled_steps_per_segment
                        )
                    ).items()
                )
            }

        return result

    # =========================================================================
    # DEBUG SUMMARY
    # =========================================================================

    def summary(
        self,
    ) -> str:
        """
        Human-readable design summary for command-line tooling.
        """

        bounds = self.geometry_bounds()

        return "\n".join(
            [
                (
                    f"Level {self.level_id:03d} — "
                    f"{self.name}"
                ),
                f"Slug: {self.slug}",
                (
                    "Tradition: "
                    f"{self.cultural_context.tradition}"
                ),
                (
                    "Region: "
                    f"{self.cultural_context.region}"
                ),
                (
                    "Evidence: "
                    f"{self.cultural_context.evidence.value}"
                ),
                (
                    "Material: "
                    f"{self.material_style.value}"
                ),
                (
                    "Difficulty: "
                    f"{self.difficulty.value}"
                ),
                (
                    "Grid: "
                    f"{self.grid_rows}x"
                    f"{self.grid_columns}"
                ),
                (
                    "Points: "
                    f"{len(self.points)} "
                    f"({len(self.visible_dots)} visible, "
                    f"{len(self.control_points)} controls)"
                ),
                (
                    "Gameplay paths: "
                    f"{len(self.gameplay_paths)}"
                ),
                (
                    "Required paths: "
                    f"{self.required_path_count}"
                ),
                (
                    "Fill regions: "
                    f"{len(self.fill_regions)}"
                ),
                (
                    "Marks: "
                    f"{len(self.marks)}"
                ),
                (
                    "Bounds: "
                    f"x={bounds[0]:.3f}..{bounds[2]:.3f}, "
                    f"y={bounds[1]:.3f}..{bounds[3]:.3f}"
                ),
            ]
        )


# =============================================================================
# CONVENIENCE BUILDERS
# =============================================================================


def visible_dot(
    point_id: str,
    x: float,
    y: float,
    *,
    start_candidate: bool = False,
    label: str | None = None,
) -> RangoliPoint:
    """
    Convenience constructor for an interactive visible gameplay dot.
    """

    return RangoliPoint(
        id=point_id,
        x=x,
        y=y,
        role=PointRole.VISIBLE_DOT,
        interactive=True,
        start_candidate=start_candidate,
        label=label,
    )


def anchor_point(
    point_id: str,
    x: float,
    y: float,
    *,
    interactive: bool = False,
    start_candidate: bool = False,
    label: str | None = None,
) -> RangoliPoint:
    """
    Convenience constructor for an invisible path anchor.
    """

    return RangoliPoint(
        id=point_id,
        x=x,
        y=y,
        role=PointRole.PATH_ANCHOR,
        interactive=interactive,
        start_candidate=start_candidate,
        label=label,
    )


def control_point(
    point_id: str,
    x: float,
    y: float,
    *,
    label: str | None = None,
) -> RangoliPoint:
    """
    Convenience constructor for an invisible Bézier control point.
    """

    return RangoliPoint(
        id=point_id,
        x=x,
        y=y,
        role=PointRole.CONTROL,
        interactive=False,
        start_candidate=False,
        label=label,
    )


def fill_vertex(
    point_id: str,
    x: float,
    y: float,
    *,
    label: str | None = None,
) -> RangoliPoint:
    """
    Convenience constructor for an invisible fill polygon vertex.
    """

    return RangoliPoint(
        id=point_id,
        x=x,
        y=y,
        role=PointRole.FILL_VERTEX,
        interactive=False,
        start_candidate=False,
        label=label,
    )


def decoration_anchor(
    point_id: str,
    x: float,
    y: float,
    *,
    label: str | None = None,
) -> RangoliPoint:
    """
    Convenience constructor for a static decorative mark anchor.
    """

    return RangoliPoint(
        id=point_id,
        x=x,
        y=y,
        role=PointRole.DECORATION_ANCHOR,
        interactive=False,
        start_candidate=False,
        label=label,
    )


# =============================================================================
# PATH-BUILDING HELPERS
# =============================================================================


def line_path(
    *,
    path_id: int,
    point_ids: Sequence[str],
    closed: bool = False,
    purpose: PathPurpose = PathPurpose.GAMEPLAY,
    required: bool = True,
    reverse_allowed: bool = True,
    stroke_role: StrokeRole = StrokeRole.PRIMARY,
    draw_order: int = 0,
    label: str | None = None,
) -> RangoliPath:
    """
    Build a path consisting entirely of straight segments.

    When closed=True, the function automatically adds the final segment
    back to the first point when needed.

    Example:

        line_path(
            path_id=1,
            point_ids=("north", "east", "south", "west"),
            closed=True,
        )
    """

    if len(point_ids) < 2:
        raise RangoliGeometryError(
            "line_path requires at least two point IDs."
        )

    ids = list(
        point_ids
    )

    if closed and ids[-1] != ids[0]:
        ids.append(
            ids[0]
        )

    segments = tuple(
        RangoliSegment.line(
            start,
            end,
        )
        for start, end in zip(
            ids,
            ids[1:],
        )
    )

    return RangoliPath(
        id=path_id,
        segments=segments,
        closed=closed,
        purpose=purpose,
        required=required,
        reverse_allowed=reverse_allowed,
        stroke_role=stroke_role,
        draw_order=draw_order,
        label=label,
    )


# =============================================================================
# CUBIC CIRCLE HELPER
# =============================================================================


def cubic_circle_segments(
    *,
    top: str,
    right: str,
    bottom: str,
    left: str,
    top_right_c1: str,
    top_right_c2: str,
    right_bottom_c1: str,
    right_bottom_c2: str,
    bottom_left_c1: str,
    bottom_left_c2: str,
    left_top_c1: str,
    left_top_c2: str,
) -> tuple[RangoliSegment, ...]:
    """
    Build a four-cubic closed circle/ellipse-like path.

    This helper intentionally accepts authored point IDs rather than
    calculating geometry automatically.

    Why?

    Because traditional Rangoli should not always be mechanically perfect.
    Designers may intentionally alter controls to produce a more organic
    petal/ring shape.
    """

    return (
        RangoliSegment.cubic(
            top,
            top_right_c1,
            top_right_c2,
            right,
        ),
        RangoliSegment.cubic(
            right,
            right_bottom_c1,
            right_bottom_c2,
            bottom,
        ),
        RangoliSegment.cubic(
            bottom,
            bottom_left_c1,
            bottom_left_c2,
            left,
        ),
        RangoliSegment.cubic(
            left,
            left_top_c1,
            left_top_c2,
            top,
        ),
    )


# =============================================================================
# UTILITY — NORMALIZED GRID POINT
# =============================================================================


def normalized_grid_position(
    *,
    row: int,
    column: int,
    rows: int,
    columns: int,
    padding: float = 0.12,
) -> tuple[float, float]:
    """
    Generate a regular normalized grid position.

    Indices are zero-based.

    Example:

        normalized_grid_position(
            row=0,
            column=1,
            rows=3,
            columns=3,
        )

    This is useful for visible puzzle dots, but NOT every Rangoli point needs
    to sit on a regular grid.

    Curves and artistic motifs should freely use invisible anchor/control
    points between visible dots.
    """

    if rows < 2 or columns < 2:
        raise RangoliGeometryError(
            "Grid rows/columns must be >= 2."
        )

    if not 0 <= row < rows:
        raise RangoliGeometryError(
            f"row={row} outside grid."
        )

    if not 0 <= column < columns:
        raise RangoliGeometryError(
            f"column={column} outside grid."
        )

    if not 0.0 <= padding < 0.5:
        raise RangoliGeometryError(
            "padding must be >= 0 and < 0.5."
        )

    usable = 1.0 - (padding * 2.0)

    x = (
        padding
        + (
            usable
            * column
            / (columns - 1)
        )
    )

    y = (
        padding
        + (
            usable
            * row
            / (rows - 1)
        )
    )

    return x, y


# =============================================================================
# UTILITY — BATCH GRID DOT CREATION
# =============================================================================


def make_visible_dot_grid(
    *,
    rows: int,
    columns: int,
    padding: float = 0.12,
    id_prefix: str = "dot",
    start_candidate_ids: Iterable[str] = (),
) -> tuple[RangoliPoint, ...]:
    """
    Create a regular visible interactive dot grid.

    IDs are row-major:

        dot_01
        dot_02
        ...

    For a 3x3 grid:

        dot_01  dot_02  dot_03
        dot_04  dot_05  dot_06
        dot_07  dot_08  dot_09
    """

    start_ids = set(
        start_candidate_ids
    )

    points: list[RangoliPoint] = []

    count = rows * columns

    width = max(
        2,
        len(str(count)),
    )

    index = 1

    for row in range(rows):
        for column in range(columns):
            point_id = (
                f"{id_prefix}_"
                f"{index:0{width}d}"
            )

            x, y = normalized_grid_position(
                row=row,
                column=column,
                rows=rows,
                columns=columns,
                padding=padding,
            )

            points.append(
                visible_dot(
                    point_id,
                    x,
                    y,
                    start_candidate=(
                        point_id
                        in start_ids
                    ),
                )
            )

            index += 1

    return tuple(
        points
    )


# =============================================================================
# PUBLIC EXPORT LIST
# =============================================================================

__all__ = [
    "RANGOLI_SCHEMA_VERSION",
    "RangoliDesignError",
    "RangoliGeometryError",
    "RangoliReferenceError",
    "RangoliMaterialStyle",
    "RangoliDifficulty",
    "EvidenceLevel",
    "PointRole",
    "SegmentType",
    "PathPurpose",
    "StrokeRole",
    "MarkType",
    "ColorRole",
    "RangoliPoint",
    "RangoliSegment",
    "RangoliPath",
    "RangoliFillRegion",
    "RangoliMark",
    "RangoliColor",
    "RangoliCulturalContext",
    "RangoliRenderProfile",
    "RangoliDesign",
    "validate_argb",
    "argb_to_hex",
    "visible_dot",
    "anchor_point",
    "control_point",
    "fill_vertex",
    "decoration_anchor",
    "line_path",
    "cubic_circle_segments",
    "normalized_grid_position",
    "make_visible_dot_grid",
]