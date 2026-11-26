import 'package:dio/dio.dart';
import 'package:either_dart/either.dart';
import 'package:flutter_foodstore/resource/model/cart_response_model.dart';

class CartRemoteResource {
  final Dio _dio;

  CartRemoteResource(this._dio);

  Future<Either<String, CartResponseModel>> fetchCart() async {
    try {
      final response = await _dio.get('public/carts');
      final result = CartResponseModel.fromMap(response.data['data']);
      return Right(result);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return Left('401');
      }
      return Left(e.toString());
    } catch (e) {
      return Left(e.toString());
    }
  }

  Future<Either<String, String>> cartStore(int productId, int qty) {
    return _send(() => _dio.post('public/carts', data: {
          'product_id': productId.toString(),
          'qty': qty.toString(),
        }));
  }

  Future<Either<String, String>> incrementCart(int productId, int cartId) {
    return _send(() => _dio.post('public/carts/increment', data: {
          'product_id': productId.toString(),
          'cart_id': cartId.toString(),
        }));
  }

  Future<Either<String, String>> decrementCart(int productId, int cartId) {
    return _send(() => _dio.post('public/carts/decrement', data: {
          'product_id': productId.toString(),
          'cart_id': cartId.toString(),
        }));
  }

  Future<Either<String, String>> removeCart(int cartId) {
    return _send(() => _dio.delete('public/carts/$cartId'));
  }

  /// Kirim request lalu ubah hasilnya jadi Right(pesan) / Left(error).
  Future<Either<String, String>> _send(
    Future<Response> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      final message =
          (data is Map ? data['message'] : null)?.toString() ?? '';
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(message);
      }
      return Left(message);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return Left('401');
      }
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return Left(data['message'].toString());
      }
      return Left(e.toString());
    } catch (e) {
      return Left(e.toString());
    }
  }
}