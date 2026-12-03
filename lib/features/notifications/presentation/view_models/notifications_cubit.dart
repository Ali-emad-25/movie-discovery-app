import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/core/network/api_result.dart';
import 'package:movie_discovery_app/features/notifications/domain/entities/movie_reminder.dart';
import 'package:movie_discovery_app/features/notifications/domain/entities/notification_settings.dart';
import 'package:movie_discovery_app/features/notifications/domain/use_cases/notifications_use_cases.dart';
import 'package:movie_discovery_app/features/notifications/presentation/view_models/notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final GetRemindersUseCase getRemindersUseCase;
  final ScheduleReminderUseCase scheduleReminderUseCase;
  final CancelReminderUseCase cancelReminderUseCase;
  final ClearAllRemindersUseCase clearAllRemindersUseCase;
  final GetNotificationSettingsUseCase getNotificationSettingsUseCase;
  final SaveNotificationSettingsUseCase saveNotificationSettingsUseCase;

  NotificationsCubit({
    required this.getRemindersUseCase,
    required this.scheduleReminderUseCase,
    required this.cancelReminderUseCase,
    required this.clearAllRemindersUseCase,
    required this.getNotificationSettingsUseCase,
    required this.saveNotificationSettingsUseCase,
  }) : super(const NotificationsInitial());

  int _requestId = 0;

  String get _currentUserId =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  String? _loadedUserId;

  List<MovieReminder> get _currentReminders => switch (state) {
    NotificationsLoaded(:final reminders) => reminders,
    _ => const [],
  };

  NotificationSettings get _currentSettings => switch (state) {
    NotificationsLoaded(:final settings) => settings,
    _ => const NotificationSettings(),
  };

  Future<void> onUserChanged() async {
    _requestId++;
    _loadedUserId = _currentUserId;

    emit(const NotificationsInitial());

    await loadReminders();
  }

  Future<void> loadReminders() async {
    final requestId = ++_requestId;
    final userId = _currentUserId;

    _loadedUserId = userId;
    emit(const NotificationsLoading());

    try {
      final results = await Future.wait([
        getRemindersUseCase(),
        getNotificationSettingsUseCase(),
      ]);

      if (isClosed || requestId != _requestId || userId != _currentUserId) {
        return;
      }

      final remindersResult = results[0] as ApiResult<List<MovieReminder>>;
      final settingsResult = results[1] as ApiResult<NotificationSettings>;

      final settings = switch (settingsResult) {
        ApiSuccess(:final data) => data,
        ApiError() => const NotificationSettings(),
      };

      switch (remindersResult) {
        case ApiSuccess(:final data):
          emit(NotificationsLoaded(data, settings: settings));

        case ApiError(:final failure):
          emit(NotificationsError(failure.message));
      }
    } catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(NotificationsError(e.toString()));
      }
    }
  }

  Future<bool?> toggleReminder({
    required int movieId,
    required String title,
    String? posterPath,
    required String releaseDate,
    required String notificationTitle,
    required String notificationBody,
    DateTime? customScheduledTime,
  }) async {
    if (_loadedUserId != _currentUserId) return null;

    final userId = _currentUserId;
    final requestId = _requestId;

    final currentlySet = _currentReminders.any((r) => r.movieId == movieId);

    if (currentlySet) {
      final result = await cancelReminderUseCase(movieId);

      if (isClosed || requestId != _requestId || userId != _currentUserId) {
        return null;
      }

      switch (result) {
        case ApiSuccess():
          final updated = _currentReminders
              .where((r) => r.movieId != movieId)
              .toList();

          emit(NotificationsLoaded(updated, settings: _currentSettings));
          return false;

        case ApiError(:final failure):
          emit(NotificationsError(failure.message));
          return null;
      }
    }

    final scheduledTime =
        customScheduledTime ??
        _computeDefaultScheduledTime(
          releaseDate,
          _currentSettings.defaultTiming,
        );

    final result = await scheduleReminderUseCase(
      movieId: movieId,
      title: title,
      posterPath: posterPath,
      releaseDate: releaseDate,
      scheduledTime: scheduledTime,
      notificationTitle: notificationTitle,
      notificationBody: notificationBody,
    );

    if (isClosed || requestId != _requestId || userId != _currentUserId) {
      return null;
    }

    switch (result) {
      case ApiSuccess(:final data):
        final updated = [..._currentReminders, data]
          ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

        emit(NotificationsLoaded(updated, settings: _currentSettings));
        return true;

      case ApiError(:final failure):
        emit(NotificationsError(failure.message));
        return null;
    }
  }

  Future<void> cancelReminder(int movieId) async {
    if (_loadedUserId != _currentUserId) return;

    final userId = _currentUserId;
    final requestId = _requestId;

    final result = await cancelReminderUseCase(movieId);

    if (isClosed || requestId != _requestId || userId != _currentUserId) {
      return;
    }

    switch (result) {
      case ApiSuccess():
        final updated = _currentReminders
            .where((r) => r.movieId != movieId)
            .toList();

        emit(NotificationsLoaded(updated, settings: _currentSettings));

      case ApiError(:final failure):
        emit(NotificationsError(failure.message));
    }
  }

  Future<void> clearAllReminders() async {
    if (_loadedUserId != _currentUserId) return;

    final userId = _currentUserId;
    final requestId = _requestId;

    final result = await clearAllRemindersUseCase();

    if (isClosed || requestId != _requestId || userId != _currentUserId) {
      return;
    }

    switch (result) {
      case ApiSuccess():
        emit(NotificationsLoaded(const [], settings: _currentSettings));

      case ApiError(:final failure):
        emit(NotificationsError(failure.message));
    }
  }

  Future<void> rescheduleMovie({
    required MovieReminder reminder,
    required DateTime newScheduledTime,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    if (_loadedUserId != _currentUserId) return;

    final userId = _currentUserId;
    final requestId = _requestId;

    final result = await scheduleReminderUseCase(
      movieId: reminder.movieId,
      title: reminder.title,
      posterPath: reminder.posterPath,
      releaseDate: reminder.releaseDate,
      scheduledTime: newScheduledTime,
      notificationTitle: notificationTitle,
      notificationBody: notificationBody,
    );

    if (isClosed || requestId != _requestId || userId != _currentUserId) {
      return;
    }

    switch (result) {
      case ApiSuccess(:final data):
        final updated =
            _currentReminders
                .map((r) => r.movieId == data.movieId ? data : r)
                .toList()
              ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

        emit(NotificationsLoaded(updated, settings: _currentSettings));

      case ApiError(:final failure):
        emit(NotificationsError(failure.message));
    }
  }

  Future<void> updateSettings(
    NotificationSettings newSettings, {
    String? notificationTitleSuffix,
    String? notificationBody,
  }) async {
    if (_loadedUserId != _currentUserId) return;

    final userId = _currentUserId;
    final requestId = _requestId;
    final previousTiming = _currentSettings.defaultTiming;
    final reminders = _currentReminders;

    emit(NotificationsLoaded(reminders, settings: newSettings));

    final result = await saveNotificationSettingsUseCase(
      newSettings,
      notificationTitleSuffix: notificationTitleSuffix,
      notificationBody: notificationBody,
    );

    if (isClosed || requestId != _requestId || userId != _currentUserId) {
      return;
    }

    if (result case ApiError(:final failure)) {
      emit(NotificationsError(failure.message));
      return;
    }

    if (previousTiming != newSettings.defaultTiming && reminders.isNotEmpty) {
      final updatedList = <MovieReminder>[];

      for (final reminder in reminders) {
        final newTime = _computeDefaultScheduledTime(
          reminder.releaseDate,
          newSettings.defaultTiming,
        );

        final res = await scheduleReminderUseCase(
          movieId: reminder.movieId,
          title: reminder.title,
          posterPath: reminder.posterPath,
          releaseDate: reminder.releaseDate,
          scheduledTime: newTime,
          notificationTitle: notificationTitleSuffix != null
              ? '${reminder.title} — $notificationTitleSuffix'
              : reminder.title,
          notificationBody: notificationBody ?? reminder.releaseDate,
        );

        if (isClosed || requestId != _requestId || userId != _currentUserId) {
          return;
        }

        switch (res) {
          case ApiSuccess(:final data):
            updatedList.add(data);

          case ApiError():
            updatedList.add(reminder);
        }
      }

      updatedList.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));

      emit(NotificationsLoaded(updatedList, settings: newSettings));
    }
  }

  DateTime _computeDefaultScheduledTime(
    String releaseDate,
    ReminderTiming timing,
  ) {
    final parsed = DateTime.tryParse(releaseDate);
    final now = DateTime.now();

    if (parsed != null) {
      final targetDay = timing == ReminderTiming.oneDayBefore
          ? parsed.subtract(const Duration(days: 1))
          : parsed;

      final scheduled = DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
        10,
      );

      if (scheduled.isAfter(now)) {
        return scheduled;
      }
    }

    return now.add(const Duration(seconds: 10));
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
