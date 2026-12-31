import 'package:pos_app/core/domain/enums.dart';

/// Textos visibles de la UI, centralizados. Los widgets no llevan textos sueltos.
abstract final class Strings {
  static const String appName = 'POS Tienda';

  // Acciones generales.
  static const String retry = 'Reintentar';
  static const String cancel = 'Cancelar';
  static const String confirm = 'Confirmar';
  static const String accept = 'Aceptar';
  static const String save = 'Guardar';
  static const String close = 'Cerrar';
  static const String search = 'Buscar';
  static const String clearSearch = 'Borrar búsqueda';
  static const String all = 'Todos';
  static const String loading = 'Cargando…';
  static const String underConstruction = 'La app está en construcción.';

  // Arranque e ingreso.
  static const String appTagline = 'Tu punto de venta, tienda por tienda';
  static const String startingUp = 'Preparando todo…';
  static const String startupErrorTitle = 'No pudimos conectar';
  static const String loginGreeting = '¡Hola!';
  static const String loginSubtitle = 'Ingresa con tu usuario para empezar a vender.';
  static const String username = 'Usuario';
  static const String password = 'Contraseña';
  static const String showPassword = 'Mostrar contraseña';
  static const String hidePassword = 'Ocultar contraseña';
  static const String signIn = 'Ingresar';
  static const String signOut = 'Cerrar sesión';
  static const String signOutTitle = '¿Cerrar sesión?';
  static const String signOutMessage = 'Tendrás que volver a ingresar con tu usuario y contraseña.';
  static const String usernameRequired = 'Escribe tu usuario';
  static const String passwordRequired = 'Escribe tu contraseña';
  static String serverAddress(String url) => 'Servidor: $url';

  // Sucursal de trabajo.
  static const String pickBranchTitle = '¿En qué tienda vas a trabajar?';
  static const String pickBranchSubtitle = 'Puedes cambiarla cuando quieras desde la cabecera.';
  static const String currentBranch = 'Actual';
  static const String firstBranchTitle = 'Crea tu primera tienda';
  static const String firstBranchSubtitle =
      'Todavía no hay ninguna tienda registrada. Crea la primera para empezar a cargar '
      'productos y vender. Si tienes un solo local, con una basta.';
  static const String branchName = 'Nombre de la tienda';
  static const String branchNameHint = 'Ej. Local principal';
  static const String branchNameRequired = 'Escribe el nombre de la tienda';
  static const String branchCode = 'Código';
  static const String branchCodeHelper = 'Identificador interno. No se puede cambiar después.';
  static const String branchCodeInvalid =
      'Empieza por una letra; solo letras, números y guion bajo (máx. 20).';
  static const String createBranch = 'Crear tienda';
  static const String branchUnavailableTitle = 'No puedes operar todavía';
  static const String branchUnavailableMessage =
      'Tu tienda está inactiva o aún no existe ninguna. Pide a un gerente que la registre '
      'o la active y vuelve a intentar.';

  // Navegación principal.
  static const String navHome = 'Inicio';
  static const String navSell = 'Vender';
  static const String navInventory = 'Inventario';
  static const String navCash = 'Caja';
  static const String navMore = 'Más';
  static String greeting(String name) => '¡Hola, $name!';
  static const String homeReadyTitle = 'Todo listo para empezar';
  static const String homeReadyMessage =
      'Ya entraste a tu tienda. Las ventas del día, la caja y los avisos de stock '
      'aparecerán aquí.';
  static const String allBranches = 'Todas las tiendas';
  static const String account = 'Tu cuenta';
  static const String designPreviewEntry = 'Vista previa de diseño';

  // Inicio (dashboard).
  static const String salesToday = 'Ventas de hoy';
  static String salesCount(int count) => count == 1 ? '1 venta' : '$count ventas';
  static const String cashCardOpen = 'Tu caja está abierta';
  static const String cashCardClosed = 'No tienes una caja abierta';
  static const String cashCardOtherBranch = 'Tienes una caja abierta en otra tienda';
  static const String cashCardClosedHint = 'Ábrela para empezar a vender.';
  static String openedAt(String dateTime) => 'Abierta el $dateTime';
  static const String openCash = 'Abrir caja';
  static const String closeCash = 'Cerrar caja';
  static const String viewCash = 'Ver caja';
  static const String registerExpense = 'Registrar gasto';
  static const String lowStockTitle = 'Stock mínimo';
  static String lowStockCount(int count) =>
      count == 1 ? '1 producto por reponer' : '$count productos por reponer';
  static const String lowStockNone = 'Todo el inventario está por encima del mínimo';
  static const String rateCardTitle = 'Tasa de cambio';
  static const String activeRate = 'Tasa activa';
  static const String bcvRate = 'BCV (referencia)';
  static const String bcvUnavailable = 'No disponible';
  static const String rateStaleShort = 'Desactualizada';
  static const String rateStaleNotice =
      'Última tasa guardada (sin conexión). Puede estar desactualizada.';
  static const String rateNotSetHint =
      'Sin tasa no se puede vender ni cerrar caja. Un gerente debe registrarla.';

  // Tasa de cambio.
  static String rateSource(RateSource source) => switch (source) {
    RateSource.bcv => 'BCV',
    RateSource.manual => 'Manual',
  };
  static String rateTag(RateSource source, String dayMonth) => switch (source) {
    RateSource.bcv => 'Tasa BCV $dayMonth',
    RateSource.manual => 'Tasa manual $dayMonth',
  };
  static String rateDayLine(RateSource source, String date) => switch (source) {
    RateSource.bcv => 'Tasa del BCV correspondiente al $date',
    RateSource.manual => 'Tasa manual registrada el $date',
  };
  static const String rateChangedTitle = 'La tasa cambió';
  static String previousRate(String rate) => 'Antes: Bs/\$ $rate';
  static const String rateChangedNote = 'Los precios en bolívares ya usan la tasa nueva.';
  static const String understood = 'Entendido';
  static const String syncBcv = 'Actualizar desde el BCV';
  static const String syncBcvChanged = 'Tasa actualizada con la del BCV';
  static const String syncBcvUnchanged = 'La tasa del BCV no ha cambiado';
  static const String autoRateNote =
      'La tasa se actualiza sola con la del BCV. Una tasa manual vale hasta que el BCV '
      'publique la siguiente.';
  static const String exchangeRateTitle = 'Tasa de cambio';
  static const String rateHistory = 'Histórico';
  static const String registerRate = 'Registrar nueva tasa';
  static const String newRateTitle = 'Nueva tasa';
  static const String newRateLabel = r'Bolívares por 1 $';
  static const String useBcvRate = 'Usar la del BCV';
  static const String rateMustBePositive = 'La tasa debe ser mayor que cero';
  static const String rateSaved = 'Tasa registrada';
  static String bcvUpdatedAt(String date) => 'Publicada el $date';
  static const String bcvReferenceNote =
      'La tasa del BCV es solo una referencia. Se factura con la tasa activa.';
  static String rateDifference(String amount) => 'Diferencia con el BCV: $amount';
  static const String emptyRatesTitle = 'Aún no hay tasas';
  static const String emptyRatesMessage = 'Cuando se registre la primera, aparecerá aquí.';
  static const String loadMore = 'Cargar más';

