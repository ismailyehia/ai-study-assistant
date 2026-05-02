import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../auth/login_screen.dart';
import '../../core/providers/language_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final isAr = context.watch<LanguageProvider>().isArabic;
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Top Bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primarySoft,
                        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
                      ),
                      child: Center(child: Icon(Icons.person, color: AppColors.primary, size: 22)),
                    ),
                    const SizedBox(width: 10),
                    Text('StudyAI', style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w700,
                    )),
                    const Spacer(),
                    Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.lightCardAlt),
                      child: IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.lightTextSecondary, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Profile Avatar ──
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    user?.initials ?? 'AR',
                    style: AppTextStyles.displaySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Name & subtitle
              Text(
                user?.fullName ?? (isAr ? 'أليكس ريفيرا' : 'Alex Rivera'),
                style: AppTextStyles.headlineLarge.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                isAr ? 'طالب علوم حاسوب • السنة الثالثة' : 'Computer Science Student • Year 3',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.lightTextSecondary),
              ),

              const SizedBox(height: 24),

              // ── Resources / Performance Stats ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.description_outlined,
                        label: isAr ? 'الموارد' : 'RESOURCES',
                        value: '15',
                        subtitle: isAr ? 'مستندات تم تحليلها' : 'Docs Analyzed',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProfileStatCard(
                        icon: Icons.quiz_outlined,
                        label: isAr ? 'الأداء' : 'PERFORMANCE',
                        value: '42',
                        subtitle: isAr ? 'اختبارات منجزة' : 'Quizzes Taken',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Focus Progress Card ──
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
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isAr ? 'تقدم التركيز' : 'Focus Progress', style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(
                                isAr ? 'تم تحقيق 8.5 / 12 ساعة هذا الأسبوع' : '8.5 / 12 hours reached this week',
                                style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightTextSecondary),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome, color: AppColors.primary, size: 14),
                                const SizedBox(width: 4),
                                Text(isAr ? 'رؤية\nالذكاء' : 'AI\nInsight',
                                  style: AppTextStyles.overline.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 8,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LinearPercentIndicator(
                        percent: 0.71,
                        lineHeight: 8,
                        barRadius: const Radius.circular(4),
                        backgroundColor: AppColors.lightBorder,
                        progressColor: AppColors.primary,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Premium Plan Card ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(isAr ? 'العضوية' : 'MEMBERSHIP',
                            style: AppTextStyles.overline.copyWith(
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(isAr ? 'إدارة' : 'Manage',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(isAr ? 'الخطة المميزة ' : 'Premium Plan ',
                            style: AppTextStyles.headlineMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Icon(Icons.verified, color: Colors.white.withOpacity(0.8), size: 20),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(isAr ? 'رفع لا محدود &\nتحليلات متقدمة' : 'Unlimited AI uploads &\nAdvanced Analytics',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          // Stacked avatars
                          SizedBox(
                            width: 80,
                            height: 32,
                            child: Stack(
                              children: [
                                _MiniAvatar(offset: 0, color: AppColors.accent),
                                _MiniAvatar(offset: 20, color: AppColors.secondary),
                                Positioned(
                                  left: 40,
                                  child: Container(
                                    width: 32, height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primaryLight,
                                      border: Border.all(color: Colors.white, width: 2),
                                    ),
                                    child: Center(
                                      child: Text('+12k',
                                        style: AppTextStyles.overline.copyWith(
                                          color: Colors.white,
                                          fontSize: 7,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isAr ? 'انضم إلى 12 ألف طالب يتعلمون أسرع' : 'Join the 12k students learning faster',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Account Settings ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(isAr ? 'إعدادات الحساب' : 'ACCOUNT SETTINGS',
                    style: AppTextStyles.overline.copyWith(
                      color: AppColors.lightTextSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: isAr ? 'تعديل الملف الشخصي' : 'Edit Profile',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isAr ? 'قريباً...' : 'Coming soon...')),
                  );
                },
              ),
              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                title: isAr ? 'الوضع الليلي' : 'Dark Mode',
                onTap: () {},
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (value) => themeProvider.toggleTheme(),
                  activeColor: AppColors.primary,
                ),
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
                title: isAr ? 'لغة التطبيق' : 'App Language',
                subtitle: isAr ? 'العربية' : 'English',
                onTap: () => context.read<LanguageProvider>().toggleLanguage(),
              ),
              _SettingsTile(
                icon: Icons.shield_outlined,
                title: isAr ? 'الخصوصية' : 'Privacy',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.notifications_outlined,
                title: isAr ? 'الإشعارات' : 'Notifications',
                subtitle: isAr ? 'التنبيهات الذكية مفعلة' : 'Smart alerts active',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.help_outline_rounded,
                title: isAr ? 'المساعدة' : 'Help',
                onTap: () {},
              ),

              const SizedBox(height: 20),

              // ── Sign Out ──
              GestureDetector(
                onTap: () async {
                  await authProvider.signOut();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Text(isAr ? 'تسجيل الخروج' : 'Sign Out',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Profile Stat Card ──
class _ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;

  const _ProfileStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AppColors.primary, size: 16),
              ),
              const SizedBox(width: 8),
              Text(label,
                style: AppTextStyles.overline.copyWith(
                  color: AppColors.lightTextSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(value, style: AppTextStyles.statNumber.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.lightTextSecondary)),
        ],
      ),
    );
  }
}

// ── Settings Tile ──
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.lightBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.lightTextSecondary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.w500)),
                    if (subtitle != null)
                      Text(subtitle!,
                        style: AppTextStyles.caption.copyWith(color: AppColors.lightTextHint),
                      ),
                  ],
                ),
              ),
              trailing ?? const Icon(Icons.chevron_right, color: AppColors.lightTextHint, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Mini Avatar for stacked display ──
class _MiniAvatar extends StatelessWidget {
  final double offset;
  final Color color;

  const _MiniAvatar({required this.offset, required this.color});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: offset,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Icon(Icons.person, color: Colors.white, size: 16),
      ),
    );
  }
}
