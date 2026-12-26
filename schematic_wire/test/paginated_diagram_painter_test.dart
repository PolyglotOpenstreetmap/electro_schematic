// Regression tests for PaginatedDiagramPainter.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:schematic_device/schematic_device.dart';
import 'package:schematic_wire/schematic_wire.dart';

const _config = PaginationConfig();
final _page = DiagramPage(
  pageNumber: 1,
  totalPages: 1,
  viewport:
      Rect.fromLTWH(0, 0, _config.contentWidth, _config.contentHeight),
  columnIndex: 0,
  rowIndex: 0,
);

TerminalBlock _block(String id, {String? renderKey}) => TerminalBlock(
      id: id,
      name: id,
      diagramPosition: const Position2D(50, 50),
      blockRenderKey: renderKey,
      groups: [
        TerminalGroup(
          id: '$id-group',
          name: 'Power',
          category: ConnectionGroup.power,
          terminals: [
            Terminal(
              id: '${id}_u',
              label: 'U',
              group: ConnectionGroup.power,
              diagramPosition: const Position2D(0, 0),
            ),
          ],
        ),
      ],
    );

Connection _connection(String source, String dest, ConnectionGroup group) =>
    Connection(
      id: '$source-$dest',
      sourceDeviceId: source,
      sourceTerminalId: '${source}_u',
      destDeviceId: dest,
      destTerminalId: '${dest}_u',
      wireSpec: const WireSpec(gauge: '1', color: 'brown', maxCurrentAmps: 1),
      group: group,
    );

const _cell = TitleBlockCell(fields: []);
const _titleBlock = TitleBlockConfig(
  topRow: _cell,
  middleRow: _cell,
  bottomLeft: _cell,
  bottomRight: _cell,
);

const _noBlocks = <TerminalBlock>[];
const _noConnections = <Connection>[];

PaginatedDiagramPainter _painter({
  List<TerminalBlock> blocks = _noBlocks,
  List<Connection> connections = _noConnections,
  Map<String, DeviceDefinition> registry = const {},
  Map<String, double> bundleYOverrides = const {},
  Map<String, String> titleBlockFields = const {},
  Map<String, Size> blockSizes = const {},
  Map<String, double> blockOutputYOffsets = const {},
  Map<String, Rect>? bundleLabelRects,
  TitleBlockConfig? titleBlockConfig,
  WireColorSettings wireColorSettings = const WireColorSettings(),
  PowerGridData? powerGrid,
  double Function(String, int)? pkzCurrentFor,
  Offset? Function(TerminalBlock, Terminal)? positionResolver,
  ConnectionPainter? connectionPainter,
}) =>
    PaginatedDiagramPainter(
      terminalBlocks: blocks,
      connections: connections,
      jumpers: const [],
      page: _page,
      config: _config,
      deviceRegistry: registry,
      bundleYOverrides: bundleYOverrides,
      titleBlockFields: titleBlockFields,
      blockSizes: blockSizes,
      blockOutputYOffsets: blockOutputYOffsets,
      bundleLabelRects: bundleLabelRects,
      titleBlockConfig: titleBlockConfig,
      wireColorSettings: wireColorSettings,
      powerGrid: powerGrid,
      pkzCurrentFor: pkzCurrentFor,
      customTerminalPositionResolver: positionResolver,
      customConnectionPainter: connectionPainter,
    );

ui.Picture _paint(PaginatedDiagramPainter painter) {
  final recorder = ui.PictureRecorder();
  painter.paint(
      Canvas(recorder), Size(_config.pageWidth, _config.pageHeight));
  return recorder.endRecording();
}

DeviceDefinition _device(String typeKey, List<DrawableNode> drawables) =>
    DeviceDefinition(
      typeKey: typeKey,
      name: typeKey,
      parameters: const [],
      connectors: const [],
      appearance: DeviceAppearance(
        wire: LevelAppearance(size: const Size(50, 50), drawables: drawables),
      ),
    );

void main() {
  testWidgets('composite devices render their nested device refs',
      (tester) async {
    final registry = {
      'child': _device('child', const [
        DrawRect(
          rect: Rect.fromLTWH(0, 0, 50, 50),
          fillColor: Color(0xFFFF0000),
        ),
      ]),
      'composite': _device('composite', const [
        DrawDeviceRef(typeKey: 'child', offset: Offset.zero),
      ]),
    };

    await tester.runAsync(() async {
      final picture = _paint(_painter(
        blocks: [_block('A', renderKey: 'composite')],
        registry: registry,
      ));
      final image = await picture.toImage(
          _config.pageWidth.toInt(), _config.pageHeight.toInt());
      final bytes = (await image.toByteData())!;
      final x = (_config.contentLeft + 75).toInt();
      final y = (_config.contentTop + 75).toInt();
      expect(bytes.getUint32((y * image.width + x) * 4), 0xFF0000FF); // RGBA
    });
  });

  group('connections to missing blocks are skipped', () {
    // Sensor (communication) and power wires take different spacing paths.
    for (final group in [ConnectionGroup.power, ConnectionGroup.communication]) {
      test(group.name, () {
        final blocks = [_block('A')];
        for (final c in [
          _connection('A', 'MISSING', group),
          _connection('MISSING', 'A', group),
        ]) {
          _paint(_painter(blocks: blocks, connections: [c]));
        }
      });
    }
  });

  test('connections to missing blocks do not shift other wires', () {
    double offsetWith(List<Connection> extra) {
      late double offset;
      _paint(_painter(
        blocks: [_block('A'), _block('B')],
        connections: [_connection('A', 'B', ConnectionGroup.power), ...extra],
        connectionPainter: (_, connection, __, ___, ____, _____, ______,
            _______, verticalOffset, ________) {
          if (connection.id == 'A-B') offset = verticalOffset;
          return true;
        },
      ));
      return offset;
    }

    expect(
      offsetWith([_connection('A', 'MISSING', ConnectionGroup.power)]),
      offsetWith([]),
    );
  });

  group('shouldRepaint', () {
    test('is false when nothing changed', () {
      expect(_painter().shouldRepaint(_painter()), isFalse);
    });

    final changed = <String, PaginatedDiagramPainter>{
      'bundleYOverrides': _painter(bundleYOverrides: {'a_b': 20}),
      'titleBlockFields': _painter(titleBlockFields: {'projectName': 'X'}),
      'titleBlockConfig': _painter(titleBlockConfig: _titleBlock),
      'blockSizes': _painter(blockSizes: {'k': const Size(1, 1)}),
      'blockOutputYOffsets': _painter(blockOutputYOffsets: {'k': 1}),
      'bundleLabelRects': _painter(bundleLabelRects: {}),
      'wireColorSettings': _painter(
          wireColorSettings: const WireColorSettings(showWireGaugeLabels: false)),
      'powerGrid': _painter(
          powerGrid:
              const PowerGridData(phases: 3, voltage: 400, frequency: 50)),
      'pkzCurrentFor': _painter(pkzCurrentFor: (_, __) => 1),
      'customTerminalPositionResolver':
          _painter(positionResolver: (_, __) => null),
      'customConnectionPainter': _painter(
          connectionPainter: (_, __, ___, ____, _____, ______, _______,
                  ________, _________, __________) =>
              false),
    };
    changed.forEach((name, painter) {
      test('is true when $name changes', () {
        expect(painter.shouldRepaint(_painter()), isTrue);
      });
    });
  });
}
