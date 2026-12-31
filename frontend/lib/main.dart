import 'theme/landing_preference.dart';
import 'widgets/network_notice.dart';

import 'package:mobile/widgets/fishcon_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:mobile/app/workspace_sidebar.dart';
import 'package:mobile/data/demo_repositories.dart';
import 'package:mobile/main.dart' as shared;
import 'package:mobile/providers/auth_provider.dart' as shared_auth;
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/repositories/marketplace_repositories.dart';
import 'package:mobile/screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';

import 'data/sample_users.dart';
import 'models/app_user.dart';
import 'providers/auth_provider.dart';
import 'screens/account_security_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/landing_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/fishcon_brand.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.createRepositories});
  final MarketplaceRepositories<AppUser> Function()? createRepositories;

  @override
  Widget build(BuildContext context) {
    return shared.FishConProviders<AppUser>(
      createRepositories:
          createRepositories ??
          () => demoRepositories(
            accounts: SampleUsers.createWorkingCopy(),
            accountPrefix: 'web_user_',
          ),
      createAuth: AuthProvider.new,
      child: Provider<WorkspaceAppearance>.value(
        value: const WorkspaceAppearance(FishConBrand(fontSize: 24)),
        child: Provider<ProfileActions>.value(
          value: ProfileActions(_accountActions),
          child: ChangeNotifierProvider(
            create: (context) => LandingPreference(
              context.read<shared_auth.AuthProvider>(),
              context.read<SettingsProvider>(),
            ),
            child: shared.MyApp(
              useNavigationRail: true,
              builder: (context, child) => NetworkNotice(child: child!),
              signedOutBuilder: (context) => Theme(
                data: context.watch<LandingPreference>().value
                    ? AppTheme.lightTheme
                    : AppTheme.darkTheme,
                child: LandingScreen(
                  authProvider:
                      context.read<shared_auth.AuthProvider>() as AuthProvider,
                  heroImagePath: 'assets/images/landing/fishcon_hero.png',
                  // AuthGate observes login and logout directly.
                  onAuthenticated: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountActions(BuildContext context) {
    final auth = context.read<shared_auth.AuthProvider>() as AuthProvider;
    void open({required bool security}) {
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (page) {
            void close() => Navigator.of(page).pop();
            return Scaffold(
              appBar: MediaQuery.sizeOf(page).width >= 900
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(76),
                      child: WorkspaceHeader(
                        title: security ? 'Change Password' : 'Account Details',
                        back: () => Navigator.of(page).maybePop(),
                      ),
                    )
                  : null,
              body: SafeArea(
                child: security
                    ? AccountSecurityScreen(
                        authProvider: auth,
                        onBack: close,
                        onSaved: close,
                      )
                    : EditProfileScreen(
                        authProvider: auth,
                        onBack: close,
                        onSaved: close,
                      ),
              ),
            );
          },
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.badge_outlined, size: 18),
          onPressed: () => open(security: false),
          label: const Text('Account Details'),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.lock_outline, size: 18),
          onPressed: () => open(security: true),
          label: const Text('Change Password'),
        ),
      ],
    );
  }
}
