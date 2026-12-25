import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/auth_user.dart';
import '../models/dashboard_data.dart';
import '../models/page_result.dart';
import '../models/service_record.dart';
import '../models/vehicle.dart';
import '../models/vehicle_detail.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  ApiService._() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _token;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // A 401 on any call except login means the token is missing/expired.
        if (error.response?.statusCode == 401 &&
            error.requestOptions.path != '/auth/login') {
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
  }
  static final ApiService instance = ApiService._();

  String? _token;

  /// Set by AuthCubit; called when the server rejects our token.
  void Function()? onUnauthorized;

  void setToken(String? token) => _token = token;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  /// Backend errors come back as a plain String body (GlobalExceptionHandler).
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final String msg;
      if (data is String && data.isNotEmpty) {
        msg = data;
      } else if (status == 401) {
        msg = 'Session expired. Please sign in again.';
      } else if (status == 403) {
        msg = 'You do not have permission to do this.';
      } else if (status != null) {
        msg = 'Request failed (error $status).';
      } else {
        msg = 'Could not reach the server. Is the backend running?';
      }
      throw ApiException(msg, status);
    }
  }

  List<T> _list<T>(Response res, T Function(Map<String, dynamic>) fromJson) =>
      (res.data as List)
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();

  PageResult<T> _page<T>(Response res, T Function(Map<String, dynamic>) fromJson) {
    final data = res.data as Map<String, dynamic>;
    return PageResult<T>(
      content: (data['content'] as List)
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList(),
      page: data['page'] as int,
      totalPages: data['totalPages'] as int,
      totalElements: data['totalElements'] as int,
    );
  }

  Future<PageResult<Vehicle>> getVehiclePage({
    String query = '',
    int page = 0,
    String sortBy = 'id',
    bool ascending = false,
  }) =>
      _guard(() async => _page(
          await _dio.get('/vehicles/page', queryParameters: {
            'q': query,
            'page': page,
            'sortBy': sortBy,
            'direction': ascending ? 'asc' : 'desc',
          }),
          Vehicle.fromJson));

  Future<PageResult<ServiceRecord>> getServicePage({
    int page = 0,
    String sortBy = 'serviceDate',
    bool ascending = false,
  }) =>
      _guard(() async => _page(
          await _dio.get('/services/page', queryParameters: {
            'page': page,
            'sortBy': sortBy,
            'direction': ascending ? 'asc' : 'desc',
          }),
          ServiceRecord.fromJson));

  // ---------- First-time setup ----------
  Future<bool> isSetupRequired() => _guard(() async =>
      (await _dio.get('/setup/status')).data['setupRequired'] as bool);

  Future<void> completeSetup(
          String shopName, String username, String password) =>
      _guard(() async {
        await _dio.post('/setup', data: {
          'shopName': shopName,
          'username': username,
          'password': password,
        });
      });

  // ---------- Auth ----------
  Future<LoginResult> login(String username, String password) =>
      _guard(() async => LoginResult.fromJson((await _dio.post('/auth/login',
              data: {'username': username, 'password': password}))
          .data as Map<String, dynamic>));

  Future<AuthUser> me() => _guard(() async => AuthUser.fromJson(
      (await _dio.get('/auth/me')).data as Map<String, dynamic>));

  // ---------- Vehicles ----------
  Future<List<Vehicle>> getAllVehicles() => _guard(
      () async => _list(await _dio.get('/vehicles'), Vehicle.fromJson));

  Future<Vehicle> getVehicleById(int id) => _guard(
      () async => Vehicle.fromJson((await _dio.get('/vehicles/$id')).data));

  Future<Vehicle> addVehicle(Vehicle v) => _guard(() async =>
      Vehicle.fromJson((await _dio.post('/vehicles', data: v.toJson())).data));

  Future<Vehicle> updateVehicle(int id, Vehicle v) => _guard(() async =>
      Vehicle.fromJson(
          (await _dio.put('/vehicles/$id', data: v.toJson())).data));

  Future<void> deleteVehicle(int id) =>
      _guard(() => _dio.delete('/vehicles/$id'));

  Future<List<Vehicle>> searchByOwner(String name) => _guard(() async =>
      _list(
          await _dio.get('/vehicles/search/owner',
              queryParameters: {'ownerName': name}),
          Vehicle.fromJson));

  Future<List<Vehicle>> searchByVehicleNumber(String number) =>
      _guard(() async => _list(
          await _dio.get('/vehicles/search/vehicle-number',
              queryParameters: {'vehicleNumber': number}),
          Vehicle.fromJson));

  Future<VehicleDetail> getVehicleDetails(int id) => _guard(() async =>
    VehicleDetail.fromJson(
        (await _dio.get('/vehicles/$id/details')).data as Map<String, dynamic>));

  // ---------- Service records ----------
  Future<List<ServiceRecord>> getAllServices() => _guard(() async =>
      _list(await _dio.get('/services'), ServiceRecord.fromJson));

  Future<ServiceRecord> getServiceById(int id) => _guard(() async =>
      ServiceRecord.fromJson((await _dio.get('/services/$id')).data));

  Future<ServiceRecord> addService(ServiceRecord s) => _guard(() async =>
      ServiceRecord.fromJson(
          (await _dio.post('/services', data: s.toJson())).data));

  Future<ServiceRecord> updateService(int id, ServiceRecord s) =>
      _guard(() async => ServiceRecord.fromJson(
          (await _dio.put('/services/$id', data: s.toJson())).data));

  Future<void> deleteService(int id) =>
      _guard(() => _dio.delete('/services/$id'));

  Future<List<ServiceRecord>> getServicesByVehicleId(int vehicleId) =>
      _guard(() async => _list(await _dio.get('/services/vehicle/$vehicleId'),
          ServiceRecord.fromJson));

  // ---------- Dashboard ----------
  Future<DashboardData> getDashboard() => _guard(() async =>
      DashboardData.fromJson((await _dio.get('/services/dashboard')).data));


  // Invoice email
  Future<String> sendInvoice(int serviceId) => _guard(() async {
        final res = await _dio.post('/services/$serviceId/invoice/email',
            options: Options(receiveTimeout: const Duration(seconds: 60)));
        return res.data.toString();
      });

  // Password Reset
  Future<void> changePassword(String currentPassword, String newPassword) =>
    _guard(() async {
      await _dio.post('/auth/change-password', data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
    });
}
