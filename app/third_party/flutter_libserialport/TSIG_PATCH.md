# TSIG local patch — flutter_libserialport 0.6.0

Origin: https://pub.dev/packages/flutter_libserialport (MIT)

Change:
- `android/build.gradle`: replace removed `jcenter()` repository with `mavenCentral()`.
  Upstream 0.6.0 still references jcenter, which Gradle 8+/AGP 8.7 rejects.
- `example/` removed to keep the repository small.
- Android USB serial in TSIG uses `usb_serial` (runtime USB permission handled by the plugin);
  this vendored package is used by Linux / Windows / macOS / iOS desktop serial builds.

All other files are unmodified upstream.
