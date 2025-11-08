import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/trip.dart';

class AppState extends ChangeNotifier {
  bool isAuthenticated = false;
  String? phoneNumber;

  Trip? _activeTrip;
  final List<Trip> _tripHistory = <Trip>[];
  DateTime? _waitingStartedAt;

  Trip? get activeTrip => _activeTrip;

  List<Trip> get tripHistory => List.unmodifiable(_tripHistory);

  DateTime? get waitingStartedAt => _waitingStartedAt;

  static const Duration waitingLimit = Duration(minutes: 20);

  void authenticate(String phone) {
    phoneNumber = phone;
    isAuthenticated = true;
    notifyListeners();
  }

  void logout() {
    isAuthenticated = false;
    phoneNumber = null;
    _activeTrip = null;
    _waitingStartedAt = null;
    notifyListeners();
  }

  void createTrip({
    required String from,
    required String to,
    required DateTime dateTime,
    String? comment,
    bool needEscort = false,
  }) {
    final trip = Trip(
      id: _generateTripId(),
      from: from,
      to: to,
      dateTime: dateTime,
      comment: comment,
      needEscort: needEscort,
      status: TripStatus.pending,
      driverPhone: '+79991234567',
    );

    _activeTrip = trip;
    _waitingStartedAt = null;

    _tripHistory.removeWhere((element) => element.id == trip.id);
    _tripHistory.insert(0, trip);
    notifyListeners();
  }

  void markActiveTripAsWaiting() {
    if (_activeTrip == null) {
      return;
    }
    if (_activeTrip!.status == TripStatus.waitingForPassenger) {
      return;
    }
    _activeTrip = _activeTrip!.copyWith(status: TripStatus.waitingForPassenger);
    _replaceTripInHistory(_activeTrip!);
    _waitingStartedAt = DateTime.now();
    notifyListeners();
  }

  void markActiveTripAsExpired() {
    if (_activeTrip == null) {
      return;
    }
    if (_activeTrip!.status == TripStatus.expired) {
      return;
    }
    _activeTrip = _activeTrip!.copyWith(status: TripStatus.expired);
    _waitingStartedAt = null;
    _replaceTripInHistory(_activeTrip!);
    notifyListeners();
  }

  void completeActiveTrip() {
    if (_activeTrip == null) {
      return;
    }
    _activeTrip = _activeTrip!.copyWith(status: TripStatus.completed);
    _replaceTripInHistory(_activeTrip!);
    _waitingStartedAt = null;
    notifyListeners();
  }

  void clearActiveTrip() {
    _activeTrip = null;
    _waitingStartedAt = null;
    notifyListeners();
  }

  String _generateTripId() {
    final random = Random();
    final buffer = StringBuffer('INV');
    for (var i = 0; i < 5; i++) {
      buffer.write(random.nextInt(9));
    }
    return buffer.toString();
  }

  void _replaceTripInHistory(Trip updated) {
    final index = _tripHistory.indexWhere((trip) => trip.id == updated.id);
    if (index == -1) {
      _tripHistory.insert(0, updated);
    } else {
      _tripHistory[index] = updated;
    }
  }
}

