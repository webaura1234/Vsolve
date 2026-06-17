// feature: auth | layer: data

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../domain/user_model.dart';
import '../domain/verify_otp_response.dart';

part 'auth_api.g.dart';

@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String baseUrl}) = _AuthApi;

  @POST('/auth/send-otp')
  Future<void> sendOtp(@Body() Map<String, dynamic> body);

  @POST('/auth/verify-otp')
  Future<VerifyOtpResponse> verifyOtp(@Body() Map<String, dynamic> body);

  @GET('/auth/me')
  Future<UserModel> getCurrentUser();
}
