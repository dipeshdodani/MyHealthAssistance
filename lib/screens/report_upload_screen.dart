import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_colors.dart';
import '../data/health_data.dart';
import '../services/report_service.dart';
import '../services/storage_service.dart';

class ReportUploadScreen extends StatefulWidget {
  const ReportUploadScreen({super.key});

  @override
  State<ReportUploadScreen> createState() => _ReportUploadScreenState();
}

enum _UploadState { idle, analyzing, done, error }

class _ReportUploadScreenState extends State<ReportUploadScreen> {
  _UploadState _state = _UploadState.idle;
  String _statusMessage = '';
  String _errorMessage = '';
  String? _pdfName;
  int _concernCount = 0;
  int _goodCount = 0;
  int _borderlineCount = 0;
  String _patientName = '';

  Future<void> _pickAndAnalyze() async {
    final openAiKey = await StorageService.getOpenAiKey();
    if (openAiKey == null || openAiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please add your OpenAI API key in Settings first.'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.path == null) {
      setState(() {
        _state = _UploadState.error;
        _errorMessage = 'Could not access the selected file.';
      });
      return;
    }

    setState(() {
      _state = _UploadState.analyzing;
      _pdfName = file.name;
      _statusMessage = 'Starting analysis...';
    });

    try {
      final report = await ReportService.analyzePdf(
        file.path!,
        openAiKey,
        onProgress: (step) {
          if (mounted) setState(() => _statusMessage = step);
        },
      );

      await StorageService.saveUserReport(report);
      HealthData.setReport(report);

      if (mounted) {
        setState(() {
          _state = _UploadState.done;
          _patientName = report.patient.name;
          _concernCount = report.metrics.where((m) => m.status == 'concern').length;
          _borderlineCount = report.metrics.where((m) => m.status == 'borderline').length;
          _goodCount = report.metrics.where((m) => m.status == 'good').length;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _UploadState.error;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  Future<void> _clearReport() async {
    await StorageService.clearUserReport();
    HealthData.clearReport();
    if (mounted) {
      setState(() {
        _state = _UploadState.idle;
        _pdfName = null;
        _errorMessage = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Upload Health Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context, _state == _UploadState.done),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeroCard(),
            const SizedBox(height: 24),
            if (_state == _UploadState.idle) _buildIdleContent(),
            if (_state == _UploadState.analyzing) _buildAnalyzingContent(),
            if (_state == _UploadState.done) _buildDoneContent(),
            if (_state == _UploadState.error) _buildErrorContent(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.cyan.withAlpha(15), AppColors.purple.withAlpha(10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cyan.withAlpha(40)),
      ),
      child: Column(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryLinear,
            ),
            child: const Icon(Icons.document_scanner_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 16),
          const Text(
            'AI Health Report Analysis',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload any blood test or health report PDF.\nAI will analyze all parameters and generate\na personalized 30-day meal plan for you.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildIdleContent() {
    final hasExisting = HealthData.hasUploadedReport;
    return Column(
      children: [
        _buildInfoRow(Icons.check_circle_outline_rounded, AppColors.success,
            'Works with Healthians, Thyrocare, Dr. Lal, SRL, any lab PDF'),
        const SizedBox(height: 10),
        _buildInfoRow(Icons.visibility_outlined, AppColors.cyan,
            'GPT-4o reads each page — works on both digital and scanned reports'),
        const SizedBox(height: 10),
        _buildInfoRow(Icons.lock_outline_rounded, AppColors.purple,
            'Data stays on your device — only sent to OpenAI for analysis'),
        const SizedBox(height: 32),

        GestureDetector(
          onTap: _pickAndAnalyze,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              gradient: AppColors.primaryLinear,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyan.withAlpha(60),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.upload_file_rounded, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Text('Select Health Report PDF', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),

        if (hasExisting) ...[
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _clearReport,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.danger.withAlpha(15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.danger.withAlpha(60)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                  const SizedBox(width: 8),
                  Text('Remove Uploaded Report', style: TextStyle(color: AppColors.danger, fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, Color color, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
        ),
      ],
    );
  }

  Widget _buildAnalyzingContent() {
    final steps = [
      'Reading PDF pages...',
      'Analyzing health metrics with AI...',
      'Generating personalized meal plan...',
      'Saving report...',
    ];
    final currentStep = steps.indexOf(_statusMessage);

    return Column(
      children: [
        if (_pdfName != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_pdfName!, style: const TextStyle(color: Colors.white, fontSize: 13), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],

        SizedBox(
          width: 80, height: 80,
          child: CircularProgressIndicator(
            color: AppColors.cyan,
            backgroundColor: AppColors.cyan.withAlpha(20),
            strokeWidth: 3,
          ),
        ).animate(onPlay: (c) => c.repeat()).rotate(duration: 1500.ms),
        const SizedBox(height: 24),

        Text(
          _statusMessage,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ).animate().fadeIn(),
        const SizedBox(height: 8),
        Text(
          'This takes about 30–60 seconds',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 32),

        ...steps.asMap().entries.map((e) {
          final idx = e.key;
          final step = e.value;
          final isDone = currentStep > idx;
          final isCurrent = currentStep == idx;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? AppColors.success
                        : isCurrent
                            ? AppColors.cyan
                            : AppColors.cardBg,
                    border: Border.all(
                      color: isDone ? AppColors.success : isCurrent ? AppColors.cyan : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                        : isCurrent
                            ? const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Text('${idx + 1}', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  step,
                  style: TextStyle(
                    color: isDone ? AppColors.success : isCurrent ? Colors.white : AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDoneContent() {
    return Column(
      children: [
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.success.withAlpha(20),
            border: Border.all(color: AppColors.success, width: 2),
          ),
          child: Icon(Icons.check_rounded, color: AppColors.success, size: 40),
        ).animate().scale(begin: const Offset(0.5, 0.5), end: const Offset(1.0, 1.0), curve: Curves.elasticOut, duration: 600.ms),

        const SizedBox(height: 20),
        Text(
          'Report analyzed!',
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 6),
        Text(
          _patientName,
          style: TextStyle(color: AppColors.cyan, fontSize: 14),
        ).animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 28),

        Row(
          children: [
            _buildResultChip(_concernCount.toString(), 'Concerns', AppColors.danger),
            const SizedBox(width: 10),
            _buildResultChip(_borderlineCount.toString(), 'Borderline', AppColors.warning),
            const SizedBox(width: 10),
            _buildResultChip(_goodCount.toString(), 'Good', AppColors.success),
          ],
        ).animate().fadeIn(delay: 400.ms),

        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text('✅', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text('Health metrics updated', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Text('✅', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text('30-day meal plan generated', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                const Text('✅', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text('AI chat updated with your profile', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ]),
            ],
          ),
        ).animate().fadeIn(delay: 500.ms),

        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => Navigator.pop(context, true),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryLinear,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.home_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('View My Health Dashboard', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 600.ms),

        const SizedBox(height: 12),
        GestureDetector(
          onTap: _pickAndAnalyze,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.upload_file_rounded, color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Text('Upload a different report', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 700.ms),
      ],
    );
  }

  Widget _buildResultChip(String count, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          children: [
            Text(count, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color.withAlpha(180), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContent() {
    return Column(
      children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.danger.withAlpha(20),
            border: Border.all(color: AppColors.danger, width: 2),
          ),
          child: Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 36),
        ).animate().scale(),

        const SizedBox(height: 20),
        const Text('Analysis Failed', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.danger.withAlpha(10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.danger.withAlpha(40)),
          ),
          child: Text(
            _errorMessage,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 24),
        _buildInfoRow(Icons.info_outline_rounded, AppColors.cyan,
            'Make sure your OpenAI API key is valid and has GPT-4o access.'),
        const SizedBox(height: 8),
        _buildInfoRow(Icons.picture_as_pdf_rounded, AppColors.cyan,
            'The PDF must be a real health/blood test report (not a blank or corrupted file).'),

        const SizedBox(height: 28),
        GestureDetector(
          onTap: _pickAndAnalyze,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryLinear,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.refresh_rounded, color: Colors.white),
                SizedBox(width: 8),
                Text('Try Again', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
