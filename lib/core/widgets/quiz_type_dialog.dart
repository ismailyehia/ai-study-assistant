import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../models/document_model.dart';
import '../../features/quiz/quiz_screen.dart';

void showQuizTypeSelection(BuildContext context, DocumentModel document, bool isAr) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAr ? '❓ نوع الاختبار' : '❓ Quiz Type',
                style: AppTextStyles.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              _TypeTile(
                icon: Icons.list_rounded,
                title: isAr ? 'MCQ (اختيار من متعدد)' : 'MCQ (Multiple Choice)',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuizScreen(document: document, quizType: 'mcq'),
                      ));
                },
              ),
              const SizedBox(height: 12),
              _TypeTile(
                icon: Icons.check_circle_outline_rounded,
                title: isAr ? 'صح / خطأ' : 'True / False',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuizScreen(document: document, quizType: 'tf'),
                      ));
                },
              ),
              const SizedBox(height: 12),
              _TypeTile(
                icon: Icons.edit_note_rounded,
                title: isAr ? 'أسئلة مقالية' : 'Essay Questions',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            QuizScreen(document: document, quizType: 'essay'),
                      ));
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _TypeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _TypeTile({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.lightCardAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 16),
            Text(title,
                style: AppTextStyles.titleMedium
                    .copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.lightTextHint, size: 20),
          ],
        ),
      ),
    );
  }
}
