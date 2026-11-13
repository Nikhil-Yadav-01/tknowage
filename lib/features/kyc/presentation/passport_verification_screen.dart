
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'selfie_verification_screen.dart';

class PassportVerificationScreen extends StatefulWidget {
  const PassportVerificationScreen({super.key});

  @override
  State<PassportVerificationScreen> createState() =>
      _PassportVerificationScreenState();
}

class _PassportVerificationScreenState
    extends State<PassportVerificationScreen> {
  static const Color primary = Color(0xFF00658E);
  static const Color primaryLight = Color(0xFF35B6F6);
  static const Color secondary = Color(0xFF006495);
  static const Color background = Color(0xFFF6FAFF);
  static const Color textColor = Color(0xFF171C20);
  static const Color secondaryText = Color(0xFF3E4850);
  static const Color outline = Color(0xFFBDC8D1);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _passportController =
  TextEditingController();

  DateTime? _issueDate;
  DateTime? _expiryDate;
  PlatformFile? _selectedFile;

  bool _isPicking = false;

  @override
  void dispose() {
    _passportController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate({
    required bool isIssueDate,
  }) async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: isIssueDate
          ? (_issueDate ?? now)
          : (_expiryDate ?? DateTime(now.year + 5)),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: isIssueDate
          ? 'Select Date of Issue'
          : 'Select Date of Expiry',
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isIssueDate) {
        _issueDate = picked;
      } else {
        _expiryDate = picked;
      }
    });
  }


  Future<void> _pickDocument() async {
    if (_isPicking) return;

    setState(() {
      _isPicking = true;
    });

    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (!mounted || file == null) return;

      final int? fileSize = file.lengthSync() ?? await file.length();

      if (fileSize == null) {
        _showMessage('Unable to determine file size');
        return;
      }

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Maximum file size is 5 MB');
        return;
      }

      setState(() {
        _selectedFile = file;
      });

      _showMessage('Document selected successfully');
    } catch (e) {
      debugPrint('File Picker Error: $e');

      if (mounted) {
        _showMessage('Unable to select document');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    if (_issueDate == null) {
      _showMessage('Please select date of issue');
      return;
    }

    if (_expiryDate == null) {
      _showMessage('Please select date of expiry');
      return;
    }

    if (_issueDate!.isAfter(DateTime.now())) {
      _showMessage('Issue date cannot be in the future');
      return;
    }

    if (!_expiryDate!.isAfter(DateTime.now())) {
      _showMessage('Passport has expired');
      return;
    }

    if (!_expiryDate!.isAfter(_issueDate!)) {
      _showMessage('Expiry date must be after issue date');
      return;
    }

    if (_selectedFile == null) {
      _showMessage('Please upload your passport front page');
      return;
    }


    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SelfieVerificationScreen(),
      ),
    );

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Colors.white.withAlpha(235),
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: primary,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'T9A',
          style: TextStyle(
            color: primary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE4E9EE),
              radius: 20,
              child: Icon(
                Icons.person_rounded,
                color: primary,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _progressHeader(),
                  const SizedBox(height: 22),
                  const Text(
                    'Please provide your passport details '
                        'and upload a clear photo of the data page.',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // PASSPORT NUMBER
                  const Text(
                    'Passport Number',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passportController,
                    textCapitalization:
                    TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp('[A-Za-z0-9]'),
                      ),
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: _inputDecoration(
                      'e.g. A1234567',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter passport number';
                      }

                      if (value.trim().length < 6) {
                        return 'Enter a valid passport number';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 22),

                  // DATES
                  Row(
                    children: [
                      Expanded(
                        child: _dateField(
                          'Date of Issue',
                          _issueDate,
                              () => _pickDate(isIssueDate: true),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _dateField(
                          'Date of Expiry',
                          _expiryDate,
                              () => _pickDate(isIssueDate: false),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // FRONT PAGE UPLOAD
                  const Text(
                    'Front Page Upload',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _uploadCard(),

                  const SizedBox(height: 16),

                  // UPLOAD INSTRUCTIONS
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0x335ABCFF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: secondary,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ensure all four corners of the page '
                                'are visible and the text is clearly '
                                'legible without glare.',
                            style: TextStyle(
                              color: Color(0xFF004A6F),
                              fontSize: 12,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // NEXT STEP
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: outline.withAlpha(85),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFCAE6FF),
                          child: Icon(
                            Icons.face_rounded,
                            color: Color(0xFF001E30),
                            size: 27,
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Next: Selfie Verification',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                "We'll use your camera to "
                                    'confirm identity.',
                                style: TextStyle(
                                  color: secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.lock_outline_rounded,
                          color: outline,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // CONTINUE BUTTON
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          primaryLight,
                          primary,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3300658E),
                          blurRadius: 16,
                          offset: Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: _continue,
                        child: const Row(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 12),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text(
                        "I'll complete this later",
                        style: TextStyle(
                          color: primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _progressHeader() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEP 2 OF 4',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Passport Verification',
                style: TextStyle(
                  color: textColor,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const SizedBox.expand(
                child: CircularProgressIndicator(
                  value: 0.5,
                  strokeWidth: 4,
                  backgroundColor: Color(0xFFDEE3E8),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    primary,
                  ),
                ),
              ),
              const Text(
                '50%',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: outline),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryLight,
          width: 2,
        ),
      ),
    );
  }

  Widget _dateField(
      String title,
      DateTime? value,
      VoidCallback onTap,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: outline),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDate(value),
                    style: TextStyle(
                      color: value == null ? outline : textColor,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _uploadCard() {
    return InkWell(
      onTap: _isPicking ? null : _pickDocument,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 225,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primaryLight,
            width: 2,
          ),
        ),
        child: _isPicking
            ? const Center(
          child: CircularProgressIndicator(color: primary),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 33,
              backgroundColor: primaryLight.withAlpha(45),
              child: Icon(
                _selectedFile == null
                    ? Icons.photo_camera_outlined
                    : Icons.check_circle_outline,
                color: primary,
                size: 35,
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Text(
                _selectedFile?.name ??
                    'Tap to capture or upload',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              _selectedFile == null
                  ? 'JPG, PNG or PDF (Max 5MB)'
                  : 'Document selected • Tap to change',
              style: const TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
