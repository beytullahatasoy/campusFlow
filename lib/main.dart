import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/sample_student_data.dart';
import 'data/student_data.dart';
import 'screens/student/student_shell.dart';
import 'theme/app_theme.dart';

void main() => runApp(const CampusFlowApp());

class CampusFlowApp extends StatefulWidget {
  const CampusFlowApp({this.now, this.studentData, super.key});

  final DateTime? now;
  final StudentData? studentData;

  @override
  State<CampusFlowApp> createState() => _CampusFlowAppState();
}

class _CampusFlowAppState extends State<CampusFlowApp> {
  late final _startupTime = DateTime.now();
  late final _sampleData = sampleStudentData(widget.now ?? _startupTime);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: StudentShell(
        data: widget.studentData ?? _sampleData,
        now: widget.now ?? _startupTime,
      ),
    );
  }
}
