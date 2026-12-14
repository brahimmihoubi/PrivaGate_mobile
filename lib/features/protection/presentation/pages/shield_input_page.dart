import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/config/runtime_config.dart';
import 'package:himayagate_mobile/core/theme/app_theme.dart';
import 'package:himayagate_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:himayagate_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:himayagate_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:himayagate_mobile/features/protection/domain/entities/synthetic_preset.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_bloc.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_event.dart';
import 'package:himayagate_mobile/features/protection/presentation/bloc/protection_state.dart';
import 'package:himayagate_mobile/features/protection/presentation/pages/shield_result_page.dart';
import 'package:himayagate_mobile/features/protection/presentation/widgets/mode_segmented_toggle.dart';
import 'package:himayagate_mobile/injection_container.dart';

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
  final _textController = TextEditingController(
    text: SyntheticPreset.presets.first.text,
  );
  String _activePresetId = SyntheticPreset.presets.first.id;
  String _docCategory = SyntheticPreset.presets.first.docCategory;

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

  void _submitText() {
    FocusScope.of(context).unfocus();
    HapticFeedback.lightImpact();
    context.read<ProtectionBloc>().add(
          ProtectionTextSubmitted(
            text: _textController.text,
            docCategory: _docCategory,
          ),
        );
  }

  Future<void> _pickAndProtectFile() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'docx'],
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;

    final file = picked.files.single;
    final path = file.path;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not read the selected file path.'),
          backgroundColor: AppColors.riskCrimson,
        ),
      );
      return;
    }

    context.read<ProtectionBloc>().add(
          ProtectionFileSubmitted(
            filePath: path,
            fileName: file.name,
            fileSizeBytes: file.size,
          ),
        );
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
        final textDir = TextDirectionHelper.resolve(_textController.text);

        final currentMode = sl.isRegistered<RuntimeConfig>()
            ? sl<RuntimeConfig>().apiMode
            : ApiConstants.apiMode;

        return Scaffold(
          appBar: widget.showAppBar
              ? AppBar(
                  title: const Row(
                    children: [
                      Icon(Icons.verified_user_rounded, size: 22),
                      SizedBox(width: 8),
                      Text('HimayaGate'),
                    ],
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sovereignNavyLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            widget.user.institutionCode,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      onPressed: () {
                        context
                            .read<AuthBloc>()
                            .add(const AuthLogoutRequested());
                      },
                    ),
                  ],
                )
              : null,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Institution & Compliance Context Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.protectionCobaltSoft,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.account_balance_rounded,
                              color: AppColors.protectionCobalt,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.user.institutionName,
                                  style: const TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'IP DZ: ${widget.user.ipRange} • Mode: ${currentMode.name.toUpperCase()}',
                                  style: const TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.safeEmeraldSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Zero-PII',
                              style: TextStyle(
                                color: AppColors.safeEmerald,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4 One-Click Synthetic Algerian Banking Presets (FR-1)
                  const Text(
                    'Synthetic Banking Presets (FR / AR)',
                    style: TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: SyntheticPreset.presets.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final preset = SyntheticPreset.presets[index];
                        final selected = preset.id == _activePresetId;
                        return ChoiceChip(
                          label: Text(preset.title),
                          selected: selected,
                          onSelected: isLoading
                              ? null
                              : (_) => _selectPreset(preset),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // UTF-8 Text Input (Auto RTL/LTR)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Customer Document / Prompt Text',
                          style: TextStyle(
                            color: AppColors.sovereignNavy,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  _activePresetId = '';
                                  _docCategory = 'text';
                                  _textController.clear();
                                });
                              },
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        label: const Text('Clear'),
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
                      style: const TextStyle(fontSize: 14, height: 1.5),
                      decoration: const InputDecoration(
                        hintText:
                            'Paste Arabic, French, or mixed banking text containing RIB, CCP, NIF, NIN, Card, or Phone...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // In-Memory PDF / DOCX Upload Card (FR-1)
                  InkWell(
                    onTap: isLoading ? null : _pickAndProtectFile,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.protectionCobalt.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppColors.protectionCobaltSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.upload_file_rounded,
                              color: AppColors.protectionCobalt,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Upload Digital PDF or DOCX',
                                  style: TextStyle(
                                    color: AppColors.sovereignNavy,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'In-memory extraction ≤ 5 MB • Zero disk write',
                                  style: TextStyle(
                                    color: AppColors.slateMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.slateMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Sensitivity Mode Toggle (Balanced vs Strict)
                  const Text(
                    'Protection Sensitivity Mode',
                    style: TextStyle(
                      color: AppColors.sovereignNavy,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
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
                  const SizedBox(height: 22),

                  // Primary CTA
                  FilledButton.icon(
                    onPressed: isLoading ? null : _submitText,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.shield_outlined, size: 20),
                    label: Text(
                      isLoading
                          ? 'Scanning & Pseudonymizing...'
                          : 'Shield Text Before AI Use',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
