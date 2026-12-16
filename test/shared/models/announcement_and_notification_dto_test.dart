import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/shared/models/announcement_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/app_notification_dto.dart';

void main() {
  group('AnnouncementDto', () {
    test('fromJson -> toJson dönüşümünü iç içe author ile yapar', () {
      final json = {
        'id': 'ann_1',
        'title': 'Genel Kurul Toplantısı',
        'slug': 'genel-kurul-toplantisi',
        'content': 'Toplantı Cuma günü yapılacaktır.',
        'isPinned': true,
        'publishedAt': '2026-03-20T08:00:00.000Z',
        'author': {'id': 'usr_3', 'fullName': 'Mehmet Demir'},
      };

      final announcement = AnnouncementDto.fromJson(json);

      expect(announcement.id, 'ann_1');
      expect(announcement.isPinned, isTrue);
      expect(announcement.author?.fullName, 'Mehmet Demir');
      expect(announcement.toJson(), json);
    });

    test(
      'explicit null alanları güvenli işler ve toJson çıktısından çıkarır',
      () {
        final json = {
          'id': 'ann_2',
          'title': 'Duyuru',
          'slug': 'duyuru',
          'content': 'İçerik',
          'isPinned': false,
          'publishedAt': null,
          'author': null,
        };

        final announcement = AnnouncementDto.fromJson(json);

        expect(announcement.publishedAt, isNull);
        expect(announcement.author, isNull);
        expect(announcement.toJson(), {
          'id': 'ann_2',
          'title': 'Duyuru',
          'slug': 'duyuru',
          'content': 'İçerik',
          'isPinned': false,
        });
      },
    );

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => AnnouncementDto.fromJson({
          'id': 'ann_2',
          'title': 'Duyuru',
          'slug': 'duyuru',
          'content': 'İçerik',
        }),
        throwsFormatException,
      );
    });
  });

  group('AnnouncementAuthorDto', () {
    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => AnnouncementAuthorDto.fromJson({'id': 'usr_3'}),
        throwsFormatException,
      );
      expect(
        () => AnnouncementAuthorDto.fromJson({'id': null, 'fullName': 'Mehmet'}),
        throwsFormatException,
      );
    });
  });

  group('AppNotificationDto', () {
    test(
      'planlanan enum değerlerini (EVENT, BLOG, NEWS, APPLICATION) destekler',
      () {
        for (final type in AppNotificationType.values) {
          final json = {
            'id': 'notif_1',
            'title': 'Bildirim',
            'body': 'İçerik',
            'type': type.value,
            'targetId': 'target_1',
            'isRead': true,
            'readAt': '2026-05-01T11:00:00.000Z',
            'createdAt': '2026-05-01T10:00:00.000Z',
          };

          final notification = AppNotificationDto.fromJson(json);

          expect(notification.type, type);
          expect(notification.isRead, isTrue);
          expect(notification.readAt, DateTime.utc(2026, 5, 1, 11, 0));
          expect(notification.toJson(), json);
        }
      },
    );

    test('bilinmeyen type ve explicit null alanlarda çökmez', () {
      final json = {
        'id': 'notif_2',
        'title': 'Bildirim',
        'body': 'İçerik',
        'type': 'UNKNOWN_TYPE',
        'targetId': null,
        'isRead': true,
        'createdAt': null,
      };

      final notification = AppNotificationDto.fromJson(json);

      expect(notification.type, isNull);
      expect(notification.targetId, isNull);
      expect(notification.createdAt, isNull);
      expect(notification.isRead, isTrue);
      expect(notification.toJson(), {
        'id': 'notif_2',
        'title': 'Bildirim',
        'body': 'İçerik',
        'isRead': true,
      });
    });

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => AppNotificationDto.fromJson({
          'id': 'notif_2',
          'title': 'Bildirim',
          'isRead': true,
        }),
        throwsFormatException,
      );
    });
  });
}
