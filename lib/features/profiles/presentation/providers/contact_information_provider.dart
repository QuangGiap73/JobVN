import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/contact_information_state.dart';
import 'seeker_profile_provider.dart';

final contactInformationControllerProvider =
    NotifierProvider.autoDispose<
      ContactInformationController,
      ContactInformationState
    >(ContactInformationController.new);

class ContactInformationController extends Notifier<ContactInformationState> {
  @override
  ContactInformationState build() {
    final profile = ref.read(seekerProfileControllerProvider).profile;
    return ContactInformationState(
      phone: profile?.phone ?? '',
      zalo: profile?.zalo ?? '',
      contactEmail: profile?.contactEmail ?? '',
    );
  }

  void phoneChanged(String value) =>
      state = state.copyWith(phone: value, clearError: true);

  void zaloChanged(String value) =>
      state = state.copyWith(zalo: value, clearError: true);

  void emailChanged(String value) =>
      state = state.copyWith(contactEmail: value, clearError: true);

  void togglePhoneSharing() =>
      state = state.copyWith(sharePhone: !state.sharePhone);

  void toggleZaloSharing() =>
      state = state.copyWith(shareZalo: !state.shareZalo);

  void toggleEmailSharing() =>
      state = state.copyWith(shareEmail: !state.shareEmail);

  Future<bool> submit() async {
    final phone = state.phone.trim();
    final zalo = state.zalo.trim();
    final email = state.contactEmail.trim();
    if (email.isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      state = state.copyWith(
        status: ContactInformationStatus.failure,
        errorMessage: 'Email liên hệ không đúng định dạng.',
      );
      return false;
    }

    state = state.copyWith(
      status: ContactInformationStatus.submitting,
      clearError: true,
    );
    try {
      final profile = await ref
          .read(seekerProfileRepositoryProvider)
          .updateContactInformation(
            ContactInformationUpdate(
              phone: phone.isEmpty ? null : phone,
              zalo: zalo.isEmpty ? null : zalo,
              contactEmail: email.isEmpty ? null : email,
            ),
          );
      if (!ref.mounted) return false;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      state = state.copyWith(status: ContactInformationStatus.success);
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: ContactInformationStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }
}
