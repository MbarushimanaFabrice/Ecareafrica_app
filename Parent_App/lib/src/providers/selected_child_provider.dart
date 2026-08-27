import 'package:flutter/foundation.dart';

import '../models/user_context.dart';
import '../services/api_service.dart';

/// Holds the parent's children and which one the app is currently scoped to.
///
/// Every parent module screen reads [selected] to decide which student id to
/// query, so switching the child here re-scopes the whole parent portal.
class SelectedChildProvider extends ChangeNotifier {
  List<ChildInfo> _children = const [];
  ChildInfo? _selected;
  bool _isLoading = false;
  String? _error;

  List<ChildInfo> get children => _children;
  ChildInfo? get selected => _selected;
  String? get selectedStudentId => _selected?.studentId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasChildren => _children.isNotEmpty;

  /// Seeds from an already-fetched context (e.g. the login response) without
  /// spending another round-trip.
  void hydrateFrom(UserContext? ctx) {
    if (ctx == null || ctx.children.isEmpty) return;
    _children = ctx.children;
    _selected ??= _children.first;
    notifyListeners();
  }

  void select(ChildInfo child) {
    if (_selected?.studentId == child.studentId) return;
    _selected = child;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.getParentChildren();
      final list = (res.data['data'] as List? ?? [])
          .map((c) => ChildInfo.fromJson(c as Map<String, dynamic>))
          .toList();

      _children = list;
      // Keep the current selection if it survived the refresh.
      final previousId = _selected?.studentId;
      _selected = list.isEmpty
          ? null
          : list.firstWhere(
              (c) => c.studentId == previousId,
              orElse: () => list.first,
            );
    } catch (e) {
      _error = 'Could not load your children. Pull to retry.';
      debugPrint('[SelectedChildProvider] load failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
