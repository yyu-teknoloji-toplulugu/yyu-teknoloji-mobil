import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/shared/models/blog_post_dto.dart';

void main() {
  group('BlogPostDto', () {
    test('liste yanıtını (contentMd, status, updatedAt olmadan) işler', () {
      final json = {
        'id': 'post_1',
        'title': 'Dart 3 Yenilikleri',
        'slug': 'dart-3-yenilikleri',
        'excerpt': 'Dart 3 ile gelen özellikler.',
        'coverImageUrl': 'https://example.com/blog.png',
        'readingTimeMinutes': 5,
        'publishedAt': '2026-04-01T12:00:00.000Z',
        'author': {
          'id': 'usr_2',
          'fullName': 'Zeynep Kaya',
          'avatarUrl': 'https://example.com/zeynep.png',
        },
        'category': {
          'id': 'cat_1',
          'name': 'Mobil',
          'slug': 'mobil',
        },
        'tags': [
          {'id': 'tag_1', 'name': 'Flutter', 'slug': 'flutter'},
          {'id': 'tag_2', 'name': 'Dart', 'slug': 'dart'},
        ],
      };

      final post = BlogPostDto.fromJson(json);

      expect(post.id, 'post_1');
      expect(post.readingTimeMinutes, 5);
      expect(post.author?.department, isNull);
      expect(post.tags.length, 2);
      expect(post.contentMd, isNull);
      expect(post.status, isNull);
      expect(post.updatedAt, isNull);
      expect(post.toJson(), json);
    });

    test('detay yanıtını (contentMd, status, updatedAt ve author.department ile) işler', () {
      final json = {
        'id': 'post_1',
        'title': 'Dart 3 Yenilikleri',
        'slug': 'dart-3-yenilikleri',
        'author': {
          'id': 'usr_2',
          'fullName': 'Zeynep Kaya',
          'department': 'Yazılım Mühendisliği',
        },
        'tags': <Map<String, dynamic>>[],
        'contentMd': '# Başlık\nİçerik',
        'status': 'sample_status',
        'updatedAt': '2026-04-02T15:00:00.000Z',
      };

      final post = BlogPostDto.fromJson(json);

      expect(post.contentMd, '# Başlık\nİçerik');
      expect(post.status, 'sample_status');
      expect(post.updatedAt, DateTime.utc(2026, 4, 2, 15, 0));
      expect(post.author?.department, 'Yazılım Mühendisliği');
      expect(post.toJson(), json);
    });

    test('contentType (BLOG, TECHNICAL_ARTICLE, NEWS) değerlerini parse/serialize eder', () {
      for (final type in BlogContentType.values) {
        final json = {
          'id': 'post_ct',
          'title': 'Başlık',
          'slug': 'baslik',
          'contentType': type.value,
          'tags': <Map<String, dynamic>>[],
        };

        final post = BlogPostDto.fromJson(json);

        expect(post.contentType, type);
        expect(post.toJson(), json);
      }
    });

    test('explicit null alanları güvenli işler ve toJson çıktısından çıkarır', () {
      final json = {
        'id': 'post_1',
        'title': 'Dart 3 Yenilikleri',
        'slug': 'dart-3-yenilikleri',
        'excerpt': null,
        'coverImageUrl': null,
        'readingTimeMinutes': null,
        'publishedAt': null,
        'author': null,
        'category': null,
        'tags': null,
        'contentMd': null,
        'status': null,
        'updatedAt': null,
      };

      final post = BlogPostDto.fromJson(json);

      expect(post.excerpt, isNull);
      expect(post.author, isNull);
      expect(post.category, isNull);
      expect(post.tags, isEmpty);
      expect(post.contentMd, isNull);
      expect(post.toJson(), {
        'id': 'post_1',
        'title': 'Dart 3 Yenilikleri',
        'slug': 'dart-3-yenilikleri',
        'tags': <Map<String, dynamic>>[],
      });
    });

    test('zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => BlogPostDto.fromJson({
          'id': 'post_1',
          'slug': 'dart-3-yenilikleri',
        }),
        throwsFormatException,
      );
    });
  });

  group('Blog alt DTO doğrulamaları', () {
    test('BlogAuthorDto zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => BlogAuthorDto.fromJson({'id': 'usr_1'}),
        throwsFormatException,
      );
      expect(
        () => BlogAuthorDto.fromJson({'id': null, 'fullName': 'Zeynep Kaya'}),
        throwsFormatException,
      );
    });

    test('BlogCategoryDto zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => BlogCategoryDto.fromJson({'id': 'cat_1', 'name': 'Mobil'}),
        throwsFormatException,
      );
      expect(
        () => BlogCategoryDto.fromJson({'id': null, 'name': 'Mobil', 'slug': 'mobil'}),
        throwsFormatException,
      );
    });

    test('BlogTagDto zorunlu alan eksik veya null ise FormatException fırlatır', () {
      expect(
        () => BlogTagDto.fromJson({'id': 'tag_1', 'name': 'Flutter'}),
        throwsFormatException,
      );
      expect(
        () => BlogTagDto.fromJson({'id': null, 'name': 'Flutter', 'slug': 'flutter'}),
        throwsFormatException,
      );
    });
  });
}
