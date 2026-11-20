/// State model representing user progress and capture status in selfie verification.
class SelfieVerificationState {
  final int currentStep;
  final bool isCameraLoading;
  final bool isCapturing;
  final String? cameraError;
  final String? capturedSelfiePath;
  final bool isSubmitting;
  final String? errorMessage;

  static const List<String> stepTitles = [
    'Blink slowly',
    'Move head slowly',
    'Stay still',
    'Capture Selfie',
  ];

  static const List<String> stepDescriptions = [
    'Look directly at the camera',
    'Turn your head slightly to the right',
    'Keep your face centered',
    'Take a clear selfie to continue',
  ];

  const SelfieVerificationState({
    this.currentStep = 0,
    this.isCameraLoading = true,
    this.isCapturing = false,
    this.cameraError,
    this.capturedSelfiePath,
    this.isSubmitting = false,
    this.errorMessage,
  });

  bool get isFinalStep => currentStep >= 3;

  double get progress => (currentStep + 1) / 4;

  String get title =>
      currentStep < stepTitles.length ? stepTitles[currentStep] : '';

  String get description => currentStep < stepDescriptions.length
      ? stepDescriptions[currentStep]
      : '';

  bool get isCaptured =>
      capturedSelfiePath != null && capturedSelfiePath!.isNotEmpty;

  bool get canCapture => isFinalStep && !isCapturing && !isSubmitting;

  SelfieVerificationState copyWith({
    int? currentStep,
    bool? isCameraLoading,
    bool? isCapturing,
    String? cameraError,
    String? capturedSelfiePath,
    bool? isSubmitting,
    String? errorMessage,
    bool clearCameraError = false,
  }) {
    return SelfieVerificationState(
      currentStep: currentStep ?? this.currentStep,
      isCameraLoading: isCameraLoading ?? this.isCameraLoading,
      isCapturing: isCapturing ?? this.isCapturing,
      cameraError:
          clearCameraError ? null : (cameraError ?? this.cameraError),
      capturedSelfiePath: capturedSelfiePath ?? this.capturedSelfiePath,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelfieVerificationState &&
          runtimeType == other.runtimeType &&
          currentStep == other.currentStep &&
          isCameraLoading == other.isCameraLoading &&
          isCapturing == other.isCapturing &&
          cameraError == other.cameraError &&
          capturedSelfiePath == other.capturedSelfiePath &&
          isSubmitting == other.isSubmitting &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      currentStep.hashCode ^
      isCameraLoading.hashCode ^
      isCapturing.hashCode ^
      cameraError.hashCode ^
      capturedSelfiePath.hashCode ^
      isSubmitting.hashCode ^
      errorMessage.hashCode;
}
