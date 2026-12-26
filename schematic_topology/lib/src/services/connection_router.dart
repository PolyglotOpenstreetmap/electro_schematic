// schematic_topology — connection routing geometry (pure, stateless).

import 'dart:ui';

import '../models/connection_side.dart';
import '../models/schematic_node.dart';

/// Stateless geometry for connection routing. No stored state.
class SchematicConnectionRouter {
  const SchematicConnectionRouter();

  /// The connection point on a node's border for a given [side].
  ///
  /// For dual connections between the same node pair, [isMulticore] offsets the
  /// point to avoid overlap.
  Offset getConnectionPoint(
    SchematicNode node,
    ConnectionSide side, {
    bool isMulticore = false,
  }) {
    final nodeCenter = Offset(
      node.position.dx + node.size.width / 2,
      node.position.dy + node.size.height / 2,
    );

    if (side == ConnectionSide.center) {
      return nodeCenter;
    }

    const dualOffset = 15.0;
    final offset = isMulticore ? dualOffset : -dualOffset;

    switch (side) {
      case ConnectionSide.top:
        return Offset(nodeCenter.dx + offset, node.position.dy);
      case ConnectionSide.bottom:
        return Offset(
            nodeCenter.dx + offset, node.position.dy + node.size.height);
      case ConnectionSide.left:
        return Offset(node.position.dx, nodeCenter.dy + offset);
      case ConnectionSide.right:
        return Offset(
            node.position.dx + node.size.width, nodeCenter.dy + offset);
      case ConnectionSide.center:
        return nodeCenter;
    }
  }

  /// 90-degree corner waypoints between two ports.
  List<Offset> generate90DegreeRoute(
    Offset startPoint,
    Offset endPoint,
    ConnectionSide exitSide,
    ConnectionSide entrySide,
  ) {
    final waypoints = <Offset>[];

    final needsCorners =
        exitSide != ConnectionSide.center && entrySide != ConnectionSide.center;
    if (!needsCorners) return waypoints;

    final isExitHorizontal =
        exitSide == ConnectionSide.left || exitSide == ConnectionSide.right;
    final isEntryHorizontal =
        entrySide == ConnectionSide.left || entrySide == ConnectionSide.right;

    if (isExitHorizontal == isEntryHorizontal) {
      final midX = (startPoint.dx + endPoint.dx) / 2;
      final midY = (startPoint.dy + endPoint.dy) / 2;
      if (isExitHorizontal) {
        waypoints.add(Offset(midX, startPoint.dy));
        waypoints.add(Offset(midX, endPoint.dy));
      } else {
        waypoints.add(Offset(startPoint.dx, midY));
        waypoints.add(Offset(endPoint.dx, midY));
      }
    } else {
      if (isExitHorizontal) {
        waypoints.add(Offset(endPoint.dx, startPoint.dy));
      } else {
        waypoints.add(Offset(startPoint.dx, endPoint.dy));
      }
    }

    return waypoints;
  }

  /// Find a position where a node of [nodeSize] overlaps none of
  /// [existingNodes].
  ///
  /// Returns [desiredPosition] when it is free, otherwise tries up to
  /// [maxAttempts] nearby positions. If those are all taken, the node is
  /// placed to the right of every existing node.
  Offset findNonOverlappingPosition(
    Offset desiredPosition,
    Size nodeSize, {
    required List<SchematicNode> existingNodes,
    int maxAttempts = 20,
  }) {
    final occupied = [for (final n in existingNodes) n.position & n.size];
    bool isFree(Offset position) {
      final candidate = position & nodeSize;
      return !occupied.any(candidate.overlaps);
    }

    if (isFree(desiredPosition)) return desiredPosition;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final radius = 60.0 + attempt * 10;
      final candidate = Offset(
        desiredPosition.dx + (attempt % 2 == 0 ? radius : -radius),
        desiredPosition.dy + ((attempt ~/ 2) % 2 == 0 ? radius : -radius),
      );
      if (isFree(candidate)) return candidate;
    }

    const gap = 50.0;
    final rightEdge =
        occupied.map((r) => r.right).reduce((a, b) => a > b ? a : b);
    return Offset(rightEdge + gap, desiredPosition.dy);
  }
}
