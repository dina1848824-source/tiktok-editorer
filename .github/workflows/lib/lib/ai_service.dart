import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MontagePlan {
  final List<Map<String, dynamic>> zooms;
  final String filter;
  MontagePlan({required this.zooms, required this.filter});

  factory MontagePlan.fromJson(Map<String, dynamic> j) {
    return MontagePlan(
      zooms: List<Map<String, dynamic>>.from(j['zooms'] ?? []),
      filter: j['filter'] ?? 'none',
    );
  }
}

class AiService {
  // Clé gratuite Zhipu AI — à remplacer par la vôtre
  // Inscription gratuite : https://open.bigmodel.cn
  static const String _apiKey = '1824d6d55d6c4720b600a7a5440cf1be';
  static const String _url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

  static Future<MontagePlan> analyzeVideo(String videoPath) async {
    // Analyse basée sur le nom de la vidéo et des métadonnées simples
    // (pour simplifier, on ne fait pas d'extraction d'images ici)
    final prompt = '''
Tu es un expert TikTok. Analyse cette vidéo (nom: ${videoPath.split('/').last}).
Retourne UNIQUEMENT un JSON valide avec ce format exact:
{"zooms": [{"time": 1.5, "scale": 1.2}], "filter": "teal_orange"}
Les filtres possibles: none, teal_orange, vibrant, cyberpunk, warm.
Réponds en JSON uniquement, sans texte autour.
''';

    try {
      final r = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'glm-4.6v-flash',
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (r.statusCode == 200) {
        final data = jsonDecode(r.body);
        final content = data['choices'][0]['message']['content'] as String;
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
        if (jsonMatch != null) {
          return MontagePlan.fromJson(jsonDecode(jsonMatch.group(0)!));
        }
      }
    } catch (e) {
      debugPrint('AI error: $e');
    }

    // Fallback gratuit si l'API ne marche pas : plan par défaut
    return MontagePlan(
      zooms: [
        {'time': 0.5, 'scale': 1.15},
        {'time': 3.0, 'scale': 1.08},
      ],
      filter: 'teal_orange',
    );
  }
}
