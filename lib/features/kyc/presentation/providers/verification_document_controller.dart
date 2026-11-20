import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/verification_document_item.dart';

/// Riverpod controller managing the verification document selection list.
class VerificationDocumentController
    extends AutoDisposeAsyncNotifier<VerificationDocumentFeedData> {
  @override
  FutureOr<VerificationDocumentFeedData> build() async {
    final repo = ref.watch(kycRepositoryProvider);
    final docs = await repo.getVerificationDocuments();
    return VerificationDocumentFeedData(documents: docs);
  }

  /// Selects a document and mutates the current feed selection state.
  Future<void> selectDocument(VerificationDocumentItem document) async {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(selectedDocumentId: document.id));
    try {
      final repo = ref.read(kycRepositoryProvider);
      await repo.selectVerificationDocument(document.id);
    } catch (_) {
      // Keep optimistic selection
    }
  }

  /// Refreshes the verification document feed.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

/// Provider exposing [VerificationDocumentController].
final verificationDocumentControllerProvider = AsyncNotifierProvider.autoDispose<
    VerificationDocumentController, VerificationDocumentFeedData>(
  VerificationDocumentController.new,
);
