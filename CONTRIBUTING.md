# Contributing Guide

물듦 Frontend(Flutter) 레포의 협업 규칙입니다. 실행 환경 설정, 프로젝트 구조, 라우팅 규칙은 [README.md](README.md)를 참고하세요.

## 1. 브랜치 전략

- `main` : 제출용 브랜치
- `develop` : 개발 통합 브랜치
- 작업 브랜치 : `develop`에서 분기해 작업한 뒤 PR로 `develop`에 합칩니다.

## 2. 브랜치 네이밍 규칙

- 형식: `타입/작업명`
- 작업명은 `kebab-case`로 작성합니다.

| 브랜치            | 용도              | 예시                         |
| ----------------- | ----------------- | ---------------------------- |
| `feat/작업명`     | 새로운 기능 개발  | `feat/floating-navigation`   |
| `fix/작업명`      | 버그 수정         | `fix/login-token-refresh`    |
| `refactor/작업명` | 리팩토링          | `refactor/feature-structure` |
| `design/작업명`   | UI 디자인 변경    | `design/home-card`           |
| `docs/작업명`     | 문서 수정         | `docs/readme`                |
| `chore/작업명`    | 빌드 및 설정 변경 | `chore/design-system-theme`  |

## 3. 커밋 컨벤션

- 형식: `타입: 작업 내용 (#이슈번호)`
- 커밋 메시지 끝에 관련 이슈 번호를 붙입니다.
- 타입 목록은 [README의 Commit Message](README.md#-commit-message)와 같습니다.

```text
feat: 컬렉션 목록 화면 구현 (#12)
fix: 컬러 도감 색상 표시 오류 수정 (#15)
```

## 4. 코딩 컨벤션

### 네이밍

[README의 Code Naming](README.md#-code-naming) 규칙을 따릅니다. 추가로,

- 디렉터리 이름도 파일과 같이 `snake_case`로 작성합니다.
- 화면 위젯은 `~View`, 상태 클래스는 `~State`, 상태 변경 로직은 `~ViewModel`로 끝냅니다.

### 파일 및 디렉터리 구조

- 기능 코드는 `lib/features/{기능명}/` 아래에 `data` / `domain` / `presentation`으로 나눠 둡니다.
- 여러 기능에서 함께 쓰는 코드는 `lib/core/`에, 앱 전역 설정(라우터, 테마)은 `lib/app/`에 둡니다.
- 한 기능 안에서만 쓰는 위젯은 그 기능의 `presentation/widgets/`에 두고, 두 곳 이상에서 쓰게 되면 `core/widgets/`로 옮깁니다.
- 라우트는 자기 기능의 `presentation/routes/{기능명}_routes.dart`에만 추가하고, 메인 라우터(`lib/app/router/app_router.dart`)에서 합칩니다.
- View는 API를 직접 호출하지 않고 ViewModel에만 요청합니다. DTO는 `data` 안에서만 사용합니다.
- 색상·글자 스타일·모서리·여백·그림자 값은 `lib/app/theme/`에 정의된 이름(`AppColors`, `AppGradients`, `AppTextStyles`, `AppRadius`, `AppLayout`, `AppShadows`)을 사용하고, 화면에 `Color(0xFF...)`나 글자 크기를 직접 적지 않습니다.
- 이미지·아이콘·폰트는 `assets/` 아래 해당 폴더에 넣고 `pubspec.yaml`에 등록합니다.

### 코드 포맷팅

- 포맷은 `dart format` 기본 설정을 따릅니다.
- 린트는 `analysis_options.yaml`의 `flutter_lints` 규칙을 따릅니다.
- PR을 올리기 전에 아래 명령을 통과시킵니다.

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## 5. Issue 작성 규칙

- 작업 시작 전 Issue를 먼저 생성하고, 그 번호를 브랜치 작업과 커밋에 사용합니다.
- 작업 종류에 맞는 템플릿을 선택합니다. 제목 머리말은 템플릿에 들어 있습니다.

| 템플릿                 | 제목 머리말  | 용도                                  |
| ---------------------- | ------------ | ------------------------------------- |
| ✨ 기능 추가           | `[Feat]`     | 새로운 기능 구현                      |
| 🐛 버그 수정           | `[Fix]`      | 오류 제보 및 수정                     |
| 🎨 UI 변경             | `[UI]`       | 화면 구현 및 디자인 수정              |
| ♻️ 리팩토링            | `[Refactor]` | 코드 구조 및 유지보수성 개선          |
| 📝 문서·설정·기타 변경 | `[Chore]`    | 문서 작성, 프로젝트 설정 및 기타 작업 |

- 담당자(Assignees)와 Label을 설정합니다.
- 작업 내용은 체크리스트로 작성합니다.

## 6. Pull Request 규칙

- 작업 브랜치에서 `develop`으로 PR을 생성합니다.
- PR 생성 전 `develop`의 최신 내용을 반영하고, 충돌(Conflict)을 해결한 상태로 올립니다.
- PR 템플릿에 맞춰 작성합니다.
  - 관련 이슈는 `Closes #이슈번호`로 연결합니다.
  - 작업 내용과 확인한 항목, 제한 사항(API 미연결, 임시 데이터 등)을 적습니다.
  - UI가 바뀌면 스크린샷이나 영상을 첨부합니다.
- PR을 열면 작성자가 담당자로, 나머지 팀원이 리뷰어로 자동 지정됩니다.
- 최소 1명 이상의 팀원에게 리뷰를 받은 뒤 Merge합니다.

## 7. 협업 시 주의사항

- `main`, `develop` 브랜치에 직접 Push하지 않습니다.
- 작업 시작 전 `develop`의 최신 코드를 반영합니다.
- 논리적으로 독립적인 단위로 Commit합니다.
- Merge 전 포맷·분석·테스트(`dart format`, `flutter analyze`, `flutter test`)를 통과시킵니다.
- `.env`처럼 민감한 값이 들어 있는 파일은 커밋하지 않습니다.
- `pubspec.yaml`, `lib/app/router/`, `lib/app/theme/`처럼 함께 쓰는 파일을 수정할 때는 팀에 먼저 공유합니다.
