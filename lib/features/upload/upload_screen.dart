import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../core/models/document_model.dart';
import '../../core/providers/document_provider.dart';
import '../../core/widgets/gradient_button.dart';
import '../summary/summary_screen.dart';
import '../chat/chat_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/widgets/quiz_type_dialog.dart';
import '../../core/providers/language_provider.dart';
import '../../core/services/ad_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  // Track which document is selected for AI processing
  DocumentModel? _selectedDoc;

  @override
  Widget build(BuildContext context) {
    final docProvider = context.watch<DocumentProvider>();
    final isAr = context.watch<LanguageProvider>().isArabic;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primarySoft,
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.3),
                            width: 2),
                      ),
                      child: const Center(
                          child: Icon(Icons.person,
                              color: AppColors.primary, size: 22)),
                    ),
                    const SizedBox(width: 10),
                    Text('StudyAI',
                        style: AppTextStyles.headlineSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        )),
                    const Spacer(),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lightCardAlt),
                      child: IconButton(
                        icon: const Icon(Icons.settings_outlined,
                            color: AppColors.lightTextSecondary, size: 20),
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ProfileScreen()));
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Title ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'المواد الدراسية' : 'Study Material',
                      style: AppTextStyles.displayMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.lightTextSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAr
                          ? 'قم برفع ملفات PDF أو الصور لتوليد ملخصات واختبارات ذكية فوراً.'
                          : 'Upload your PDFs or images to generate smart notes, quizzes, and summaries instantly.',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.lightTextSecondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Upload Area ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: docProvider.isUploading
                      ? null
                      : () => _handleUpload(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                        width: 1.5,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primarySoft,
                          ),
                          child: const Icon(Icons.cloud_upload_outlined,
                              color: AppColors.primary, size: 28),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isAr
                              ? 'اضغط لرفع ملف PDF أو صورة'
                              : 'Tap to upload PDF or Image',
                          style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightTextSecondary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isAr
                              ? 'يدعم PDF, PNG, JPG حتى 25 ميجابايت'
                              : 'Supports PDF, PNG, JPG up to 25MB',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.lightTextHint),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Currently Uploading ──
              if (docProvider.isUploading) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CURRENTLY UPLOADING',
                        style: AppTextStyles.overline.copyWith(
                          color: AppColors.lightTextSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text('1 File',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _UploadingFileCard(
                  fileName: 'Processing document...',
                  fileSize: '',
                  progress: docProvider.uploadProgress,
                ),
              ],

              // ── Uploaded Documents (selectable) ──
              if (!docProvider.isUploading &&
                  docProvider.documents.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAr ? 'الملفات المرفوعة' : 'Uploaded Documents',
                        style: AppTextStyles.overline.copyWith(
                          color: AppColors.lightTextSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                          isAr
                              ? '${docProvider.documents.length} ${docProvider.documents.length == 1 ? 'ملف' : 'ملفات'}'
                              : '${docProvider.documents.length} ${docProvider.documents.length == 1 ? 'File' : 'Files'}',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_selectedDoc == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      isAr
                          ? 'اختر ملفاً لمعالجته بالذكاء الاصطناعي'
                          : 'Select a document to process with AI',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                const SizedBox(height: 8),
                ...docProvider.documents.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SelectableDocCard(
                      document: doc,
                      isSelected: _selectedDoc?.id == doc.id,
                      onTap: () {
                        setState(() {
                          _selectedDoc =
                              _selectedDoc?.id == doc.id ? null : doc;
                        });
                      },
                    ),
                  ),
                ),
              ],

              // ── Error display ──
              if (docProvider.error != null)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            docProvider.error!,
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // ── Process with AI Button ──
              Padding(
                padding: const EdgeInsets.all(20),
                child: GradientButton(
                  text: isAr ? 'معالجة بالذكاء الاصطناعي' : 'Process with AI',
                  icon: Icons.auto_awesome,
                  onPressed: _selectedDoc != null
                      ? () => _showAIActions(context, _selectedDoc!, isAr)
                      : (docProvider.documents.isNotEmpty
                          ? () => _promptSelectDoc(context, isAr)
                          : null),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Handle file upload ──
  Future<void> _handleUpload(BuildContext context) async {
    final provider = context.read<DocumentProvider>();
    final isAr = context.read<LanguageProvider>().isArabic;
    final document = await provider.uploadDocument();

    if (document != null && context.mounted) {
      AdService.showInterstitialAd(() {
        if (!context.mounted) return;
        setState(() => _selectedDoc = document);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isAr
                ? 'تم رفع ${document.title} بنجاح! اضغط "معالجة بالذكاء الاصطناعي" للمتابعة.'
                : '${document.title} uploaded successfully! Tap "Process with AI" to continue.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
          ),
        );
      });
    } else if (provider.error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ── Prompt to select a document first ──
  void _promptSelectDoc(BuildContext context, bool isAr) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isAr
            ? 'الرجاء اختيار ملف من القائمة أولاً.'
            : 'Please select a document from the list first.'),
        backgroundColor: AppColors.lightTextSecondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Show AI action bottom sheet ──
  void _showAIActions(BuildContext context, DocumentModel document, bool isAr) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_awesome,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              isAr
                                  ? 'معالجة بالذكاء الاصطناعي'
                                  : 'Process with AI',
                              style: AppTextStyles.titleLarge
                                  .copyWith(fontWeight: FontWeight.w700)),
                          Text(
                            document.title,
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.lightTextHint),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── AI Actions ──
                _AIActionTile(
                  icon: Icons.auto_awesome_rounded,
                  title: isAr ? 'توليد ملخص' : 'Generate Summary',
                  subtitle: isAr
                      ? 'ملخص قصير، متوسط أو مفصل'
                      : 'Short, medium, or detailed AI summary',
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SummaryScreen(document: document),
                        ));
                  },
                ),
                const SizedBox(height: 8),
                _AIActionTile(
                  icon: Icons.quiz_rounded,
                  title: isAr ? 'بدء اختبار' : 'Take Quiz',
                  subtitle: isAr
                      ? 'أسئلة خيارات متعددة مع تقييم'
                      : 'AI-generated MCQ questions with scoring',
                  color: AppColors.accent,
                  onTap: () {
                    Navigator.pop(context);
                    showQuizTypeSelection(context, document, isAr);
                  },
                ),
                const SizedBox(height: 8),
                _AIActionTile(
                  icon: Icons.chat_rounded,
                  title: isAr ? 'محادثة مع الملف' : 'Chat with Document',
                  subtitle: isAr
                      ? 'اسأل أي شيء حول المحتوى'
                      : 'Ask questions about the content',
                  color: AppColors.secondary,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(document: document),
                        ));
                  },
                ),
                const SizedBox(height: 8),
                _AIActionTile(
                  icon: Icons.lightbulb_outline_rounded,
                  title: isAr ? 'شرح مبسط' : 'Simplified Explanation',
                  subtitle: isAr
                      ? 'شرح سهل وواضح بلغة بسيطة'
                      : 'Explain in simple, easy-to-understand language',
                  color: AppColors.explainColor,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SummaryScreen(
                              document: document, isExplanation: true),
                        ));
                  },
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Selectable Document Card ──
class _SelectableDocCard extends StatelessWidget {
  final DocumentModel document;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectableDocCard({
    required this.document,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBg : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.lightBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // File icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: document.isPdf
                      ? const Color(0xFFFFF0F3)
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  document.isPdf
                      ? Icons.picture_as_pdf_rounded
                      : Icons.image_rounded,
                  color: document.isPdf ? AppColors.accent : AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${document.title}.${document.fileType}',
                      style: AppTextStyles.titleSmall
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Added ${document.timeAgo} • ${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'}',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.lightTextHint),
                    ),
                    if (document.hasExtractedText)
                      Text(
                        '✓ Text extracted',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.success, fontSize: 10),
                      ),
                    if (!document.hasExtractedText && !document.isPdf)
                      Text(
                        'Image — will use AI vision',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.info, fontSize: 10),
                      ),
                  ],
                ),
              ),
              // Selection indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.lightBorder,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Uploading file card with progress ──
class _UploadingFileCard extends StatelessWidget {
  final String fileName;
  final String fileSize;
  final double progress;

  const _UploadingFileCard({
    required this.fileName,
    required this.fileSize,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.description_rounded,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: AppTextStyles.titleSmall
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${(progress * 100).toInt()}% complete',
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.lightTextHint),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearPercentIndicator(
              percent: progress.clamp(0.0, 1.0),
              lineHeight: 6,
              barRadius: const Radius.circular(3),
              backgroundColor: AppColors.lightBorder,
              progressColor: AppColors.primary,
              padding: EdgeInsets.zero,
              animation: true,
              animationDuration: 300,
            ),
          ],
        ),
      ),
    );
  }
}

// ── AI Action Tile for bottom sheet ──
class _AIActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AIActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTextStyles.titleSmall
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.lightTextHint)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.lightTextHint, size: 22),
          ],
        ),
      ),
    );
  }
}
