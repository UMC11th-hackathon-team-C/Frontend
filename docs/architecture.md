# Flutter 개발 가이드

## 1. 기본 개발 환경

- Flutter 버전: 3.47.1
- 지원 플랫폼: Android, iOS
- 상태 관리 및 의존성 주입: Riverpod
- 아키텍처: Feature-first Clean Architecture + MVVM
- 개발은 `develop` 브랜치를 기준으로 진행한다.
- 기능 개발은 `feat/{기능명}` 브랜치를 생성한다.

```bash
git switch develop
git pull origin develop
git switch -c feat/login
```

## 2. 전체 폴더 구조

```
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   ├── navigation/
│   ├── router/
│   └── theme/
│
├── core/
│   ├── error/
│   ├── network/
│   ├── storage/
│   └── widgets/
│
└── features/
    └── sample/
        ├── data/
        │   ├── datasources/
        │   ├── dtos/
        │   ├── mappers/
        │   └── repositories/
        │
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        │
        └── presentation/
            ├── routes/
            ├── states/
            ├── view_models/
            ├── views/
            └── widgets/
```

## 3. 최상위 폴더 역할

### app

앱 전체 설정을 관리한다.

- 앱 시작 설정
- 라우팅
- 전역 테마

기능 전용 코드는 `app`에 작성하지 않는다.

### core

여러 기능이 공통으로 사용하는 코드를 관리한다.

```
core/
├── error/       # 공통 오류 타입
├── network/     # API Client, Interceptor
├── storage/     # SecureStorage, SharedPreferences
└── widgets/     # 공통 버튼, 다이얼로그
```

한 기능에서만 사용하는 코드는 `core`에 넣지 않는다. 실제로 두 개 이상의 기능에서 사용할 때 `core`로 이동한다.

### features

기능별 코드를 관리한다. 기능 하나가 자신의 UI, 상태, 비즈니스 로직, 데이터 처리를 소유한다.

```
features/
├── 기능1/
├── 기능2/
└── 기능3/
```

## 4. Data 레이어

서버, 로컬 저장소 등 외부 데이터와 직접 연결되는 영역이다.

### datasources

실제 외부 기능을 호출한다. (REST API, 로컬 저장소, 카메라 등)

```dart
abstract interface class SampleRemoteDataSource {
  Future<SampleDto> fetchSample(int id);
}
```

### dtos

서버 요청과 응답의 JSON 구조를 표현한다.

```dart
class SampleDto {
  const SampleDto({
    required this.sampleId,
    required this.title,
  });

  final int sampleId;
  final String title;
}
```

- 서버 필드와 최대한 동일하게 작성한다.
- JSON 변환은 DTO에서만 처리한다.
- 화면에서 DTO를 직접 사용하지 않는다.

### mappers

DTO와 Entity 사이를 변환한다.

```dart
extension SampleDtoMapper on SampleDto {
  SampleEntity toEntity() {
    return SampleEntity(id: sampleId, title: title);
  }
}
```

### repositories

Domain의 Repository 인터페이스를 실제로 구현한다.

```dart
class SampleRepositoryImpl implements SampleRepository {
  SampleRepositoryImpl(this.dataSource);

  final SampleRemoteDataSource dataSource;

  @override
  Future<SampleEntity> fetchSample(int id) async {
    final dto = await dataSource.fetchSample(id);

    return dto.toEntity();
  }
}
```

## 5. Domain 레이어

앱의 핵심 데이터와 비즈니스 규칙을 관리한다. Domain은 JSON, HTTP, Dio, Widget, BuildContext를 알면 안 된다.

### entities

앱 내부에서 사용하는 핵심 모델이다.

```dart
class SampleEntity {
  const SampleEntity({
    required this.id,
    required this.title,
  });

  final int id;
  final String title;
}
```

### repositories

기능에 필요한 동작을 인터페이스로 정의한다. 구현 방법은 모르고 필요한 동작만 정의한다.

```dart
abstract interface class SampleRepository {
  Future<SampleEntity> fetchSample(int id);
}
```

### usecases

하나의 사용자 행동이나 비즈니스 규칙을 표현한다.

```dart
class FetchSampleUseCase {
  const FetchSampleUseCase(this.repository);

  final SampleRepository repository;

  Future<SampleEntity> call(int id) {
    return repository.fetchSample(id);
  }
}
```

단순 전달만 하고 별도 규칙이 없다면 UseCase를 무조건 만들 필요는 없다.

## 6. Presentation 레이어

화면과 화면 상태를 관리한다.

### states

화면에 필요한 상태를 표현한다.

```dart
class SampleState {
  const SampleState({
    this.sample,
    this.isLoading = false,
    this.errorMessage,
  });

  final SampleEntity? sample;
  final bool isLoading;
  final String? errorMessage;

  SampleState copyWith({
    SampleEntity? sample,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SampleState(
      sample: sample ?? this.sample,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
```

- State는 immutable하게 작성한다.
- 기존 객체의 필드를 직접 수정하지 않고 새로운 State 객체로 교체한다.
- View에 필요한 정보만 포함한다.
- DTO를 State에 직접 저장하지 않는다.

### view_models

Riverpod Notifier를 사용해 상태를 변경한다.

