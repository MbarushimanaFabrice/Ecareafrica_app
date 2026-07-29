import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';

/// Student Assignments — homework list grouped by status with due dates.
class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  State<StudentAssignmentsScreen> createState() =>
      _StudentAssignmentsScreenState();
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen> {
  int _tab = 0; // 0 = To-do, 1 = Done

  @override
  Widget build(BuildContext context) {
    final all = SchoolSeedData.assignments;
    final todo = all
        .where((a) =>
            a.status == AssignmentStatus.pending ||
            a.status == AssignmentStatus.overdue)
        .toList();
    final done = all
        .where((a) =>
            a.status == AssignmentStatus.submitted ||
            a.status == AssignmentStatus.graded)
        .toList();
    final list = _tab == 0 ? todo : done;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('Assignments',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          _tabBar(todo.length, done.length),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text('Nothing here yet',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _AssignmentCard(item: list[i])
                        .animate(delay: (i * 55).ms)
                        .fadeIn(duration: 280.ms)
                        .slideY(begin: 0.06, end: 0),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tabBar(int todo, int done) {
    Widget tab(String label, int count, int index) {
      final selected = _tab == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _tab = index),
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$label ($count)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? AppColors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          tab('To-Do', todo, 0),
          tab('Done', done, 1),
        ],
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  final Assignment item;
  const _AssignmentCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d');
    final overdue = item.status == AssignmentStatus.overdue;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(item.subject,
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.status.chipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.grade != null
                      ? 'Grade ${item.grade}'
                      : item.status.label.toUpperCase(),
                  style: TextStyle(
                      color: item.status.color,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(item.title,
              style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(item.description,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.event_rounded,
                  size: 16,
                  color: overdue ? AppColors.error : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                overdue
                    ? 'Was due ${fmt.format(item.dueDate)}'
                    : 'Due ${fmt.format(item.dueDate)}',
                style: TextStyle(
                  color: overdue ? AppColors.error : AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: overdue ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
