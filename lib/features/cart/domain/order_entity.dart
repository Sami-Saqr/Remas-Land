import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:remas_land/features/cart/domain/order_status.dart';

part 'order_entity.freezed.dart';

/// Placed order line item snapshot.
@freezed
abstract class OrderItemEntity with _$OrderItemEntity {
  const factory OrderItemEntity({
    required int id,
    required String orderId,
    required String productId,
    required String productName,
    @Default('') String productNameAr,
    required String unitLabel,
    @Default('') String unitLabelAr,
    required String imageAsset,
    required int unitPricePiasters,
    required int quantity,
  }) = _OrderItemEntity;

  const OrderItemEntity._();

  String localizedProductName(bool isArabic) =>
      isArabic && productNameAr.isNotEmpty ? productNameAr : productName;

  String localizedUnitLabel(bool isArabic) =>
      isArabic && unitLabelAr.isNotEmpty ? unitLabelAr : unitLabel;
}

/// Placed order entity (monetary amounts in integer piasters).
@freezed
abstract class OrderEntity with _$OrderEntity {
  const factory OrderEntity({
    required String id,
    required String orderNumber,
    required String status,
    required String addressSummary,
    required String paymentMethod,
    required int subtotalPiasters,
    required int deliveryFeePiasters,
    required int packagingFeePiasters,
    required int discountPiasters,
    required int totalPiasters,
    String? promoCode,
    required DateTime createdAt,
    required List<OrderItemEntity> items,
  }) = _OrderEntity;
}

/// Domain behavior helpers on [OrderEntity] (Tell, Don't Ask).
extension OrderEntityDomainX on OrderEntity {
  /// Typed lifecycle status parsed from the stored [status] string.
  OrderStatus get orderStatus => OrderStatus.fromStorage(status);

  /// Total unit count across all line items in this order.
  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);
}
