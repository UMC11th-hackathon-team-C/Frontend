## **물듦, 무채색의 일상을 물들이다**

> UMC 11th 해커톤 Team C

매일 뽑은 '오늘의 색'을 일상 속에서 찾아 사진으로 인증하고, 모은 색을 달력과 컬러 도감에 쌓아 가는 앱입니다.

<table align="center">
  <tr>
    <td><img src="assets/images/main_image.png" width="250"></td>
    <td><img src="assets/images/home_image.png" width="250"></td>
  </tr>
</table>

## ✨ 주요 기능

- **로그인·회원가입**: 아이디·비밀번호 또는 카카오 계정으로 로그인하고, 닉네임을 정해 시작합니다.
- **오늘의 색 뽑기**: 하루를 시작할 때 룰렛을 돌려 오늘 찾을 색을 뽑습니다.
- **홈**: 오늘의 색과 내일 예약된 색, 이번 달에 모은 색을 달력으로 확인합니다.
- **카메라 인증**: 사진을 찍거나 앨범에서 골라 올리면, 오늘의 색과 맞는지 분석해 성공·실패를 알려 줍니다.
- **컬렉션**: 날짜별로 얻은 색을 달력에서 한 눈에 모아 보고, 날짜를 클릭하면 인증한 사진도 확인할 수 있습니다. 마음에 들지 않는 사진은 지울 수 있습니다.
- **컬러 도감**: 모은 색을 병에 담아 보관하고, 색마다 획득 방법·날짜·인증 횟수를 확인하며, 조합권으로 두 색을 섞어 새 색을 만듭니다.
- **마이페이지**: 프로필과 기록 통계를 확인하고, 로그아웃이나 회원 탈퇴를 할 수 있습니다.

## 📱 앱 정보

- **앱 이름**: 물듦
- **패키지 이름**: `team_c_app`
- **Bundle ID / Application ID**: `com.umc.teamc.team_c_app`

## 👥 팀원 소개

<table>
  <tr>
    <td align="center" valign="top" width="250">
      <a href="https://github.com/chaemin58"><img src="https://github.com/chaemin58.png" width="100"><br><b>차밍 / 유채민</b></a><br>
      Front-End<br>컬렉션, 컬러 도감
    </td>
    <td align="center" valign="top" width="250">
      <a href="https://github.com/choiyunseok0"><img src="https://github.com/choiyunseok0.png" width="100"><br><b>리야 / 최윤석</b></a><br>
      Front-End<br>홈, 카메라
    </td>
    <td align="center" valign="top" width="250">
      <a href="https://github.com/rkdalsrna"><img src="https://github.com/rkdalsrna.png" width="100"><br><b>구민 / 강민구</b></a><br>
      Front-End<br>로그인, 토큰 관리, 마이페이지
    </td>
  </tr>
</table>

## 🚀 시작하기

### 1. 실행 환경

- Flutter 3.47.0 이상 (stable), Dart 3.13.0 이상 (`pubspec.lock`의 `sdks` 기준)
- Android Studio 또는 VS Code
- Android 에뮬레이터 / iOS 시뮬레이터 또는 실제 기기

### 2. 환경 설정 파일 (`.env`)

프로젝트 루트의 `.env.example`을 복사해 `.env`를 만들고 값을 채웁니다.

```text
BASE_URL=서버 주소
KAKAO_NATIVE_APP_KEY=카카오 네이티브 앱 키
```

| 키                     | 사용하는 곳                                                                                                                           |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| `BASE_URL`             | API 요청 주소 (`lib/core/network/api_client.dart`)                                                                                    |
| `KAKAO_NATIVE_APP_KEY` | 카카오 SDK 초기화 (`lib/main.dart`), 카카오 로그인 후 앱으로 돌아오는 주소 (Android `build.gradle.kts`, iOS `Debug/Release.xcconfig`) |

- `.env`는 `pubspec.yaml`의 assets에 등록되어 있어서, 파일이 없으면 빌드가 실패합니다.
- `KAKAO_NATIVE_APP_KEY`가 비어 있으면 빌드는 되지만 카카오 로그인 후 앱으로 돌아오지 못합니다.
- 필요한 값은 팀원에게 별도로 전달받습니다. `.env`는 Git에 커밋하지 않습니다.

<!-- TODO: iOS 실제 기기 실행 시 필요한 서명(Signing) 설정 확인 -->

### 3. 실행

```bash
flutter pub get
flutter run
```

