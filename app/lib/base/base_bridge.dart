/// L1 底座 · 层桥与装配模块。
library;

import '../kernel/contracts.dart';
import '../kernel/di.dart';
import '../kernel/module.dart';
import 'disk/blob_store.dart';
import 'disk/kv_store.dart';
import 'net/transport_factory.dart' as net;

class BaseBridge {
  final KeyValueStore kv;
  final BlobStore blobs;
  final bool durable;

  BaseBridge({required this.kv, required this.blobs, required this.durable});

  static BaseBridge of(KernelBridgeRegistry bridges) =>
      bridges.resolve<BaseBridge>(ModuleLayer.base.key);

  Transport createTransport(TransportKind kind) => net.createTransport(kind);
  Future<List<String>> listSerialPorts() => net.listSerialPorts();

  /// 生产装配：SharedPreferences + 应用文档目录；任一步失败回落内存，
  /// 同时把 durable 标记设为 false（上层据此如实提示“本次保存不落盘”）。
  static Future<BaseBridge> create() async {
    KeyValueStore kv;
    BlobStore blobs;
    var durable = true;
    try {
      kv = await SharedPreferencesKv.open();
    } catch (_) {
      kv = MemoryKv();
      durable = false;
    }
    try {
      blobs = await FileBlobStore.open();
    } catch (_) {
      blobs = MemoryBlobStore();
      durable = false;
    }
    return BaseBridge(kv: kv, blobs: blobs, durable: durable);
  }
}

class BaseModule extends TsigModule {
  BaseBridge? _bridge;

  @override
  ModuleDescriptor get descriptor => const ModuleDescriptor(
        id: 'base.layer',
        layer: ModuleLayer.base,
        version: '1.0.0',
        provides: ['base.bridge', 'base.kv', 'base.blobs', 'base.transport'],
        description: 'TSIG 底座：KV 存储、二进制存储、传输工厂',
      );

  @override
  Future<void> onRegister(KernelContext context) async {
    _bridge ??= await BaseBridge.create();
    context.di.register<BaseBridge>(_bridge!);
    context.bridges.register(ModuleLayer.base.key, _bridge!);
  }
}
