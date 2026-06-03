import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/food_item.dart';

class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );
  }

  Future<String> getRecipeSuggestions(List<FoodItem> expiringItems) async {
    if (expiringItems.isEmpty) {
      return 'No expiring items to suggest recipes for right now!';
    }

    final itemNames = expiringItems.map((e) => e.name).join(', ');

    final prompt = '''
You are a helpful chef assistant. I have these food items that are expiring soon: $itemNames.

Please suggest 2-3 simple, practical recipes I can make using these ingredients. 
For each recipe:
- Give it a name
- List the key steps briefly (3-4 steps max)
- Mention which expiring ingredients it uses

Keep the response friendly, practical, and under 300 words. Use emojis to make it engaging.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Could not generate recipes. Please try again.';
    } catch (e) {
      return 'Recipe suggestions unavailable. Check your API key in settings.\n\nError: $e';
    }
  }

  Future<String> analyzeFoodFreshness(String foodName, int daysRemaining) async {
    final prompt = '''
For the food item "$foodName" with $daysRemaining days until expiry:
- Give 1 quick storage tip to extend its life
- Give 1 warning sign to check for spoilage
Keep it under 60 words total. Be direct and practical.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? '';
    } catch (e) {
      return '';
    }
  }
}
