import 'package:dio/dio.dart';
import 'package:pos_app/core/network/paginated.dart';
import 'package:pos_app/features/purchases/data/dtos/purchase_invoice_dto.dart';

class PurchaseInvoiceRemoteDataSource {
  const PurchaseInvoiceRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Paginated<PurchaseInvoiceDto>> fetchInvoices({
    required String branchCode,
    required int page,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'purchase-invoices/',
      queryParameters: {'branch': branchCode, 'page': page},
    );
    return Paginated.fromJson(response.data!, PurchaseInvoiceDto.fromJson);
  }

  Future<PurchaseInvoiceDto> createInvoice(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('purchase-invoices/', data: body);
    return PurchaseInvoiceDto.fromJson(response.data!);
  }
}
