import 'package:Gixa/Modules/register/controller/register_controller.dart';
import 'package:Gixa/commonmodels/course_model.dart';
import 'package:Gixa/commonmodels/specialty_model.dart';
import 'package:Gixa/commonmodels/state_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  group('RegisterController statewise course scoping', () {
    late RegisterController controller;
    late StateModel mcc;
    late StateModel maharashtra;
    late StateModel haryana;

    setUp(() {
      controller = RegisterController();
      mcc = StateModel(id: 47, name: 'MCC');
      maharashtra = StateModel(id: 21, name: 'Maharashtra');
      haryana = StateModel(id: 12, name: 'Haryana');

      final mbbs = CourseModel.fromJson({
        'id': 44,
        'course_name': 'MBBS',
        'course_code': 'MBBS',
      });
      final bams = CourseModel.fromJson({
        'id': 45,
        'course_name': 'BAMS',
        'course_code': 'BAMS',
      });
      final bhms = CourseModel.fromJson({
        'id': 46,
        'course_name': 'BHMS',
        'course_code': 'BHMS',
      });

      controller.ugCourseList.assignAll([mbbs, bams, bhms]);
      controller.statewiseUgCoursesById.assignAll({
        47: [mbbs],
        21: [bams, bhms],
      });
      controller.statewiseUgCoursesByName.assignAll({
        'mcc': [mbbs],
        'maharashtra': [bams, bhms],
      });

      final md = CourseModel(
        id: 101,
        name: 'M.D.',
        category: 'Clinical',
        specialties: [SpecialtyModel(id: 1, name: 'General Medicine')],
      );
      final ms = CourseModel(
        id: 102,
        name: 'M.S.',
        category: 'Clinical',
        specialties: [SpecialtyModel(id: 2, name: 'General Surgery')],
      );
      controller.pgCourseList.assignAll([md, ms]);
      controller.statewisePgCourses.assignAll({
        'Maharashtra': [md],
      });
    });

    tearDown(() {
      controller.onClose();
    });

    test('filters UG courses by selected state_id', () {
      controller.updateCategoriesByState(mcc);
      controller.onCourseLevelSelected(CourseLevel.ug);

      expect(controller.availableCourses.map((c) => c.name).toList(), ['MBBS']);

      controller.updateCategoriesByState(maharashtra);
      expect(
        controller.availableCourses.map((c) => c.name).toList(),
        ['BAMS', 'BHMS'],
      );
    });

    test('clears selected course and specialty when state changes', () {
      controller.updateCategoriesByState(mcc);
      controller.onCourseLevelSelected(CourseLevel.ug);
      controller.onCourseNameSelected('MBBS');
      controller.selectedCourseCategory.value = 'Clinical';
      controller.selectedSpecialty.value = SpecialtyModel(id: 9, name: 'Test');

      expect(controller.selectedCourse.value?.name, 'MBBS');

      controller.updateCategoriesByState(maharashtra);

      expect(controller.selectedCourseName.value, isNull);
      expect(controller.selectedCourseCategory.value, isNull);
      expect(controller.selectedCourse.value, isNull);
      expect(controller.selectedSpecialty.value, isNull);
    });

    test('falls back to full UG list when state has no UG mapping', () {
      controller.updateCategoriesByState(haryana);
      controller.onCourseLevelSelected(CourseLevel.ug);

      expect(
        controller.availableCourses.map((c) => c.name).toList(),
        ['MBBS', 'BAMS', 'BHMS'],
      );
    });

    test('scopes PG courses by state and keeps fallback for unmapped state', () {
      controller.updateCategoriesByState(maharashtra);
      controller.onCourseLevelSelected(CourseLevel.pg);

      expect(controller.availableCourses.map((c) => c.name).toList(), ['M.D.']);

      controller.updateCategoriesByState(mcc);
      expect(
        controller.availableCourses.map((c) => c.name).toList(),
        ['M.D.', 'M.S.'],
      );
    });

    test('excludes MCC and AACCC from registration state dropdown', () {
      final aaccc = StateModel(id: 48, name: 'AACCC');
      final filtered = RegisterController.filterRegistrationStates([
        mcc,
        maharashtra,
        aaccc,
        haryana,
      ]);

      expect(
        filtered.map((s) => s.name).toList(),
        ['Maharashtra', 'Haryana'],
      );
    });
  });
}
