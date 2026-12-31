import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/workspace_sidebar.dart';
import '../../constants/app_colors.dart';
import '../../theme/mobile_preference.dart';
import '../../widgets/fish_mark.dart';
import '../../widgets/fishcon_brand.dart';
import 'landing_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

enum _Page { home, login, register }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _change(VoidCallback update) {
    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(update);
  }

  _Page _page = _Page.home;
  int _step = 0;
  String _number = '';
  bool _recover = false;
  bool _fromLogin = false;

  void _open(_Page page) {
    _change(() {
      _fromLogin = _page == _Page.login;
      _recover = false;
      _page = page;
      _step = 0;
    });
  }

  void _back() {
    if (_recover) {
      _change(() => _recover = false);
      return;
    }
    if (_step > 0) {
      _change(() => _step--);
      return;
    }
    _open(_page == _Page.register && _fromLogin ? _Page.login : _Page.home);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fishColors;
    final home = _page == _Page.home;
    final bar = c.light ? Colors.white : const Color(0xff071a2a);
    final body = switch (_page) {
      _Page.home => MobileLanding(onStart: () => _open(_Page.register)),
      _Page.login => LoginScreen(
        initialNumber: _number,
        recover: _recover,
        onRecovery: (v) => _change(() => _recover = v),
        onCreateAccount: () => _open(_Page.register),
      ),
      _Page.register => RegisterScreen(
        step: _step,
        onStep: (step) => _change(() => _step = step),
        onLogin: () => _open(_Page.login),
        onCreated: (number) {
          _number = number;
          _open(_Page.login);
        },
      ),
    };
    return PopScope(
      canPop: home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !home) _back();
      },
      child: Scaffold(
        backgroundColor: bar,
        appBar: AppBar(
          backgroundColor: bar,
          surfaceTintColor: Colors.transparent,
          foregroundColor: c.textPrimary,
          centerTitle: false,
          titleSpacing: home ? 18 : 0,
          leading: home
              ? null
              : BackButton(onPressed: _back, color: c.textPrimary),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(34, 23),
                  painter: FishMarkPainter(c.primary),
                ),
                const SizedBox(width: 6),
                const FishConBrand(fontSize: 24, showTagline: false),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: c.light ? 'Switch to dark mode' : 'Switch to light mode',
              onPressed: context.read<MobilePreference>().toggle,
              icon: Icon(
                c.light ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: c.primary,
              ),
            ),
            if (home)
              FilledButton(
                onPressed: () => _open(_Page.login),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                ),
                child: const Text('Log In'),
              ),
            const SizedBox(width: 14),
          ],
        ),
        body: DecoratedBox(
          decoration: WorkspaceAppearance.background(c.light),
          child: SafeArea(
            top: false,
            child: Align(
              alignment: home ? Alignment.topCenter : Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: home
                      ? body
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 22,
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: c.border),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(
                                    height: 108,
                                    child: Image.asset(
                                      'assets/images/landing/fishcon_about.png',
                                      fit: BoxFit.cover,
                                      alignment: const Alignment(0, -.67),
                                      cacheWidth: 960,
                                      errorBuilder: (_, _, _) => Icon(
                                        Icons.sailing_outlined,
                                        size: 50,
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: body,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