  // Calculadora de divisas.
  static const String calculatorTitle = 'Calculadora';
  static const String calculatorRateSection = 'Tasa de cálculo';
  static const String calculatorRateBcv = 'Tasa BCV';
  static const String calculatorRateCustom = 'Tasa propia';
  static const String calculatorCustomRateHint = 'Ej. 450,00';
  static const String calculatorUseActiveRate = 'Usar tasa activa';
  static const String calculatorLocalOnlyNote =
      'Solo para cálculos: no cambia la tasa con la que cobra la tienda.';
  static const String calculatorRefreshBcv = 'Actualizar tasa BCV';
  static const String calculatorSwap = 'Invertir conversión';
  static const String calculatorAmountInUsd = r'Monto en dólares ($)';
  static const String calculatorAmountInVes = 'Monto en bolívares (Bs)';
  static const String calculatorEquivalentVes = 'Equivalente en bolívares';
  static const String calculatorEquivalentUsd = 'Equivalente en dólares';
  static const String calculatorEnterValidRate = 'Escribe una tasa mayor que cero';
  static const String calculatorWaitingBcv = 'Esperando la tasa del BCV';
  static String calculatorRateApplied(String rate) => 'Tasa aplicada: Bs/\$ $rate';
  static String calculatorWithBcv(String amount) => 'Con tasa BCV: $amount';
  static String calculatorDiffWithBcv(String amount) => 'Diferencia frente al BCV: $amount';
  static const String calculatorCopy = 'Copiar';
  static const String calculatorClear = 'Limpiar';
  static const String calculatorCopied = 'Monto copiado';
  static const String calculatorReferenceTitle = 'Referencia rápida';
  static String calculatorReferenceSubtitle(String rate) => 'Calculado a Bs/\$ $rate';

  // Caja.
  static const String cashTitle = 'Caja';
  static const String openCashTitle = 'Abre tu caja';
  static const String openCashMessage =
      'Indica con cuánto efectivo en dólares empiezas el turno. Si empiezas sin fondo, deja cero.';
  static const String openingFloat = r'Fondo inicial ($)';
  static const String openingFloatShort = 'Fondo inicial';
  static const String amountRequired = 'Escribe un monto';
  static const String amountNotNegative = 'No puede ser negativo';
  static const String cashOpenedSnack = 'Caja abierta';
  static const String cashHistory = 'Historial de cajas';
  static const String currentCash = 'Caja actual';
  static String otherBranchSession(String branch) =>
      'Esta caja pertenece a otra tienda ($branch). Ciérrala allí o desde aquí.';
  static const String expectedCash = 'Efectivo esperado';
  static const String cashSales = 'Ventas en efectivo';
  static const String creditCashPayments = 'Abonos de clientes en efectivo';
  static const String creditElectronicPayments = 'Abonos de clientes por punto y pago móvil';
  static const String electronicSales = 'Punto y pago móvil';
  static const String electronicNote =
      'Informativo: no es efectivo en gaveta. Equivalente en USD a tasa BCV.';
  static const String expenses = 'Gastos';
  static const String noExpenses = 'Sin gastos registrados en este turno.';
  static const String expenseReason = 'Motivo';
  static const String expenseReasonHint = 'Ej. Bolsas, transporte, hielo';
  static const String expenseReasonRequired = 'Escribe el motivo del gasto';
  static const String expenseAmount = 'Monto';
  static const String expenseCurrency = 'Moneda';
  static const String expenseSaved = 'Gasto registrado';
  static const String dollars = 'Dólares';
  static const String bolivars = 'Bolívares';
  static const String cashCountTitle = 'Arqueo y cierre';
  static const String cashCountMessage = 'Cuenta el efectivo de la gaveta y escribe lo que hay.';
  static const String countedUsd = r'Contado en dólares ($)';
  static const String countedVes = 'Contado en bolívares (Bs)';
  static const String expected = 'Esperado';
  static const String counted = 'Contado';
  static const String estimatedDifference = 'Diferencia estimada';
  static const String finalDifference = 'Diferencia del arqueo';
  static const String surplus = 'Sobrante';
  static const String shortage = 'Faltante';
  static const String balanced = 'Cuadra';
  static const String noRateForCount =
      'No hay tasa activa: no se puede estimar la diferencia ni cerrar la caja.';
  static const String closeCashConfirmTitle = '¿Cerrar la caja?';
  static const String closeCashConfirmMessage =
      'Se guardará el arqueo y no podrás registrar más ventas ni gastos en este turno.';
  static const String cashClosedTitle = 'Caja cerrada';
  static const String cashClosedMessage = 'El arqueo quedó guardado.';
  static const String closedSession = 'Cerrada';
  static const String openSession = 'Abierta';
  static String sessionNumber(int id) => 'Caja #$id';
  static String sessionOpenedOn(String dateTime) => 'Apertura: $dateTime';
  static String sessionClosedOn(String dateTime) => 'Cierre: $dateTime';
  static String sessionUser(int id) => 'Usuario #$id';
  static const String mySession = 'Tu turno';
  static const String emptyCashHistoryTitle = 'Aún no hay cajas';
  static const String emptyCashHistoryMessage = 'Las cajas que abras aparecerán aquí.';
  static const String sessionDetail = 'Detalle de caja';

