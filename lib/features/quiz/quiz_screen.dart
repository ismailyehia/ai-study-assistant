import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../core/models/document_model.dart';
import '../../core/providers/quiz_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/providers/language_provider.dart';
import '../../core/services/ad_service.dart';

class QuizScreen extends StatefulWidget {
  final DocumentModel document;
  final String quizType;

  const QuizScreen({super.key, required this.document, this.quizType = 'mcq'});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Auto-start the quiz immediately
      _startQuiz();
    });
  }

  void _startQuiz() {
    final provider = context.read<QuizProvider>();
    provider.resetQuiz();

    if (widget.document.extractedText == null ||
        widget.document.extractedText!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No text was extracted from this document'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    provider.generateQuiz(
      documentId: widget.document.id,
      documentText: widget.document.extractedText!,
      quizType: widget.quizType,
    );
    context.read<AuthProvider>().incrementAiUsage();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        child: _buildBody(provider),
      ),
    );
  }

  Widget _buildBody(QuizProvider provider) {
    if (provider.error != null) return _buildError(provider);
    if (provider.isGenerating) return _buildGenerating();
    if (provider.showResult) return _buildResult(provider);
    if (provider.currentQuiz != null) return _buildQuizContent(provider);
    return _buildStartQuiz();
  }

  // ── Error View ──
  Widget _buildError(QuizProvider provider) {
    final isAr = context.watch<LanguageProvider>().isArabic;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.errorLight,
              ),
              child: const Icon(Icons.error_outline,
                  size: 40, color: AppColors.error),
            ),
            const SizedBox(height: 20),
            Text(isAr ? 'فشل توليد الاختبار' : 'Quiz Generation Failed',
                style: AppTextStyles.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              provider.error!,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.lightTextSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: isAr ? 'حاول مرة أخرى' : 'Try Again',
              icon: Icons.refresh_rounded,
              width: 200,
              onPressed: () {
                provider.clearError();
                _startQuiz();
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Go Back',
                  style: AppTextStyles.labelLarge
                      .copyWith(color: AppColors.lightTextSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Start Quiz View (fallback) ──
  Widget _buildStartQuiz() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySoft,
              ),
              child: const Icon(Icons.quiz_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 28),
            Text('Ready for a Quiz?',
                style: AppTextStyles.displaySmall
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(
              'Test your knowledge with AI-generated questions from "${widget.document.title}"',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.lightTextSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            GradientButton(
              text: 'Start Quiz',
              icon: Icons.play_arrow_rounded,
              width: 200,
              onPressed: _startQuiz,
            ),
          ],
        ),
      ),
    );
  }

  // ── Generating View ──
  Widget _buildGenerating() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              )),
          const SizedBox(height: 24),
          Text('Generating Quiz...', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 8),
          Text('AI is creating questions from your document',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.lightTextSecondary)),
        ],
      ),
    );
  }

  // ── Quiz Content (Matching the design) ──
  Widget _buildQuizContent(QuizProvider provider) {
    final isAr = context.watch<LanguageProvider>().isArabic;
    final question = provider.currentQuestion;
    if (question == null) return const SizedBox();
    final quiz = provider.currentQuiz!;

    return Column(
      children: [
        // ── Top Bar ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              // Back
              GestureDetector(
                onTap: () {
                  provider.resetQuiz();
                  Navigator.pop(context);
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primarySoft,
                  ),
                  child: Icon(Icons.person, color: AppColors.primary, size: 22),
                ),
              ),
              const SizedBox(width: 10),
              Text('StudyAI',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(width: 8),
              // AI Active badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lightTextPrimary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'AI ASSISTANT\nACTIVE',
                      style: AppTextStyles.overline.copyWith(
                        color: Colors.white,
                        fontSize: 7,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(Icons.settings_outlined,
                  color: AppColors.lightTextSecondary, size: 22),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Category Label ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.document.title.toUpperCase(),
              style: AppTextStyles.overline.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
                fontSize: 11,
              ),
            ),
          ),
        ),

        const SizedBox(height: 4),

        // ── Quiz title + question counter ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${widget.document.title} Quiz',
                  style: AppTextStyles.headlineLarge
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: isAr ? 'السؤال ' : 'Question ',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.lightTextSecondary),
                        ),
                        TextSpan(
                          text: '${provider.currentQuestionIndex + 1}',
                          style: AppTextStyles.titleLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: isAr ? ' من ' : ' of ',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.lightTextSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${quiz.totalQuestions}',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // ── Progress bar ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LinearPercentIndicator(
            percent: provider.progress,
            lineHeight: 6,
            barRadius: const Radius.circular(3),
            backgroundColor: AppColors.lightBorder,
            progressColor: AppColors.primary,
            animation: true,
            animationDuration: 300,
            padding: EdgeInsets.zero,
          ),
        ),

        const SizedBox(height: 16),

        // ── Scrollable content ──
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question card with icon
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primarySoft),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.help_outline_rounded,
                            color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MarkdownBody(
                          data: question.question,
                          styleSheet: MarkdownStyleSheet(
                            p: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.lightTextPrimary,
                              height: 1.5,
                            ),
                            strong: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Answer options ──
                if (question.options.isEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.mode_edit_outline_outlined,
                            color: AppColors.primary, size: 32),
                        const SizedBox(height: 16),
                        Text(
                          isAr
                              ? 'فكر في إجابتك ثم اضغط على الزر أدناه لمقارنتها بالإجابة النموذجية'
                              : 'Think about your answer then press the button below to compare it with the model answer',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.lightTextSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        if (!question.isAnswered)
                          GradientButton(
                            text: isAr
                                ? 'عرض الإجابة النموذجية'
                                : 'Show Model Answer',
                            onPressed: () => provider.answerQuestion(-1),
                            icon: Icons.visibility_outlined,
                          ),
                      ],
                    ),
                  ),
                ] else
                  ...List.generate(question.options.length, (index) {
                    final isSelected = question.selectedAnswer == index;
                    final isCorrect = index == question.correctAnswer;
                    final isAnswered = question.isAnswered;

                    Color bgColor = Colors.white;
                    Color borderColor = AppColors.lightBorder;
                    Color labelBg = AppColors.lightCardAlt;
                    Color labelColor = AppColors.lightTextSecondary;
                    Color textColor = AppColors.lightTextPrimary;
                    Widget? trailingIcon;

                    if (isAnswered) {
                      if (isSelected && isCorrect) {
                        bgColor = AppColors.primary;
                        borderColor = AppColors.primary;
                        labelBg = Colors.white.withOpacity(0.2);
                        labelColor = Colors.white;
                        textColor = Colors.white;
                        trailingIcon = Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: Colors.white),
                          child: Icon(Icons.check,
                              color: AppColors.primary, size: 16),
                        );
                      } else if (isSelected && !isCorrect) {
                        bgColor = AppColors.error.withOpacity(0.05);
                        borderColor = AppColors.error;
                        labelBg = AppColors.error.withOpacity(0.1);
                        labelColor = AppColors.error;
                        textColor = AppColors.error;
                        trailingIcon =
                            Icon(Icons.close, color: AppColors.error, size: 20);
                      } else if (isCorrect) {
                        bgColor = AppColors.success.withOpacity(0.05);
                        borderColor = AppColors.success;
                        labelBg = AppColors.success.withOpacity(0.1);
                        labelColor = AppColors.success;
                      } else {
                        bgColor = Colors.white;
                        borderColor = AppColors.lightBorder;
                        textColor = AppColors.lightTextHint;
                      }
                    }

                    final labels = ['A', 'B', 'C', 'D'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: isAnswered
                            ? null
                            : () => provider.answerQuestion(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              // Label circle
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: labelBg,
                                ),
                                child: Center(
                                  child: Text(
                                    labels[index],
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: labelColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  question.options[index],
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: textColor,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (trailingIcon != null) trailingIcon,
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                // ── AI Insight / Explanation ──
                if (provider.showExplanation && question.isAnswered) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primarySoft),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.lightbulb_rounded,
                              color: AppColors.primary, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'AI Insight: ',
                                      style: AppTextStyles.labelLarge.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text: question.explanation,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.lightTextSecondary,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // ── Bottom Navigation (Previous / Next) ──
        if (question.isAnswered)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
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
            child: Row(
              children: [
                // Previous
                if (provider.currentQuestionIndex > 0)
                  TextButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.arrow_back,
                        color: AppColors.lightTextSecondary, size: 18),
                    label: Text(isAr ? 'السابق' : 'Previous',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: AppColors.lightTextSecondary)),
                  ),
                const Spacer(),
                // Next Question
                GestureDetector(
                  onTap: () {
                    if (provider.isLastQuestion) {
                      AdService.showInterstitialAd(() {
                        provider.nextQuestion();
                      });
                    } else {
                      provider.nextQuestion();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Text(
                          provider.isLastQuestion
                              ? (isAr ? 'رؤية النتائج' : 'See Results')
                              : (isAr ? 'السؤال التالي' : 'Next Question'),
                          style: AppTextStyles.labelLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward,
                            color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ── Results Screen ──
  Widget _buildResult(QuizProvider provider) {
    final quiz = provider.currentQuiz!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // Score circle
          CircularPercentIndicator(
            radius: 80,
            lineWidth: 10,
            percent: quiz.scorePercentage / 100,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(quiz.scoreEmoji, style: const TextStyle(fontSize: 28)),
                Text(
                  '${quiz.scorePercentage.toInt()}%',
                  style: AppTextStyles.displayMedium
                      .copyWith(color: AppColors.primary),
                ),
              ],
            ),
            progressColor: quiz.scorePercentage >= 70
                ? AppColors.success
                : AppColors.warning,
            backgroundColor: AppColors.lightBorder,
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
            animationDuration: 1200,
          ),

          const SizedBox(height: 24),

          Text('Quiz Complete!',
              style: AppTextStyles.displaySmall
                  .copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Grade: ${quiz.scoreGrade}',
            style:
                AppTextStyles.headlineMedium.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            '${quiz.correctCount} out of ${quiz.totalQuestions} correct',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.lightTextSecondary),
          ),

          const SizedBox(height: 32),

          GradientButton(
              text: 'Try Again',
              icon: Icons.refresh_rounded,
              onPressed: _startQuiz),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () {
                provider.resetQuiz();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.home_rounded),
              label: const Text('Back to Home'),
            ),
          ),
        ],
      ),
    );
  }
}