```dart
final sampleProvider = NotifierProvider<SampleViewModel, SampleState>(
  SampleViewModel.new,
);

class SampleViewModel extends Notifier<SampleState> {
  @override
  SampleState build() {
    return const SampleState();
  }

  Future<void> load(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final useCase = ref.read(fetchSampleUseCaseProvider);
      final sample = await useCase(id);

      state = state.copyWith(sample: sample, isLoading: false);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: '데이터를 불러오지 못했습니다.',
      );
    }
  }
}
```

- ViewModel에 BuildContext를 전달하지 않는다.
- ViewModel에서 Widget을 만들거나 화면 이동을 직접 처리하지 않는다.
- API를 직접 호출하지 않고 UseCase 또는 Repository를 사용한다.
- 상태 변경은 ViewModel에서 처리한다.

### views

전체 화면을 작성한다.

```dart
class SampleView extends ConsumerWidget {
  const SampleView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sampleProvider);

    return Scaffold(
      body: Center(
        child: Text(state.sample?.title ?? '불러오는 중입니다.'),
      ),
    );
  }
}
```

- View에 복잡한 비즈니스 로직을 작성하지 않는다.
- View에서 API를 직접 호출하거나 DTO를 직접 사용하지 않는다.

### widgets

해당 기능 안에서만 재사용하는 UI를 작성한다. 여러 기능에서 동일하게 사용하게 되면 `core/widgets`로 이동한다.

## 7. 파일 이름 규칙

| 종류 | 파일 이름 | 클래스 이름 |
| --- | --- | --- |
| DTO | `sample_dto.dart` | `SampleDto` |
| Entity | `sample_entity.dart` | `SampleEntity` |
| Mapper | `sample_mapper.dart` | `SampleDtoMapper` |
| Repository 인터페이스 | `sample_repository.dart` | `SampleRepository` |
| Repository 구현체 | `sample_repository_impl.dart` | `SampleRepositoryImpl` |
| UseCase | `fetch_sample_use_case.dart` | `FetchSampleUseCase` |
| State | `sample_state.dart` | `SampleState` |
| ViewModel | `sample_view_model.dart` | `SampleViewModel` |
| View | `sample_view.dart` | `SampleView` |
| Widget | `sample_card.dart` | `SampleCard` |

- 파일 이름은 snake_case를 사용한다.
- 클래스 이름은 PascalCase를 사용한다.
- 변수와 함수 이름은 camelCase를 사용한다.
- Provider 이름은 `{기능명}Provider` 형태를 사용한다.

## 8. Riverpod 사용 규칙

```
watch  → 화면에 상태 표시
read   → 사용자 이벤트 전달
listen → Snackbar, Dialog, 화면 이동
```

```dart
// 상태 표시
final state = ref.watch(sampleProvider);

// 이벤트 전달
ref.read(sampleProvider.notifier).load(id);

// 부수 효과
ref.listen(sampleProvider, (previous, next) {
  // Snackbar, 화면 이동, Dialog
});
```

## 9. 상태 관리 기준

**Riverpod으로 관리하는 상태**

- API 요청 결과
- 로그인 사용자
- 여러 Widget이 공유하는 데이터
- 화면을 벗어나도 유지해야 하는 데이터

**setState로 관리해도 되는 상태**

- 비밀번호 표시 여부, 단순 탭 선택
- 애니메이션, FocusNode, TextEditingController
- 한 Widget 안에서만 사용하는 임시 UI 상태

단순한 UI 표현 상태라면 setState, 앱의 업무 상태라면 Riverpod을 사용한다.

## 10. 데이터 흐름

```
사용자 입력 → View → ViewModel → UseCase → Repository → DataSource → API
```

API 응답은 반대 방향으로 전달된다.

```
API JSON → DTO → Mapper → Entity → ViewModel State → View
```

## 11. 기능 개발 순서

1. Figma 화면과 필요한 상태를 확인한다.
2. API 명세를 확인한다.
3. Entity와 Repository 인터페이스를 정의한다.
4. DTO, Mapper, DataSource, Repository 구현체를 작성한다.
5. 필요한 경우 UseCase를 작성한다.
6. State와 ViewModel을 작성한다.
7. View와 Widget을 작성한다.
8. 로딩·성공·실패 상태를 확인한다.

API가 없는 기능은 필요한 레이어만 만든다. 빈 폴더를 채우기 위해 DTO, Mapper, Repository를 억지로 만들지 않는다.

## 12. Git 및 PR 규칙

```
main           제출 가능한 안정 코드
develop        통합 개발 코드
feat/{기능명}  기능 개발
fix/{기능명}   버그 수정
```

- 기능 브랜치는 `develop`에서 생성하고, PR은 `develop`으로 보낸다. 단, 기능 브랜치에서 분기한 하위 작업 브랜치는 부모 기능 브랜치로 PR을 보낸다.
- 본인의 PR을 바로 Merge하지 않고 상대방이 최소 한 번 확인한다.

**PR 전 확인**

```bash
dart format lib test
flutter analyze
flutter test
```

- 파일이 올바른 레이어에 있는가?
- View에서 API를 직접 호출하지 않았는가?
- DTO를 View에서 직접 사용하지 않았는가?
- 로딩·성공·실패 상태를 처리했는가?
- UI 변경이면 스크린샷을 첨부했는가?
