import '../../models/rangoli_dot.dart';
import '../../models/rangoli_fill_region.dart';
import '../../models/rangoli_level.dart';
import '../../models/rangoli_path.dart';
import '../../models/rangoli_path_segment.dart';

const double _kappa = 0.5522847498307936;

const double _secondaryStrokeMultiplier =
    0.0115 / 0.0145;

const double _detailStrokeMultiplier =
    0.0072 / 0.0145;

const String _referenceAsset =
    'assets/images/rangoli/references/level_001_threshold_diamond.png';

const String _thumbnailAsset =
    'assets/images/rangoli/thumbnails/level_001_threshold_diamond_thumbnail.png';

final RangoliLevel level001ThresholdDiamond =
    RangoliLevel(
  id: 1,
  name: 'Threshold Diamond',
  region: 'Pan-India',
  style: 'Threshold Rangoli-Inspired',
  difficulty: RangoliDifficulty.beginner,
  gridRows: 3,
  gridColumns: 3,
  dots: _dots,
  paths: _paths,
  materialStyle: RangoliMaterialStyle.riceFlour,
  referenceAsset: _referenceAsset,
  thumbnailAsset: _thumbnailAsset,
  rewardCoins: 10,
);

const List<RangoliDot> _dots =
    <RangoliDot>[
  RangoliDot(
    id: 1,
    x: 0.28,
    y: 0.28,
  ),
  RangoliDot(
    id: 2,
    x: 0.50,
    y: 0.28,
  ),
  RangoliDot(
    id: 3,
    x: 0.72,
    y: 0.28,
  ),
  RangoliDot(
    id: 4,
    x: 0.28,
    y: 0.50,
  ),
  RangoliDot(
    id: 5,
    x: 0.50,
    y: 0.50,
  ),
  RangoliDot(
    id: 6,
    x: 0.72,
    y: 0.50,
  ),
  RangoliDot(
    id: 7,
    x: 0.28,
    y: 0.72,
  ),
  RangoliDot(
    id: 8,
    x: 0.50,
    y: 0.72,
  ),
  RangoliDot(
    id: 9,
    x: 0.72,
    y: 0.72,
  ),
  RangoliDot(
    id: 10,
    x: 0.425,
    y: 0.185,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 11,
    x: 0.500,
    y: 0.105,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 12,
    x: 0.575,
    y: 0.185,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 13,
    x: 0.815,
    y: 0.425,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 14,
    x: 0.895,
    y: 0.500,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 15,
    x: 0.815,
    y: 0.575,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 16,
    x: 0.575,
    y: 0.815,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 17,
    x: 0.500,
    y: 0.895,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 18,
    x: 0.425,
    y: 0.815,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 19,
    x: 0.185,
    y: 0.575,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 20,
    x: 0.105,
    y: 0.500,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 21,
    x: 0.185,
    y: 0.425,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 22,
    x: 0.28,
    y: 0.24,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 23,
    x: 0.32,
    y: 0.28,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 24,
    x: 0.28,
    y: 0.32,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 25,
    x: 0.24,
    y: 0.28,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 26,
    x: 0.72,
    y: 0.24,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 27,
    x: 0.76,
    y: 0.28,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 28,
    x: 0.72,
    y: 0.32,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 29,
    x: 0.68,
    y: 0.28,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 30,
    x: 0.72,
    y: 0.68,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 31,
    x: 0.76,
    y: 0.72,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 32,
    x: 0.72,
    y: 0.76,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 33,
    x: 0.68,
    y: 0.72,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 34,
    x: 0.28,
    y: 0.68,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 35,
    x: 0.32,
    y: 0.72,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 36,
    x: 0.28,
    y: 0.76,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 37,
    x: 0.24,
    y: 0.72,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 38,
    x: 0.50,
    y: 0.475,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 39,
    x: 0.525,
    y: 0.50,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 40,
    x: 0.50,
    y: 0.525,
    role: RangoliDotRole.interactiveAnchor,
  ),
  RangoliDot(
    id: 41,
    x: 0.475,
    y: 0.50,
    role: RangoliDotRole.interactiveAnchor,
  ),
];