  // Resumen de ventas de la caja.
  static const String salesReportTitle = 'Resumen de ventas';
  static const String totalSales = 'Ventas totales';
  static const String paymentBreakdown = 'Cobrado por forma de pago';
  static const String investmentAndProfit = 'Inversión y ganancia';
  static const String investment = 'Inversión (costo)';
  static const String profit = 'Ganancia';
  static const String loss = 'Pérdida';
  static const String investmentNote =
      'La inversión es lo que costaron los productos vendidos, con el costo que tenían al '
      'venderse. En bolívares, la inversión se calcula siempre con la tasa del BCV del momento '
      'de la venta. Los gastos de caja no se descuentan.';
  static const String soldByProduct = 'Por producto';
  static String soldQuantity(String quantity) => 'Vendido: $quantity';
  static String soldAmount(String amount) => 'Venta $amount';
  static String costAmount(String amount) => 'Costo $amount';
  static const String noSalesInSession = 'No se registraron ventas en este turno.';
  static const String creditCollections = 'Abonos de clientes cobrados';
  static const String creditCollectionsNote =
      'Pagos de deudas de ventas a crédito. No son ventas de este turno.';
  static const String done = 'Listo';

  // Vender (POS).
  static const String needOpenCashSnack = 'Abre la caja para empezar a vender';
  static const String emptyCatalogTitle = 'Aún no hay productos';
  static const String emptyCatalogMessage =
      'Cuando un gerente registre productos aparecerán aquí para venderlos.';
  static const String noResultsTitle = 'Sin resultados';
  static const String noResultsMessage = 'Ningún producto coincide con la búsqueda.';
  static const String noRateToSellTitle = 'Falta la tasa de cambio';
  static const String noRateToSellMessage =
      'Sin tasa no se puede vender. Un gerente debe registrarla en Más → Tasa de cambio.';
  static const String changeBranchWithCartTitle = '¿Cambiar de tienda?';
  static const String changeBranchWithCartMessage =
      'El carrito se vaciará: el stock y la caja son de cada tienda.';

  // Cobro.
  static const String checkoutTitle = 'Cobrar';
  static const String cartItemsTitle = 'Productos';
  static const String emptyCartTitle = 'El carrito está vacío';
  static const String emptyCartMessage = 'Vuelve a Vender y agrega productos.';
  static const String backToSell = 'Volver a Vender';
  static const String removeItem = 'Quitar del carrito';
  static String availableOnly(String amount) => 'Solo quedan $amount';
  static const String total = 'Total';
  static String rateUsed(String rate) => 'Tasa: Bs/\$ $rate';
  static const String customerOptional = 'Cliente (opcional)';
  static const String customerTaxId = 'Cédula o RIF';
  static const String customerName = 'Nombre';
  static const String payments = 'Pagos';
  static const String addPaymentHint = 'Elige cómo paga el cliente. Puedes combinar varios.';
  static const String paymentAmount = 'Monto';
  static const String paymentReference = 'Referencia (opcional)';
  static const String removePayment = 'Quitar pago';
  static const String remaining = 'Restante';
  static const String change = 'Vuelto';
  static const String paidExact = 'Pago completo';
  static const String overpaidWithoutCash =
      'Sobra dinero y no hay pago en efectivo del que dar vuelto. Ajusta los montos.';
  static const String changeExceedsCash =
      'El vuelto es mayor que el último pago en efectivo. Quita o ajusta ese pago.';
  static const String incompletePayments = 'Completa el monto y la referencia de cada pago.';
  static const String stockIssues = 'Ajusta las cantidades marcadas: ya no hay tanto stock.';
  static const String confirmSale = 'Confirmar venta';
  static const String queueSaleButton = 'Guardar venta en cola';
  static const String saleQueuedOffline =
      'Sin conexión: la venta quedó en cola y se enviará al volver la red.';
  static String pendingSalesQueue(int count) =>
      count == 1 ? '1 venta pendiente por enviar' : '$count ventas pendientes por enviar';
  static String saleSyncedOffline(int count) =>
      count == 1 ? 'Se envió 1 venta pendiente' : 'Se enviaron $count ventas pendientes';
  static const String saleTimeoutCheckHistory =
      'Se cortó la conexión esperando respuesta. Revisa en Ventas si quedó registrada antes de reintentar.';
  static const String saleNeedsOpenCash = 'Tu caja no está abierta. Ábrela y vuelve a confirmar.';
  static String productsRemoved(int count) => count == 1
      ? 'Se quitó un producto que ya no está disponible.'
      : 'Se quitaron $count productos que ya no están disponibles.';

  // Comprobante.
  static const String receiptTitle = 'Venta registrada';
  static String saleNumber(int id) => 'Venta #$id';
  static const String newSale = 'Nueva venta';
  static const String share = 'Compartir';
  static const String customer = 'Cliente';
  static String quantityTimesPrice(String quantity, String unit, String price) =>
      '$quantity $unit × $price';
  static String referenceLabel(String reference) => 'Ref. $reference';

  // Estados.
  static const String emptyTitle = 'No hay nada que mostrar';
  static const String emptyMessage = 'Cuando haya datos aparecerán aquí.';
  static const String errorTitle = 'Algo salió mal';
  static const String offlineBanner = 'Sin conexión con el servidor';
  static const String offlineHint = 'Revisa el Wi-Fi o el cable USB y vuelve a intentar.';

  // Cabecera de sucursal.
  static const String branchLabel = 'Tienda';
  static const String noBranch = 'Sin tienda';
  static const String changeBranch = 'Cambiar de tienda';
  static const String rateOfTheDay = 'Tasa del día';
  static const String rateUnit = r'Bs/$';
  static const String rateNotSet = 'Sin tasa';
  static const String sessionOpen = 'Caja abierta';
  static const String sessionClosed = 'Caja cerrada';
  static const String sessionOpenShort = 'Abierta';
  static const String sessionClosedShort = 'Cerrada';
  static const String goToCashSession = 'Ir a Caja';

  // Montos.
  static const String vesUnavailable = 'Bs —';

  // Productos y stock.
  static const String searchProducts = 'Buscar producto';
  static const String stockLabel = 'Stock';
  static const String outOfStock = 'Sin stock';
  static const String lowStock = 'Stock mínimo';
  static const String inStock = 'Disponible';
  static const String add = 'Agregar';
  static const String increase = 'Aumentar cantidad';
  static const String decrease = 'Disminuir cantidad';
  static const String editQuantity = 'Editar cantidad';
  static const String quantity = 'Cantidad';
  static const String quantityDialogTitle = 'Cantidad a vender';
  static const String invalidNumber = 'Escribe un número válido';
  static const String mustBePositive = 'Debe ser mayor que cero';
  static String maxAvailable(String amount) => 'Máximo disponible: $amount';
  static String stockOf(String amount, String unit) => '$amount $unit';

