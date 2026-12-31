/// Rutas de la app. Los nombres y las rutas van en inglés.
abstract final class RouteNames {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String firstBranch = '/first-branch';
  static const String branchPicker = '/branch-picker';
  static const String branchUnavailable = '/branch-unavailable';

  // Pestañas de la navegación principal.
  static const String home = '/home';
  static const String sell = '/sell';
  static const String inventory = '/inventory';
  static const String cash = '/cash';
  static const String more = '/more';

  // Pantallas completas, por encima de la barra de navegación.
  static const String exchangeRate = '/exchange-rate';
  static const String calculator = '/calculator';
  static const String cashHistory = '/cash-history';
  static const String cashSessionDetail = '/cash-history/detail';
  static const String cashClosePattern = '/cash-close/:sessionId';
  static String cashClose(int sessionId) => '/cash-close/$sessionId';

  static const String checkout = '/checkout';
  static const String saleReceipt = '/sale-receipt';

  static const String productDetailPattern = '/inventory-product/:productId';
  static String productDetail(int productId) => '/inventory-product/$productId';
  static const String productForm = '/inventory-product-form';
  static const String inventoryMovements = '/inventory-movements';
  static const String purchaseInvoices = '/purchase-invoices';
  static const String purchaseInvoiceForm = '/purchase-invoices/new';
  static const String purchaseInvoiceDetail = '/purchase-invoices/detail';

  static const String salesHistory = '/sales-history';
  static const String saleDetail = '/sales-history/detail';
  static const String categories = '/categories';
  static const String users = '/users';
  static const String userForm = '/users/form';
  static const String branches = '/branches';

  static const String priceList = '/price-list';
  static const String statistics = '/statistics';

  static const String customers = '/customers';
  static const String customerForm = '/customers/form';
  static const String customerDetailPattern = '/customers/:customerId';
  static String customerDetail(int customerId) => '/customers/$customerId';

  static const String designPreview = '/design-preview';
}