final List<RangoliPath> _paths =
    <RangoliPath>[
  RangoliPath(
    id: 1,
    dotIds: const <int>[
      2,
      6,
      8,
      4,
    ],
    segments: <RangoliPathSegment>[
      RangoliPathSegment.line(
        start: const RangoliGeometryPoint(
          x: 0.50,
          y: 0.28,
        ),
        end: const RangoliGeometryPoint(
          x: 0.72,
          y: 0.50,
        ),
      ),
      RangoliPathSegment.line(
        start: const RangoliGeometryPoint(
          x: 0.72,
          y: 0.50,
        ),
        end: const RangoliGeometryPoint(
          x: 0.50,
          y: 0.72,
        ),
      ),
      RangoliPathSegment.line(
        start: const RangoliGeometryPoint(
          x: 0.50,
          y: 0.72,
        ),
        end: const RangoliGeometryPoint(
          x: 0.28,
          y: 0.50,
        ),
      ),
      RangoliPathSegment.line(
        start: const RangoliGeometryPoint(
          x: 0.28,
          y: 0.50,
        ),
        end: const RangoliGeometryPoint(
          x: 0.50,
          y: 0.28,
        ),
      ),
    ],
    isClosed: true,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 2,
    dotIds: const <int>[
      10,
      11,
      12,
    ],
    segments: <RangoliPathSegment>[
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.425,
          y: 0.185,
        ),
        control: const RangoliGeometryPoint(
          x: 0.467,
          y: 0.170,
        ),
        end: const RangoliGeometryPoint(
          x: 0.500,
          y: 0.105,
        ),
      ),
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.500,
          y: 0.105,
        ),
        control: const RangoliGeometryPoint(
          x: 0.533,
          y: 0.170,
        ),
        end: const RangoliGeometryPoint(
          x: 0.575,
          y: 0.185,
        ),
      ),
    ],
    strokeWidthMultiplier:
        _secondaryStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 3,
    dotIds: const <int>[
      13,
      14,
      15,
    ],
    segments: <RangoliPathSegment>[
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.815,
          y: 0.425,
        ),
        control: const RangoliGeometryPoint(
          x: 0.830,
          y: 0.467,
        ),
        end: const RangoliGeometryPoint(
          x: 0.895,
          y: 0.500,
        ),
      ),
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.895,
          y: 0.500,
        ),
        control: const RangoliGeometryPoint(
          x: 0.830,
          y: 0.533,
        ),
        end: const RangoliGeometryPoint(
          x: 0.815,
          y: 0.575,
        ),
      ),
    ],
    strokeWidthMultiplier:
        _secondaryStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 4,
    dotIds: const <int>[
      16,
      17,
      18,
    ],
    segments: <RangoliPathSegment>[
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.575,
          y: 0.815,
        ),
        control: const RangoliGeometryPoint(
          x: 0.533,
          y: 0.830,
        ),
        end: const RangoliGeometryPoint(
          x: 0.500,
          y: 0.895,
        ),
      ),
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.500,
          y: 0.895,
        ),
        control: const RangoliGeometryPoint(
          x: 0.467,
          y: 0.830,
        ),
        end: const RangoliGeometryPoint(
          x: 0.425,
          y: 0.815,
        ),
      ),
    ],
    strokeWidthMultiplier:
        _secondaryStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 5,
    dotIds: const <int>[
      19,
      20,
      21,
    ],
    segments: <RangoliPathSegment>[
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.185,
          y: 0.575,
        ),
        control: const RangoliGeometryPoint(
          x: 0.170,
          y: 0.533,
        ),
        end: const RangoliGeometryPoint(
          x: 0.105,
          y: 0.500,
        ),
      ),
      RangoliPathSegment.quadratic(
        start: const RangoliGeometryPoint(
          x: 0.105,
          y: 0.500,
        ),
        control: const RangoliGeometryPoint(
          x: 0.170,
          y: 0.467,
        ),
        end: const RangoliGeometryPoint(
          x: 0.185,
          y: 0.425,
        ),
      ),
    ],
    strokeWidthMultiplier:
        _secondaryStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 6,
    dotIds: const <int>[
      22,
      23,
      24,
      25,
    ],
    segments: _ringSegments(
      centerX: 0.28,
      centerY: 0.28,
      radius: 0.040,
    ),
    isClosed: true,
    strokeWidthMultiplier:
        _detailStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 7,
    dotIds: const <int>[
      26,
      27,
      28,
      29,
    ],
    segments: _ringSegments(
      centerX: 0.72,
      centerY: 0.28,
      radius: 0.040,
    ),
    isClosed: true,
    strokeWidthMultiplier:
        _detailStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 8,
    dotIds: const <int>[
      30,
      31,
      32,
      33,
    ],
    segments: _ringSegments(
      centerX: 0.72,
      centerY: 0.72,
      radius: 0.040,
    ),
    isClosed: true,
    strokeWidthMultiplier:
        _detailStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 9,
    dotIds: const <int>[
      34,
      35,
      36,
      37,
    ],
    segments: _ringSegments(
      centerX: 0.28,
      centerY: 0.72,
      radius: 0.040,
    ),
    isClosed: true,
    strokeWidthMultiplier:
        _detailStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
  RangoliPath(
    id: 10,
    dotIds: const <int>[
      38,
      39,
      40,
      41,
    ],
    segments: _ringSegments(
      centerX: 0.50,
      centerY: 0.50,
      radius: 0.025,
    ),
    isClosed: true,
    strokeWidthMultiplier:
        _detailStrokeMultiplier,
    purpose: RangoliPathPurpose.gameplay,
    isRequired: true,
    allowReverse: true,
  ),
];