  // Inventario.
  static const String emptyInventoryMessage =
      'Cuando un gerente registre productos aparecerán aquí con su stock.';
  static const String onlyLowStock = 'Por reponer';
  static String onlyLowStockCount(int count) => 'Por reponer ($count)';
  static const String noLowStockTitle = 'Nada por reponer';
  static const String noFilterResultsMessage = 'Ningún producto coincide con estos filtros.';
  static const String viewMovements = 'Ver movimientos';
  static const String newProduct = 'Nuevo producto';
  static const String editProduct = 'Editar producto';
  static const String inactiveProduct = 'Inactivo';
  static const String productDetail = 'Producto';
  static const String productNotFoundTitle = 'Producto no encontrado';
  static const String productNotFoundMessage = 'Puede que ya no exista. Vuelve al inventario.';
  static const String salePrice = 'Precio de venta';
  static const String costPrice = 'Costo';
  static String perUnit(String unit) => 'por $unit';
  static String stockInBranch(String branch) => 'Stock en $branch';
  static const String minimumStock = 'Stock mínimo';
  static String minimumStockOf(String amount) => 'Mínimo: $amount';
  static String minimumStockWithSource(String amount, String source) =>
      'Mínimo: $amount · $source';
  static const String changeMinimum = 'Cambiar mínimo';
  static const String editFallbackMinimum = 'Cambiar respaldo';
  static const String minimumStockHint =
      'Cuando el stock llegue a esta cantidad, el producto se marca por reponer.';
  static const String minimumStockFallbackLabel = 'Mínimo de respaldo';
  static const String minimumStockFallbackHint =
      'Se usa cuando el producto no tuvo ventas en los últimos 30 días. '
      'Si vuelve a vender, el mínimo se calcula automáticamente.';
  static String currentDynamicMinimum(String amount, String source) =>
      'Mínimo automático actual: $amount ($source)';
  static const String minimumSaved = 'Stock mínimo actualizado';
  static const String minimumStockSettingsTitle = 'Modo de stock mínimo';
  static const String minimumStockModeManual = 'Manual';
  static const String minimumStockModeDynamic = 'Dinámico';
  static const String minimumStockAutoChip = 'Mínimo dinámico';
  static const String minimumStockManualChip = 'Mínimo manual';
  static const String minimumStockModeManualHint =
      'Cada producto usa el mínimo que tú fijes en cada tienda.';
  static const String minimumStockModeDynamicHint =
      'Usa lo vendido en los últimos 7 días. Si no vendió en la semana, usa el promedio '
      'semanal del mes (ventas de 30 días ÷ 4). Si no vendió en el mes, usa el mínimo '
      'manual guardado como respaldo. Los productos por unidad se redondean hacia arriba.';
  static const String minimumStockModeManualSaved = 'Stock mínimo configurado en modo manual';
  static const String minimumStockModeDynamicSaved = 'Stock mínimo configurado en modo dinámico';
  static String minimumStockModeLabel(MinimumStockMode mode) => switch (mode) {
    MinimumStockMode.manual => 'Manual',
    MinimumStockMode.dynamicMode => 'Dinámico',
  };
  static String minimumStockSourceLabel(MinimumStockSource source) => switch (source) {
    MinimumStockSource.manual => 'Manual',
    MinimumStockSource.week => 'Últimos 7 días',
    MinimumStockSource.month => 'Promedio del mes',
  };
  static String minimumStockSourceDynamicLabel(MinimumStockSource source) => switch (source) {
    MinimumStockSource.manual => 'Respaldo manual',
    MinimumStockSource.week => 'Últimos 7 días',
    MinimumStockSource.month => 'Promedio del mes',
  };
  static String minimumStockRowSource({
    required bool isDynamic,
    required MinimumStockSource source,
  }) {
    if (!isDynamic) return 'Manual';
    return switch (source) {
      MinimumStockSource.week => 'Dinámico (7 días)',
      MinimumStockSource.month => 'Dinámico (mes)',
      MinimumStockSource.manual => 'Respaldo manual',
    };
  }
  static const String registerEntry = 'Registrar entrada';
  static const String registerWaste = 'Registrar merma';
  static const String adjustStock = 'Ajustar stock';
  static const String entryQuantity = 'Cantidad que entra';
  static const String wasteQuantity = 'Cantidad perdida';
  static const String countedStock = 'Stock contado';
  static const String adjustmentHint =
      'Escribe lo que contaste en el estante. El sistema calcula la diferencia.';
  static const String movementNotes = 'Nota (opcional)';
  static const String movementNotesHint = 'Ej. Factura 123, envase roto';
  static String currentStockOf(String amount) => 'Stock actual: $amount';
  static String resultingStock(String amount) => 'Quedará en: $amount';
  static String stockChange(String before, String after) => '$before → $after';
  static const String quantityRequired = 'Escribe una cantidad';
  static const String movementSaved = 'Movimiento registrado';
  static const String adjustmentUnchanged = 'El stock ya coincidía: no se registró ningún ajuste';
  static const String inactiveEntryNote = 'El producto está inactivo: no admite entradas.';
  static const String otherBranchesStock = 'En otras tiendas';
  static const String movementsTitle = 'Movimientos';
  static const String emptyMovementsTitle = 'Sin movimientos';
  static const String emptyMovementsMessage =
      'Las entradas, ventas, mermas y ajustes aparecerán aquí.';
  static String productNumber(int id) => 'Producto #$id';
  static const String you = 'Tú';
  static const String deactivateProduct = 'Desactivar producto';
  static const String activateProduct = 'Activar producto';
  static const String deactivate = 'Desactivar';
  static const String deactivateProductTitle = '¿Desactivar el producto?';
  static const String deactivateProductMessage =
      'Dejará de aparecer en Vender. Su stock y su historial se conservan, y puedes volver '
      'a activarlo cuando quieras.';
  static const String productActivated = 'Producto activado';
  static const String productDeactivated = 'Producto desactivado';
  static const String productName = 'Nombre del producto';
  static const String productNameHint = 'Ej. Cloro, Desengrasante';
  static const String productNameRequired = 'Escribe el nombre del producto';
  static const String categoryLabel = 'Categoría';
  static const String categoryRequired = 'Elige una categoría';
  static const String unitLabel = 'Se vende por';
  static const String costPriceLabel = r'Costo ($)';
  static const String salePriceLabel = r'Precio de venta ($)';
  static const String priceRequired = 'Escribe un precio';
  static const String saleBelowCost = 'Ojo: el precio de venta es menor que el costo.';
  static const String catalogSharedNote =
      'El producto y sus precios son los mismos en todas las tiendas. El stock es de cada una.';
  static const String createProduct = 'Crear producto';
  static const String saveChanges = 'Guardar cambios';
  static const String productCreated = 'Producto creado';
  static const String productSaved = 'Producto guardado';

