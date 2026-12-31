import 'package:mobile/app/workspace_sidebar.dart';

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../fishcon_brand.dart';
import 'login_form.dart';
import 'register_form.dart';

enum AuthDialogMode { login, register }

/// Hosts both authentication forms above the blurred landing page.
class AuthDialog extends StatefulWidget {
  const AuthDialog({
    super.key,
    required this.authProvider,
    this.initialMode = AuthDialogMode.login,
  });

  final AuthProvider authProvider;
  final AuthDialogMode initialMode;

  /// Returns true after successful login, or false when dismissed.
  static Future<bool> show({
    required BuildContext context,
    required AuthProvider authProvider,
    AuthDialogMode initialMode = AuthDialogMode.login,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: AppColors.modalBarrier,
      builder: (_) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: AuthDialog(
            authProvider: authProvider,
            initialMode: initialMode,
          ),
        ),
      ),
    );

    return result ?? false;
  }

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  final _scrollController = ScrollController();

  late AuthDialogMode _mode;
  String _loginIdentifier = '';
  bool _accountCreated = false;
  int _loginVersion = 0;
  int _registerVersion = 0;

  bool get _isLogin => _mode == AuthDialogMode.login;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  void _switchMode(AuthDialogMode mode) {
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
      _accountCreated = false;
    });
    _scrollToTop();
  }

  void _onRegistered(String contactNumber) {
    FocusScope.of(context).unfocus();
    setState(() {
      _loginIdentifier = contactNumber;
      _accountCreated = true;
      _mode = AuthDialogMode.login;

      // Recreate login with the registered number and clear the completed form.
      _loginVersion++;
      _registerVersion++;
    });
    _scrollToTop();
  }

  void _close() {
    Navigator.of(context).pop(false);
  }

  void _onLoggedIn() {
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: _isLogin ? 'Log in to FishCon' : 'Create a FishCon account',
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _isLogin ? 480 : 760),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: WorkspaceAppearance.background(
                  context.landing.light,
                ),
                padding: EdgeInsets.fromLTRB(compact ? 20 : 32, 12, 12, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: FishConBrand(fontSize: 24),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _close,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: false,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    primary: false,
                    padding: EdgeInsets.all(compact ? 20 : 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_isLogin && _accountCreated)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                'Account created. Log in to continue.',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: context.landing.success),
                              ),
                            ),
                          ),
                        // Hidden forms keep drafts but cannot receive focus.
                        ExcludeFocus(
                          excluding: !_isLogin,
                          child: Offstage(
                            offstage: !_isLogin,
                            child: AutofillGroup(
                              child: LoginForm(
                                key: ValueKey(_loginVersion),
                                authProvider: widget.authProvider,
                                initialIdentifier: _loginIdentifier,
                                onLoginSuccess: _onLoggedIn,
                                onRegisterPressed: () =>
                                    _switchMode(AuthDialogMode.register),
                              ),
                            ),
                          ),
                        ),
                        ExcludeFocus(
                          excluding: _isLogin,
                          child: Offstage(
                            offstage: _isLogin,
                            child: AutofillGroup(
                              child: RegisterForm(
                                key: ValueKey(_registerVersion),
                                authProvider: widget.authProvider,
                                onRegistrationSuccess: _onRegistered,
                                onStepChanged: _scrollToTop,
                                onLoginPressed: () =>
                                    _switchMode(AuthDialogMode.login),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
