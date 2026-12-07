import 'dart:convert';
import 'dart:io';

/// Flutter varlık dönüştürücü CLI giriş noktası.
/// Flutter derleme sırasında `--input` ve `--output` argümanları ile
/// `FLUTTER_BUILD_MODE` ortam değişkenini aktararak çalıştırır.
Future<void> main(List<String> arguments) async {
  String? inputPath;
  String? outputPath;

  for (int i = 0; i < arguments.length; i++) {
    final arg = arguments[i];
    if (arg.startsWith('--input=')) {
      inputPath = arg.substring('--input='.length);
    } else if (arg == '--input' && i + 1 < arguments.length) {
      inputPath = arguments[++i];
    } else if (arg.startsWith('--output=')) {
      outputPath = arg.substring('--output='.length);
    } else if (arg == '--output' && i + 1 < arguments.length) {
      outputPath = arguments[++i];
    }
  }

  if (inputPath == null || outputPath == null) {
    stderr.writeln(
      'asset_stamp_transformer: --input ve --output argümanları zorunludur.',
    );
    exitCode = 1;
    return;
  }

  final rawText = await File(inputPath).readAsString();
  final decoded = jsonDecode(rawText) as Map<String, dynamic>;
  final buildMode = Platform.environment['FLUTTER_BUILD_MODE'] ?? 'debug';

  final stamped = <String, dynamic>{
    ...decoded,
    'transformedAtBuild': true,
    'transformerPackage': 'asset_stamp_transformer',
    'flutterBuildMode': buildMode,
  };

  final outFile = File(outputPath);
  await outFile.parent.create(recursive: true);
  await outFile.writeAsString(
    const JsonEncoder.withIndent('  ').convert(stamped),
  );
}
