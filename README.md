## **물듦, 한 줄 소개를 여기에 적어 주세요**

> UMC 11th 해커톤 Team C

## 📱 앱 정보

- **앱 이름**: 물듦
- **패키지 이름**: `team_c_app`
- **Bundle ID / Application ID**: `com.umc.teamc.team_c_app`

## 👥 팀원 소개

| 이름 | 역할 | 담당 기능 |
| --- | --- | --- |
| 차밍 | Front-End | 컬렉션, 컬러 도감 |
| 리야 | Front-End | 홈, 카메라 |
| 구민 | Front-End | 로그인, 토큰 관리, 마이페이지 |

## 🛠 기술 스택

- **Framework**: Flutter 3.47.1
- **Language**: Dart 3.13.1
- **Platform**: Android / iOS
- **Architecture**: Feature-first Clean Architecture + MVVM
- **State Management / DI**: Riverpod
- **Network**: Dio

## 📂 프로젝트 구조

```text
lib/
├── main.dart
├── app/                          # 앱 진입점, 라우팅, 네비게이션, 전역 테마
│   ├── app.dart                  # 앱 루트 위젯
│   ├── navigation/               # 하단 플로팅 네비게이션 (MainNavigation, FloatingNavBar, CameraButton)
│   ├── router/                   # 기능별 라우트를 하나로 합치는 메인 라우터
│   └── theme/                    # AppColors, AppTextStyles, AppDimens, AppTheme
├── core/                         # 기능에 종속되지 않는 공통 코드
│   ├── error/                    # 공통 오류 타입 (AppException)
│   ├── network/                  # API Client, Interceptor
│   ├── storage/                  # SecureStorage, SharedPreferences
│   └── widgets/                  # 공통 버튼, 다이얼로그
└── features/                     # 기능별 코드
    ├── auth/                     # 로그인, 토큰 관리 (구민)
    ├── mypage/                   # 마이페이지 (구민)
    ├── camera/                   # 카메라 (리야)
    ├── collection/               # 컬렉션 (차밍)
    ├── color_book/               # 컬러 도감 (차밍)
    └── home/                     # 홈 (리야) — 아래는 기능 하나의 구조
        ├── data/                 # 서버·저장소와 직접 닿는 영역
        │   ├── datasources/      # API, 로컬 저장소 호출
        │   ├── dtos/             # 서버 JSON 구조 모델, JSON 변환
        │   ├── mappers/          # DTO → Entity 변환
        │   └── repositories/     # Repository 인터페이스 구현체
        ├── domain/               # 앱의 핵심 모델과 규칙
        │   ├── entities/         # 앱 내부에서 쓰는 순수 모델
        │   ├── repositories/     # 필요한 동작만 정의한 인터페이스
        │   └── usecases/         # 사용자 행동 하나를 표현 (필요할 때만)
        └── presentation/         # 화면과 화면 상태
            ├── routes/           # 이 기능의 라우트 목록
            ├── states/           # 화면 상태를 담는 불변 클래스
            ├── view_models/      # Riverpod Notifier, 상태 변경 로직
            ├── views/            # 전체 화면 위젯
            └── widgets/          # 이 기능 안에서만 쓰는 UI 조각
```

```text
assets/
├── images/                       # 이미지
├── icons/                        # 아이콘
└── fonts/                        # 폰트 파일 (pubspec.yaml의 fonts에 등록)
```

### 데이터 흐름

```text
사용자 입력 → View → ViewModel → UseCase → Repository → DataSource → API
API 응답   → DTO → Mapper → Entity → State → View
```

### 레이어 규칙

- View는 API를 직접 호출하지 않고 ViewModel에만 요청합니다.
- DTO는 `data` 안에서만 사용하고, 화면에는 Entity나 State만 전달합니다.
- 의존 방향은 `presentation → domain ← data`입니다. `domain`은 다른 두 레이어를 알지 못합니다.
- 새 기능은 `features/` 아래에 `home`과 같은 구조로 추가합니다.

### 디자인

- 색상은 `AppColors`, 글자 스타일은 `AppTextStyles`, 모서리·여백 값은 `app_dimens.dart`(`AppRadius`, `AppLayout` 등)에 정의된 이름을 사용합니다.
- 화면에서 `Color(0xFF...)`나 글자 크기를 직접 적지 않습니다.

### 라우팅

라우트는 기능별로 나눠서 정의하고, 메인 라우터에서 하나로 합칩니다. 화면을 추가할 때 각자 자기 기능의 라우트 파일만 수정하므로 충돌이 줄어듭니다.

