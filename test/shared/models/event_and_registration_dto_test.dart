import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_registration_dto.dart';

void main() {
  const sampleQrPayload =
      'YYU-EVT:550e8400-e29b-41d4-a716-446655440000:0123456789abcdef0123456789abcdef0123456789abcdef';

  group('EventDto', () {
    test('liste yanıtını (description olmadan) ve _count anahtarını işler', () {
      final json = {
        'id': 'evt_1',
        'title': 'Flutter Workshop',
        'slug': 'flutter-workshop',
        'summary': 'Temel Flutter eğitimi',
        'location': 'Mühendislik Fakültesi B101',
        'coverImageUrl': 'https://example.com/cover.jpg',
        'startsAt': '2026-05-10T14:00:00.000Z',
        'endsAt': '2026-05-10T17:00:00.000Z',
        'capacity': 50,
        'status': 'sample_status',
        'committee': {
          'id': 'com_1',
          'name': 'Mobil Komitesi',
          'slug': 'mobil-komitesi',
        },
        '_count': {
          'registrations': 32,
        },
      };

      final event = EventDto.fromJson(json);

      expect(event.id, 'evt_1');
      expect(event.description, isNull);
      expect(event.committee?.name, 'Mobil Komitesi');
      expect(event.count?.registrations, 32);
      expect(event.toJson(), json);
    });

    test('detay yanıtını (description dahil) işler', () {
      final json = {
        'id': 'evt_1',
        'title': 'Flutter Workshop',
        'slug': 'flutter-workshop',
        'description': 'Detaylı etkinlik açıklaması.',
        'status': 'sample_status',
      };

      final event = EventDto.fromJson(json);

      expect(event.description, 'Detaylı etkinlik açıklaması.');
      expect(event.committee, isNull);
      expect(event.count, isNull);
      expect(event.toJson(), json);
    });

    test('explicit null alanları güvenli işler ve toJson çıktısından çıkarır', () {
      final json = {
        'id': 'evt_1',
        'title': 'Flutter Workshop',
        'slug': 'flutter-workshop',
        'summary': null,
        'description': null,
        'location': null,
        'coverImageUrl': null,
        'startsAt': null,
        'endsAt': null,
        'capacity': null,
        'status': 'sample_status',
        'committee': null,
        '_count': null,
      };

      final event = EventDto.fromJson(json);

      expect(event.description, isNull);
      expect(event.committee, isNull);
      expect(event.count, isNull);
      expect(event.toJson(), {
        'id': 'evt_1',
        'title': 'Flutter Workshop',
        'slug': 'flutter-workshop',
        'status': 'sample_status',
      });
    });

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => EventDto.fromJson({
          'id': 'evt_1',
          'slug': 'flutter-workshop',
          'status': 'sample_status',
        }),
        throwsFormatException,
      );
    });
  });

  group('EventCommitteeDto', () {
    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => EventCommitteeDto.fromJson({'id': 'com_1'}),
        throwsFormatException,
      );
      expect(
        () => EventCommitteeDto.fromJson({'id': null, 'name': 'Mobil'}),
        throwsFormatException,
      );
    });
  });

  group('EventRegistrationDto', () {
    test('POST /events/:id/register yanıtını işler', () {
      final json = {
        'id': 'reg_1',
        'eventId': '550e8400-e29b-41d4-a716-446655440000',
        'qrToken': '0123456789abcdef0123456789abcdef0123456789abcdef',
        'qrPayload': sampleQrPayload,
        'status': 'sample_status',
      };

      final reg = EventRegistrationDto.fromJson(json);

      expect(reg.id, 'reg_1');
      expect(reg.eventId, '550e8400-e29b-41d4-a716-446655440000');
      expect(reg.qrToken, '0123456789abcdef0123456789abcdef0123456789abcdef');
      expect(reg.qrPayload, sampleQrPayload);
      expect(reg.event, isNull);
      expect(reg.checkedInAt, isNull);
      expect(reg.toJson(), json);
    });

    test('GET /me/registrations yanıtını iç içe event ile işler', () {
      final json = {
        'id': 'reg_1',
        'qrToken': '0123456789abcdef0123456789abcdef0123456789abcdef',
        'qrPayload': sampleQrPayload,
        'status': 'sample_status',
        'checkedInAt': '2026-05-10T14:05:00.000Z',
        'createdAt': '2026-05-01T09:00:00.000Z',
        'event': {
          'id': '550e8400-e29b-41d4-a716-446655440000',
          'title': 'Flutter Workshop',
          'slug': 'flutter-workshop',
          'status': 'sample_status',
        },
      };

      final reg = EventRegistrationDto.fromJson(json);

      expect(reg.eventId, isNull);
      expect(reg.checkedInAt, DateTime.utc(2026, 5, 10, 14, 5));
      expect(reg.createdAt, DateTime.utc(2026, 5, 1, 9, 0));
      expect(reg.event, isNotNull);
      expect(reg.event!.title, 'Flutter Workshop');
      expect(reg.toJson(), json);
    });

    test('explicit null alanları güvenli işler', () {
      final json = {
        'id': 'reg_1',
        'eventId': null,
        'qrToken': '0123456789abcdef0123456789abcdef0123456789abcdef',
        'qrPayload': null,
        'status': 'sample_status',
        'checkedInAt': null,
        'createdAt': null,
        'event': null,
      };

      final reg = EventRegistrationDto.fromJson(json);

      expect(reg.eventId, isNull);
      expect(reg.qrPayload, isNull);
      expect(reg.checkedInAt, isNull);
      expect(reg.createdAt, isNull);
      expect(reg.event, isNull);
      expect(reg.toJson(), {
        'id': 'reg_1',
        'qrToken': '0123456789abcdef0123456789abcdef0123456789abcdef',
        'status': 'sample_status',
      });
    });

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => EventRegistrationDto.fromJson({
          'id': 'reg_1',
          'status': 'sample_status',
        }),
        throwsFormatException,
      );
    });
  });
}
