// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$remindersNotifierHash() => r'reminders_notifier_hash_kotiba_ai_v2';

/// See also [RemindersNotifier].
@ProviderFor(RemindersNotifier)
final remindersNotifierProvider =
    AutoDisposeAsyncNotifierProvider<RemindersNotifier, List<Reminder>>.internal(
  RemindersNotifier.new,
  name: r'remindersNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$remindersNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RemindersNotifier = AutoDisposeAsyncNotifier<List<Reminder>>;