  // Facturas de compra (solo MANAGER).
  static const String purchaseInvoicesTitle = 'Facturas de compra';
  static const String addInvoice = 'Agregar factura';
  static const String invoiceDetailTitle = 'Detalle de factura';
  static const String supplierLabel = 'Proveedor (opcional)';
  static const String supplierHint = 'Ej. Distribuidora Norte';
  static const String invoiceNumberLabel = 'N.º de factura (opcional)';
  static const String invoiceNumberHint = 'Ej. F-00123';
  static const String invoiceDateLabel = 'Fecha de la factura';
  static const String invoiceCurrencyLabel = 'Moneda de la factura';
  static const String invoiceNotesLabel = 'Nota (opcional)';
  static const String invoiceNotesHint = 'Ej. Pago a 15 días, entrega parcial';
  static const String invoiceNoRateWarning =
      'No hay tasa activa para convertir bolívares. Regístrala o usa USD.';
  static const String invoiceProductsTitle = 'Productos de la factura';
  static const String addProductToInvoice = 'Agregar producto';
  static const String pickProductTitle = 'Elige un producto';
  static const String invoiceNoProductsYet =
      'Agrega los productos que compraste para comparar costos y sumar stock.';
  static const String invoiceAllProductsAdded = 'Ya agregaste todos los productos activos.';
  static const String removeLine = 'Quitar producto';
  static String currentCostOf(String amount) => 'Costo actual: $amount';
  static String currentSalePriceOf(String amount) => 'Venta actual: $amount';
  static String unitCostInCurrency(Currency currency) =>
      currency == Currency.usd ? r'Costo unitario ($)' : 'Costo unitario (Bs)';
  static String equivalentCostUsd(String amount, String unit) => 'Equivale a $amount / $unit';
  static const String costUnchanged = 'Sin cambio';
  static String costUp(String diff, String? percent) =>
      percent == null ? 'Subió +$diff' : 'Subió +$diff (+$percent)';
  static String costDown(String diff, String? percent) =>
      percent == null ? 'Bajó $diff' : 'Bajó $diff ($percent)';
  static String costChangeSummary(int up, int down) {
    final parts = <String>[
      if (up > 0) up == 1 ? '1 subió' : '$up subieron',
      if (down > 0) down == 1 ? '1 bajó' : '$down bajaron',
    ];
    return parts.isEmpty ? 'Sin cambios de costo' : parts.join(' · ');
  }
  static const String updateCostToggle = 'Actualizar costo en el catálogo';
  static const String costUpdatedBadge = 'Costo actualizado';
  static const String newSalePriceOptional = r'Nuevo precio de venta ($, opcional)';
  static String salePriceChanged(String before, String after) => 'Venta: $before → $after';
  static String invoiceMarginPreview(String margin) => 'Margen estimado: $margin';
  static const String invoiceTotal = 'Total factura';
  static const String saveInvoice = 'Registrar factura';
  static const String invoiceSaved = 'Factura registrada e inventario actualizado';
  static const String invoiceNeedsProducts = 'Agrega al menos un producto.';
  static const String invoiceInvalidLines = 'Revisa las cantidades y costos de cada producto.';
  static const String emptyInvoicesTitle = 'Sin facturas registradas';
  static const String emptyInvoicesMessage =
      'Cuando registres una compra aparecerá aquí con la comparación de costos.';
  static String invoiceTitleOf(String number, int id) =>
      number.isNotEmpty ? 'Factura $number' : 'Factura #$id';

  // Ventas realizadas.
  static const String salesHistoryTitle = 'Ventas';
  static const String saleDetailTitle = 'Detalle de venta';
  static const String today = 'Hoy';
  static const String yesterday = 'Ayer';
  static const String previousDay = 'Día anterior';
  static const String nextDay = 'Día siguiente';
  static const String pickDay = 'Elegir día';
  static const String dayTotal = 'Total del día';
  static const String emptySalesTitle = 'Sin ventas este día';
  static const String emptySalesMessage = 'Las ventas que se registren aparecerán aquí.';
  static const String deleteSale = 'Eliminar venta';
  static const String deleteSaleTitle = '¿Eliminar venta?';
  static const String deleteSaleMessage =
      'Esta venta dejará de contar en los totales y en la caja, y sus productos volverán al inventario.';
  static const String saleDeleted = 'Venta eliminada y stock repuesto';
  static String saleLine(int id, String time) => 'Venta #$id · $time';

  // Administración.
  static const String administration = 'Administración';
  static const String usersTitle = 'Usuarios';
  static const String newUser = 'Nuevo usuario';
  static const String editUser = 'Editar usuario';
  static const String createUser = 'Crear usuario';
  static const String userCreated = 'Usuario creado';
  static const String userSaved = 'Usuario guardado';
  static const String inactiveUser = 'Inactivo';
  static const String fullName = 'Nombre completo';
  static const String fullNameRequired = 'Escribe el nombre completo';
  static const String usernameHelper = 'Con él entra a la app. No se puede cambiar después.';
  static const String roleLabel = 'Rol';
  static const String managerRoleHint = 'Administra productos, precios, tasa, usuarios y tiendas.';
  static const String supervisorRoleHint = 'Vende, maneja su caja y mueve inventario en su tienda.';
  static const String userBranch = 'Tienda';
  static const String userBranchRequired = 'Elige una tienda';
  static const String newPassword = 'Nueva contraseña';
  static const String newPasswordHelper = 'Déjala vacía para no cambiarla.';
  static String passwordTooShort(int length) => 'Mínimo $length caracteres';
  static const String activeUser = 'Usuario activo';
  static const String activeUserHint = 'Un usuario inactivo no puede entrar a la app.';
  static const String cannotDeactivateSelf = 'No puedes desactivar tu propio usuario.';
  static const String branchesTitle = 'Tiendas';
  static const String newBranch = 'Nueva tienda';
  static const String renameBranch = 'Cambiar nombre';
  static const String branchCreated = 'Tienda creada';
  static const String branchRenamed = 'Tienda actualizada';
  static const String branchActivated = 'Tienda activada';
  static const String branchDeactivated = 'Tienda desactivada';
  static const String branchInUse = 'Estás trabajando en esta tienda';
  static const String inactiveBranch = 'Inactiva';
  static const String branchesHint =
      'Cada tienda tiene su propio stock y sus cajas. Una tienda inactiva no admite ventas '
      'ni se puede asignar a usuarios.';

