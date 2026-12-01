import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:med_tech/models/procurement_order.dart';
import 'package:med_tech/models/requirement.dart';
import 'package:med_tech/models/user_model.dart';
import 'package:med_tech/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('CT scanner procurement flow', () {
    test('RFQ → quotation → order → fulfilment → delivery confirmation', () {
      final state = AppState();
      state.loginWithRole(UserRole.buyer);

      // 1–2. Hospital raises a requirement for a CT scanner.
      final buyer = state.currentUser!;
      final rfq = ProcurementRequirement(
        id: 'rfq_ct',
        buyerId: buyer.id,
        buyerName: buyer.name,
        hospitalName: buyer.hospitalName!,
        location: 'New Delhi, India',
        productName: '32-Slice CT Scanner',
        categoryId: 'cat_imaging',
        quantity: 1,
        unit: 'Unit',
        neededByDate: DateTime.now().add(const Duration(days: 30)),
        deliveryLocation: 'Radiology, Metro General',
        specifications: '32 slice, 70 cm bore',
        createdAt: DateTime.now(),
      );
      state.addRequirement(rfq);
      expect(state.buyerRequirements.first.id, 'rfq_ct');

      // 3. Vendor quotes price, delivery time and warranty.
      state.loginWithRole(UserRole.vendor);
      expect(state.myQuotationFor(rfq), isNull);
      state.submitQuotation(
        rfq.id,
        VendorQuotation(
          id: 'quote_ct',
          requirementId: rfq.id,
          vendorId: 'vend_1',
          vendorName: state.currentUser!.companyName!,
          vendorRating: 4.9,
          vendorLocation: 'New Delhi',
          unitPrice: 9500000,
          quantity: 1,
          totalPrice: 9500000,
          deliveryDays: 21,
          warrantyMonths: 36,
          paymentTerms: '30% advance, balance on installation',
          additionalNotes: 'Includes installation',
          createdAt: DateTime.now(),
        ),
      );
      final stored = state.requirements.firstWhere((r) => r.id == rfq.id);
      expect(state.myQuotationFor(stored)!.status, QuotationStatus.pending);

      // 4–5. Buyer compares, selects the vendor and places the order.
      state.loginWithRole(UserRole.buyer);
      final withQuote = state.requirements.firstWhere((r) => r.id == rfq.id);
      expect(withQuote.status, RequirementStatus.vendorResponses);
      final order = state.placeOrder(
        requirementId: rfq.id,
        quotationId: 'quote_ct',
        deliveryAddress: 'Radiology, Metro General',
      )!;
      expect(order.stage, OrderStage.placed);
      expect(state.requirements.firstWhere((r) => r.id == rfq.id).status, RequirementStatus.finalized);
      expect(state.needsMyAction(order), isFalse); // waiting on the vendor

      // 6. Vendor accepts and starts processing.
      state.loginWithRole(UserRole.vendor);
      expect(state.myOrders.any((o) => o.id == order.id), isTrue);
      expect(state.needsMyAction(state.orderById(order.id)!), isTrue);
      state.acceptOrder(order.id);
      expect(state.orderById(order.id)!.stage, OrderStage.accepted);
      state.startProcessing(order.id);
      expect(state.orderById(order.id)!.stage, OrderStage.processing);

      // Out-of-order actions are ignored.
      state.markDelivered(order.id);
      expect(state.orderById(order.id)!.stage, OrderStage.processing);

      // 7–8. Vendor dispatches and delivers.
      state.dispatchOrder(order.id, carrier: 'BlueDart', trackingNumber: 'TRK1');
      final shipped = state.orderById(order.id)!;
      expect(shipped.stage, OrderStage.shipped);
      expect(shipped.trackingNumber, 'TRK1');
      state.markDelivered(order.id);
      expect(state.orderById(order.id)!.stage, OrderStage.delivered);

      // 9. Buyer confirms delivery.
      state.loginWithRole(UserRole.buyer);
      expect(state.needsMyAction(state.orderById(order.id)!), isTrue);
      state.confirmDelivery(order.id);
      final done = state.orderById(order.id)!;
      expect(done.stage, OrderStage.completed);
      expect(done.isClosed, isTrue);
      expect(done.stageTimes.length, OrderStage.values.length);
    });

    test('accounts: sign in and registration', () {
      final state = AppState();

      const user = AppUser(id: 'u1', name: 'Asha', email: 'asha@clinic.in', role: UserRole.buyer, hospitalName: 'Asha Clinic');
      expect(state.emailExists(user.email), isFalse);
      state.registerAccount(user, 'secret1');
      expect(state.emailExists('ASHA@clinic.in'), isTrue);
      expect(state.authenticate('asha@clinic.in', 'secret1')?.hospitalName, 'Asha Clinic');
      expect(state.authenticate('asha@clinic.in', 'wrong'), isNull);
    });

    test('requirement order resolution handles empty orders list safely without throwing No element', () {
      final state = AppState();
      state.loginWithRole(UserRole.buyer);
      expect(state.myOrders, isEmpty);
      final match = state.myOrders.where((o) => o.requirementId == 'rfq_non_existent').firstOrNull;
      expect(match, isNull);
    });
  });
}
