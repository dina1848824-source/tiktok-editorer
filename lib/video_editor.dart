import 'package:image_picker/image_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';
import 'ai_service.dart';

class VideoEditor {
  static Future<String?> pickVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);
    return file?.path;
  }

  static Future<String> applyPlan(String inputPath, MontagePlan plan) async {
    final dir = await getTemporaryDirectory();
    final outputPath = '${dir.path}/output_${DateTime.now().millisecondsSinceEpoch}.mp4';

    // Construire le filtre FFmpeg
    final buffer = StringBuffer();
    final filters = <String>[];

    // Appliquer le filtre de couleur
    if (plan.filter == 'teal_orange') {
      filters.add('colorbalance=rs=0.1:gs=-0.1:bs=-0.2');
    } else if (plan.filter == 'vibrant') {
      filters.add('eq=saturation=1.3:contrast=1.1');
    } else if (plan.filter == 'warm') {
      filters.add('colorbalance=rs=0.15:bs=-0.15');
    }

    // Zoom simple (sur la première seconde)
    if (plan.zooms.isNotEmpty) {
      final zoomScale = plan.zooms.first['scale'] ?? 1.2;
      filters.add("zoompan=z='if(between(in_time,0,1),$zoomScale,1)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1080x1920:fps=30");
    }

    final filterChain = filters.isEmpty ? 'null' : filters.join(',');
    final cmd = '-i "$inputPath" -vf "$filterChain" -preset ultrafast -c:v libx264 -crf 28 -c:a copy "$outputPath"';

    final session = await FFmpegKit.execute(cmd);
    final rc = await session.getReturnCode();
    if (ReturnCode.isSuccess(rc)) {
      return outputPath;
    } else {
      throw Exception('FFmpeg échoué');
    }
  }
}
