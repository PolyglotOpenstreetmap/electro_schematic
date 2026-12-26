# Changelog

## Unreleased

- **Breaking:** removed bell-tower-specific code, which now lives in the Tower
  Configurator app:
  - the `WiringOverview*` models, `ChannelGrouping`, `EnvironmentType`, and
    `MotorCategory`;
  - `TerminalBlock.connectsToClockTower` (use `deviceParams`);
  - `PowerGridData.motorBrand` (unused);
  - `pkzCurrentFor` and `channelGroupings` on `PaginatedDiagramPainter` and
    `BlockPaintContext` (capture such data in your custom block painter);
  - the relay colors and per-motor-type offsets on `WireColorSettings`.
- **Breaking:** `WireColorSettings` striker fields are now `coilPlusColor`,
  `coilMinusColor`, `coilWireSpacing`, and `getCoilColor`, including their
  JSON keys.
- **Breaking:** `DiagramPagination` no longer guesses block sizes from ids and
  terminal labels. Pass `blockSizeResolver` for non-standard blocks.
- Composite devices in `deviceRegistry` now render their nested `DrawDeviceRef`s.
- `PaginatedDiagramPainter` repaints when any of its inputs change, including
  bundle offsets, title-block fields, and wire colors.
- Connections that reference a missing block are skipped instead of throwing.

## 0.1.0

- Initial extraction from tower_configurator_flutter (formerly the in-repo
  `schematic_diagram` package; renamed to `schematic_wire` on move into the
  `electro_schematic` monorepo).
- Provides `PaginatedDiagramPainter`, `BlockPainter`/`BlockPaintContext` extension API,
  all physical models (`TerminalBlock`, `Connection`, `DiagramPage`, etc.), and
  supporting painters (`TerminalBlockPainter`, `PowerGridPainter`, `TitleBlockPainter`).