  // Lista de precios.
  static const String priceListTitle = 'Lista de precios';
  static const String sharePriceList = 'Compartir lista';
  static String priceListHeader(String branch) => 'Lista de precios — $branch';
  static String priceListLine(String name, String unit, String usd, String ves) =>
      '• $name ($unit): $usd / $ves';
  static const String emptyPriceListMessage = 'Cuando haya productos activos aparecerán aquí.';

  // Cómo se calculan los bolívares.
  static const String pricingSettingsTitle = 'Cómo se calculan los bolívares';
  static const String rateModeBcv = 'Tasa BCV';
  static const String rateModeManual = 'Mi tasa';
  static const String rateModeBcvHint =
      'Los precios en Bs siguen a la tasa del BCV, que se actualiza sola.';
  static const String rateModeManualHint =
      'Los precios en Bs usan la tasa que tú registres. El BCV no la cambia.';
  static const String rateModeBcvSaved = 'Ahora se vende con la tasa del BCV';
  static const String rateModeManualSaved = 'Ahora se vende con tu tasa. Regístrala si hace falta.';
  static const String ownRateNote = 'Tasa propia del negocio. El BCV no la reemplaza.';
  static const String roundVesUp = 'Redondear los Bs hacia arriba';
  static const String roundVesUpHint =
      r'El precio de la unidad sube al bolívar entero: Bs 180,37 pasa a Bs 181. '
      r'Las fracciones se calculan sobre ese precio. Los precios en $ no cambian.';
  static const String roundVesUpOn = 'Los precios en Bs se redondean hacia arriba';
  static const String roundVesUpOff = 'Los precios en Bs ya no se redondean';

  // Categorías.
  static const String categoriesTitle = 'Categorías';
  static const String categoriesHint =
      'Agrupan los productos en Vender e Inventario. Una categoría inactiva conserva sus '
      'productos, pero no se le pueden asignar nuevos.';
  static const String newCategory = 'Nueva categoría';
  static const String editCategory = 'Editar categoría';
  static const String categorySticker = 'Sticker (opcional)';
  static const String categoryStickerHint =
      'Elige uno para reconocerla rápido. Si no eliges, la app le pone un ícono.';
  static const String automaticSticker = 'Automático';
  static const String categoryName = 'Nombre de la categoría';
  static const String categoryNameHint = 'Ej. Aromatizantes';
  static const String categoryNameRequired = 'Escribe el nombre de la categoría';
  static const String categoryCreated = 'Categoría creada';
  static const String categoryRenamed = 'Categoría actualizada';
  static const String categoryActivated = 'Categoría activada';
  static const String categoryDeactivated = 'Categoría desactivada';
  static const String inactiveCategory = 'Inactiva';
  static const String emptyCategoriesTitle = 'Aún no hay categorías';
  static const String emptyCategoriesMessage = 'Crea la primera para poder registrar productos.';
  static const String noCategoriesYet = 'Todavía no hay categorías. Crea una para continuar.';

  // Subcategorías.
  static const String subcategoriesTitle = 'Subcategorías';
  static String subcategoriesOf(String category) => 'Subcategorías de $category';
  static const String manageSubcategories = 'Ver subcategorías';
  static const String subcategoriesHint =
      'Dividen la categoría para verla con más detalle en Estadísticas. Son opcionales.';
  static const String newSubcategory = 'Nueva subcategoría';
  static const String editSubcategory = 'Editar subcategoría';
  static const String subcategoryName = 'Nombre de la subcategoría';
  static const String subcategoryNameHint = 'Ej. Detergentes';
  static const String subcategoryNameRequired = 'Escribe el nombre de la subcategoría';
  static const String subcategoryActivated = 'Subcategoría activada';
  static const String subcategoryDeactivated = 'Subcategoría desactivada';
  static const String emptySubcategories = 'Esta categoría todavía no tiene subcategorías.';
  static const String subcategoryLabel = 'Subcategoría (opcional)';
  static const String noSubcategory = 'Sin subcategoría';
  static String subcategoryCount(int count) =>
      count == 1 ? '1 subcategoría' : '$count subcategorías';

