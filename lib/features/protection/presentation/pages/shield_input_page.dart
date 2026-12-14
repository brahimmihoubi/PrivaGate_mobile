import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/core/theme/app_theme.dart';
import 'package:privagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:privagate_mobile/features/protection/domain/entities/synthetic_preset.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:privagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:privagate_mobile/features/protection/presentation/pages/shield_result_page.dart';
import 'package:privagate_mobile/features/protection/presentation/widgets/mode_segmented_toggle.dart';

enum _ShieldInputTab { text, file, scan }

/// Tab 1 — PRIVAGATE Shield Workspace matching Screen 1 (Text/File + Protection Level)
/// and Screen 2 (OpenCV Document Alignment Scan viewfinder).
class ShieldInputPage extends StatefulWidget {
  final AuthUser user;
  final bool showAppBar;

  const ShieldInputPage({
    super.key,
    required this.user,
    this.showAppBar = true,
  });

  @override
  State<ShieldInputPage> createState() => _ShieldInputPageState();
}

class _ShieldInputPageState extends State<ShieldInputPage> {
  _ShieldInputTab _activeTab = _ShieldInputTab.file;

  final _textController = TextEditingController(
    text: SyntheticPreset.presets.first.text,
  );
  String _activePresetId = SyntheticPreset.presets.first.id;
  String _docCategory = SyntheticPreset.presets.first.docCategory;

  // Selected file preview state (pre-populated with synthetic demo file matching Screen 1)
  String _selectedFileName = 'Extrait_CCP_Benali.pdf';
  String? _selectedFilePath;
  int _selectedFileSizeBytes = 2400000;

