// Regression tests: generated node ids must not collide with loaded ones.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schematic_designer/schematic_designer.dart';
import 'package:schematic_device/schematic_device.dart';

DesignerNotifier _load(List<DrawableNode> wire, {List<DrawableNode>? symbol}) =>
    DesignerNotifier(DesignerState.fromDefinition(
      DeviceDefinition(
        typeKey: 'x',
        name: 'X',
        parameters: const [],
        connectors: const [],
        appearance: DeviceAppearance(
          wire: LevelAppearance(size: const Size(100, 100), drawables: wire),
          symbol: symbol == null
              ? null
              : LevelAppearance(size: const Size(100, 100), drawables: symbol),
        ),
      ),
      initialLevel: DrawingLevel.wire,
    ));

DrawRect _rect(String id) =>
    DrawRect(id: id, rect: const Rect.fromLTWH(0, 0, 10, 10));

void main() {
  setUpAll(SchematicDevicePackage.initialize);

  test('deleting a node added after loading leaves loaded nodes intact', () {
    final n = _load([_rect('n0'), _rect('n1')]);
    n.addNode(n.defaultLine(Offset.zero));
    n.removeNode(n.state.selectedId!);
    expect(n.state.drawables.map((d) => d.id), ['n0', 'n1']);
  });

  test('ids stay unique after loadFromJson', () {
    final source = _load([_rect('n0'), _rect('n1')]);
    final n = DesignerNotifier(DesignerState.empty('y', 'Y'))
      ..loadFromJson(source.exportJson());
    n.addNode(n.defaultLine(Offset.zero));
    expect(n.state.drawables.map((d) => d.id).toSet(), hasLength(3));
  });

  test('the terminal tool also avoids loaded ids', () {
    final n = _load([_rect('n0')]);
    n.addTerminalWithAnchor(Offset.zero);
    expect(n.state.drawables.map((d) => d.id).toSet(), hasLength(2));
  });

  test('avoids ids nested in groups and used on other levels', () {
    final n = _load([
      DrawGroup(id: 'g', children: [_rect('n0')]),
    ], symbol: [
      _rect('n1')
    ]);
    n.addNode(n.defaultLine(Offset.zero));
    expect(n.state.selectedId, 'n2');
  });
}
