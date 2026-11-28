import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/kyc/data/dto/kyc_dtos.dart';
import 'package:tknowage/features/kyc/data/repositories/http_kyc_repository.dart';

class MultipartMockAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  String? lastBodyText;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((e) => e).toList();
      lastBodyText = utf8.decode(bytes, allowMalformed: true);
    }

    return ResponseBody.fromString(
      jsonEncode({
        'statusCode': 200,
        'message': 'KYC submitted successfully.',
        'data': {},
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory tempDir;
  late File frontFile;
  late File backFile;
  late File panFile;
  late MultipartMockAdapter adapter;
  late HttpKycRepository repository;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('kyc_repo_test_');
    frontFile = File('${tempDir.path}/aadhaar_front.jpg')
      ..writeAsBytesSync([1, 2, 3, 4]);
    backFile = File('${tempDir.path}/aadhaar_back.jpg')
      ..writeAsBytesSync([5, 6, 7, 8]);
    panFile = File('${tempDir.path}/pan_front.jpg')
      ..writeAsBytesSync([9, 10, 11, 12]);

    adapter = MultipartMockAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    repository = HttpKycRepository(ApiClient(dio));
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('HttpKycRepository Tests', () {
    test('submitFullKyc uploads multipart form with exact backend keys', () async {
      final dto = KycSubmissionDto(
        fullName: 'Rohan Verma',
        aadhaarNumber: '123456789012',
        panNumber: 'ABCDE1234F',
        bankName: 'HDFC Bank',
        ifscCode: 'HDFC0001234',
        accountNumber: '123456789012',
        accountHolderName: 'Rohan Verma',
        aadhaarFrontImagePath: frontFile.path,
        aadhaarBackImagePath: backFile.path,
        panImagePath: panFile.path,
      );

      final result = await repository.submitFullKyc(dto);
      expect(result, true);
      expect(adapter.lastOptions?.path, ApiEndpoints.submitKyc);

      final body = adapter.lastBodyText ?? '';
      expect(body, contains('name="FullName"'));
      expect(body, contains('name="AadhaarNumber"'));
      expect(body, contains('name="PANNumber"'));
      expect(body, contains('name="bankname"'));
      expect(body, contains('name="ifceCode"'));
      expect(body, contains('name="accountNO"'));
      expect(body, contains('name="bankHolterName"'));
      expect(body, contains('name="AadhaarFrontImage"'));
      expect(body, contains('name="AadhaarBackImage"'));
      expect(body, contains('name="PANImage"'));
    });

    test('submitFullKyc throws ValidationFailure when file does not exist on disk', () async {
      final dto = KycSubmissionDto(
        fullName: 'Rohan Verma',
        aadhaarNumber: '123456789012',
        panNumber: 'ABCDE1234F',
        bankName: 'HDFC Bank',
        ifscCode: 'HDFC0001234',
        accountNumber: '123456789012',
        accountHolderName: 'Rohan Verma',
        aadhaarFrontImagePath: '${tempDir.path}/missing_front.jpg',
        aadhaarBackImagePath: backFile.path,
        panImagePath: panFile.path,
      );

      await expectLater(
        () => repository.submitFullKyc(dto),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
