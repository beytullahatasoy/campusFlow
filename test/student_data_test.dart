import 'package:campus_flow/data/sample_student_data.dart';
import 'package:campus_flow/data/student_data.dart';
import 'package:campus_flow/models/campus_event.dart';
import 'package:campus_flow/models/club.dart';
import 'package:campus_flow/models/user_profile.dart';
import 'package:campus_flow/utils/campus_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps document identifiers separate and preserves map fields', () {
    final data = sampleStudentData(DateTime.utc(2027, 3, 11));
    final club = data.clubs.first;
    final event = data.events.first;
    final profile = data.profile;

    expect(Club.fromMap(club.id, club.toMap()).toMap(), club.toMap());
    expect(
      UserProfile.fromMap(profile.uid, profile.toMap()).toMap(),
      profile.toMap(),
    );
    expect(CampusEvent.fromMap(event.id, event.toMap()).toMap(), event.toMap());
    expect(event.toMap(), isNot(contains('id')));
    expect(
      event.toMap()['startsAt'],
      isA<DateTime>().having((time) => time.isUtc, 'UTC', isTrue),
    );
  });

  test(
    'keeps drafts out of the preview and compares campus days consistently',
    () {
      final data = sampleStudentData(DateTime.utc(2027, 3, 11));
      final published = data.events.first;
      final draft = CampusEvent.fromMap('draft-event', {
        ...published.toMap(),
        'status': 'draft',
      });
      final preview = StudentData(
        clubs: data.clubs,
        events: [draft, ...data.events],
        profile: data.profile,
      );

      expect(preview.events, isNot(contains(draft)));
      expect(
        eventStartsOn(DateTime.utc(2027, 3, 11, 22), DateTime(2027, 3, 12)),
        isTrue,
      );
      expect(
        eventOccursOn(
          DateTime.utc(2027, 3, 11, 20),
          DateTime.utc(2027, 3, 11, 22),
          DateTime(2027, 3, 12),
        ),
        isTrue,
      );
    },
  );
}
