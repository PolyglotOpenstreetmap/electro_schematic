# Changelog

## Unreleased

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