- 기능 라우트: `features/{기능명}/presentation/routes/{기능명}_routes.dart`
- 메인 라우터: `app/router/app_router.dart`
- 경로는 `/{기능명}/...` 형태로 시작해 기능끼리 겹치지 않게 합니다.
- 하단 탭 틀: `app/navigation/main_navigation.dart`. 탭 순서는 메인 라우터의 `branches` 순서와 같아야 합니다.
- 탭 바 없이 전체 화면으로 띄울 화면은 메인 라우터의 최상위 `routes`에 추가합니다.

```dart
// features/home/presentation/routes/home_routes.dart
final homeRoutes = <RouteBase>[
  GoRoute(
    path: '/home',
    name: 'home',
    builder: (context, state) => const HomeView(),
  ),
];

// app/router/app_router.dart
final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigation(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: homeRoutes), // 홈
        StatefulShellBranch(routes: collectionRoutes), // 컬렉션
        StatefulShellBranch(routes: colorBookRoutes), // 컬러 도감
        StatefulShellBranch(routes: mypageRoutes), // 마이페이지
      ],
    ),
    // 탭 바 없이 전체 화면으로 띄우는 화면
    ...authRoutes, // 로그인
    ...cameraRoutes, // 카메라
  ],
);
```

#### 화면 이동

| 메서드 | 동작 | 사용하는 경우 |
| --- | --- | --- |
| `context.go('/경로')` | 해당 경로로 이동하면서 화면 스택을 새로 구성 | 탭 전환, 로그인 후 홈으로 이동처럼 뒤로 돌아갈 필요가 없을 때 |
| `context.push('/경로')` | 현재 화면 위에 새 화면을 쌓음 | 목록에서 상세로 이동처럼 뒤로 돌아와야 할 때 |
| `context.pop()` | 현재 화면을 닫고 이전 화면으로 돌아감 | 뒤로 가기, 닫기 버튼 |

```dart
// 뒤로 돌아갈 필요 없이 이동
context.go('/home');

// 상세 화면을 위에 쌓기
context.push('/collection/detail');

// 이전 화면으로 돌아가기
context.pop();

// 결과를 돌려주며 닫기
context.pop(true);
final result = await context.push<bool>('/camera');
```

- `go`로 이동한 화면에서는 이전 화면이 스택에 남지 않으므로 `pop`으로 돌아갈 수 없습니다.
- 돌아갈 화면이 없을 때 `pop`을 호출하면 오류가 나므로, 필요하면 `context.canPop()`으로 먼저 확인합니다.
- 화면 이동은 View에서 처리하고, ViewModel에서는 호출하지 않습니다.

상세한 레이어 책임과 코드 예시는 [docs/architecture.md](docs/architecture.md)를 참고하세요.

## 🚀 빌드 및 실행 방법

### 1. 프로젝트 실행 환경

- Flutter 3.47.1 (stable)
- Android Studio 또는 VS Code
- Android 에뮬레이터 / iOS 시뮬레이터 또는 실제 기기

Flutter 버전은 `.fvmrc`에 고정합니다. FVM을 사용하지 않는 경우에도 동일한 Flutter 버전을 설치해 주세요.

### 2. 환경 설정 파일

프로젝트 실행에 필요한 다음 설정 파일을 준비합니다.

- `.env`

프로젝트 루트의 `.env.example`을 복사해 `.env`를 만들고 값을 채웁니다. `.env`가 없으면 빌드가 실패합니다.

```text
BASE_URL=서버 주소
```

필요한 값은 팀원에게 별도로 전달받습니다.

> 환경 설정 파일에는 민감한 정보가 포함될 수 있으므로 Git에 커밋하지 않습니다.

### 3. 실행

```bash
flutter --version
flutter pub get
flutter run
```

## 📖 Convention

브랜치 전략, 커밋 컨벤션, 코딩 컨벤션, Issue·PR 규칙 등 협업 방식은 [CONTRIBUTING.md](CONTRIBUTING.md)에 정리되어 있습니다.

## 📱 화면 목록

| 화면 이름 | View | 담당자 |
| --- | --- | --- |
| 로그인 | LoginView | 구민 |
| 마이페이지 | MypageView | 구민 |
| 홈 | HomeView | 리야 |
| 카메라 | CameraView | 리야 |
| 컬렉션 | CollectionView | 차밍 |
| 컬러 도감 | ColorBookView | 차밍 |

## 🔄 화면 플로우

```text
시작
├── 로그인
└── 메인 (플로팅 네비게이션)
    ├── 홈
    ├── 컬렉션
    ├── 도감
    ├── 마이페이지
    └── 카메라 (네비게이션 옆 버튼, 전체 화면)
```