  // Scan viewfinder toggles (Screen 2)
  bool _flashEnabled = false;
  bool _gridEnabled = true;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _selectPreset(SyntheticPreset preset) {
    setState(() {
      _activePresetId = preset.id;
      _docCategory = preset.docCategory;
      _textController.text = preset.text;
    });
    context.read<ProtectionBloc>().add(
          ProtectionModeChanged(preset.recommendedMode),
        );
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'docx', 'jpg', 'jpeg', 'png'],
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;
    final file = picked.files.single;
    setState(() {
      _selectedFileName = file.name;
      _selectedFilePath = file.path;
      _selectedFileSizeBytes = file.size;
    });
  }

  void _runProtection() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();

    if (_activeTab == _ShieldInputTab.text) {
      context.read<ProtectionBloc>().add(
            ProtectionTextSubmitted(
              text: _textController.text,
              docCategory: _docCategory,
            ),
          );
      return;
    }

    if (_activeTab == _ShieldInputTab.file && _selectedFilePath != null) {
      context.read<ProtectionBloc>().add(
            ProtectionFileSubmitted(
              filePath: _selectedFilePath!,
              fileName: _selectedFileName,
              fileSizeBytes: _selectedFileSizeBytes,
            ),
          );
      return;
    }

    // Synthetic demo file or OpenCV camera scan capture -> protect via canonical flow
    context.read<ProtectionBloc>().add(
          ProtectionTextSubmitted(
            text: SyntheticPreset.presets.first.text,
            docCategory: _activeTab == _ShieldInputTab.scan ? 'scan' : 'releve',
          ),
        );
  }

  String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 0.1) return '${mb.toStringAsFixed(1)} MB';
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProtectionBloc, ProtectionState>(
      listenWhen: (prev, curr) =>
          (prev.status == ProtectionStatus.loading &&
              curr.status == ProtectionStatus.success &&
              curr.result != null) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.status == ProtectionStatus.success && state.result != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: context.read<ProtectionBloc>(),
                child: ShieldResultPage(user: widget.user),
              ),
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.riskCrimson,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == ProtectionStatus.loading;

        return Scaffold(
          appBar: widget.showAppBar
              ? AppBar(title: const Text('PRIVAGATE'))
              : null,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Top 3-Segment Input Switcher: Text | File | Scan (Screen 1)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE5EF).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _TopModePill(
                        label: context.tr('shield.tabText'),
                        selected: _activeTab == _ShieldInputTab.text,
                        onTap: () =>
                            setState(() => _activeTab = _ShieldInputTab.text),
                      ),
                      _TopModePill(
                        label: context.tr('shield.tabFile'),
                        selected: _activeTab == _ShieldInputTab.file,
                        onTap: () =>
                            setState(() => _activeTab = _ShieldInputTab.file),
                      ),
                      _TopModePill(
                        label: context.tr('shield.tabScan'),
                        selected: _activeTab == _ShieldInputTab.scan,
                        onTap: () =>
                            setState(() => _activeTab = _ShieldInputTab.scan),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Dynamic Center Panel: Text | File | OpenCV Scan
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _buildActiveInputPanel(isLoading),
                ),
                const SizedBox(height: 18),

                // PROTECTION LEVEL (Personal | Financial | Strict)
                if (_activeTab != _ShieldInputTab.scan) ...[
                  Text(
                    context.tr('shield.protectionLevel'),
                    style: AppTypography.sectionOverline,
                  ),
                  const SizedBox(height: 8),
                  ModeSegmentedToggle(
                    selectedMode: state.mode,
                    onChanged: (mode) {
                      context
                          .read<ProtectionBloc>()
                          .add(ProtectionModeChanged(mode));
                    },
                  ),
                  const SizedBox(height: 18),

                  // Primary Obsidian CTA (Thumb Zone)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sovereignNavy,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: isLoading ? null : _runProtection,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.shield_outlined,
                            size: 20,
                            color: AppColors.protectionCobalt,
                          ),
                    label: Text(
                      isLoading
                          ? context.tr('shield.scanning')
                          : (_activeTab == _ShieldInputTab.text
                              ? context.tr('shield.protectText')
                              : context.tr('shield.protectDocument')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveInputPanel(bool isLoading) {
    switch (_activeTab) {
      case _ShieldInputTab.text:
        final textDir = TextDirectionHelper.resolve(_textController.text);
        return Column(
          key: const ValueKey('panel_text'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: SyntheticPreset.presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final preset = SyntheticPreset.presets[index];
                  return ChoiceChip(
                    label: Text(preset.title),
                    selected: preset.id == _activePresetId,
                    onSelected: isLoading ? null : (_) => _selectPreset(preset),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.tr('shield.documentPromptTitle'),
                    style: AppTypography.cardTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => setState(() {
                            _activePresetId = '';
                            _textController.clear();
                          }),
                  icon: const Icon(Icons.clear_rounded, size: 16),
                  label: Text(context.tr('shield.clear')),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: textDir,
              child: TextField(
                controller: _textController,
                maxLines: 6,
                minLines: 5,
                onChanged: (_) => setState(() => _activePresetId = ''),
                textAlign: textDir == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                style: AppTypography.bodyDocument,
                decoration: InputDecoration(
                  hintText: context.tr('shield.inputHint'),
                ),
              ),
            ),
          ],
        );

      case _ShieldInputTab.file:
        return Column(
          key: const ValueKey('panel_file'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Upload Dropzone matching Screen 1
            InkWell(
              onTap: isLoading ? null : _pickFile,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.slateBorder,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.protectionCobaltSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.protectionCobalt
                              .withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.upload_file_rounded,
                        size: 30,
                        color: AppColors.protectionCobalt,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('shield.selectDocument'),
                      textAlign: TextAlign.center,
                      style: AppTypography.cardTitle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('shield.maxSizeLocal'),
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Selected File Preview Card (Screen 1)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppColors.protectionCobaltSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColors.protectionCobalt,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedFileName,
                                style: AppTypography.cardTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatBytes(_selectedFileSizeBytes),
                                style: AppTypography.tabularMeta,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.protectionCobaltSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.protectionCobalt
                              .withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: AppColors.protectionCobalt,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              context.tr('shield.readyToScan'),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.sovereignNavy,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case _ShieldInputTab.scan:
        // Screen 2: OpenCV Document Alignment Viewfinder
        return Container(
          key: const ValueKey('panel_scan'),
          decoration: BoxDecoration(
            color: const Color(0xFF09131F),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top Alignment Pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 9,
                      color: AppColors.safeEmerald,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        context.tr('shield.alignDocument'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.sovereignNavy,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Document Alignment Frame with Live PII Bounding Tags
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF132236),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.protectionCobalt.withValues(alpha: 0.85),
                    width: 2,
                  ),
                ),
                child: Stack(
                  children: [
                    if (_gridEnabled)
                      Positioned.fill(
                        child: CustomPaint(painter: _ScanGridPainter()),
                      ),
                    Center(
                      child: Container(
                        width: 190,
                        height: 195,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'EXTRAIT DE COMPTE CCP',
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.sovereignNavy,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 6,
                              width: 110,
                              color: AppColors.slateBorder,
                            ),
                            const SizedBox(height: 10),
                            const _LiveTagChip(label: 'NOM'),
                            const SizedBox(height: 8),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _LiveTagChip(label: 'CCP'),
                                _LiveTagChip(label: 'RIB'),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              height: 5,
                              width: 140,
                              color: AppColors.slateBorder,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 5,
                              width: 90,
                              color: AppColors.slateBorder,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('shield.opencvCaption'),
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),

              // Camera Controls (Flash, Grid, Shutter)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ScanCircleAction(
                    icon: _flashEnabled
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    active: _flashEnabled,
                    onTap: () =>
                        setState(() => _flashEnabled = !_flashEnabled),
                  ),
                  const SizedBox(width: 14),
                  _ScanCircleAction(
                    icon: Icons.grid_view_rounded,
                    active: _gridEnabled,
                    onTap: () => setState(() => _gridEnabled = !_gridEnabled),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: isLoading ? null : _runProtection,
                    child: Container(
                      width: 62,
                      height: 62,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.sovereignNavy,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  context.tr('shield.holdSteady'),
                  style: const TextStyle(
                    color: AppColors.sovereignNavy,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _TopModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.sovereignNavy.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? AppColors.sovereignNavy : AppColors.slateMuted,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveTagChip extends StatelessWidget {
  final String label;

  const _LiveTagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.safeEmeraldSoft,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.safeEmerald),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.circle, size: 6, color: AppColors.safeEmerald),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.sovereignNavy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanCircleAction extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ScanCircleAction({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active
              ? AppColors.safeEmerald.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 19),
      ),
    );
  }
}

class _ScanGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
