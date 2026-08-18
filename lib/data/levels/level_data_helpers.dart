import '../../models/rangoli_dot.dart';
import '../../models/rangoli_path.dart';

/// Helper utilities used only while defining Rangoli level data.
///
/// These functions keep the 100-level campaign files compact,
/// readable and easier to tune.
///
/// Important:
/// These helpers only generate level DATA.
/// They do not change gameplay rules or validation behavior.
abstract final class LevelDataHelpers {
  // ---------------------------------------------------------------------------
  // Dot grids
  // ---------------------------------------------------------------------------

  /// Generates a regularly spaced normalized dot grid.
  ///
  /// Dot IDs are assigned row-by-row starting from 1.
  ///
  /// Example 3x3:
  ///
  /// 1   2   3
  /// 4   5   6
  /// 7   8   9
  ///
  /// [anchorDotIds] can be used to mark important starting dots.
  ///
  /// This becomes useful on Hard levels where only anchor dots
  /// receive minimal automatic guidance.
  static List<RangoliDot> gridDots({
    required int rows,
    required int columns,
    double padding = 0.15,
    Set<int> anchorDotIds = const <int>{},
  }) {
    assert(rows >= 2);
    assert(columns >= 2);
    assert(padding >= 0);
    assert(padding < 0.5);

    final dots = <RangoliDot>[];

    final usableWidth =
        1.0 - (padding * 2);

    final usableHeight =
        1.0 - (padding * 2);

    final horizontalGap =
        usableWidth / (columns - 1);

    final verticalGap =
        usableHeight / (rows - 1);

    var id = 1;

    for (var row = 0; row < rows; row++) {
      for (
        var column = 0;
        column < columns;
        column++
      ) {
        dots.add(
          RangoliDot(
            id: id,
            x: padding +
                (column * horizontalGap),
            y: padding +
                (row * verticalGap),
            isAnchor:
                anchorDotIds.contains(id),
          ),
        );

        id++;
      }
    }

    return List<RangoliDot>.unmodifiable(
      dots,
    );
  }

  /// Converts a row + column position into its dot ID.
  ///
  /// Rows and columns are zero-based.
  ///
  /// Example for a 3-column board:
  ///
  /// dotId(
  ///   row: 1,
  ///   column: 1,
  ///   columns: 3,
  /// )
  ///
  /// returns dot ID 5.
  static int dotId({
    required int row,
    required int column,
    required int columns,
  }) {
    assert(row >= 0);
    assert(column >= 0);
    assert(columns >= 2);
    assert(column < columns);

    return (row * columns) +
        column +
        1;
  }

  // ---------------------------------------------------------------------------
  // Path creation
  // ---------------------------------------------------------------------------

  /// Creates RangoliPath objects from simple dot sequences.
  ///
  /// Example:
  ///
  /// pathsFromSequences([
  ///   [1, 2, 5],
  ///   [5, 8, 9],
  /// ])
  ///
  /// automatically produces Path 1 and Path 2.
  ///
  /// [closedPaths] contains PATH IDs, not dot IDs.
  ///
  /// Example:
  ///
  /// closedPaths: {1, 3}
  ///
  /// means Path 1 and Path 3 are closed loops.
  static List<RangoliPath> pathsFromSequences(
    List<List<int>> sequences, {
    Set<int> closedPaths = const <int>{},
    Map<int, double> strokeWidthMultipliers =
        const <int, double>{},
  }) {
    return List<RangoliPath>.generate(
      sequences.length,
      (index) {
        final pathId =
            index + 1;

        final sequence =
            sequences[index];

        assert(
          sequence.length >= 2,
          'Every Rangoli path should contain at least two dots.',
        );

        return RangoliPath(
          id: pathId,
          dotIds:
              List<int>.unmodifiable(
            sequence,
          ),
          isClosed:
              closedPaths.contains(
            pathId,
          ),
          strokeWidthMultiplier:
              strokeWidthMultipliers[
                      pathId] ??
                  1.0,
        );
      },
      growable: false,
    );
  }

  // ---------------------------------------------------------------------------
  // Anchor helpers
  // ---------------------------------------------------------------------------

