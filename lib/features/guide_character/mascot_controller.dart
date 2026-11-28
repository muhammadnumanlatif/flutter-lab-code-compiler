import 'package:get/get.dart';

import '../compiler/domain/compile_response.dart';

/// Visual & behavioral states for the Labby guide character.
enum MascotMood { idle, guiding, compiling, success, error }

/// GetX controller managing Labby's mood, contextual tips, and 4-step tour.
class MascotController extends GetxController {
  final Rx<MascotMood> mood = MascotMood.guiding.obs;
  final RxBool isVisible = true.obs;
  final RxBool isBubbleOpen = true.obs;
  final RxBool isTourActive = true.obs;
  final RxInt tourStep = 0.obs;
  final RxString message =
      'Hi! I\'m Labby. Pick any of 35+ languages from the sidebar to begin!'
          .obs;

  static const List<String> tourMessages = [
    'Step 1/4: Pick any of 35+ languages & compiler versions.',
    'Step 2/4: Write code, toggle compiler flags, or pass stdin.',
    'Step 3/4: Hit Run to compile & execute on Wandbox.',
    'Step 4/4: Share a permalink or toggle dark/light IDE themes!',
  ];

  @override
  void onInit() {
    super.onInit();
    message.value = tourMessages[0];
  }

  void nextTourStep() {
    if (tourStep.value < tourMessages.length - 1) {
      tourStep.value += 1;
      message.value = tourMessages[tourStep.value];
      mood.value = MascotMood.guiding;
    } else {
      completeTour();
    }
  }

  void completeTour() {
    isTourActive.value = false;
    mood.value = MascotMood.idle;
    message.value = 'Ready when you are! Tap me anytime for tips.';
  }

  void restartTour() {
    isVisible.value = true;
    isBubbleOpen.value = true;
    isTourActive.value = true;
    tourStep.value = 0;
    mood.value = MascotMood.guiding;
    message.value = tourMessages[0];
  }

  void toggleVisibility() {
    isVisible.value = !isVisible.value;
  }

  void toggleBubble() {
    isBubbleOpen.value = !isBubbleOpen.value;
  }

  /// Updates Labby's mood and tip based on compilation lifecycle.
  void onCompileStarted() {
    isTourActive.value = false;
    mood.value = MascotMood.compiling;
    message.value = 'Compiling your code on Wandbox...';
    isBubbleOpen.value = true;
  }

  void onCompileFinished(CompileResponse response) {
    isTourActive.value = false;
    if (response.isSuccess) {
      mood.value = MascotMood.success;
      message.value = 'Build succeeded (Exit 0)! Check the Output tab.';
    } else {
      mood.value = MascotMood.error;
      message.value = response.compilerError.contains('unreachable')
          ? 'Compiler API seems offline — check Settings or your connection.'
          : 'Oops! Check the Errors tab for compiler or runtime details.';
    }
    isBubbleOpen.value = true;
  }
}
