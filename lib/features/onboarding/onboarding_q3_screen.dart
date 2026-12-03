import 'package:flutter/material.dart';
import 'package:ping_my_therapist/features/onboarding/onboarding_success_screen.dart';
import 'package:ping_my_therapist/widgets/custom_back_button.dart';

class OnboardingQuestionThreeScreen extends StatefulWidget {
  final String answer1;
  final String answer2;

  const OnboardingQuestionThreeScreen({
    super.key,
    required this.answer1,
    required this.answer2,
  });

  @override
  State<OnboardingQuestionThreeScreen> createState() =>
      _OnboardingQuestionThreeScreenState();
}

class _OnboardingQuestionThreeScreenState
    extends State<OnboardingQuestionThreeScreen> {
  final TextEditingController _additionalContextController =
      TextEditingController();
  @override
  void dispose() {
    _additionalContextController.dispose();
    super.dispose();
  }

  // Collects the onboarding answers and moves to the completion step.
  void _handleFinish() {
    final additionalText = _additionalContextController.text.trim();
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder:
            (_) => SuccessScreen(
              userAnswers: {
                'answer1': widget.answer1,
                'answer2': widget.answer2,
                'additional_context': additionalText,
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(iconColor: Colors.black87, iconSize: 24),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(16, keyboardVisible ? 16 : 66, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const CircleAvatar(
                radius: 24.0,
                backgroundColor: Color(0xFFE5E5F8),
                child: Text(
                  '3',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                    fontFamily: 'quicksand',
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              const Text(
                'Anything else you\'d like to tell?',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontFamily: 'quicksand',
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 48.0),
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: TextField(
                  controller: _additionalContextController,
                  maxLines: 4,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  onTapOutside:
                      (_) => FocusManager.instance.primaryFocus?.unfocus(),
                  scrollPadding: const EdgeInsets.only(bottom: 24),
                  style: const TextStyle(
                    fontFamily: 'General Sans',
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What are your likes and dislikes?',
                    hintStyle: const TextStyle(
                      color: Color.fromARGB(137, 146, 139, 139),
                      fontFamily: 'General Sans',
                      letterSpacing: 0,
                      fontSize: 12.0,
                    ),
                    contentPadding: const EdgeInsets.all(16.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(
                        color: Color(0xFF9F7AEA),
                        width: 2.0,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),
              ),
              const SizedBox(height: 48.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleFinish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7D7DDE),
                    padding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 16.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        'Finish',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.0,
                          fontFamily: 'General Sans',
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                        ),
                      ),
                      SizedBox(width: 8.0),
                      Icon(Icons.check, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
