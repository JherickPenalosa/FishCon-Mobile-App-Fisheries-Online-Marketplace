import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/demo_repositories.dart';
import 'package:mobile/data/sample_users.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/models/app_user.dart';
import 'package:mobile/repositories/marketplace_repositories.dart';
import 'package:mobile/providers/catches_provider.dart';
import 'package:mobile/providers/notifications_provider.dart';
import 'package:mobile/providers/orders_provider.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/repositories/repository.dart';

void main() {
  final buyer = SampleUsers.defaults.firstWhere((user) => user.isBuyer);
  final fisherman = SampleUsers.defaults.firstWhere((user) => user.isFisherman);
  MarketplaceRepositories<AppUser> demo() => demoRepositories(
    accounts: SampleUsers.defaults,
    accountPrefix: 'account_',
  );

  test('IDs skip existing keys and updates preserve message order', () {
    final store = MemoryRepository<String>(
      'item_',
      (item) => item.split(':').first,
      ['item_1:first', 'item_2:second'],
    );
    expect(store.nextId(), 'item_3');
    store.update('item_1:updated');
    expect(store.values, ['item_1:updated', 'item_2:second']);
    expect(() => store.add('item_1:duplicate'), throwsStateError);
    expect(() => store.update('unknown'), throwsStateError);
    expect(store.delete('item_2'), 'item_2:second');
    expect(store.find('item_2'), isNull);
    expect(store.nextId(), 'item_4');
    store.add('item_8:imported');
    store.delete('item_8');
    expect(store.nextId(), 'item_9');
  });

  test('Preferences survive provider recreation and stay scoped to account and session', () {
    final data = demo();
    final first = SettingsProvider(data.settings);
    first.updateSettings(
      userId: buyer.id,
      lightWorkspace: true,
      messageAlertsEnabled: false,
    );
    first.dispose();
    final next = SettingsProvider(data.settings);
    addTearDown(next.dispose);
    expect(next.settingsFor(buyer.id).lightWorkspace, isTrue);
    expect(next.settingsFor(buyer.id).messageAlertsEnabled, isFalse);
    expect(next.settingsFor(fisherman.id).lightWorkspace, isFalse);
    expect(demo().settings.find(buyer.id), isNull);
    next.updateSettings(userId:fisherman.id,marketplaceLocation:'',replyAlertsEnabled:false);
    next.restoreDefaults(fisherman.id);
    expect(next.settingsFor(fisherman.id),SettingsProvider.defaults);
    expect(next.settingsFor(buyer.id).lightWorkspace,isTrue);
    expect(next.settingsFor(buyer.id).messageAlertsEnabled,isFalse);
  });

  test('Competing orders reserve stock once, release on cancellation and consume on pickup', () {
    final data = demo();
    final auth = AuthProvider(users: data.accounts);
    final alerts = NotificationsProvider(notifications: data.notifications);
    final catches = CatchesProvider(
      listings: data.listings,
      authProvider: auth,
      notificationsProvider: alerts,
    );
    OrdersProvider connect() => OrdersProvider(
      orders: data.orders,
      catchesProvider: catches,
      notificationsProvider: alerts,
    );
    final first = connect();
    final listing = data.listings.values.firstWhere((item) => item.canOrder);
    final available = listing.availableQuantityKg;
    for (var i = 0; i < 2; i++) {
      expect(
        first.submitOrder(
          buyer: buyer,
          listingId: listing.id,
          quantityKg: available,
        ),
        isNull,
      );
    }
    first.dispose();
    final orders = connect();
    addTearDown(() {
      orders.dispose();
      catches.dispose();
      alerts.dispose();
      auth.dispose();
    });
    final ids = data.orders.values.map((item) => item.id).toList();
    expect(ids.toSet(), hasLength(2));
    expect(catches.listingById(listing.id)!.availableQuantityKg, available);
    expect(
      orders.acceptOrder(fisherman: fisherman, orderId: ids.first),
      isNull,
    );
    expect(
      orders.acceptOrder(fisherman: fisherman, orderId: ids.last),
      isNotNull,
    );
    expect(orders.orderById(ids.last)!.isPending, isTrue);
    expect(catches.listingById(listing.id)!.availableQuantityKg, 0);
    expect(orders.cancelOrder(actor: buyer, orderId: ids.first), isNull);
    expect(catches.listingById(listing.id)!.availableQuantityKg, available);
    expect(orders.acceptOrder(fisherman: fisherman, orderId: ids.last), isNull);
    expect(
      orders.completeOrder(fisherman: fisherman, orderId: ids.last),
      isNull,
    );
    final sold = data.listings.find(listing.id)!;
    expect(sold.availableQuantityKg, 0);
    expect(sold.reservedQuantityKg, 0);
    expect(sold.soldQuantityKg, listing.soldQuantityKg + available);
    final alert = alerts.notificationsFor(buyer.id).first;
    expect(
      alerts.deleteNotification(userId: fisherman.id, notificationId: alert.id),
      isNull,
    );
    alerts.clearAll(fisherman.id);
    expect(alerts.notificationsFor(fisherman.id), isEmpty);
    expect(data.notifications.find(alert.id), same(alert));
    expect(demo().orders.values, isEmpty);
  });
}