## 🛠 기술 스택

버전은 `pubspec.lock` 기준입니다.

- **Framework / Language**: Flutter 3.47.0+ / Dart 3.13.0+
- **Platform**: Android / iOS
- **Architecture**: Feature-first Clean Architecture + MVVM
- **State Management / DI**: Riverpod (`flutter_riverpod` 3.5.0)
- **Routing**: go_router 18.2.1
- **Network**: Dio 5.11.1
- **Login**: Kakao SDK (`kakao_flutter_sdk_user`)

## 📂 프로젝트 구조

```text
lib/
├── main.dart                     # 앱 진입점 (.env 로드, 카카오 SDK 초기화)
├── main_mixing_preview.dart      # 색 조합 연출 단독 미리보기용 진입점
├── app/                          # 앱 전역 설정
│   ├── app.dart                  # MaterialApp 설정
│   ├── navigation/               # 하단 플로팅 네비게이션, 카메라 버튼
│   ├── router/                   # 기능별 라우트를 하나로 합치는 메인 라우터
│   └── theme/                    # AppColors, AppTextStyles, AppTheme 등 디자인 값
├── core/                         # 기능에 종속되지 않는 공통 코드
│   ├── error/                    # 공통 오류 타입 (AppException)
│   ├── network/                  # API Client, 인증 Interceptor, 토큰 갱신
│   ├── storage/                  # 토큰, 로그인 방식 저장
│   ├── utils/                    # 공통 유틸
│   └── widgets/                  # 공통 버튼, 모달, 앱바, 달력
└── features/                     # 기능별 코드
    ├── auth/                     # 스플래시, 로그인, 회원가입, 토큰 관리 (구민)
    ├── mypage/                   # 마이페이지 (구민)
    ├── camera/                   # 카메라, 색 인증 (리야)
    ├── color_draw/               # 오늘의 색 뽑기
    ├── collection/               # 컬렉션 (차밍)
    ├── color_book/               # 컬러 도감, 색 조합 (차밍)
    └── home/                     # 홈 (리야)

features/{기능명}/                 # 기능 하나의 기본 구조 (필요한 폴더만 만듦)
        ├── data/                 # 서버·저장소와 직접 닿는 영역
        │   ├── datasources/      # API, 로컬 저장소 호출
        │   ├── dtos/             # 서버 JSON 구조 모델, JSON 변환
        │   ├── mappers/          # DTO → Entity 변환
        │   └── repositories/     # Repository 인터페이스 구현체
        ├── domain/               # 앱의 핵심 모델과 규칙
        │   ├── entities/         # 앱 내부에서 쓰는 순수 모델
        │   └── repositories/     # 필요한 동작만 정의한 인터페이스
        └── presentation/         # 화면과 화면 상태
            ├── routes/           # 이 기능의 라우트 목록
            ├── states/           # 화면 상태를 담는 불변 클래스
            ├── view_models/      # Riverpod Notifier, 상태 변경 로직
            ├── views/            # 전체 화면 위젯
            └── widgets/          # 이 기능 안에서만 쓰는 UI 조각
```

```text
assets/
├── app_icon/                     # 앱 아이콘 원본
├── fonts/                        # 폰트 파일 (pubspec.yaml의 fonts에 등록)
├── icons/                        # 아이콘
├── images/                       # 이미지
└── splash/                       # 네이티브 스플래시 로고
```

### 데이터 흐름

기본 흐름은 아래와 같습니다. UseCase는 아직 쓰지 않고, ViewModel이 Repository를 바로 호출합니다. 여러 Repository를 묶거나 별도 규칙이 생기면 그때 `domain/usecases/` 폴더를 만들어 추가합니다.

```text
사용자 입력 → View → ViewModel → Repository → DataSource → API
API 응답   → DTO → Entity (Mapper 또는 DTO의 toEntity) → State → View
```

Repository는 `domain/repositories/`에 인터페이스, `data/repositories/`에 구현체(`~RepositoryImpl`)를 둡니다. 기능마다 실제 구현은 조금씩 다릅니다.

