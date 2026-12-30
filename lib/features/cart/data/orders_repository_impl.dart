import 'package:drift/drift.dart';

import 'package:remas_land/core/database/app_database.dart' as db;
import 'package:remas_land/core/database/daos/cart_dao.dart';
import 'package:remas_land/core/database/daos/catalog_dao.dart';
import 'package:remas_land/core/database/daos/orders_dao.dart';
import 'package:remas_land/core/errors/failures.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/features/cart/data/cart_mapper.dart';
import 'package:remas_land/features/cart/domain/cart_repository.dart';
import 'package:remas_land/features/cart/domain/order_entity.dart';

/// Drift-backed implementation of [OrdersRepository].
class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl({
    required this.ordersDao,
    required this.cartDao,
    required this.cartRepository,
    required this.prefs,
    this.catalogDao,
  });

  final OrdersDao ordersDao;
  final CartDao cartDao;
  final CartRepository cartRepository;
  final PrefsService prefs;
  final CatalogDao? catalogDao;

  @override
  Stream<List<OrderEntity>> watchOrders() {
    return ordersDao.watchOrders().map(
      (rows) => rows.map(CartMapper.orderToEntity).toList(),
    );
  }

  @override
  Stream<int> watchActiveOrdersCount() => ordersDao.watchActiveOrdersCount();

  @override
  Future<OrderEntity> placeOrder({
    required String addressSummary,
    required String paymentMethod,
    required bool payWithWallet,
  }) {
    return guardDatabaseCall(() async {
      final summary = await cartRepository.watchCartSummary().first;
      if (summary.items.isEmpty) {
        throw const ValidationFailure(
          'Cannot place an order with an empty cart.',
        );
      }

      final now = DateTime.now();
      final orderId = 'ord_${now.microsecondsSinceEpoch}';
      final orderNumber = _generateUniqueOrderNumber(now);

      try {
        final created = await ordersDao.createOrder(
          order: db.OrdersCompanion.insert(
            id: orderId,
            orderNumber: orderNumber,
            status: 'preparing',
            addressSummary: addressSummary,
            paymentMethod: paymentMethod,
            subtotalPiasters: summary.subtotalPiasters,
            deliveryFeePiasters: summary.deliveryFeePiasters,
            packagingFeePiasters: summary.packagingFeePiasters,
            discountPiasters: summary.promoDiscountPiasters,
            totalPiasters: summary.totalPiasters,
            promoCode: Value(summary.appliedPromo?.code),
          ),
          items: summary.items
              .map(
                (item) => db.OrderItemsCompanion.insert(
                  orderId: orderId,
                  productId: item.product.id,
                  productName: item.product.name,
                  productNameAr: Value(item.product.nameAr),
                  unitLabel: item.product.unitLabel,
                  unitLabelAr: Value(item.product.unitLabelAr),
                  imageAsset: item.product.imageAsset,
                  unitPricePiasters: item.product.pricePiasters,
                  quantity: item.quantity,
                ),
              )
              .toList(),
          payWithWallet: payWithWallet,
        );
        await prefs.setActivePromoCode(null);
        return CartMapper.orderToEntity(created);
      } on StateError catch (error) {
        throw ValidationFailure(error.message);
      }
    });
  }

  @override
  Future<void> reorder(OrderEntity order) {
    return guardDatabaseCall(() async {
      for (final item in order.items) {
        final targetProductId = catalogDao != null
            ? await catalogDao!.resolveProductIdForCart(
                item.productId,
                fallbackName: item.productName,
              )
            : item.productId;
        await cartDao.addOrIncrement(targetProductId, delta: item.quantity);
      }
    });
  }

  static int _orderSequence = 0;

  static String _generateUniqueOrderNumber(DateTime now) {
    _orderSequence = (_orderSequence + 1) % 1000;
    final micros = now.microsecondsSinceEpoch.toString();
    final timePart = micros.length > 9
        ? micros.substring(micros.length - 9)
        : micros.padLeft(9, '0');
    final seqPart = _orderSequence.toString().padLeft(3, '0');
    return '$timePart$seqPart';
  }
}