List<RangoliPathSegment> _ringSegments({
  required double centerX,
  required double centerY,
  required double radius,
}) {
  final controlDistance =
      radius * _kappa;

  final top = RangoliGeometryPoint(
    x: centerX,
    y: centerY - radius,
  );

  final right = RangoliGeometryPoint(
    x: centerX + radius,
    y: centerY,
  );

  final bottom = RangoliGeometryPoint(
    x: centerX,
    y: centerY + radius,
  );

  final left = RangoliGeometryPoint(
    x: centerX - radius,
    y: centerY,
  );

  return <RangoliPathSegment>[
    RangoliPathSegment.cubic(
      start: top,
      control1: RangoliGeometryPoint(
        x: centerX + controlDistance,
        y: centerY - radius,
      ),
      control2: RangoliGeometryPoint(
        x: centerX + radius,
        y: centerY - controlDistance,
      ),
      end: right,
    ),
    RangoliPathSegment.cubic(
      start: right,
      control1: RangoliGeometryPoint(
        x: centerX + radius,
        y: centerY + controlDistance,
      ),
      control2: RangoliGeometryPoint(
        x: centerX + controlDistance,
        y: centerY + radius,
      ),
      end: bottom,
    ),
    RangoliPathSegment.cubic(
      start: bottom,
      control1: RangoliGeometryPoint(
        x: centerX - controlDistance,
        y: centerY + radius,
      ),
      control2: RangoliGeometryPoint(
        x: centerX - radius,
        y: centerY + controlDistance,
      ),
      end: left,
    ),
    RangoliPathSegment.cubic(
      start: left,
      control1: RangoliGeometryPoint(
        x: centerX - radius,
        y: centerY - controlDistance,
      ),
      control2: RangoliGeometryPoint(
        x: centerX - controlDistance,
        y: centerY - radius,
      ),
      end: top,
    ),
  ];
}