| 기능       | 실제 흐름                                                               | 기본 흐름과 다른 점                                                                                                                        |
| ---------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| auth       | ViewModel → Repository → DataSource → DTO → Mapper → Entity             | 없음. 카카오 SDK도 DataSource로 감쌈                                                                                                       |
| mypage     | ViewModel → Repository → DataSource → DTO → Entity                      | DTO → Entity 변환을 Repository에서 함                                                                                                      |
| home       | ViewModel → Repository → DataSource → 다른 기능의 Repository·DataSource | 자체 API 없이 DataSource가 auth의 DataSource(닉네임), color_draw·collection의 Repository(오늘 미션, 달력)를 모아 씀                        |
| camera     | View → Repository → DataSource → DTO → Mapper → Entity                  | ViewModel 없이 View가 Repository를 호출함                                                                                                  |
| color_draw | ViewModel → Repository → API(Dio) → DTO → Entity                        | 미션 조회는 DataSource 없이 Repository가 API를 호출함. 하루 1회 뽑기 기록은 View가 로컬 저장소(SharedPreferences) Repository로 직접 처리함 |
| collection | ViewModel → Repository → API(Dio) → Entity                              | 인터페이스·DataSource·DTO 없이 Repository가 API를 호출하고 `Entity.fromJson`으로 변환함. 사진 삭제는 View가 Repository를 호출함            |
| color_book | ViewModel → Repository → API(Dio) → Entity                              | collection과 같음. Repository 파일이 `domain/repositories/`에 있음                                                                         |

<!-- TODO: camera·collection·color_book·color_draw를 기본 흐름에 맞출지 팀에서 결정 -->

<!-- TODO: home·camera는 다른 기능의 ViewModel·Repository를 직접 import함 (인증 성공 후 홈·컬렉션·도감 갱신 등) -->

레이어 규칙과 디자인 값 사용 규칙은 [CONTRIBUTING.md](CONTRIBUTING.md#4-코딩-컨벤션), 레이어별 책임과 코드 예시는 [docs/architecture.md](docs/architecture.md)를 참고하세요.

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
  navigatorKey: rootNavigatorKey,
  initialLocation: '/auth/splash',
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
    ...colorDrawRoutes, // 오늘의 색 뽑기
  ],
);
```

#### 화면 이동

| 메서드                  | 동작                                         | 사용하는 경우                                                 |
| ----------------------- | -------------------------------------------- | ------------------------------------------------------------- |
| `context.go('/경로')`   | 해당 경로로 이동하면서 화면 스택을 새로 구성 | 탭 전환, 로그인 후 홈으로 이동처럼 뒤로 돌아갈 필요가 없을 때 |
| `context.push('/경로')` | 현재 화면 위에 새 화면을 쌓음                | 목록에서 상세로 이동처럼 뒤로 돌아와야 할 때                  |
| `context.pop()`         | 현재 화면을 닫고 이전 화면으로 돌아감        | 뒤로 가기, 닫기 버튼                                          |

- `go`로 이동한 화면에서는 이전 화면이 스택에 남지 않으므로 `pop`으로 돌아갈 수 없습니다.
- 돌아갈 화면이 없을 때 `pop`을 호출하면 오류가 나므로, 필요하면 `context.canPop()`으로 먼저 확인합니다.
- 화면 이동은 View에서 처리하고, ViewModel에서는 호출하지 않습니다.

## 📱 화면 목록

| 화면 이름              | View                  | 담당자 |
| ---------------------- | --------------------- | ------ |
| 스플래시               | SplashView            | 구민   |
| 로그인                 | LoginView             | 구민   |
| 회원가입 / 닉네임 설정 | SignUpView            | 구민   |
| 마이페이지             | MypageView            | 구민   |
| 오늘의 색 뽑기         | TodayColorDrawView    | 리야   |
| 홈                     | HomeView              | 리야   |
| 카메라 인증            | ColorVerificationView | 리야   |
| 컬렉션                 | CollectionView        | 차밍   |
| 컬러 도감              | ColorBookView         | 차밍   |
| 색 상세                | ColorDetailView       | 차밍   |
| 색 조합                | ColorMixingView       | 차밍   |

## 🔄 화면 플로우

```text
스플래시
├── 로그인 ── 회원가입 / 닉네임 설정
├── 오늘의 색 뽑기
└── 메인 (플로팅 네비게이션)
    ├── 홈
    ├── 컬렉션
    ├── 도감 ── 색 상세, 색 조합
    ├── 마이페이지
    └── 카메라 (네비게이션 옆 버튼, 전체 화면) ── 색 인증 결과
```

## 🤝 협업 규칙

브랜치 전략, 커밋 메시지·네이밍 규칙, PR 규칙, PR 전 확인할 명령은 [CONTRIBUTING.md](CONTRIBUTING.md)를 참고하세요.
