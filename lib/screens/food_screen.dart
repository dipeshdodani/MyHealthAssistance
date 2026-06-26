import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_colors.dart';
import '../services/ai_service.dart';
import '../widgets/glass_card.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  File? _image;
  String? _result;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
    );
    if (file == null) return;
    setState(() {
      _image = File(file.path);
      _result = null;
    });
    await _analyze();
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    setState(() => _isAnalyzing = true);
    try {
      final bytes = await _image!.readAsBytes();
      final base64Image = base64Encode(bytes);
      final result = await AiService.analyzeFoodImage(base64Image);
      setState(() {
        _result = result;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _result = '⚠️ Error: ${e.toString().replaceAll('Exception: ', '')}';
        _isAnalyzing = false;
      });
    }
  }

  Color _getVerdictColor(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('🟢') || lower.contains('good')) return AppColors.success;
    if (lower.contains('🔴') || lower.contains('avoid')) return AppColors.danger;
    return AppColors.warning;
  }

  String _getVerdictEmoji(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('🟢') || (lower.contains('good') && !lower.contains('not good'))) return '🟢';
    if (lower.contains('🔴') || lower.contains('avoid')) return '🔴';
    return '🟡';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(gradient: AppColors.purpleLinear, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Food AI Check', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info card
            GradientCard(
              colors: const [Color(0xFF10082A), Color(0xFF080C20)],
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(gradient: AppColors.purpleLinear, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.info_outline_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Personalized Food Analysis', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          'AI checks food against YOUR health: HbA1c 5.9%, Cholesterol 255.8, CRP 17.3 & more.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 24),

            // Image area
            if (_image == null) ...[
              Container(
                height: 240,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight, style: BorderStyle.solid),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [AppColors.purple.withAlpha(60), AppColors.cyan.withAlpha(30)],
                        ),
                      ),
                      child: const Icon(Icons.add_photo_alternate_rounded, size: 40, color: AppColors.purple),
                    ),
                    const SizedBox(height: 16),
                    const Text('Take or upload a food photo', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('AI will tell if it\'s safe for your health', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
            ] else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.file(_image!, height: 280, width: double.infinity, fit: BoxFit.cover),
              ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95)),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => setState(() { _image = null; _result = null; }),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded, color: AppColors.textSecondary, size: 16),
                    const SizedBox(width: 4),
                    Text('Try another photo', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: GradientButton(
                    text: 'Camera',
                    icon: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                    colors: AppColors.purpleGradient,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    text: 'Gallery',
                    icon: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 18),
                    colors: AppColors.cyanGradient,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 24),

            // Result
            if (_isAnalyzing) ...[
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 60, height: 60,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(AppColors.cyan),
                        strokeWidth: 3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('AI is analyzing your food...', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Checking against your health profile', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ).animate().fadeIn(),
            ] else if (_result != null) ...[
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getVerdictColor(_result!).withAlpha(20),
                      AppColors.cardBg,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getVerdictColor(_result!).withAlpha(60)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: _getVerdictColor(_result!).withAlpha(30),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_getVerdictEmoji(_result!), style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 10),
                          Text(
                            _getVerdictEmoji(_result!).contains('🟢')
                                ? 'GOOD FOR YOU!'
                                : _getVerdictEmoji(_result!).contains('🔴')
                                    ? 'AVOID THIS'
                                    : 'EAT CAREFULLY',
                            style: TextStyle(
                              color: _getVerdictColor(_result!),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: MarkdownBody(
                        data: _result!,
                        styleSheet: MarkdownStyleSheet(
                          p: const TextStyle(color: Colors.white, fontSize: 14, height: 1.6),
                          strong: TextStyle(color: _getVerdictColor(_result!), fontWeight: FontWeight.w700),
                          listBullet: TextStyle(color: _getVerdictColor(_result!)),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3, end: 0),
            ],
          ],
        ),
      ),
    );
  }
}
