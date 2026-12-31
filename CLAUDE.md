# POS multi-sucursal — guía para trabajar en este repositorio

Backend de un Punto de Venta y Control de Inventario para un negocio con una o varias
sucursales. Django 5.2 + DRF sobre PostgreSQL, en `pos_backend/`.

## Arquitectura en capas

Cada módulo es una app Django en `pos_backend/apps/` (`auth`, `branches`, `inventory`,
`exchange_rate`, `cash_sessions`, `sales`, `credits`, `statistics`) con esta división interna:

| Capa | Contenido | Regla |
|---|---|---|
| `api/` | `urls.py`, `views.py`, `serializers.py` | Vistas delgadas: validan entrada, llaman a un service y serializan. Sin lógica de negocio ni ORM. |
| `services/` | Reglas de negocio | Controlan las transacciones de forma explícita con `transaction.atomic()`. |
| `repositories/` | Consultas | **Única** capa que usa el ORM (`select_for_update`, `F()`, `bulk_create`). |
| `models/` | Un archivo por modelo | Re-exportados en `models/__init__.py`. |
| `domain/dtos.py` | `dataclass(frozen=True)` | Entrada de los services, cuando aplica. |

`core/` contiene lo transversal: enums, excepciones de dominio, manejador de errores, permisos,
resolución de sucursal, utilidades de dinero y paginación.

### Regla de dependencias

`views → services → repositories → models`. Nunca en sentido contrario ni saltando capas.

- Un service puede llamar a **services** de otra app, **nunca** a repositorios de otra app.
- `ATOMIC_REQUESTS = False`: la transacción la abre el service, no la petición.
- La app `apps/auth` tiene `label = "accounts"` (evita chocar con `django.contrib.auth`).
  El modelo de usuario es `accounts.User`.

## Reglas obligatorias

- **Idioma**: identificadores (carpetas, archivos, clases, funciones, variables, campos, rutas)
  estrictamente en **inglés**. Comentarios, docstrings y mensajes de commit en **español**.
- **Dinero y cantidades**: siempre `Decimal` y `DecimalField`. **Nunca `float`.** Usar las
  funciones de `core/money.py` para redondear y convertir (dinero 14,2; stock 12,3; tasa 14,4).
- **Stock**: todo cambio de stock pasa por `apps/inventory/services/stock_service.py`. Es el único
  punto que modifica `BranchInventory.current_stock` y que inserta `InventoryMovement` (Kardex).
  El Kardex es de solo inserción: los errores se corrigen con un `ADJUSTMENT`.
- **Precios**: el precio de una venta sale siempre de la base de datos, nunca del cliente. Cada
  línea congela también el costo (`SaleDetail.unit_cost_usd`): la ganancia de una venta pasada
  no cambia al editar el costo del producto. El resumen de una caja lo arma
  `sales_report_service.build_session_report`.
- **Costo en bolívares**: se calcula **siempre con la tasa del BCV**, nunca con la tasa manual
  con la que se cobró. Cada venta congela esa tasa en `Sale.bcv_rate_at_invoice`
  (`bcv_rate_service.get_cost_rate()`; si no hay ninguna del BCV, vale la tasa activa). Así la
  ganancia en VES es lo facturado menos el costo valorado al BCV.
- **Errores de negocio**: lanzar subclases de `core.exceptions.DomainError`. El manejador las
  responde como `{"code": ..., "detail": ..., "meta": {...}}`.
- **Sucursal**: las sucursales son filas de `branches.Branch`, no un enum; se crean por la API o
  el admin y nunca se borran (se desactivan). Cada tienda es **completamente independiente**:
  tiene sus propios productos (costos y precios), categorías, subcategorías, clientes a crédito,
  tasa activa e histórico de tasas, `PricingSettings` e `InventorySettings`. Solo la fuente
  oficial del BCV (`bcv_rate_service.get_bcv_rate()`) es compartida. Resolverla siempre con
  `core.branch_scope.resolve_branch(user, requested_branch)`, que devuelve su `code`.
  Un SUPERVISOR solo opera en su sucursal; un MANAGER sin sucursal asignada (`assigned_branch`
  nulo) accede a todas y debe indicar cuál, salvo que solo haya una activa.
- **Configuración de precios**: `exchange_rate.PricingSettings` tiene una fila por sucursal con
  el modo de tasa (`RateMode.BCV` o `MANUAL`) y `round_ves_up`. En modo `MANUAL` el BCV no
  reemplaza la tasa activa de esa sucursal. Con `round_ves_up`, `sale_calculator` sube al bolívar
  entero **solo el precio unitario** en VES; el subtotal de la línea es cantidad × ese precio, sin
  volver a subir (litro a 797 Bs → medio litro 398,50 Bs). Los pagos en VES se validan con
  `payment_rate` (total VES ÷ total USD) en vez de con la tasa. Los importes en USD nunca se
  redondean distinto.
- **Categorías**: son filas de `inventory.Category` por sucursal que crea un MANAGER por la API,
  no un enum; nunca se borran (se desactivan). Un producto solo puede crearse o pasar a una
  categoría activa de la misma sucursal (`category_service.require_active`), pero conserva la suya
  si después se desactiva. No hay categorías por defecto; `icon` es un emoji opcional.
- **Subcategorías**: filas de `inventory.Subcategory` dentro de una categoría (heredan su
  sucursal); tampoco se borran ni cambian de categoría. `Product.subcategory` es opcional y debe
  ser de la categoría del producto (`subcategory_service.require_active_in_category`); al cambiar
  la categoría sin indicar otra subcategoría, el producto se queda sin ella.