  // Estadísticas.
  static const String statisticsTitle = 'Estadísticas';
  static const String statsRange7 = '7 días';
  static const String statsRange30 = '30 días';
  static const String statsRange90 = '90 días';
  static const String statsRangeCustom = 'Personalizado';
  static const String statsPickPeriod = 'Elige el período';
  static const String statsBackToOverview = 'Volver a la vista general';
  static const String statsNoSales = 'No hay ventas en este período';
  static const String statsRevenue = 'Ingresos';
  static const String statsProfit = 'Ganancia';
  static const String statsMargin = 'Margen';
  static const String statsUnits = 'Unidades';
  static const String statsSalesCount = 'Ventas';
  static const String statsAverageTicket = 'Ticket promedio';
  static const String statsNoPrevious = '—';
  static const String statsVsPrevious = 'vs. período anterior';
  static const String statsCreditTitle = 'Contado y crédito';
  static const String statsCash = 'Contado';
  static const String statsCredit = 'Crédito';
  static String statsCreditShare(String percent) => '$percent de los ingresos se vendió a crédito';
  static const String statsNoCreditSales = 'En este período no se vendió nada a crédito.';
  static const String statsPending = 'Por cobrar de estas ventas';
  static String statsPendingProfit(String amount) => 'Ganancia aún por cobrar: $amount';
  static const String statsAllCollected = 'Todo lo vendido a crédito en este período ya se cobró.';
  static const String statsCreditNote =
      'Una venta a crédito cuenta el día en que se factura, aunque se cobre después.';
  static const String statsByCategory = 'Rendimiento por categoría';
  static String statsBySubcategory(String category) => 'Subcategorías de $category';
  static const String statsGroupsHint = 'Toca una categoría para ver sus subcategorías';
  static const String statsRankingTitle = 'Ranking de productos';
  static const String statsOrderUnits = 'Más vendidos';
  static const String statsOrderRevenue = 'Mayor facturación';
  static const String statsOrderProfit = 'Mayor ganancia';
  static const String statsOrderMargin = 'Mejor margen';
  static const String statsMatrixTitle = 'Volumen vs. margen';
  static const String statsMatrixHint = 'Toca un punto para ver el producto';
  static const String statsMatrixAxisX = 'Unidades vendidas';
  static const String statsMatrixAxisY = 'Margen %';
  static const String statsQuadrantStar = 'Estrellas';
  static const String statsQuadrantVolume = 'Volumen';
  static const String statsQuadrantNiche = 'Nicho';
  static const String statsQuadrantReview = 'Revisar';
  static const String statsActionStar = 'Cuidar el stock';
  static const String statsActionVolume = 'Revisar el precio o el costo';
  static const String statsActionNiche = 'Darles más visibilidad';
  static const String statsActionReview = 'Considerar liquidarlos';
  static const String statsHealthTitle = 'Salud del inventario';
  static const String statsImmobilizedCapital = 'Capital inmovilizado';
  static String statsRunningOut(int count) => 'Por agotarse ($count)';
  static String statsNoMovement(int count) => 'Sin movimiento ($count)';
  static String statsStock(String quantity) => 'Stock: $quantity';
  static String statsDaysLeft(String days) => '~$days días restantes';
  static const String statsOutOfStock = 'Agotado';
  static String statsNoSalesSince(String date) => 'Sin ventas desde $date';
  static const String statsNeverSold = 'Nunca vendido';
  static const String statsNothingRunningOut = 'Ningún producto está por agotarse.';
  static const String statsNothingStale = 'Todos los productos con stock se están vendiendo.';
  static String statsCategoryPath(String category, String? subcategory) =>
      subcategory == null ? category : '$category › $subcategory';

  // Clientes a crédito.
  static const String customersTitle = 'Clientes a crédito';
  static const String newCustomer = 'Nuevo cliente';
  static const String editCustomer = 'Editar cliente';
  static const String createCustomer = 'Crear cliente';
  static const String customerCreated = 'Cliente creado';
  static const String customerSaved = 'Cliente guardado';
  static const String customerNameLabel = 'Nombre del cliente';
  static const String customerNameRequired = 'Escribe el nombre del cliente';
  static const String customerPhone = 'Teléfono (opcional)';
  static const String customerTaxIdOptional = 'Cédula o RIF (opcional)';
  static const String creditDaysLabel = 'Plazo para pagar (días)';
  static const String creditDaysHelper =
      'Se propone al venderle a crédito. Puedes cambiarlo en cada venta.';
  static const String creditDaysRequired = 'Escribe el plazo en días';
  static String creditDaysTooLong(int max) => 'Máximo $max días';
  static String creditTerm(int days) => days == 1 ? 'Plazo: 1 día' : 'Plazo: $days días';
  static const String activeCustomer = 'Cliente activo';
  static const String activeCustomerHint =
      'A un cliente inactivo no se le vende a crédito, pero puede seguir abonando.';
  static const String inactiveCustomer = 'Inactivo';
  static const String searchCustomers = 'Buscar por nombre, cédula o teléfono';
  static const String onlyDebtors = 'Con deuda';
  static const String emptyCustomersTitle = 'Aún no hay clientes';
  static const String emptyCustomersMessage =
      'Registra a los clientes que se llevan productos y pagan después.';
  static const String noDebtorsTitle = 'Nadie debe nada';
  static const String noDebtorsMessage = 'Los clientes con deudas pendientes aparecerán aquí.';
  static const String noDebt = 'Sin deuda';
  static const String owes = 'Debe';
  static String overdueAmount(String amount) => 'Vencido: $amount';
  static String nextDue(String date) => 'Vence el $date';
  static String dueOn(String date) => 'Vence: $date';
  static String overdueSince(String date) => 'Venció el $date';
  static const String dueToday = 'Vence hoy';
  static String openCreditsCount(int count) =>
      count == 1 ? '1 compra pendiente' : '$count compras pendientes';
  static const String balanceTitle = 'Lo que debe';
  static String balanceInBs(String amount) => 'En bolívares hoy: $amount';
  static String bcvRateToday(String rate) => 'Tasa BCV del día: Bs/\$ $rate';
  static const String balanceBsNote =
      'La deuda se guarda en dólares. Si paga en bolívares, se calcula con la tasa del BCV '
      'del día del pago.';
  static const String noBcvRateForBs =
      'No hay tasa del BCV disponible: por ahora solo se pueden recibir dólares.';
  static const String pendingPurchases = 'Compras pendientes';
  static const String paidPurchases = 'Compras pagadas';
  static String purchaseLine(int saleId, String date) => 'Venta #$saleId · $date';
  static String originalAmount(String amount) => 'Total a crédito: $amount';
  static const String paymentsHistory = 'Abonos recibidos';
  static const String noPaymentsYet = 'Todavía no ha abonado nada.';
  static String paidWithRate(String rate) => 'Tasa BCV: $rate';
  static String appliedUsd(String amount) => 'Descontado: $amount';
  static const String registerPayment = 'Registrar abono';
  static const String paymentTitle = 'Abono del cliente';
  static const String paymentMethodLabel = 'Forma de pago';
  static const String payAll = 'Paga todo';
  static const String paymentSaved = 'Abono registrado';
  static const String debtSettled = 'Deuda saldada';
  static const String paymentNeedsOpenCash = 'El abono entra en tu caja: ábrela antes de cobrar.';
  static String paymentExceeds(String amount) => 'Debe solo $amount';
  static const String callCustomer = 'Llamar';
  static const String debtsCardTitle = 'Por cobrar';
  static String debtorsCount(int count) => count == 1 ? '1 cliente debe' : '$count clientes deben';
  static String overdueDebtorsCount(int count) =>
      count == 1 ? '1 deuda vencida' : '$count deudas vencidas';
  static const String noDebtsHome = 'Ningún cliente debe nada';

