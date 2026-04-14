# aandi_course_api

**A&I 과정 API 클라이언트 패키지입니다.**

## 개요

`aandi_course_api`는 A&I 관리 서비스의 **과정(Course) 관련 API**를 클라이언트 라이브러리로 제공하는 Dart 패키지입니다.

- **패키지명**: aandi_course_api
- **런타임**: Dart ^3.10.4
- **주요 의존성**:
  - `dio`: HTTP 통신
  - `aandi_api_protocol`: API 계약 및 공통 타입
  - `freezed`, `json_serializable`: 모델 생성 및 직렬화

## 주요 의존성

| 패키지 | 용도 |
|-------|------|
| `dio` | HTTP 클라이언트 |
| `aandi_api_protocol` | API 계약, 공통 응답 형식, 도메인 타입 |
| `freezed_annotation` | 불변 모델 생성 |
| `json_annotation` | JSON 직렬화/역직렬화 |

## 공개 진입점

```dart
import 'package:aandi_course_api/aandi_course_api.dart';
```

## 빠른 시작

### 1. 클라이언트 초기화

```dart
import 'package:aandi_course_api/aandi_course_api.dart';

final client = CourseApiClient(
  baseUrl: 'https://api.example.com', // trailing slash 없이 권장
);
```

### 2. 과정 목록 조회

```dart
final List<CourseSummary> courses = await client.getCourses(
  accessToken: accessToken,
);
```

### 3. 과정 상세 조회

```dart
final CourseDetail course = await client.getCourse(
  accessToken: accessToken,
  courseId: 'course-001',
);
```

### 4. 과정 생성

```dart
final CreateCourseResponse created = await client.createCourse(
  accessToken: accessToken,
  name: '2026 AI Track',
  description: 'Advanced AI course for Spring 2026',
  startDate: DateTime(2026, 3, 1),
  endDate: DateTime(2026, 6, 30),
);
```

### 5. 과정 수정

```dart
await client.updateCourse(
  accessToken: accessToken,
  courseId: created.id,
  name: '2026 AI & Advanced Track',
  description: 'Updated description',
  startDate: DateTime(2026, 3, 1),
  endDate: DateTime(2026, 6, 30),
);
```

### 6. 과정 삭제

```dart
await client.deleteCourse(
  accessToken: accessToken,
  courseId: created.id,
);
```

## API 계약 (응답 형식)

이 패키지는 서버 응답이 아래 공통 형태를 따른다고 가정합니다.

```json
{
  "success": true,
  "data": { },
  "error": {
    "message": "...",
    "code": "..."
  }
}
```

### 동작 규칙

- **HTTP 2xx + `success == true`** → 성공으로 처리
- **그 외** → `CourseApiException`으로 변환
- **삭제/수정 시** → 2xx + 빈 응답 바디를 성공으로 허용

## 주요 타입

### CourseSummary

과정 목록 조회 결과 모델입니다.

**주요 필드**:
- `id`, `name`, `description`
- `track`: AI, ML, Data Engineering 등
- `cohort`: 기수
- `startDate`, `endDate`
- `isActive`: 활성화 상태
- `createdAt`, `updatedAt`

### CreateCourseResponse

과정 생성 결과 모델입니다.

**주요 필드**:
- `id`, `name`, `description`
- `track`
- `cohort`
- `startDate`, `endDate`
- `isActive`
- `createdAt`

### CourseDetail

과정 상세 조회 결과 모델입니다.

**주요 필드**:
- `id`, `name`, `description`
- `track`, `cohort`
- `startDate`, `endDate`
- `isActive`
- `instructors`: 강사 목록
- `enrollmentCount`: 수강자 수
- `createdAt`, `updatedAt`

## 예외 처리

요청 실패/응답 파싱 실패는 `CourseApiException`으로 전달됩니다.

```dart
try {
  await client.getCourses(accessToken: accessToken);
} on CourseApiException catch (e) {
  // e.message: 사용자 노출 가능한 메시지
  // e.statusCode: HTTP 상태 코드 (네트워크/파싱 에러 시 null 가능)
  // e.code: 서버 도메인 에러 코드 (없으면 null)
  print('Error: ${e.message}');
  print('Status: ${e.statusCode}');
  print('Code: ${e.code}');
}
```

## 테스트

### 패키지 루트에서 실행

```bash
flutter test test/course_api_client_test.dart
```

### 워크스페이스 루트에서 실행

```bash
flutter test packages/course_api/test/course_api_client_test.dart
```

## 개발 메모

- **Dio 주입**: `CourseApiClient` 생성자에 Dio를 주입할 수 있어 테스트/인터셉터 구성에 유리합니다.
  ```dart
  final dio = Dio();
  dio.interceptors.add(LoggingInterceptor());
  
  final client = CourseApiClient(
    baseUrl: 'https://api.example.com',
    dio: dio,
  );
  ```

- **인증 토큰**: 모든 메서드가 `accessToken`을 파라미터로 직접 받으므로, 주입한 Dio는 인증 토큰 자동 주입보다 **로깅/타임아웃/재시도 설정** 용도로 사용하는 것을 권장합니다.

- **모델 파싱**: 모델 파싱 시 key 변형(camelCase/snake_case)과 숫자 타입 편차(int/num/String)를 흡수하도록 구현되어 있습니다.
