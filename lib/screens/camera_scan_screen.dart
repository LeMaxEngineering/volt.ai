import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../core/app_colors.dart';
import '../services/firebase_service.dart';

class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({super.key});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isProcessing = false;
  File? _capturedImage;
  Uint8List? _capturedBytes;
  Map<String, dynamic>? _extractedData;

  Future<void> _editField(
    String key,
    String label, {
    String suffix = '',
  }) async {
    final controller = TextEditingController(
      text: (_extractedData?[key] ?? '').toString(),
    );
    final isFrameField = key == 'frame';
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.secondaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            label,
            style: GoogleFonts.shareTechMono(color: AppColors.electricOrange),
          ),
          content: TextField(
            controller: controller,
            keyboardType: isFrameField
                ? TextInputType.text
                : const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.roboto(color: AppColors.textPrimary),
            decoration: InputDecoration(
              suffixText: suffix,
              suffixStyle: GoogleFonts.shareTechMono(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'CANCEL',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(
                'SAVE',
                style: GoogleFonts.shareTechMono(
                  color: AppColors.electricOrange,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _extractedData?[key] = result;
      });
    }
  }

  Map<String, dynamic> _emptyData() {
    return {
      'hp': '',
      'voltage': '',
      'phase': '',
      'rpm': '',
      'frame': '',
      'amps': '',
      'efficiency': '',
    };
  }

  Future<void> _processImageData({File? file, Uint8List? bytes}) async {
    try {
      setState(() {
        _isProcessing = true;
        _extractedData = null;
      });

      final Uint8List? imageBytes = bytes ?? await file?.readAsBytes();
      if (imageBytes == null) {
        throw Exception('Unable to read image bytes');
      }

      final analysis = await FirebaseService().analyzeNameplate(imageBytes);

      if (!mounted) return;

      if (analysis == null) {
        setState(() {
          _extractedData = _emptyData();
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'AI could not read the nameplate. Please edit the fields manually.',
              style: GoogleFonts.roboto(),
            ),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }

      setState(() {
        _extractedData = {
          'hp': (analysis['hp'] ?? '').toString(),
          'voltage': (analysis['voltage'] ?? '').toString(),
          'phase': (analysis['phase'] ?? '').toString(),
          'rpm': (analysis['rpm'] ?? '').toString(),
          'frame': (analysis['frame'] ?? '').toString(),
          'amps': (analysis['amps'] ?? '').toString(),
          'efficiency': (analysis['efficiency'] ?? '').toString(),
        };
        _isProcessing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _extractedData = _emptyData();
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nameplate analysis failed: $e',
            style: GoogleFonts.roboto(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Set preferred orientations for camera
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    // Restore all orientations
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 90,
      );

      if (photo != null) {
        Uint8List? bytes;
        if (kIsWeb) {
          bytes = await photo.readAsBytes();
        }

        setState(() {
          _capturedImage = kIsWeb ? null : File(photo.path);
          _capturedBytes = bytes;
          _isProcessing = true;
        });

        await _processImageData(file: _capturedImage, bytes: _capturedBytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Image capture error: $e',
              style: GoogleFonts.roboto(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 90,
      );

      if (image != null) {
        Uint8List? bytes;
        if (kIsWeb) {
          bytes = await image.readAsBytes();
        }

        setState(() {
          _capturedImage = kIsWeb ? null : File(image.path);
          _capturedBytes = bytes;
          _isProcessing = true;
        });

        await _processImageData(file: _capturedImage, bytes: _capturedBytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error selecting image: $e',
              style: GoogleFonts.roboto(),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _useExtractedData() {
    if (_extractedData != null &&
        _extractedData!.values.any(
          (value) => (value ?? '').toString().isNotEmpty,
        )) {
      Navigator.pop(context, _extractedData);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No data extracted yet. Capture a plate or edit the fields first.',
            style: GoogleFonts.roboto(),
          ),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  void _retakePhoto() {
    setState(() {
      _capturedImage = null;
      _capturedBytes = null;
      _extractedData = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'SCAN NAMEPLATE',
          style: GoogleFonts.shareTechMono(
            fontSize: 18,
            color: AppColors.electricOrange,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_capturedImage == null) {
      return _buildCameraPreview();
    } else {
      return _buildResultPreview();
    }
  }

  Widget _buildCameraPreview() {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.secondaryDark,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.electricOrange, width: 2),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 80,
                    color: AppColors.electricOrange.withOpacity(0.5),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Frame the motor nameplate',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ensure good lighting',
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: AppColors.textSecondary.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _buildCaptureControls(),
      ],
    );
  }

  Widget _buildCaptureControls() {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Gallery button
          GestureDetector(
            onTap: _pickFromGallery,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.secondaryDark,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.tertiaryDark),
              ),
              child: const Icon(
                Icons.photo_library,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),

          // Shutter button
          GestureDetector(
            onTap: _takePhoto,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          // Spacer for symmetry
          const SizedBox(width: 60),
        ],
      ),
    );
  }

  Widget _buildResultPreview() {
    return Column(
      children: [
        // Image preview
        Expanded(
          flex: 2,
          child: Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.electricOrange, width: 2),
              image: (_capturedBytes != null || _capturedImage != null)
                  ? DecorationImage(
                      image: _capturedBytes != null
                          ? MemoryImage(_capturedBytes!)
                          : FileImage(_capturedImage!) as ImageProvider,
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: (_capturedBytes == null && _capturedImage == null)
                ? Center(
                    child: Text(
                      'No image loaded',
                      style: GoogleFonts.roboto(color: AppColors.textSecondary),
                    ),
                  )
                : null,
          ),
        ),

        // Processing indicator or extracted data
        Expanded(
          flex: 3,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.secondaryDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: _isProcessing
                ? _buildProcessingIndicator()
                : _buildExtractedDataCard(),
          ),
        ),
        // Action buttons
        if (!_isProcessing)
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    label: 'REPEAT',
                    icon: Icons.refresh,
                    onTap: _retakePhoto,
                    isSecondary: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildActionButton(
                    label: 'USE DATA',
                    icon: Icons.check,
                    onTap: _useExtractedData,
                    isSecondary: false,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProcessingIndicator() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricOrange),
        ),
        const SizedBox(height: 20),
        Text(
          'Processing image with AI...',
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Extracting nameplate data',
          style: GoogleFonts.roboto(
            fontSize: 14,
            color: AppColors.textSecondary.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildExtractedDataCard() {
    if (_extractedData == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 24),
            const SizedBox(width: 8),
            Text(
              'Extracted Data',
              style: GoogleFonts.shareTechMono(
                fontSize: 18,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Tap a value to edit before using the data.',
          style: GoogleFonts.roboto(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              _buildDataRow(
                'HP',
                _extractedData!['hp'] ?? 'N/A',
                onTap: () => _editField('hp', 'Horsepower'),
              ),
              _buildDataRow(
                'Voltage',
                '${_extractedData!['voltage']}V',
                onTap: () => _editField('voltage', 'Voltage', suffix: 'V'),
              ),
              _buildDataRow(
                'Phases',
                _extractedData!['phase'] ?? 'N/A',
                onTap: () => _editField('phase', 'Phases'),
              ),
              _buildDataRow(
                'RPM',
                _extractedData!['rpm'] ?? 'N/A',
                onTap: () => _editField('rpm', 'RPM'),
              ),
              _buildDataRow(
                'Frame',
                _extractedData!['frame'] ?? 'N/A',
                onTap: () => _editField('frame', 'Frame'),
              ),
              _buildDataRow(
                'Amps',
                '${_extractedData!['amps']}A',
                onTap: () => _editField('amps', 'Amps', suffix: 'A'),
              ),
              _buildDataRow(
                'Efficiency',
                '${_extractedData!['efficiency']}%',
                onTap: () =>
                    _editField('efficiency', 'Efficiency', suffix: '%'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataRow(String label, String value, {VoidCallback? onTap}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.tertiaryDark, width: 1),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: GoogleFonts.shareTechMono(
                    fontSize: 16,
                    color: AppColors.electricOrange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.edit, size: 16, color: AppColors.textMuted),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool isSecondary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: isSecondary ? Colors.transparent : AppColors.electricOrange,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSecondary
                ? AppColors.tertiaryDark
                : AppColors.electricOrange,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSecondary ? Colors.white : Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.shareTechMono(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
