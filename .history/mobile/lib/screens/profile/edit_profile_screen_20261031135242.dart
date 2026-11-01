import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../app/account_shell.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/catch_photo.dart';
import '../../widgets/fishcon_app_bar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _suffixController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _barangayController = TextEditingController();
  final _pickupController = TextEditingController();
  final _businessController = TextEditingController();
  final _introductionController = TextEditingController();

  String? _accountId;
  String _photoPath = '';
  String? _loadError;
  String? _saveError;

  bool _initialized = false;
  bool _dirty = false;
  bool _busy = false;
  bool _confirmingExit = false;

  List<TextEditingController> get _controllers => [
        _firstNameController,
        _middleNameController,
        _lastNameController,
        _suffixController,
        _contactController,
        _emailController,
        _cityController,
        _barangayController,
        _pickupController,
        _businessController,
        _introductionController,
      ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    _initialized = true;

    final user = context.read<AuthProvider>().currentUser;

    if (user == null) {
      _loadError = 'Log in before editing your profile.';
      return;
    }

    _accountId = user.id;
    _photoPath = user.photoPath;

    _firstNameController.text = user.firstName;
    _middleNameController.text = user.middleName;
    _lastNameController.text = user.lastName;
    _suffixController.text = user.suffix;
    _contactController.text = user.contactNumber;
    _emailController.text = user.email;
    _cityController.text = user.city;
    _barangayController.text = user.barangay;
    _pickupController.text = user.usualPickupLocation;
    _businessController.text = user.businessName;
    _introductionController.text = user.introduction;

    for (final controller in _controllers) {
      controller.addListener(_markChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_markChanged);
      controller.dispose();
    }

    super.dispose();
  }

  void _markChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _dirty = true;
      _saveError = null;
    });
  }

  Future<bool> _canLeave() async {
    if (!_dirty || _accountId == null) {
      return true;
    }

    final confirm = context
        .read<SettingsProvider>()
        .settingsFor(_accountId!)
        .confirmBeforeDiscarding;

    if (!confirm) {
      return true;
    }

    if (_confirmingExit) {
      return false;
    }

    _confirmingExit = true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text(
            'Your profile changes have not been saved.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard Changes'),
            ),
          ],
        );
      },
    );

    _confirmingExit = false;
    return discard == true;
  }

  Future<void> _leave(VoidCallback action) async {
    if (_busy) {
      return;
    }

    FocusScope.of(context).unfocus();

    final allowed = await _canLeave();

    if (!mounted || !allowed) {
      return;
    }

    setState(() {
      _dirty = false;
    });

    await WidgetsBinding.instance.endOfFrame;

    if (mounted) {
      action();
    }
  }

  Future<void> _choosePhoto() async {
    if (_busy) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _saveError = null;
    });

    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 85,
        requestFullMetadata: false,
      );

      if (!mounted || photo == null) {
        return;
      }

      setState(() {
        _photoPath = photo.path;
        _dirty = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _saveError = 'Unable to select a photo. Check photo '
              'permissions in your device settings and try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();

    if (_accountId == null ||
        auth.currentUser?.id != _accountId) {
      setState(() {
        _saveError = 'Your account session has changed. Please log in again.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _saveError = null;
    });

    final error = auth.updateProfile(
      firstName: _firstNameController.text,
      middleName: _middleNameController.text,
      lastName: _lastNameController.text,
      suffix: _suffixController.text,
      contactNumber: _contactController.text,
      email: _emailController.text,
      city: _cityController.text,
      barangay: _barangayController.text,
      introduction: _introductionController.text,
      usualPickupLocation: _pickupController.text,
      businessName: _businessController.text,
      photoPath: _photoPath,
    );

    if (error != null) {
      setState(() {
        _busy = false;
        _saveError = error;
      });
      return;
    }

    setState(() {
      _dirty = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
      ),
    );

    await WidgetsBinding.instance.endOfFrame;

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Widget _heading(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    bool optional = false,
    String? hint,
    String? helperText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.words,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        enabled: !_busy,
        maxLines: maxLines,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        textInputAction: maxLines > 1
            ? TextInputAction.newline
            : TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          helperMaxLines: 2,
        ),
        validator: validator ??
            (value) {
              if (!optional &&
                  (value == null || value.trim().isEmpty)) {
                return 'This field is required.';
              }

              return null;
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    final confirmDiscard = _accountId != null &&
        context
            .watch<SettingsProvider>()
            .settingsFor(_accountId!)
            .confirmBeforeDiscarding;

    final preview = user?.copyWith(
      firstName: _firstNameController.text,
      middleName: _middleNameController.text,
      lastName: _lastNameController.text,
      suffix: _suffixController.text,
    );

    return PopScope(
      canPop: !_busy && (!_dirty || !confirmDiscard),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_busy) {
          _leave(() {
            Navigator.of(context).maybePop();
          });
        }
      },
      child: Scaffold(
        appBar: FishConAppBar(
          title: 'Edit Profile',
          showBackButton: true,
          onBackPressed: () {
            _leave(() {
              Navigator.of(context).maybePop();
            });
          },
          onSettingsPressed: () {
            _leave(() {
              AccountShell.openSettings(context);
            });
          },
          onNotificationsPressed: () {
            _leave(() {
              AccountShell.openNotifications(context);
            });
          },
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: _loadError != null ||
                      user == null ||
                      user.id != _accountId
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _loadError ?? 'Your account session has changed.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Form(
                      key: _formKey,
                      child: ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.all(20),
                        children: [
                          Center(
                            child: _photoPath.isEmpty
                                ? CircleAvatar(
                                    radius: 44,
                                    backgroundColor:
                                        AppColors.selectedBackground,
                                    foregroundColor: AppColors.primary,
                                    child: Text(
                                      preview?.initials ?? '?',
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : ClipOval(
                                    child: SizedBox(
                                      width: 88,
                                      height: 88,
                                      child: CatchPhoto(
                                        path: _photoPath,
                                        semanticLabel:
                                            'Profile photo preview',
                                      ),
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _busy ? null : _choosePhoto,
                            child: Text(
                              _photoPath.isEmpty
                                  ? 'Add Profile Photo'
                                  : 'Change Profile Photo',
                            ),
                          ),
                          if (_photoPath.isNotEmpty)
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () {
                                      setState(() {
                                        _photoPath = '';
                                        _dirty = true;
                                        _saveError = null;
                                      });
                                    },
                              child: const Text('Remove Photo'),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            preview?.fullName.isNotEmpty == true
                                ? preview!.fullName
                                : 'Your display name',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _heading('Personal Information'),
                          _field(
                            controller: _firstNameController,
                            label: 'First name',
                          ),
                          _field(
                            controller: _middleNameController,
                            label: 'Middle name (optional)',
                            optional: true,
                            helperText:
                                'Your middle initial is generated automatically.',
                          ),
                          _field(
                            controller: _lastNameController,
                            label: 'Last name',
                          ),
                          _field(
                            controller: _suffixController,
                            label: 'Suffix (optional)',
                            hint: 'Jr., Sr., III',
                            optional: true,
                          ),
                          _heading('Contact Information'),
                          _field(
                            controller: _contactController,
                            label: 'Contact number',
                            helperText:
                                'Use this number the next time you log in.',
                            keyboardType: TextInputType.phone,
                            capitalization: TextCapitalization.none,
                            validator: (value) {
                              if (value == null ||
                                  !AuthProvider.isValidContactNumber(value)) {
                                return 'Enter a valid mobile number.';
                              }

                              return null;
                            },
                          ),
                          _field(
                            controller: _emailController,
                            label: 'Email (optional)',
                            optional: true,
                            keyboardType: TextInputType.emailAddress,
                            capitalization: TextCapitalization.none,
                            validator: (value) {
                              final email = value?.trim() ?? '';

                              if (email.isNotEmpty &&
                                  !RegExp(
                                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                  ).hasMatch(email)) {
                                return 'Enter a valid email or leave it empty.';
                              }

                              return null;
                            },
                          ),
                          _heading('Location'),
                          _field(
                            controller: _cityController,
                            label: 'City / Municipality',
                          ),
                          _field(
                            controller: _barangayController,
                            label: 'Barangay',
                          ),
                          _heading(
                            user.isFisherman
                                ? 'Fishing / Pickup Details'
                                : 'Buyer Details',
                          ),
                          if (user.isFisherman)
                            _field(
                              controller: _pickupController,
                              label: 'Usual pickup / landing location (optional)',
                              optional: true,
                              helperText:
                                  'Each catch can use a different pickup location.',
                            ),
                          if (user.isBuyer)
                            _field(
                              controller: _businessController,
                              label: 'Business name (optional)',
                              optional: true,
                            ),
                          _field(
                            controller: _introductionController,
                            label: 'Introduction (optional)',
                            optional: true,
                            maxLines: 3,
                            keyboardType: TextInputType.multiline,
                            capitalization: TextCapitalization.sentences,
                          ),
                          if (_saveError != null) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _saveError!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          ElevatedButton(
                            onPressed: _busy ? null : _save,
                            child: const Text('Save Changes'),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}