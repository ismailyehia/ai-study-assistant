import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../core/models/document_model.dart';
import '../../core/providers/summary_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/ai_service.dart';
import '../../core/widgets/gradient_button.dart';

class SummaryScreen extends StatefulWidget {
  final DocumentModel document;
  final bool isExplanation;

  const SummaryScreen({
    super.key,
    required this.document,
    this.isExplanation = false,
  });

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  String? _explanationContent;
  bool _isExplaining = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isExplanation) {
        _generateExplanation();
      } else {
        // Auto-generate summary on open
        _autoGenerate();
      }
    });
  }

  Future<void> _autoGenerate() async {
    final provider = context.read<SummaryProvider>();
    // First try to load existing summaries
    await provider.loadSummaries(widget.document.id);

    // If no summary exists, auto-generate one
    if (provider.currentSummary == null && widget.document.extractedText != null) {
      provider.generateSummary(
        documentId: widget.document.id,
        documentText: widget.document.extractedText!,
      );
    } else if (widget.document.extractedText == null) {
      setState(() {
        _localError = 'No text was extracted from this document. Only PDF files support text extraction.';
      });
    }
  }

  Future<void> _generateExplanation() async {
    if (widget.document.extractedText == null) {
      setState(() {
        _localError = 'No text was extracted from this document.';
      });
      return;
    }
    setState(() {
      _isExplaining = true;
      _localError = null;
    });
    try {
      _explanationContent = await AIService.generateExplanation(
        text: widget.document.extractedText!,
      );
      if (mounted) {
        context.read<AuthProvider>().incrementAiUsage();
      }
    } catch (e) {
      _localError = 'Failed to generate explanation: $e';
    }
    if (mounted) setState(() => _isExplaining = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: AppColors.lightBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.isExplanation ? 'Explanation' : 'AI Summary'),
        actions: [
          if (!widget.isExplanation)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => _regenerate(),
              tooltip: 'Regenerate',
            ),
        ],
      ),
      body: widget.isExplanation
          ? _buildExplanationView()
          : _buildSummaryView(),
    );
  }

  Widget _buildSummaryView() {
    final provider = context.watch<SummaryProvider>();

    return Column(
      children: [
        // Document title bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          color: AppColors.lightCardAlt,
          child: Row(
            children: [
              Icon(
                widget.document.isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                color: AppColors.accent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.document.title,
                  style: AppTextStyles.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),

        // Summary type tabs
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _TypeChip(
                label: '⚡ Short',
                isSelected: provider.selectedType == 'short',
                onTap: () {
                  provider.setType('short');
                  // Auto-generate if not cached
                  if (provider.currentSummary == null && widget.document.extractedText != null) {
                    _regenerate();
                  }
                },
              ),
              const SizedBox(width: 8),
              _TypeChip(
                label: '📝 Medium',
                isSelected: provider.selectedType == 'medium',
                onTap: () {
                  provider.setType('medium');
                  if (provider.currentSummary == null && widget.document.extractedText != null) {
                    _regenerate();
                  }
                },
              ),
              const SizedBox(width: 8),
              _TypeChip(
                label: '📚 Detailed',
                isSelected: provider.selectedType == 'detailed',
                onTap: () {
                  provider.setType('detailed');
                  if (provider.currentSummary == null && widget.document.extractedText != null) {
                    _regenerate();
                  }
                },
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: _buildContent(provider),
        ),
      ],
    );
  }

  Widget _buildContent(SummaryProvider provider) {
    // Show error
    if (provider.error != null || _localError != null) {
      return _buildErrorView(provider.error ?? _localError!);
    }
    // Show loading
    if (provider.isGenerating) return _buildLoadingState();
    // Show summary
    if (provider.currentSummary != null) {
      return _buildSummaryContent(provider.currentSummary!.content);
    }
    // Show generate prompt
    return _buildGeneratePrompt();
  }

  Widget _buildExplanationView() {
    if (_localError != null) return _buildErrorView(_localError!);
    if (_isExplaining) return _buildLoadingState();
    if (_explanationContent != null) return _buildSummaryContent(_explanationContent!);
    return _buildGeneratePrompt();
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.errorLight,
              ),
              child: const Icon(Icons.error_outline, size: 40, color: AppColors.error),
            ),
            const SizedBox(height: 20),
            Text('Something went wrong', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 8),
            Text(
              error,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightTextSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Try Again',
              icon: Icons.refresh_rounded,
              width: 180,
              onPressed: () {
                setState(() => _localError = null);
                if (widget.isExplanation) {
                  _generateExplanation();
                } else {
                  context.read<SummaryProvider>().clearError();
                  _regenerate();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
          ),
          const SizedBox(height: 20),
          Text('AI is thinking...', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          Text(
            widget.isExplanation
                ? 'Simplifying the content for you'
                : 'Generating your summary',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryContent(String content) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lightBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: MarkdownBody(
              data: content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                p: AppTextStyles.bodyMedium.copyWith(color: AppColors.lightTextPrimary, height: 1.8, fontSize: 15),
                h1: AppTextStyles.headlineLarge.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                h2: AppTextStyles.headlineMedium.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                h3: AppTextStyles.headlineSmall.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                listBullet: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                strong: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                blockquote: AppTextStyles.bodyMedium.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.lightTextSecondary,
                ),
                blockquoteDecoration: BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.primary, width: 4)),
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: content));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Copied to clipboard!')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: 'Regenerate',
                  icon: Icons.refresh_rounded,
                  height: 48,
                  onPressed: _regenerate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratePrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.1),
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text('Ready to summarize', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Tap generate to create an AI-powered summary of your document',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.lightTextSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: 'Generate Summary',
              icon: Icons.auto_awesome_rounded,
              width: 220,
              onPressed: _regenerate,
            ),
          ],
        ),
      ),
    );
  }

  void _regenerate() {
    setState(() => _localError = null);
    if (widget.document.extractedText == null || widget.document.extractedText!.isEmpty) {
      setState(() {
        _localError = 'No text was extracted from this document. Only PDF files with readable text are supported.';
      });
      return;
    }

    final provider = context.read<SummaryProvider>();
    provider.generateSummary(
      documentId: widget.document.id,
      documentText: widget.document.extractedText!,
    );
    context.read<AuthProvider>().incrementAiUsage();
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