  /// Returns useful starting-anchor IDs from path sequences.
  ///
  /// For open paths the first and last dots are returned because
  /// gameplay currently allows drawing open paths in either direction.
  ///
  /// Closed paths are ignored by default because any dot in a closed
  /// path may legally be a starting point.
  static Set<int> anchorsFromSequences(
    List<List<int>> sequences, {
    Set<int> closedPaths = const <int>{},
    bool includeClosedPathFirstDot = false,
  }) {
    final result =
        <int>{};

    for (
      var index = 0;
      index < sequences.length;
      index++
    ) {
      final sequence =
          sequences[index];

      if (sequence.isEmpty) {
        continue;
      }

      final pathId =
          index + 1;

      final isClosed =
          closedPaths.contains(
        pathId,
      );

      if (isClosed) {
        if (includeClosedPathFirstDot) {
          result.add(
            sequence.first,
          );
        }

        continue;
      }

      result
        ..add(
          sequence.first,
        )
        ..add(
          sequence.last,
        );
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // Perimeters / rings
  // ---------------------------------------------------------------------------

  /// Returns dot IDs forming a rectangular perimeter.
  ///
  /// [inset] allows nested rings.
  ///
  /// Example 5x5:
  ///
  /// inset 0 = outside border
  /// inset 1 = inner 3x3 border
  ///
  /// Do NOT repeat the first dot at the end.
  /// RangoliPath.isClosed handles closing the loop.
  static List<int> perimeterPath({
    required int rows,
    required int columns,
    int inset = 0,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);
    assert(inset >= 0);

    final top =
        inset;

    final left =
        inset;

    final bottom =
        rows - 1 - inset;

    final right =
        columns - 1 - inset;

    assert(top <= bottom);
    assert(left <= right);

    final ids =
        <int>[];

    // One-row ring.
    if (top == bottom) {
      for (
        var column = left;
        column <= right;
        column++
      ) {
        ids.add(
          dotId(
            row: top,
            column: column,
            columns: columns,
          ),
        );
      }

      return ids;
    }

    // One-column ring.
    if (left == right) {
      for (
        var row = top;
        row <= bottom;
        row++
      ) {
        ids.add(
          dotId(
            row: row,
            column: left,
            columns: columns,
          ),
        );
      }

      return ids;
    }

    // Top edge.
    for (
      var column = left;
      column <= right;
      column++
    ) {
      ids.add(
        dotId(
          row: top,
          column: column,
          columns: columns,
        ),
      );
    }

    // Right edge.
    for (
      var row = top + 1;
      row <= bottom;
      row++
    ) {
      ids.add(
        dotId(
          row: row,
          column: right,
          columns: columns,
        ),
      );
    }

    // Bottom edge.
    for (
      var column = right - 1;
      column >= left;
      column--
    ) {
      ids.add(
        dotId(
          row: bottom,
          column: column,
          columns: columns,
        ),
      );
    }

    // Left edge.
    for (
      var row = bottom - 1;
      row > top;
      row--
    ) {
      ids.add(
        dotId(
          row: row,
          column: left,
          columns: columns,
        ),
      );
    }

    return ids;
  }

  /// Creates all possible nested rectangular rings.
  ///
  /// Useful for Medium, Hard and Master Rangolis.
  ///
  /// Example 6x6 produces:
  ///
  /// outer 6x6 ring
  /// inner 4x4 ring
  /// inner 2x2 ring
  static List<List<int>> concentricPerimeters({
    required int rows,
    required int columns,
    int? maximumLayers,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    final possibleLayers =
        ((rows < columns ? rows : columns) /
                2)
            .floor();

    final layerCount =
        maximumLayers == null
            ? possibleLayers
            : maximumLayers
                .clamp(
                  0,
                  possibleLayers,
                )
                .toInt();

    final result =
        <List<int>>[];

    for (
      var inset = 0;
      inset < layerCount;
      inset++
    ) {
      final path =
          perimeterPath(
        rows: rows,
        columns: columns,
        inset: inset,
      );

      if (path.length >= 2) {
        result.add(
          path,
        );
      }
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // Rows / columns
  // ---------------------------------------------------------------------------

  /// Returns every dot in one grid row from left to right.
  static List<int> rowPath({
    required int row,
    required int rows,
    required int columns,
    bool reversed = false,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);
    assert(row >= 0);
    assert(row < rows);

    final result =
        List<int>.generate(
      columns,
      (column) => dotId(
        row: row,
        column: column,
        columns: columns,
      ),
      growable: false,
    );

    if (reversed) {
      return result.reversed
          .toList(
        growable: false,
      );
    }

    return result;
  }

  /// Returns every dot in one grid column from top to bottom.
  static List<int> columnPath({
    required int column,
    required int rows,
    required int columns,
    bool reversed = false,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);
    assert(column >= 0);
    assert(column < columns);

    final result =
        List<int>.generate(
      rows,
      (row) => dotId(
        row: row,
        column: column,
        columns: columns,
      ),
      growable: false,
    );

    if (reversed) {
      return result.reversed
          .toList(
        growable: false,
      );
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // Diagonals
  // ---------------------------------------------------------------------------

  /// Creates a diagonal running from top-left to bottom-right.
  static List<int> mainDiagonal({
    required int gridSize,
  }) {
    assert(gridSize >= 2);

    return List<int>.generate(
      gridSize,
      (index) => dotId(
        row: index,
        column: index,
        columns: gridSize,
      ),
      growable: false,
    );
  }

  /// Creates a diagonal running from top-right to bottom-left.
  static List<int> reverseDiagonal({
    required int gridSize,
  }) {
    assert(gridSize >= 2);

    return List<int>.generate(
      gridSize,
      (index) => dotId(
        row: index,
        column:
            gridSize - 1 - index,
        columns: gridSize,
      ),
      growable: false,
    );
  }

  // ---------------------------------------------------------------------------
  // Diamond
  // ---------------------------------------------------------------------------

  /// Creates a simple four-point diamond inside a grid.
  ///
  /// Best with odd-sized grids such as 3x3 or 5x5.
  ///
  /// Example 5x5:
  ///
  ///       top
  ///
  /// left       right
  ///
  ///      bottom
  ///
  /// Mark the resulting path as closed when creating
  /// RangoliPath data.
  static List<int> diamondPath({
    required int rows,
    required int columns,
    int inset = 0,
  }) {
    assert(rows >= 3);
    assert(columns >= 3);
    assert(inset >= 0);

    final top =
        inset;

    final bottom =
        rows - 1 - inset;

    final left =
        inset;

    final right =
        columns - 1 - inset;

    assert(top < bottom);
    assert(left < right);

    final middleRow =
        ((top + bottom) / 2)
            .floor();

    final middleColumn =
        ((left + right) / 2)
            .floor();

    return <int>[
      dotId(
        row: top,
        column: middleColumn,
        columns: columns,
      ),
      dotId(
        row: middleRow,
        column: right,
        columns: columns,
      ),
      dotId(
        row: bottom,
        column: middleColumn,
        columns: columns,
      ),
      dotId(
        row: middleRow,
        column: left,
        columns: columns,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Snake paths
  // ---------------------------------------------------------------------------

  /// Creates one continuous horizontal snake through the entire grid.
  ///
  /// Example 3x3:
  ///
  /// 1 -> 2 -> 3
  ///           |
  /// 6 <- 5 <- 4
  /// |
  /// 7 -> 8 -> 9
  ///
  /// Useful for longer Medium/Hard paths.
  static List<int> horizontalSnake({
    required int rows,
    required int columns,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    final result =
        <int>[];

    for (
      var row = 0;
      row < rows;
      row++
    ) {
      if (row.isEven) {
        for (
          var column = 0;
          column < columns;
          column++
        ) {
          result.add(
            dotId(
              row: row,
              column: column,
              columns: columns,
            ),
          );
        }
      } else {
        for (
          var column =
              columns - 1;
          column >= 0;
          column--
        ) {
          result.add(
            dotId(
              row: row,
              column: column,
              columns: columns,
            ),
          );
        }
      }
    }

    return result;
  }

  /// Creates one continuous vertical snake through the entire grid.
  static List<int> verticalSnake({
    required int rows,
    required int columns,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    final result =
        <int>[];

    for (
      var column = 0;
      column < columns;
      column++
    ) {
      if (column.isEven) {
        for (
          var row = 0;
          row < rows;
          row++
        ) {
          result.add(
            dotId(
              row: row,
              column: column,
              columns: columns,
            ),
          );
        }
      } else {
        for (
          var row =
              rows - 1;
          row >= 0;
          row--
        ) {
          result.add(
            dotId(
              row: row,
              column: column,
              columns: columns,
            ),
          );
        }
      }
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // Spiral
  // ---------------------------------------------------------------------------

  /// Creates a rectangular inward spiral using every dot once.
  ///
  /// Example 4x4:
  ///
  ///  1 ->  2 ->  3 ->  4
  ///                    |
  /// 12 -> 13 -> 14     5
  ///  |          |      |
  /// 11    16 <- 15     6
  ///  |                 |
  /// 10 <-  9 <-  8 <-  7
  ///
  /// This is useful for longer Hard/Master paths.
  static List<int> spiralPath({
    required int rows,
    required int columns,
    int inset = 0,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);
    assert(inset >= 0);

    var top =
        inset;

    var bottom =
        rows - 1 - inset;

    var left =
        inset;

    var right =
        columns - 1 - inset;

    assert(top <= bottom);
    assert(left <= right);

    final result =
        <int>[];

    while (
        top <= bottom &&
        left <= right) {
      // Top edge.
      for (
        var column = left;
        column <= right;
        column++
      ) {
        result.add(
          dotId(
            row: top,
            column: column,
            columns: columns,
          ),
        );
      }

      top++;

      // Right edge.
      for (
        var row = top;
        row <= bottom;
        row++
      ) {
        result.add(
          dotId(
            row: row,
            column: right,
            columns: columns,
          ),
        );
      }

      right--;

      if (top <= bottom) {
        // Bottom edge.
        for (
          var column = right;
          column >= left;
          column--
        ) {
          result.add(
            dotId(
              row: bottom,
              column: column,
              columns: columns,
            ),
          );
        }

        bottom--;
      }

      if (left <= right) {
        // Left edge.
        for (
          var row = bottom;
          row >= top;
          row--
        ) {
          result.add(
            dotId(
              row: row,
              column: left,
              columns: columns,
            ),
          );
        }

        left++;
      }
    }

    return result;
  }

  // ---------------------------------------------------------------------------
  // Cross / centre paths
  // ---------------------------------------------------------------------------

  /// Returns the horizontal and vertical centre paths.
  ///
  /// Useful for cross-shaped and flower-like Rangoli designs.
  static List<List<int>> centerCrossPaths({
    required int rows,
    required int columns,
  }) {
    assert(rows >= 3);
    assert(columns >= 3);

    final centerRow =
        (rows - 1) ~/ 2;

    final centerColumn =
        (columns - 1) ~/ 2;

    return <List<int>>[
      rowPath(
        row: centerRow,
        rows: rows,
        columns: columns,
      ),
      columnPath(
        column: centerColumn,
        rows: rows,
        columns: columns,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Symmetry helpers
  // ---------------------------------------------------------------------------

  /// Mirrors a sequence across the vertical centre line.
  ///
  /// Left becomes right.
  static List<int> mirrorHorizontally({
    required List<int> sequence,
    required int rows,
    required int columns,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    return sequence.map(
      (id) {
        final position =
            _rowColumnForDotId(
          id: id,
          columns: columns,
        );

        final mirroredColumn =
            columns -
            1 -
            position.column;

        return dotId(
          row: position.row,
          column: mirroredColumn,
          columns: columns,
        );
      },
    ).toList(
      growable: false,
    );
  }

  /// Mirrors a sequence across the horizontal centre line.
  ///
  /// Top becomes bottom.
  static List<int> mirrorVertically({
    required List<int> sequence,
    required int rows,
    required int columns,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    return sequence.map(
      (id) {
        final position =
            _rowColumnForDotId(
          id: id,
          columns: columns,
        );

        final mirroredRow =
            rows -
            1 -
            position.row;

        return dotId(
          row: mirroredRow,
          column: position.column,
          columns: columns,
        );
      },
    ).toList(
      growable: false,
    );
  }

  /// Rotates a dot sequence by 180 degrees.
  ///
  /// Very useful when creating symmetric Rangoli path pairs.
  static List<int> rotate180({
    required List<int> sequence,
    required int rows,
    required int columns,
  }) {
    assert(rows >= 2);
    assert(columns >= 2);

    return sequence.map(
      (id) {
        final position =
            _rowColumnForDotId(
          id: id,
          columns: columns,
        );

        return dotId(
          row:
              rows -
              1 -
              position.row,
          column:
              columns -
              1 -
              position.column,
          columns: columns,
        );
      },
    ).toList(
      growable: false,
    );
  }

  // ---------------------------------------------------------------------------
  // Difficulty-oriented helpers
  // ---------------------------------------------------------------------------

  /// Suggested board size for a campaign level.
  ///
  /// This is only a recommendation for creating level data.
  /// Individual Rangoli designs may intentionally use a
  /// different board size.
  static int suggestedGridSizeForLevel(
    int level,
  ) {
    if (level <= 10) {
      return 3;
    }

    if (level <= 20) {
      return 4;
    }

    if (level <= 40) {
      return 5;
    }

    if (level <= 60) {
      return 6;
    }

    if (level <= 80) {
      return 8;
    }

    return 10;
  }

  /// Suggested minimum number of required paths.
  ///
  /// Again, this is a data-authoring guideline rather than
  /// a gameplay requirement.
  static int suggestedPathCountForLevel(
    int level,
  ) {
    if (level <= 10) {
      return 2;
    }

    if (level <= 20) {
      return 3;
    }

    if (level <= 40) {
      return 4;
    }

    if (level <= 60) {
      return 6;
    }

    if (level <= 80) {
      return 8;
    }

    return 10;
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  static _GridPosition _rowColumnForDotId({
    required int id,
    required int columns,
  }) {
    assert(id >= 1);
    assert(columns >= 2);

    final zeroBased =
        id - 1;

    return _GridPosition(
      row:
          zeroBased ~/ columns,
      column:
          zeroBased % columns,
    );
  }
}

class _GridPosition {
  const _GridPosition({
    required this.row,
    required this.column,
  });

  final int row;
  final int column;
}