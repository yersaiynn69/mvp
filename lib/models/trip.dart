import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum TripStatus { pending, waitingForPassenger, expired, completed }

extension TripStatusLabel on TripStatus {
  String get label {
    switch (this) {
      case TripStatus.pending:
        return 'Заявка отправлена';
      case TripStatus.waitingForPassenger:
        return 'Такси ожидает вас';
      case TripStatus.expired:
        return 'Время ожидания истекло';
      case TripStatus.completed:
        return 'Поездка завершена';
    }
  }

  Color get color {
    switch (this) {
      case TripStatus.pending:
        return const Color(0xFF2A9D8F);
      case TripStatus.waitingForPassenger:
        return const Color(0xFFF4A261);
      case TripStatus.expired:
        return const Color(0xFFE76F51);
      case TripStatus.completed:
        return const Color(0xFF264653);
    }
  }
}

class Trip {
  Trip({
    required this.id,
    required this.from,
    required this.to,
    required this.dateTime,
    this.comment,
    this.needEscort = false,
    this.status = TripStatus.pending,
    this.driverPhone,
  });

  final String id;
  final String from;
  final String to;
  final DateTime dateTime;
  final String? comment;
  final bool needEscort;
  TripStatus status;
  final String? driverPhone;

  String get formattedDateTime {
    final date = DateFormat('d MMMM, HH:mm', 'ru').format(dateTime);
    return date;
  }

  Trip copyWith({
    String? id,
    String? from,
    String? to,
    DateTime? dateTime,
    String? comment,
    bool? needEscort,
    TripStatus? status,
    String? driverPhone,
  }) {
    return Trip(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      dateTime: dateTime ?? this.dateTime,
      comment: comment ?? this.comment,
      needEscort: needEscort ?? this.needEscort,
      status: status ?? this.status,
      driverPhone: driverPhone ?? this.driverPhone,
    );
  }
}

