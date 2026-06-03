import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../services/ocr_service.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/food_item.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _ocrService = OcrService();
  final _firestoreService = FirestoreService();
  final _authService = AuthService();
  final _nameController = TextEditingController();
  final _imagePicker = ImagePicker();

  File? _imageFile;
  DateTime? _detectedDate;
  bool _isScanning = false;
  bool _isSaving = false;
  String? _rawText;
  String _selectedCategory = 'Other';

  final List<String> _categories = [
    'Dairy',
    'Meat',
    'Fish',
    'Vegetables',
    'Fruit',
    'Bread & Bakery',
    'Frozen',
    'Beverages',
    'Snacks',
    'Other',
  ];

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() {
      _imageFile = File(picked.path);
      _isScanning = true;
      _detectedDate = null;
      _rawText = null;
    });

    try {
      final date = await _ocrService.extractExpiryDate(_imageFile!);
      final raw = await _ocrService.extractAllText(_imageFile!);
      setState(() {
        _detectedDate = date;
        _rawText = raw;
        _isScanning = false;
      });
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Scan failed: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    }
  }

  Future<void> _saveItem() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a food name')),
      );
      return;
    }
    if (_detectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set or confirm the expiry date')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final item = FoodItem(
        id: '',
        name: _nameController.text.trim(),
        expiryDate: _detectedDate!,
        addedDate: DateTime.now(),
        category: _selectedCategory,
        userId: _authService.userId,
      );
      await _firestoreService.addFoodItem(item);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Item saved!'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickDateManually() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _detectedDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _detectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAF5),
      appBar: AppBar(
        title: Text('Scan Expiry Date',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image preview / placeholder
            GestureDetector(
              onTap: () => _showPickOptions(),
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF4CAF50).withOpacity(0.4),
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          _imageFile!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_rounded,
                              size: 56, color: Color(0xFF4CAF50)),
                          const SizedBox(height: 12),
                          Text(
                            'Tap to take photo or choose from gallery',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[500],
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _actionBtn(
                    Icons.camera_alt_rounded,
                    'Camera',
                    () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionBtn(
                    Icons.photo_library_rounded,
                    'Gallery',
                    () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ),

            if (_isScanning) ...[
              const SizedBox(height: 20),
              const LinearProgressIndicator(color: Color(0xFF4CAF50)),
              const SizedBox(height: 8),
              Text(
                'Scanning for expiry date...',
                style: GoogleFonts.poppins(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],

            // Detected date result
            if (!_isScanning && _imageFile != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _detectedDate != null
                      ? const Color(0xFF4CAF50).withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _detectedDate != null
                        ? const Color(0xFF4CAF50)
                        : Colors.orange,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _detectedDate != null
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      color: _detectedDate != null
                          ? const Color(0xFF4CAF50)
                          : Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _detectedDate != null
                                ? 'Expiry date detected!'
                                : 'Could not detect date',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_detectedDate != null)
                            Text(
                              DateFormat('MMMM dd, yyyy').format(_detectedDate!),
                              style: GoogleFonts.poppins(fontSize: 13),
                            )
                          else
                            Text(
                              'Please set it manually below',
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _pickDateManually,
                      child: Text(
                        _detectedDate != null ? 'Edit' : 'Set',
                        style: const TextStyle(color: Color(0xFF2E7D32)),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Food name field
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Food Name *',
                hintText: 'e.g. Milk, Chicken, Yogurt',
                prefixIcon:
                    const Icon(Icons.fastfood_rounded, color: Color(0xFF4CAF50)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                labelStyle: GoogleFonts.poppins(),
              ),
            ),
            const SizedBox(height: 14),

            // Category dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Category',
                prefixIcon:
                    const Icon(Icons.category_rounded, color: Color(0xFF4CAF50)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                labelStyle: GoogleFonts.poppins(),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategory = v!),
            ),
            const SizedBox(height: 28),

            // Save button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Save Food Item',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        side: const BorderSide(color: Color(0xFF4CAF50)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.camera_alt_rounded, color: Color(0xFF2E7D32)),
              title: Text('Take Photo', style: GoogleFonts.poppins()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: Color(0xFF2E7D32)),
              title: Text('Choose from Gallery', style: GoogleFonts.poppins()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ocrService.dispose();
    super.dispose();
  }
}
