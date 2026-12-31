import '../models/app_user.dart';
import '../repositories/marketplace_repositories.dart';
import '../repositories/repository.dart';
import '../repositories/settings_repository.dart';
import 'sample_buyer_requests.dart';
import 'sample_catches.dart';

MarketplaceRepositories<U> demoRepositories<U extends AppUser>({
  required Iterable<U> accounts,
  required String accountPrefix,
}) {
  return MarketplaceRepositories<U>(
    accounts: MemoryRepository<U>(accountPrefix, (user) => user.id, accounts),
    listings: MemoryRepository(
      'catch_registered_',
      (item) => item.id,
      SampleCatches.createWorkingCopy(),
    ),
    requests: MemoryRepository(
      'buyer_request_registered_',
      (item) => item.id,
      SampleBuyerRequests.createWorkingCopy(),
    ),
    orders: MemoryRepository('order_', (item) => item.id),
    conversations: MemoryRepository('conversation_', (item) => item.id),
    messages: MemoryRepository('message_', (item) => item.id),
    comments: MemoryRepository('comment_', (item) => item.id),
    notifications: MemoryRepository('notification_', (item) => item.id),
    settings: MemorySettingsRepository(),
  );
}
