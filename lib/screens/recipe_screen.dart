import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/food_item.dart';
import '../services/gemini_service.dart';

class RecipeScreen extends StatefulWidget {
  final List<FoodItem> expiringItems;

  const RecipeScreen({super.key, required this.expiringItems});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  final _geminiService = GeminiService();
  String? _recipes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    setState(() => _isLoading = true);
    final result =
        await _geminiService.getRecipeSuggestions(widget.expiringItems);
    if (mounted) {
      setState(() {
        _recipes = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAF5),
      appBar: AppBar(
        title: Text('Recipe Suggestions',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadRecipes,
            tooltip: 'Get new suggestions',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Items being used
            if (widget.expiringItems.isNotEmpty) ...[
              Text(
                'Using your expiring items:',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: widget.expiringItems
                    .map((item) => Chip(
                          label: Text(
                            item.name,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF2E7D32)),
                          ),
                          backgroundColor:
                              const Color(0xFF4CAF50).withOpacity(0.1),
                          side: const BorderSide(color: Color(0xFF4CAF50)),
                          padding: EdgeInsets.zero,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Recipes output
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                                color: Color(0xFF4CAF50)),
                            const SizedBox(height: 16),
                            Text(
                              '🍳 AI is cooking up ideas...',
                              style: GoogleFonts.poppins(
                                  color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('🤖', style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 8),
                                Text(
                                  'AI Recipe Suggestions',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: const Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 12),
                            Text(
                              _recipes ??
                                  'Tap refresh to get recipe suggestions.',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                height: 1.7,
                                color: const Color(0xFF333333),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _loadRecipes,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(
                  'Get New Suggestions',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
