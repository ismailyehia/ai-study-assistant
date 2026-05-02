import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/document_provider.dart';
import '../../core/models/document_model.dart';
import '../upload/upload_screen.dart';
import '../summary/summary_screen.dart';
import '../chat/chat_screen.dart';
import '../profile/profile_screen.dart';
import '../../core/widgets/quiz_type_dialog.dart';
import '../../core/providers/language_provider.dart';
import '../../core/services/ad_service.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentProvider>().loadDocuments();
    });
  }

  void _loadBannerAd() {
    _bannerAd = AdService.createBannerAd()
      ..load().then((_) {
        setState(() {
          _isBannerAdLoaded = true;
        });
      });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          _HomeDashboard(
              onNavTap: (i) => setState(() => _selectedNavIndex = i)),
          const UploadScreen(),
          _QuizTabView(),
          _ChatTabView(),
        ],
      ),
      floatingActionButton: _selectedNavIndex == 0
          ? Padding(
              padding: EdgeInsets.only(bottom: _isBannerAdLoaded ? 50 : 0),
              child: FloatingActionButton(
                onPressed: () => setState(() => _selectedNavIndex = 1),
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            )
          : null,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isBannerAdLoaded && _bannerAd != null)
            Container(
              alignment: Alignment.center,
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: _selectedNavIndex == 0,
                onTap: () => setState(() => _selectedNavIndex = 0),
              ),
              _NavItem(
                icon: Icons.cloud_upload_outlined,
                label: 'Upload',
                isSelected: _selectedNavIndex == 1,
                onTap: () => setState(() => _selectedNavIndex = 1),
              ),
              _NavItem(
                icon: Icons.quiz_outlined,
                label: 'Quiz',
                isSelected: _selectedNavIndex == 2,
                onTap: () => setState(() => _selectedNavIndex = 2),
              ),
              _NavItem(
                icon: Icons.chat_outlined,
                label: 'Chat',
                isSelected: _selectedNavIndex == 3,
                onTap: () => setState(() => _selectedNavIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── HOME DASHBOARD TAB ──
class _HomeDashboard extends StatelessWidget {
  final Function(int) onNavTap;
  const _HomeDashboard({required this.onNavTap});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final docProvider = context.watch<DocumentProvider>();
    final langProvider = context.watch<LanguageProvider>();
    final isAr = langProvider.isArabic;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primarySoft,
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.3), width: 2),
                    ),
                    child: Center(
                      child: Icon(Icons.person,
                          color: AppColors.primary, size: 22),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'StudyAI',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  // Language Toggle
                  GestureDetector(
                    onTap: () => langProvider.toggleLanguage(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isAr ? 'English' : 'عربي',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lightCardAlt,
                    ),
                    child: IconButton(
                      icon: Icon(Icons.settings_outlined,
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

            // ── Greeting ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr
                        ? 'صباح الخير، ${authProvider.user?.fullName.split(' ').first ?? 'يا صديقي'}! 👋'
                        : 'Good Morning, ${authProvider.user?.fullName.split(' ').first ?? 'Alex'}! 👋',
                    style: AppTextStyles.displaySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isAr
                        ? 'هل أنت مستعد لدراستك اليوم؟'
                        : 'Ready to master your studies today?',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Upload New Card (Purple) ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () => onNavTap(1),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.purpleCardGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.cloud_upload_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        isAr ? 'رفع ملف جديد' : 'Upload New',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAr ? 'ملف PDF أو صورة' : 'PDF, Images, or Audio',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Summarize / Chat Cards ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Summarize card
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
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
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.auto_awesome,
                                  color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(height: 12),
                            Text(isAr ? 'ملخص' : 'Summarize',
                                style: AppTextStyles.titleMedium
                                    .copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.bolt,
                                    color: AppColors.primary, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  isAr ? 'مدعوم بالذكاء' : 'AI POWER',
                                  style: AppTextStyles.overline.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 9,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Chat card
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onNavTap(3),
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
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.chat_bubble_outline_rounded,
                                  color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(height: 12),
                            Text(isAr ? 'محادثة' : 'Chat',
                                style: AppTextStyles.titleMedium
                                    .copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(
                              isAr ? 'اسأل ملفاتك' : 'Ask your docs',
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.lightTextHint),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Recent Materials ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isAr ? 'المواد الأخيرة' : 'Recent Materials',
                      style: AppTextStyles.headlineSmall
                          .copyWith(fontWeight: FontWeight.w700)),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      isAr ? 'عرض الكل' : 'View all',
                      style: AppTextStyles.labelLarge
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),

            if (docProvider.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (docProvider.documents.isEmpty)
              _EmptyDocumentsWidget(isAr: isAr)
            else
              ...docProvider.recentDocuments.map(
                (doc) => _DocumentListTile(
                  document: doc,
                  onTap: () => _showDocumentActions(context, doc),
                ),
              ),

            const SizedBox(height: 20),

            // ── Study Streak Card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isAr ? 'متابعة الدراسة' : 'STUDY STREAK',
                          style: AppTextStyles.overline.copyWith(
                            color: AppColors.lightTextSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Icon(Icons.local_fire_department_rounded,
                            color: AppColors.warning, size: 22),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '12',
                          style: AppTextStyles.statNumber.copyWith(
                            color: AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            isAr ? 'يوماً متتالياً' : 'Days in a row',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearPercentIndicator(
                      percent: 0.85,
                      lineHeight: 6,
                      barRadius: const Radius.circular(3),
                      backgroundColor: AppColors.lightBorder,
                      progressColor: AppColors.primary,
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Weekly Quiz Card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primaryBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primarySoft),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAr ? 'اختبار الأسبوع' : 'Weekly Quiz',
                            style: AppTextStyles.titleLarge
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isAr
                                ? 'أنت في أعلى 5% من المتعلمين هذا الأسبوع.'
                                : "You're in the top 5% of active learners this week.",
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.lightTextSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.lightBorder),
                            ),
                            child: Text(
                              isAr ? 'مراجعة الإتقان' : 'Review Mastery',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    CircularPercentIndicator(
                      radius: 40,
                      lineWidth: 6,
                      percent: 0.85,
                      center: Text(
                        '85%',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      progressColor: AppColors.primary,
                      backgroundColor: AppColors.primarySoft,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _showDocumentActions(BuildContext context, DocumentModel document) {
    final isAr = context.read<LanguageProvider>().isArabic;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Text(document.title, style: AppTextStyles.headlineSmall),
                const SizedBox(height: 20),
                _ActionTile(
                  icon: Icons.auto_awesome_rounded,
                  label: isAr ? 'توليد ملخص' : 'Generate Summary',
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
                _ActionTile(
                  icon: Icons.quiz_rounded,
                  label: isAr ? 'بدء اختبار' : 'Take Quiz',
                  color: AppColors.accent,
                  onTap: () {
                    Navigator.pop(context);
                    showQuizTypeSelection(context, document, isAr);
                  },
                ),
                _ActionTile(
                  icon: Icons.chat_rounded,
                  label: isAr ? 'محادثة مع الملف' : 'Chat with Document',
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
                _ActionTile(
                  icon: Icons.lightbulb_outline_rounded,
                  label: isAr ? 'شرح مبسط' : 'Simplified Explanation',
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
                const SizedBox(height: 8),
                _ActionTile(
                  icon: Icons.delete_outline_rounded,
                  label: isAr ? 'حذف الملف' : 'Delete Document',
                  color: AppColors.error,
                  onTap: () {
                    Navigator.pop(context);
                    context
                        .read<DocumentProvider>()
                        .deleteDocument(document.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Document List Tile (matching the design) ──
class _DocumentListTile extends StatelessWidget {
  final DocumentModel document;
  final VoidCallback onTap;

  const _DocumentListTile({required this.document, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAr = context.read<LanguageProvider>().isArabic;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: GestureDetector(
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
              // File icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: document.isPdf
                      ? const Color(0xFFFFF0F3)
                      : const Color(0xFFF0F0FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    document.isPdf
                        ? Icons.picture_as_pdf_rounded
                        : Icons.image_rounded,
                    color:
                        document.isPdf ? AppColors.accent : AppColors.primary,
                    size: 22,
                  ),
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
                      isAr
                          ? 'أُضيف منذ ${document.timeAgo} • ${document.pageCount} صفحات'
                          : 'Added ${document.timeAgo} • ${document.pageCount} pages',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.lightTextHint),
                    ),
                  ],
                ),
              ),
              Icon(Icons.more_vert, color: AppColors.lightTextHint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ──
class _EmptyDocumentsWidget extends StatelessWidget {
  final bool isAr;
  const _EmptyDocumentsWidget({required this.isAr});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Column(
          children: [
            Icon(Icons.upload_file_rounded,
                size: 40, color: AppColors.lightTextHint),
            const SizedBox(height: 12),
            Text(isAr ? 'لا توجد ملفات بعد' : 'No documents yet',
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.lightTextSecondary)),
            const SizedBox(height: 4),
            Text(
                isAr
                    ? 'ارفع ملف PDF أو صورة للبدء'
                    : 'Upload a PDF or image to get started',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.lightTextHint)),
          ],
        ),
      ),
    );
  }
}

// ── Action Tile ──
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(label, style: AppTextStyles.titleSmall),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      contentPadding: EdgeInsets.zero,
    );
  }
}

// ── Bottom Nav Item ──
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem(
      {required this.icon,
      required this.label,
      required this.isSelected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.lightTextHint,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.lightTextHint,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Modified tabs for Quiz & Chat ──
class _QuizTabView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final docProvider = context.watch<DocumentProvider>();
    final isAr = context.watch<LanguageProvider>().isArabic;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text(
                isAr
                    ? 'اختر ملفاً لبدء الاختبار'
                    : 'Select a document for Quiz',
                style: AppTextStyles.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
          if (docProvider.documents.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: _EmptyDocumentsWidget(isAr: isAr),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: docProvider.documents.length,
                itemBuilder: (context, index) {
                  final doc = docProvider.documents[index];
                  return _DocumentListTile(
                    document: doc,
                    onTap: () {
                      showQuizTypeSelection(context, doc, isAr);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ChatTabView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final docProvider = context.watch<DocumentProvider>();
    final isAr = context.watch<LanguageProvider>().isArabic;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text(
                isAr ? 'اختر ملفاً للمحادثة' : 'Select a document to Chat',
                style: AppTextStyles.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
          if (docProvider.documents.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: _EmptyDocumentsWidget(isAr: isAr),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: docProvider.documents.length,
                itemBuilder: (context, index) {
                  final doc = docProvider.documents[index];
                  return _DocumentListTile(
                    document: doc,
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(document: doc),
                          ));
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
