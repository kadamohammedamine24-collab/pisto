import 'package:audiolearn/core/utils/formatters.dart';
import 'package:audiolearn/core/utils/validators.dart';
import 'package:audiolearn/data/models/book_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatters', () {
    test('formatClock', () {
      expect(formatClock(const Duration(minutes: 20, seconds: 14)), '20:14');
      expect(formatClock(const Duration(hours: 1, minutes: 5, seconds: 9)), '1:05:09');
    });
    test('formatRemaining', () {
      expect(formatRemaining(const Duration(minutes: 28)), '28 min restantes');
      expect(formatRemaining(const Duration(seconds: 30)), '1 min restante');
      expect(formatRemaining(Duration.zero), 'Terminé');
    });
  });

  group('validators', () {
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('invalide'), isNotNull);
    });
    test('password', () {
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('12345678'), isNull);
    });
    test('confirmPassword', () {
      expect(Validators.confirmPassword('abc', 'abd'), isNotNull);
      expect(Validators.confirmPassword('abc', 'abc'), isNull);
    });
  });

  group('BookModel', () {
    final book = BookModel.fromMap({
      'title': 'Test',
      'author': 'Auteur',
      'durationSeconds': 13500,
      'rating': 4.9,
      'ratingCount': 12,
      'chapters': [
        {'title': 'A', 'startSeconds': 0},
        {'title': 'B', 'startSeconds': 100},
      ],
    }, 'id1');

    test('fromMap + label', () {
      expect(book.durationLabel, '3h 45m');
      expect(book.hasRating, isTrue);
      expect(book.hasAudio, isFalse);
    });
    test('chapterIndexAt', () {
      expect(book.chapterIndexAt(const Duration(seconds: 50)), 0);
      expect(book.chapterIndexAt(const Duration(seconds: 100)), 1);
    });
    test('données vides ne plantent pas', () {
      final empty = BookModel.fromMap(const {}, 'x');
      expect(empty.title, '');
      expect(empty.chapters, isEmpty);
    });
  });
}
