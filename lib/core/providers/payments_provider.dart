import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/payment.dart';
import 'mcp_providers.dart';

final paymentsProvider = FutureProvider.family<List<Payment>, String>((ref, groupId) async {
  return ref.watch(localDataProvider).fetchPayments(groupId);
});

final paymentsByMonthProvider = FutureProvider.family<List<Payment>, ({String groupId, int month})>((ref, params) async {
  return ref.watch(localDataProvider).fetchPaymentsByMonth(params.groupId, params.month);
});

final paymentsActionProvider = AsyncNotifierProvider<PaymentsActionNotifier, void>(PaymentsActionNotifier.new);

class PaymentsActionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> togglePayment({
    required String groupId,
    required String memberId,
    required int monthNumber,
    required double amount,
    required bool isPaid,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final payment = Payment(
        memberId: memberId,
        groupId: groupId,
        amount: amount,
        monthNumber: monthNumber,
        paymentDate: DateTime.now(),
        isPaid: isPaid,
      );
      await ref.read(localDataProvider).upsertPayment(payment);
      ref.invalidate(paymentsProvider(groupId));
      ref.invalidate(paymentsByMonthProvider((groupId: groupId, month: monthNumber)));
    });
  }
}
