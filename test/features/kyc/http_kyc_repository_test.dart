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
  final List<RequestOptions> requests = [];
  final List<String> bodies = [];
  RequestOptions? lastOptions;
  String? lastBodyText;
  int uploadCallCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    lastOptions = options;
    if (requestStream != null) {
      final bytes = (await requestStream.toList()).expand((e) => e).toList();
      lastBodyText = utf8.decode(bytes, allowMalformed: true);
      bodies.add(lastBodyText!);
    }

    if (options.path.contains(ApiEndpoints.uploadImages)) {
      uploadCallCount++;
      return ResponseBody.fromString(
        jsonEncode({
          'statusCode': 200,
          'message': 'Uploaded',
          'data': [
            'https://api.tknowage.in/uploads/kyc_file_$uploadCallCount.jpg',
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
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
    test('submitFullKyc uploads images first then submits string URLs with exact backend keys', () async {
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
      expect(
        adapter.requests.where((r) => r.path == ApiEndpoints.uploadImages).length,
        3,
      );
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
      expect(body, contains('https://api.tknowage.in/uploads/kyc_file_1.jpg'));
      expect(body, contains('https://api.tknowage.in/uploads/kyc_file_2.jpg'));
      expect(body, contains('https://api.tknowage.in/uploads/kyc_file_3.jpg'));
      expect(body, isNot(contains('filename=')));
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

    test('submitFullKyc allows optional PAN & Bank omitted (Aadhaar-only submission)', () async {
      const aadhaarOnlyDto = KycSubmissionDto(
        fullName: 'Rohan Verma',
        aadhaarNumber: '123456789012',
        panNumber: '',
        bankName: '',
        ifscCode: '',
        accountNumber: '',
        accountHolderName: '',
        aadhaarFrontImagePath: '',
        aadhaarBackImagePath: '',
        panImagePath: '',
      );

      final result = await repository.submitFullKyc(
        KycSubmissionDto(
          fullName: aadhaarOnlyDto.fullName,
          aadhaarNumber: aadhaarOnlyDto.aadhaarNumber,
          panNumber: '',
          bankName: '',
          ifscCode: '',
          accountNumber: '',
          accountHolderName: '',
          aadhaarFrontImagePath: frontFile.path,
          aadhaarBackImagePath: backFile.path,
          panImagePath: '',
        ),
      );

      expect(result, isTrue);
      // Only 2 uploads (Aadhaar Front + Back; PAN skipped)
      expect(
        adapter.requests.where((r) => r.path == ApiEndpoints.uploadImages).length,
        2,
      );
      final body = adapter.lastBodyText ?? '';
      expect(body, contains('name="FullName"'));
      expect(body, contains('name="AadhaarNumber"'));
      expect(body, contains('name="AadhaarFrontImage"'));
      expect(body, contains('name="AadhaarBackImage"'));
      expect(body, isNot(contains('name="PANNumber"')));
      expect(body, isNot(contains('name="PANImage"')));
      expect(body, isNot(contains('name="bankname"')));
      expect(body, isNot(contains('name="ifceCode"')));
    });

    test('submitFullKyc validates partial Bank details if any bank field is entered', () async {
      final partialBankDto = KycSubmissionDto(
        fullName: 'Rohan Verma',
        aadhaarNumber: '123456789012',
        panNumber: '',
        bankName: 'HDFC Bank',
        ifscCode: '',
        accountNumber: '',
        accountHolderName: '',
        aadhaarFrontImagePath: frontFile.path,
        aadhaarBackImagePath: backFile.path,
        panImagePath: '',
      );

      await expectLater(
        () => repository.submitFullKyc(partialBankDto),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
