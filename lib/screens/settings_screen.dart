import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../data/health_data.dart';
import '../services/storage_service.dart';
import '../widgets/glass_card.dart';
import 'report_upload_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _openAiController = TextEditingController();
  final _deepSeekController = TextEditingController();
  bool _showOpenAi = false;
  bool _showDeepSeek = false;
  String _provider = 'openai';
  bool _isSaving = false;
  String? _savedMessage;

  @override
  void initState() {
    super.initState();
    _loadKeys();
  }

  Future<void> _loadKeys() async {
    final openai = await StorageService.getOpenAiKey();
    final deepseek = await StorageService.getDeepSeekKey();
    final provider = await StorageService.getProvider();
    setState(() {
      _openAiController.text = openai ?? '';
      _deepSeekController.text = deepseek ?? '';
      _provider = provider;
    });
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    if (_openAiController.text.trim().isNotEmpty) {
      await StorageService.saveOpenAiKey(_openAiController.text.trim());
    }
    if (_deepSeekController.text.trim().isNotEmpty) {
      await StorageService.saveDeepSeekKey(_deepSeekController.text.trim());
    }
    await StorageService.saveProvider(_provider);
    setState(() {
      _isSaving = false;
      _savedMessage = '✅ Settings saved successfully!';
    });
    Future.delayed(2500.ms, () {
      if (mounted) setState(() => _savedMessage = null);
    });
  }

  @override
  void dispose() {
    _openAiController.dispose();
    _deepSeekController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface,
            expandedHeight: 110,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.surface, AppColors.background],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile card
                  _buildProfileCard().animate().fadeIn(duration: 400.ms),
                  const SizedBox(height: 16),

                  // Upload health report
                  _buildUploadCard().animate().fadeIn(delay: 50.ms),
                  const SizedBox(height: 24),

                  // AI Provider section
                  _buildSectionHeader('🤖 AI Provider', 'Choose which AI powers your chat'),
                  const SizedBox(height: 12),
                  _buildProviderToggle().animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 24),

                  // OpenAI section
                  _buildSectionHeader('🔑 OpenAI API Key', 'Used for GPT-4o chat, food photo analysis & voice transcription'),
                  const SizedBox(height: 12),
                  _buildApiKeyField(
                    controller: _openAiController,
                    hint: 'sk-proj-...',
                    show: _showOpenAi,
                    onToggle: () => setState(() => _showOpenAi = !_showOpenAi),
                    accentColor: AppColors.cyan,
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 8),
                  _buildKeyInfo(
                    '• Required for: Voice input, food photos, GPT-4o chat\n• Get key at platform.openai.com',
                    AppColors.cyan,
                  ),
                  const SizedBox(height: 20),

                  // DeepSeek section
                  _buildSectionHeader('🔮 DeepSeek API Key', 'Alternative text-only AI with competitive pricing'),
                  const SizedBox(height: 12),
                  _buildApiKeyField(
                    controller: _deepSeekController,
                    hint: 'sk-...',
                    show: _showDeepSeek,
                    onToggle: () => setState(() => _showDeepSeek = !_showDeepSeek),
                    accentColor: AppColors.purple,
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 8),
                  _buildKeyInfo(
                    '• Text chat only (no vision/voice)\n• Get key at platform.deepseek.com',
                    AppColors.purple,
                  ),
                  const SizedBox(height: 28),

                  // Save button
                  GradientButton(
                    text: _isSaving ? 'Saving...' : 'Save Settings',
                    icon: _isSaving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.save_rounded, color: Colors.white, size: 18),
                    colors: AppColors.primaryGradient,
                    onTap: _isSaving ? () {} : _saveSettings,
                  ).animate().fadeIn(delay: 400.ms),

                  if (_savedMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.success.withAlpha(20),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.success.withAlpha(60)),
                      ),
                      child: Row(
                        children: [
                          const Text('✅', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Text(_savedMessage!, style: const TextStyle(color: AppColors.success, fontSize: 14, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                  ],

                  const SizedBox(height: 24),
                  _buildInfoSection().animate().fadeIn(delay: 500.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final name = HealthData.patientName;
    final initials = HealthData.patientInitials;
    final score = HealthData.healthScore;
    final bmi = HealthData.bmi.toStringAsFixed(2);
    final testDate = HealthData.lastTestDate;
    final age = HealthData.age;
    final gender = HealthData.gender[0];

    return GradientCard(
      colors: AppColors.darkCardGradient,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryLinear,
            ),
            child: Center(
              child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                Text('$age$gender • BMI $bmi • Test: $testDate', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cyan.withAlpha(50)),
                  ),
                  child: Text('Health Score: $score/100', style: TextStyle(color: AppColors.cyan, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard() {
    final hasReport = HealthData.hasUploadedReport;
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const ReportUploadScreen()),
        );
        if (result == true) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: hasReport
                ? [AppColors.success.withAlpha(15), AppColors.success.withAlpha(5)]
                : [AppColors.cyan.withAlpha(15), AppColors.purple.withAlpha(10)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasReport ? AppColors.success.withAlpha(60) : AppColors.cyan.withAlpha(40),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasReport ? AppColors.success.withAlpha(30) : AppColors.cyan.withAlpha(20),
              ),
              child: Icon(
                hasReport ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                color: hasReport ? AppColors.success : AppColors.cyan,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasReport ? 'Health Report Uploaded' : 'Upload Your Health Report',
                    style: TextStyle(
                      color: hasReport ? AppColors.success : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasReport
                        ? 'Tap to update with a new report'
                        : 'Upload any blood test PDF — AI will analyze and personalize everything',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.4),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildProviderToggle() {
    return Row(
      children: [
        Expanded(child: _ProviderChip(
          label: '🌐 OpenAI GPT-4o',
          subtitle: 'Chat + Vision + Voice',
          isSelected: _provider == 'openai',
          accentColor: AppColors.cyan,
          onTap: () => setState(() => _provider = 'openai'),
        )),
        const SizedBox(width: 12),
        Expanded(child: _ProviderChip(
          label: '🔮 DeepSeek',
          subtitle: 'Text chat only',
          isSelected: _provider == 'deepseek',
          accentColor: AppColors.purple,
          onTap: () => setState(() => _provider = 'deepseek'),
        )),
      ],
    );
  }

  Widget _buildApiKeyField({
    required TextEditingController controller,
    required String hint,
    required bool show,
    required VoidCallback onToggle,
    required Color accentColor,
  }) {
    return TextField(
      controller: controller,
      obscureText: !show,
      style: const TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'monospace'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        filled: true,
        fillColor: AppColors.cardBg,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),
        suffixIcon: IconButton(
          icon: Icon(show ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppColors.textMuted, size: 18),
          onPressed: onToggle,
        ),
      ),
    );
  }

  Widget _buildKeyInfo(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text, style: TextStyle(color: color.withAlpha(160), fontSize: 11, height: 1.6)),
    );
  }

  Widget _buildInfoSection() {
    final hasReport = HealthData.hasUploadedReport;
    final reportLine = hasReport
        ? '🏥 Report: ${HealthData.patientName} • ${HealthData.lastTestDate}'
        : '🏥 Default report: Dipesh Dodani • 26 Jun 2026';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ℹ️ About This App', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...[
            '🔒 API keys are stored locally on your device only',
            reportLine,
            '🤖 Powered by OpenAI GPT-4o / DeepSeek Chat',
            '📄 Upload any blood test PDF to personalize your dashboard',
            '📱 Built with Flutter • MyHealth AI',
          ].map((t) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(t, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
          )),
        ],
      ),
    );
  }
}

class _ProviderChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _ProviderChip({
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 250.ms,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withAlpha(20) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentColor : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(label, style: TextStyle(color: isSelected ? accentColor : Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                const Spacer(),
                if (isSelected)
                  Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: accentColor),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 12),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
