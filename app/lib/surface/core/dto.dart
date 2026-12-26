/// L3 共享内核 · 领域 DTO 类型门面（只导出数据形状与枚举，不暴露服务实现）。
library;

export '../../domain/font/font_repository.dart' show LoadedFont, FontParseException;
export '../../domain/font/gfont_models.dart' show GFont, GFontMeta, GGlyph, GStroke, GBounds;
export '../../domain/font/gfont_codec.dart' show GFontCodec;
export '../../domain/font/tfont_codec.dart' show TFontCodec;
export '../../domain/layout/layout_engine.dart'
    show PageSpec, TextSpec, TextAlignH, LayoutResult, LayoutPage, PlacedGlyph, LayoutEngine;
export '../../domain/layout/path_planner.dart' show Toolpath, PathPoint, PathPlanner;
export '../../domain/machine/device_service.dart' show DeviceService, DevicePhase;
export '../../domain/protocol/machine_models.dart'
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
        MachineProfileTransportX,
        DeviceEvent,
        DeviceEventKind,
        LogEntry,
        CommandLine;
export '../../domain/protocol/dialects.dart' show FirmwareDialect, dialectFor;
export '../../domain/protocol/tsig_off.dart';
export '../../domain/protocol/job_streamer.dart' show JobStreamer, StreamMode, JobStats;
export '../../domain/projects/project_models.dart' show TsigProject;
export '../../domain/settings/settings_models.dart' show TsigSettings, TsigThemeMode, TsigThemeModeX;
export '../../domain/online/kvenjoy_api.dart' show KvenjoyApi, KvenjoyFont, KvenjoyException, KvenjoyPage;
