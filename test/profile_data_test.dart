import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/services/profile_service.dart';
import 'package:campus_flow/utils/validators.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('timestamps become DateTime when a document is read', () {
    final time = DateTime.utc(2027, 3, 11, 9);
    final profile = UserProfile.fromMap(
      'u1',
      ProfileService.fromFirestore({
        ...completeProfile().toMap(),
        'createdAt': Timestamp.fromDate(time),
        'updatedAt': Timestamp.fromDate(time),
      }),
    );

    expect(profile.createdAt, time);
    expect(profile.updatedAt, time);
    expect(profile.university, 'Kütahya Dumlupınar Üniversitesi');
    expect(profile.isComplete, isTrue);
  });

  test('broken or missing fields make the profile incomplete, not crash', () {
    final empty = UserProfile.fromMap('u1', {});
    final broken = UserProfile.fromMap('u1', {
      'displayName': 42,
      'department': null,
      'year': 'üç',
      'interests': 'Müzik',
      'createdAt': 'dün',
    });

    for (final profile in [empty, broken]) {
      expect(profile.isComplete, isFalse);
      expect(profile.interests, isEmpty);
      expect(profile.createdAt, isNull);
    }
  });

  test('saving keeps the first creation time and never stores a password', () {
    final created = Timestamp.fromDate(DateTime.utc(2027, 1, 1));
    final first = ProfileService.toFirestore(completeProfile(), null);
    final later = ProfileService.toFirestore(completeProfile(), created);

    expect(first['createdAt'], isA<FieldValue>());
    expect(later['createdAt'], created);
    expect(later['updatedAt'], isA<FieldValue>());
    expect(
      later.keys,
      unorderedEquals([
        'displayName',
        'email',
        'university',
        'department',
        'year',
        'interests',
        'createdAt',
        'updatedAt',
      ]),
    );
  });

  test('new passwords need eight characters', () {
    expect(validateNewPassword('1234567'), isNotNull);
    expect(validateNewPassword('12345678'), isNull);
    expect(validateEmail(' ayse@example.org '), isNull);
    for (final wrong in ['', 'ayse', 'ayse@', 'ayse@example', 'a b@c.com']) {
      expect(validateEmail(wrong), isNotNull, reason: wrong);
    }
  });
}
