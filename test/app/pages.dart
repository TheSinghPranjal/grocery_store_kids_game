/// Every page a player can reach outside the activities.
final allPages = [
  '/home',
  '/world',
  '/missions',
  '/store/grocery',
  '/store/fashion',
  '/store/toy_store/missions',
  for (final t in ['stock', 'warehouse', 'orders', 'team', 'upgrades', 'decor', 'departments', 'customers']) '/store/grocery/manage?tab=$t',
  '/store/grocery/manage?tab=stock&from=home',
  '/catalogue',
  for (final t in ['level', 'badges', 'stars', 'shops', 'products']) '/progress?tab=$t',
  '/daily',
  '/summary',
  for (final t in ['sound', 'comfort', 'language', 'save', 'more']) '/settings?tab=$t',
  '/help',
  '/privacy',
  '/about',
];
