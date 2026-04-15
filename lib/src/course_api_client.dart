import 'dart:convert';

import 'package:aandi_api_protocol/aandi_api_protocol.dart';
import 'package:dio/dio.dart';

import 'course_api_exceptions.dart';
import 'course_models.dart';

class CourseApiClient {
  CourseApiClient({required this.baseUrl, Dio? dio}) : dio = dio ?? Dio() {
    ensureAandiProtocolInterceptor(this.dio);
  }

  static const _adminCoursesPath = '/v2/admin/courses';
  static const _coursesPath = '/v2/courses';
  static const _assignmentsPath = '/v2/assignments';

  final String baseUrl;
  final Dio dio;

  Future<List<CourseSummary>> getCourses({required String accessToken}) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(CourseSummary.fromJson)
        .toList();
  }

  Future<List<CourseSummary>> getCoursesV2({
    required String accessToken,
    String? status,
    String? phase,
    String? track,
  }) async {
    final query = _buildQueryString(<String, dynamic>{
      if (status != null) 'status': status,
      if (phase != null) 'phase': phase,
      if (track != null) 'track': track,
    });

    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath$query',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(CourseSummary.fromJson)
        .toList();
  }

  Future<CourseSummary> getCourseV2({
    required String accessToken,
    required String courseSlug,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return CourseSummary.fromJson(mapData);
  }

  Future<List<CourseWeek>> getCourseWeeksV2({
    required String accessToken,
    required String courseSlug,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug/weeks',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(CourseWeek.fromJson)
        .toList();
  }

  Future<List<Assignment>> getWeekAssignmentsV2({
    required String accessToken,
    required String courseSlug,
    required int weekNo,
    String? status,
  }) async {
    final query = _buildQueryString(<String, dynamic>{
      if (status != null) 'status': status,
    });

    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug/weeks/$weekNo/assignments$query',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(Assignment.fromJson)
        .toList();
  }

  Future<CourseOutline> getCourseOutlineV2({
    required String accessToken,
    required String courseSlug,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug/outline',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return CourseOutline.fromJson(mapData);
  }

  Future<List<Assignment>> getCourseAssignmentsV2({
    required String accessToken,
    required String courseSlug,
    int? weekNo,
    String? status,
  }) async {
    final query = _buildQueryString(<String, dynamic>{
      if (weekNo != null) 'weekNo': weekNo,
      if (status != null) 'status': status,
    });

    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug/assignments$query',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(Assignment.fromJson)
        .toList();
  }

  Future<Assignment> getCourseAssignmentV2({
    required String accessToken,
    required String courseSlug,
    required String assignmentId,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_coursesPath/$courseSlug/assignments/$assignmentId',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Assignment.fromJson(mapData);
  }

  Future<CourseSummary> getCourseByAssignmentV2({
    required String accessToken,
    required String assignmentId,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_assignmentsPath/$assignmentId/course',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return CourseSummary.fromJson(mapData);
  }

  Future<CourseSummary> createCourse({
    required String accessToken,
    required CreateCourseRequest request,
  }) async {
    final response = await _requestJson(
      method: 'POST',
      accessToken: accessToken,
      data: {
        'slug': request.slug,
        'fieldTag': request.targetTrack,
        'startDate': request.startDate,
        'endDate': request.endDate,
        'metadata': {
          'title': request.title,
          'description': request.description,
          'phase': request.phase,
          'attributes': <String, dynamic>{},
        },
      },
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return CourseSummary.fromJson(mapData);
  }

  Future<List<Enrollment>> getEnrollments({
    required String accessToken,
    required String courseSlug,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/enrollments',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(Enrollment.fromJson)
        .toList();
  }

  Future<Enrollment> addEnrollment({
    required String accessToken,
    required String courseSlug,
    required AddEnrollmentRequest request,
  }) async {
    final response = await _requestJson(
      method: 'POST',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/enrollments',
      data: request.toJson(),
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Enrollment.fromJson(mapData);
  }

  Future<void> deleteEnrollment({
    required String accessToken,
    required String courseSlug,
    required String userId,
  }) async {
    await _requestJson(
      method: 'DELETE',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/enrollments/$userId',
      allowEmptySuccessBody: true,
    );
  }

  Future<Enrollment> updateEnrollmentStatus({
    required String accessToken,
    required String courseSlug,
    required String userId,
    required UpdateEnrollmentStatusRequest request,
  }) async {
    final response = await _requestJson(
      method: 'PATCH',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/enrollments/$userId',
      data: request.toJson(),
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Enrollment.fromJson(mapData);
  }

  Future<Assignment> getAssignment({
    required String accessToken,
    required String courseSlug,
    required String assignmentId,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/assignments/$assignmentId',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Assignment.fromJson(mapData);
  }

  Future<AssignmentSubmissionStatuses> getAssignmentSubmissionStatuses({
    required String accessToken,
    required String courseSlug,
    required String assignmentId,
  }) async {
    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path:
          '$_adminCoursesPath/$courseSlug/assignments/$assignmentId/submission-statuses',
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return AssignmentSubmissionStatuses.fromJson(mapData);
  }

  Future<List<Assignment>> getAssignments({
    required String accessToken,
    required String courseSlug,
    int? weekNo,
    String? status,
  }) async {
    final query = _buildQueryString(<String, dynamic>{
      if (weekNo != null) 'weekNo': weekNo,
      if (status != null) 'status': status,
    });

    final response = await _requestJson(
      method: 'GET',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/assignments$query',
    );

    final listData = _readListData(
      response.body,
      statusCode: response.statusCode,
    );
    return listData
        .whereType<Map<String, dynamic>>()
        .map(Assignment.fromJson)
        .toList();
  }

  Future<Assignment> createAssignment({
    required String accessToken,
    required String courseSlug,
    required CreateAssignmentRequest request,
  }) async {
    final response = await _requestJson(
      method: 'POST',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/assignments',
      data: request.toJson(),
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Assignment.fromJson(mapData);
  }

  Future<CourseSummary> updateCourse({
    required String accessToken,
    required String courseSlug,
    required UpdateCourseRequest request,
  }) async {
    final response = await _requestJson(
      method: 'PATCH',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug',
      data: {
        'fieldTag': request.fieldTag,
        'startDate': request.startDate,
        'endDate': request.endDate,
        'metadata': {
          'title': request.title,
          'description': request.description ?? '',
          'phase': request.phase,
          'attributes': <String, dynamic>{},
        },
        'status': request.status,
      },
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return CourseSummary.fromJson(mapData);
  }

  Future<void> deleteCourse({
    required String accessToken,
    required String courseSlug,
  }) async {
    await _requestJson(
      method: 'DELETE',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug',
      allowEmptySuccessBody: true,
    );
  }

  Future<void> deleteAssignment({
    required String accessToken,
    required String courseSlug,
    required String assignmentId,
  }) async {
    await _requestJson(
      method: 'DELETE',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/assignments/$assignmentId',
      allowEmptySuccessBody: true,
    );
  }

  Future<Assignment> updateAssignment({
    required String accessToken,
    required String courseSlug,
    required String assignmentId,
    required UpdateAssignmentRequest request,
  }) async {
    final response = await _requestJson(
      method: 'PATCH',
      accessToken: accessToken,
      path: '$_adminCoursesPath/$courseSlug/assignments/$assignmentId',
      data: request.toJson(),
    );

    final mapData = _readMapData(
      response.body,
      statusCode: response.statusCode,
    );
    return Assignment.fromJson(mapData);
  }

  Future<({int statusCode, Map<String, dynamic> body})> _requestJson({
    required String method,
    required String accessToken,
    String? path,
    Object? data,
    bool allowEmptySuccessBody = false,
  }) async {
    final requestPath = path ?? _adminCoursesPath;
    final response = await dio.requestUri<dynamic>(
      Uri.parse('$baseUrl$requestPath'),
      data: data,
      options: Options(
        method: method,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Accept': 'application/json',
          if (data != null) 'Content-Type': 'application/json',
        },
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
      ),
    );

    final statusCode = response.statusCode ?? 0;
    final decoded = _decodeResponseMap(
      response.data,
      statusCode: statusCode,
      allowEmptySuccessBody: allowEmptySuccessBody,
    );
    if (decoded == null) {
      return (statusCode: statusCode, body: const <String, dynamic>{});
    }

    _throwIfRequestFailed(statusCode: statusCode, decoded: decoded);
    return (statusCode: statusCode, body: decoded);
  }

  String _buildQueryString(Map<String, dynamic> queryParams) {
    if (queryParams.isEmpty) {
      return '';
    }
    final entries = queryParams.entries
        .where((entry) => entry.value != null)
        .map(
          (entry) =>
              '${entry.key}=${Uri.encodeQueryComponent(entry.value.toString())}',
        )
        .join('&');
    return entries.isEmpty ? '' : '?$entries';
  }

  List _readListData(Map<String, dynamic> decoded, {required int statusCode}) {
    final data = decoded['data'];
    if (data is! List) {
      throw CourseApiException(
        'Response data is missing',
        statusCode: statusCode,
      );
    }
    return data;
  }

  Map<String, dynamic> _readMapData(
    Map<String, dynamic> decoded, {
    required int statusCode,
  }) {
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw CourseApiException(
        'Response data is missing',
        statusCode: statusCode,
      );
    }
    return data;
  }

  Map<String, dynamic>? _decodeResponseMap(
    dynamic responseData, {
    required int statusCode,
    required bool allowEmptySuccessBody,
  }) {
    if (_isEmptyBody(responseData)) {
      if (allowEmptySuccessBody && _isSuccessfulStatus(statusCode)) {
        return null;
      }
      throw CourseApiException('요청에 실패했습니다.', statusCode: statusCode);
    }

    final decoded = switch (responseData) {
      Map<String, dynamic> value => value,
      Map value => value.map((key, value) => MapEntry(key.toString(), value)),
      String value => _decodeJsonString(value, statusCode: statusCode),
      _ => throw CourseApiException(
        'Invalid response shape',
        statusCode: statusCode,
      ),
    };

    return decoded;
  }

  Map<String, dynamic> _decodeJsonString(
    String value, {
    required int statusCode,
  }) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) {
        return decoded.map((key, value) => MapEntry(key.toString(), value));
      }
      throw CourseApiException(
        'Invalid response shape',
        statusCode: statusCode,
      );
    } on FormatException {
      throw CourseApiException(
        'Invalid response shape',
        statusCode: statusCode,
      );
    }
  }

  bool _isEmptyBody(dynamic responseData) {
    return responseData == null ||
        (responseData is String && responseData.trim().isEmpty);
  }

  bool _isSuccessfulStatus(int statusCode) {
    return statusCode >= 200 && statusCode < 300;
  }

  void _throwIfRequestFailed({
    required int statusCode,
    required Map<String, dynamic> decoded,
  }) {
    final success = decoded['success'] == true;
    final error = decoded['error'];
    if (_isSuccessfulStatus(statusCode) && success) return;

    final message = error is Map<String, dynamic>
        ? (error['message']?.toString() ?? '요청에 실패했습니다.')
        : '요청에 실패했습니다.';
    final code = error is Map<String, dynamic>
        ? error['code']?.toString()
        : null;
    final alert = error is Map<String, dynamic>
        ? error['alert']?.toString()
        : null;
    throw CourseApiException(
      message,
      statusCode: statusCode,
      code: code,
      alert: alert,
    );
  }
}
