import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../models/user_context.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/attendance/attendance_widgets.dart';

class GradesScreen extends StatefulWidget {
  final ChildInfo child;

  const GradesScreen({super.key, required this.child});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  List<GradeRecord> _grades = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  Future<void> _loadGrades() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.getChildGrades(widget.child.studentId);
      final data = res.data['data'] as List? ?? [];
      setState(() {
        _grades = data
            .map((j) => GradeRecord.fromJson(j as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      setState(() => _error = 'Failed to load grades. Pull to retry.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AttendanceAppBar(title: '${widget.child.fullName} - Grades'),
      body: RefreshIndicator(
        onRefresh: _loadGrades,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(_error!, textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                : _grades.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Column(
                              children: [
                                Icon(Icons.school_outlined, size: 64, color: AppColors.textHint),
                                SizedBox(height: 16),
                                Text('No grades published yet',
                                    style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _grades.length,
                        itemBuilder: (_, i) => _GradeCard(grade: _grades[i]),
                      ),
      ),
    );
  }
}

class _GradeCard extends StatelessWidget {
  final GradeRecord grade;

  const _GradeCard({required this.grade});

  @override
  Widget build(BuildContext context) {
    final marks = double.tryParse(grade.marksObtained ?? '');
    final maxMarks = double.tryParse(grade.maxMarks ?? '100');
    final percentage = marks != null && maxMarks != null && maxMarks > 0
        ? (marks / maxMarks * 100).round()
        : null;

    return AttendanceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(grade.examName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.primaryDark)),
                    const SizedBox(height: 2),
                    Text(grade.subject.name,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              if (percentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: percentage >= 50
                        ? const Color(0xFF22C55E).withValues(alpha: 0.12)
                        : const Color(0xFFEF4444).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('$percentage%',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: percentage >= 50
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      )),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoChip(Icons.quiz_outlined, grade.examType),
              const SizedBox(width: 8),
              if (grade.grade != null)
                _infoChip(Icons.grade_outlined, grade.grade!),
              const SizedBox(width: 8),
              if (grade.marksObtained != null)
                _infoChip(Icons.score_outlined,
                    '${grade.marksObtained}/${grade.maxMarks}'),
            ],
          ),
          if (grade.remarks != null && grade.remarks!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(grade.remarks!,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(label.toUpperCase(),
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary)),
        ],
      ),
    );
  }
}