- **Estadísticas**: `apps/statistics` no tiene modelos ni repositorios. Sus fórmulas están solo en
  `statistics/services/metrics.py` (funciones puras) y sus datos salen de
  `sales_stats_service` e `inventory.stock_service`. Todo en USD y por sucursal, solo MANAGER.
  Ingresos = `subtotal_usd`; costo = cantidad × `unit_cost_usd` redondeado por línea, igual que en
  el resumen de caja. Sus serializers devuelven los decimales como números de JSON
  (`coerce_to_string=False`), a diferencia del resto de la API. Lo vendido a crédito
  cuenta al facturarse; `get_credit_breakdown` reparte cada venta entre contado y crédito en la
  proporción `Credit.amount_usd ÷ Sale.total_usd` y da lo pendiente con `balance_usd`. Las ventas todavía no se pueden
  anular: cuando se pueda, se excluyen en `sales_stats_repository._lines`, por donde pasan todas
  las consultas.
- **Ventas a crédito**: un pago `CREDIT` (siempre en USD) deja ese monto como deuda del cliente
  (`credits.Credit`), en la misma transacción que la venta (`credit_service.open_credit`). Exige un
  `credits.Customer` activo; los clientes nunca se borran (se desactivan). La deuda se guarda y se
  descuenta **en USD**; un abono en bolívares se pasa a USD con la tasa del BCV del día del abono
  (`bcv_rate_service.get_cost_rate()`), nunca con la de la venta ni con una manual. El abono entra
  en la caja abierta de quien lo cobra y se reparte entre las deudas del cliente en esa sucursal,
  la que vence antes primero. Lo vendido a crédito no cuenta en el arqueo; los abonos sí
  (`credit_cash_*`, `credit_electronic_ves`).
- **FK contables**: `on_delete=PROTECT`. Nada se borra: productos y usuarios se desactivan.
- Type hints en services, repositories y DTOs. Formato y lint con `ruff`.

## Comandos

Base de datos (desde la raíz del repo; usa el `.env` de la raíz):

```bash
docker compose up -d          # PostgreSQL 17 en el puerto de POSTGRES_PORT
```

Backend (desde `pos_backend/`):

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements/dev.txt
cp .env.example .env          # mismas credenciales POSTGRES_* que el .env de la raíz

python manage.py migrate
python manage.py createsuperuser
python manage.py runserver    # API en /api/v1/, documentación en /api/docs/
python manage.py sync_bcv_rate   # registra la tasa del BCV como activa si cambió
scripts/install_bcv_timer.sh     # temporizador systemd: sync_bcv_rate cada día a las 7:00 y 9:00

pytest                        # todos los tests (crea la BD test_<POSTGRES_DB>)
pytest tests/unit             # solo tests puros, sin base de datos
pytest tests/integration/test_auth.py::test_login_returns_token_pair
ruff check . && ruff format --check .
python manage.py spectacular --validate --fail-on-warn   # valida el esquema OpenAPI
```

## Estado

Todas las apps están implementadas de punta a punta: `auth` (login, refresh, `me` y gestión de
usuarios), `branches`, `exchange_rate`, `cash_sessions`, `inventory`, `sales`, `credits`
(clientes, deudas y abonos) y `statistics`. No quedan stubs.

Convenciones que no se deducen a simple vista:

- **Tasa del BCV con dos decimales**: `bcv_rate_service` redondea la tasa del BCV a 2 decimales
  al leerla (872,39275 → 872,39), así que la que se muestra es la misma con la que se cobra. El
  campo sigue siendo 14,4: una tasa manual puede llevar hasta 4 decimales.
- **Tasa automática del BCV**: `bcv_rate_service.sync_active_rate()` registra la tasa del BCV
  como activa (`source=BCV`, con `effective_date` y sin `created_by`) cuando el BCV publica una
  nueva. Compara contra la última tasa de origen BCV, no contra la activa: una tasa manual de un
  MANAGER vale hasta la siguiente publicación. Lo ejecuta el comando `sync_bcv_rate`, que
  `scripts/install_bcv_timer.sh` programa con un temporizador de systemd a las 7:00 y 9:00 (Caracas), y
  también `POST exchange-rates/bcv/sync/`. El backend en sí no programa nada.
- La sucursal viaja entre capas como su `code` (`str`). Las FK a `Branch` usan `to_field="code"`,
  así que `obj.branch_id` es el código y `obj.branch` la instancia (evitarla: dispara una consulta).
- `branch_service` importa `stock_service` y `cash_session_service` dentro de las funciones, y
  `core.branch_scope` importa `branch_service` igual: un import a nivel de módulo crearía un ciclo.
- `InventoryMovement.quantity` guarda siempre la magnitud positiva; el sentido lo dan el tipo y
  `stock_before` / `stock_after`.
- `sale_service.create_sale` bloquea primero la caja y después el inventario (ordenado por
  `product_id`). Cualquier flujo nuevo que tome ambos bloqueos debe respetar ese orden.
- Los pagos deben cuadrar con el total dentro de `PAYMENT_TOLERANCE_USD`; el vuelto no se modela.
  `CASH_USD` se cobra en USD y el resto de métodos en VES. `approval_reference` es opcional en
  todos los métodos, también en `POS_CARD` y `MOBILE_PAYMENT`.
- `cash_count_service` importa `sale_service` y `credit_service` dentro de la función: ambos
  dependen de `cash_session_service` y un import a nivel de módulo crearía un ciclo.
- Las reglas de cada método de pago (moneda, referencia, efectivo) están en `core/payment_rules.py`,
  compartidas por las ventas y los abonos.

`database/legacy/` guarda el esquema SQL manual anterior solo como referencia; el esquema real lo
definen las migraciones de Django.