  // Venta a crédito (cobro).
  static const String creditCustomer = 'Cliente del crédito';
  static const String chooseCustomer = 'Elegir cliente';
  static const String changeCustomer = 'Cambiar';
  static const String creditNeedsCustomer = 'Elige el cliente que se lleva los productos.';
  static String creditDueDate(String date) => 'Pagará a más tardar el $date';
  static const String creditNote =
      'Lo que va a crédito queda como deuda en dólares. El resto se cobra ahora.';
  static const String pickCustomerTitle = 'Elige el cliente';
  static const String creditOnReceipt = 'Venta a crédito';

  // Avisos de deudas (notificaciones del teléfono).
  static const String debtChannelName = 'Deudas de clientes';
  static const String debtChannelDescription = 'Avisa cuando vence el plazo de una deuda.';
  static const String debtDueTitle = 'Vence hoy una deuda';
  static String debtDueBody(String customer, String amount) =>
      '$customer debe $amount. Toca para verlo.';
  static const String overdueTitle = 'Deudas vencidas';
  static String overdueBody(int customers, String amount) => customers == 1
      ? 'Un cliente debe $amount con el plazo vencido.'
      : '$customers clientes deben $amount con el plazo vencido.';

  // Resumen semanal (notificación de los lunes a las 9:00 a. m. para gerentes).
  static const String weeklySummaryChannelName = 'Resumen semanal';
  static const String weeklySummaryChannelDescription =
      'Envía cada lunes a las 9:00 a. m. las ventas, ganancias, el Top 3 vendido y lo urgente por reponer.';
  static String weeklySummaryNotificationTitle(String branch) => 'Resumen semanal · $branch';
  static const String weeklySummaryNoSales = 'Sin ventas registradas en esta semana.';
  static String weeklySummaryMetricsLine({
    required int salesCount,
    required String revenue,
    required String profit,
    required String margin,
  }) => '${Strings.salesCount(salesCount)} · Ingresos: $revenue · Ganancia: $profit ($margin)';
  static const String weeklySummaryTopHeader = 'Top 3 más vendidos:';
  static String weeklySummaryTopLine({
    required int position,
    required String name,
    required String quantity,
    required String revenue,
  }) => '$position. $name — $quantity ($revenue)';
  static const String weeklySummaryRestockHeader = 'Top 3 por reponer:';
  static String weeklySummaryRestockLine({
    required int position,
    required String name,
    required String missingQuantity,
    required bool isSingular,
  }) => '$position. $name — ${isSingular ? 'falta' : 'faltan'} $missingQuantity';
  static const String weeklySummaryTestTooltip = 'Probar notificación semanal';
  static const String weeklySummaryTestSent =
      'Notificación semanal enviada y programada para los lunes 9:00 a. m.';

  // Carrito.
  static const String viewCart = 'Ver carrito';
  static String cartItems(int count) => count == 1 ? '1 producto' : '$count productos';

  // Vista previa de diseño (solo en debug).
  static const String designPreviewTitle = 'Vista previa de diseño';
  static const String previewColors = 'Colores';
  static const String previewTypography = 'Tipografía';
  static const String previewHeader = 'Cabecera de tienda';
  static const String previewAmounts = 'Montos en dos monedas';
  static const String previewButtons = 'Botones';
  static const String previewFilters = 'Búsqueda y filtros';
  static const String previewProducts = 'Tarjetas de producto';
  static const String previewBadges = 'Estados de stock';
  static const String previewInputs = 'Campos numéricos';
  static const String previewStates = 'Carga, vacío y error';
  static const String previewDialogs = 'Diálogos y avisos';
  static const String previewShowDialog = 'Mostrar confirmación';
  static const String previewToggleOffline = 'Simular sin conexión';
  static const String previewToggleSession = 'Cambiar estado de caja';
  static const String previewFrozenRate = 'Con tasa congelada (150,00)';
  static const String previewActiveRate = 'Con la tasa activa';
  static const String previewPrimary = 'Confirmar venta';
  static const String previewSuccess = 'Abrir caja';
  static const String previewDanger = 'Cerrar caja';
  static const String previewDisabled = 'Deshabilitado';
  static const String previewLoading = 'Procesando';
  static const String previewOutlined = 'Registrar gasto';
  static const String previewDialogTitle = '¿Cerrar la caja?';
  static const String previewDialogMessage =
      'Se guardará el arqueo y no podrás registrar más ventas en este turno.';
  static const String previewSampleAmount = 'Monto de ejemplo';
  static const String previewStateLoading = 'Carga';
  static const String previewStateEmpty = 'Vacío';
  static const String previewStateError = 'Error';
  static const String previewStateData = 'Datos';
  static const String previewDataLoaded = 'Datos cargados correctamente.';
  static const String previewEmptyTitle = 'Sin productos';
  static const String previewEmptyMessage = 'No hay productos que coincidan con la búsqueda.';
  static String previewDialogResult({required bool confirmed}) =>
      confirmed ? 'Confirmado' : 'Cancelado';
  static String previewSearchResult(String query) =>
      query.isEmpty ? 'Escribe para buscar' : 'Buscando: $query';

  // Etiquetas de los enums del backend.
  static String role(UserRole role) => switch (role) {
    UserRole.manager => 'Gerente',
    UserRole.supervisor => 'Supervisor',
  };

  static String unit(UnitOfMeasure unit) => switch (unit) {
    UnitOfMeasure.liter => 'Litro',
    UnitOfMeasure.kilogram => 'Kilogramo',
    UnitOfMeasure.unit => 'Unidad',
  };

  /// Abreviatura para mostrar junto a una cantidad: `2,5 L`.
  static String unitShort(UnitOfMeasure unit) => switch (unit) {
    UnitOfMeasure.liter => 'L',
    UnitOfMeasure.kilogram => 'kg',
    UnitOfMeasure.unit => 'und',
  };

  static String movementType(MovementType type) => switch (type) {
    MovementType.entry => 'Entrada',
    MovementType.sale => 'Venta',
    MovementType.waste => 'Merma',
    MovementType.adjustment => 'Ajuste',
  };

  static String paymentMethod(PaymentMethod method) => switch (method) {
    PaymentMethod.cashUsd => r'$ Efectivo',
    PaymentMethod.cashVes => 'Bs Efectivo',
    PaymentMethod.mobilePayment => 'Pago Móvil',
    PaymentMethod.posCard => 'Punto de Venta',
    PaymentMethod.credit => 'Crédito',
  };

  static String currency(Currency currency) => switch (currency) {
    Currency.usd => 'Dólares',
    Currency.ves => 'Bolívares',
  };
}
