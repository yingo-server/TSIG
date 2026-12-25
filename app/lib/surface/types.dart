/// L3 展示层 · 类型门面。
///
/// 页面只允许通过这里接触领域层 DTO / 枚举 / 异常；服务与仓储实现隐藏，
/// 统一由 [SurfaceBridge] 取用。
library;

export '../domain/font/font_repository.dart' show LoadedFont, FontParseException;
export '../domain/font/gfont_models.dart' show GFont, GFontMeta, GGlyph, GStroke, GBounds;
export '../domain/layout/layout_engine.dart' show PageSpec, TextSpec, TextAlignH, LayoutResult, LayoutPage, PlacedGlyph;
export '../domain/layout/path_planner.dart' show Toolpath, StrokePath, PathPoint;
export '../domain/machine/device_service.dart' show DeviceService, DevicePhase, LogEntry;
export '../domain/protocol/machine_models.dart'
    show
        FirmwareFamily,
        FirmwareFamilyX,
        TransportKind,
        TransportKindX,
        PenKind,
        PenKindX,
        PenConfig,
        MachineCapabilities,
        MachineProfile,
        MachineProfileTransportX;
export '../domain/projects/project_models.dart' show TsigProject;
export '../domain/settings/settings_models.dart' show TsigSettings, TsigThemeMode, TsigThemeModeX;
