import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/seed_data.dart';
import '../domain/models/models.dart';

class AuthState extends Equatable {
  final AppUser? currentUser;
  final List<AppUser> users;
  final String? errorMessage;

  const AuthState({
    this.currentUser,
    required this.users,
    this.errorMessage,
  });

  bool get isAuthenticated => currentUser != null;

  AuthState copyWith({
    AppUser? currentUser,
    bool clearUser = false,
    List<AppUser>? users,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      users: users ?? this.users,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [currentUser, users, errorMessage];
}

class AuthCubit extends Cubit<AuthState> {
  static const int maxFailedAttempts = 5;

  AuthCubit() : super(AuthState(users: SeedData.defaultUsers()));

  bool login(String username, String password) {
    final trimmed = username.trim().toLowerCase();
    final idx = state.users.indexWhere((u) => u.username.toLowerCase() == trimmed);
    if (idx < 0) {
      emit(state.copyWith(errorMessage: 'اسم المستخدم غير مسجل في النظام.'));
      return false;
    }

    final user = state.users[idx];
    if (user.isLocked) {
      emit(
        state.copyWith(
          errorMessage: 'تم قفل هذا الحساب بعد 5 محاولات فاشلة. راجع مدير الكنترول لفتحه.',
        ),
      );
      return false;
    }

    final expectedHash = SeedData.hashPassword(user.username, password);
    if (user.passwordHash != expectedHash) {
      final newAttempts = user.failedAttempts + 1;
      final locked = newAttempts >= maxFailedAttempts;
      final updated = [...state.users];
      updated[idx] = user.copyWith(failedAttempts: newAttempts, isLocked: locked);
      emit(
        state.copyWith(
          users: updated,
          errorMessage: locked
              ? 'تم قفل الحساب بعد 5 محاولات فاشلة متتالية.'
              : 'كلمة المرور غير صحيحة (محاولة $newAttempts من $maxFailedAttempts).',
        ),
      );
      return false;
    }

    final updated = [...state.users];
    updated[idx] = user.copyWith(failedAttempts: 0, isLocked: false);
    emit(state.copyWith(users: updated, currentUser: updated[idx], clearError: true));
    return true;
  }

  void loginAsReviewerQuick() {
    final reviewer = state.users.firstWhere(
      (u) => u.role == UserRole.reviewer,
      orElse: () => state.users.first,
    );
    emit(state.copyWith(currentUser: reviewer, clearError: true));
  }

  void unlockUser(String userId) {
    if (state.currentUser?.role != UserRole.admin) return;
    final updated = state.users.map((u) {
      if (u.id == userId) {
        return u.copyWith(failedAttempts: 0, isLocked: false);
      }
      return u;
    }).toList();
    emit(state.copyWith(users: updated));
  }

  void logout() {
    emit(state.copyWith(clearUser: true, clearError: true));
  }
}
