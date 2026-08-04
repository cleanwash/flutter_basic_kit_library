# flutter_basic_kit_library

*Read this in other languages: [English](README.md)*

Flutter/Dart 프로젝트를 새로 시작할 때 반복적으로 붙이는 기본 UI 위젯과 앱 스캐폴딩(라우팅, DI, 네트워킹, 모델 코드 생성) 관련 패키지들을 한 번에 모아둔 스타터 킷입니다. 이 라이브러리를 추가하면 아래 패키지들이 함께 설치됩니다.

## 포함된 패키지

### UI
- `cupertino_icons` — iOS 스타일 아이콘
- `curved_navigation_bar` — 곡선형 하단 내비게이션 바
- `google_fonts` — Google Fonts 연동

### 앱 구조 / 상태 관리
- `go_router` — 선언형 라우팅
- `provider` — 상태 관리
- `get_it` — 서비스 로케이터
- `injectable` — `get_it` 기반 의존성 주입 코드 생성

### 네트워킹 / 모델
- `dio` — HTTP 클라이언트
- `retrofit` — `dio` 기반 타입 세이프 REST 클라이언트 어노테이션
- `freezed_annotation` — 불변 모델(freezed) 어노테이션
- `json_annotation` — JSON 직렬화 어노테이션

> `freezed`, `json_serializable`, `retrofit_generator`, `injectable_generator`, `build_runner`, `flutter_native_splash`는 코드 생성/빌드 시에만 필요한 개발 도구라 `dev_dependencies`로 포함되어 있습니다. **이 라이브러리를 설치한다고 자동으로 코드 생성이 되는 것은 아니며**, 이 도구들로 만드는 모델/API 클라이언트/DI 코드는 이 라이브러리를 사용하는 프로젝트에서 직접 작성하고, 각자의 프로젝트에 `build_runner` 등을 `dev_dependencies`로 추가한 뒤 아래처럼 실행해야 합니다.

```bash
dart run build_runner build --delete-conflicting-outputs
```

## 설치

```yaml
dependencies:
  flutter_basic_kit_library: ^0.0.5
```

```bash
flutter pub get
```

> `flutter pub get`만 해도 번들된 패키지들은 바로 import해서 쓸 수 있지만, `pubspec.yaml`엔 이 한 줄만 보이고 개별 패키지 이름은 안 적힙니다. 실제로 뭐가 깔려있는지 `pubspec.yaml`에 명시적으로 남기고 싶다면 `init` 명령을 한 번 실행하세요.
>
> ```bash
> dart run flutter_basic_kit_library:init
> ```
>
> 또는 `dart pub global activate flutter_basic_kit_library`로 전역 설치한 뒤 `basic_kit init`으로도 동일하게 동작합니다. `pubspec.yaml`만 수정할 뿐, `lib/` 코드는 건드리지 않습니다.

## 사용 예시

```dart
import 'package:flutter_basic_kit_library/flutter_basic_kit_library.dart';

void main() {
  const calculator = Calculator();
  final result = calculator.addOne(1); // 2
}
```

실행 가능한 예제는 `example/main.dart`를 참고하세요. 이 패키지의 실질적인 가치는 위에 나열된 번들 의존성 자체입니다 — `pubspec.yaml`에 추가하는 순간 `go_router`, `provider`, `get_it`, `dio` 등을 하나씩 추가할 필요 없이 바로 쓸 수 있습니다.

## 언제 쓰면 좋은가

- 매번 새 프로젝트를 만들 때마다 라우팅(go_router), DI(get_it/injectable), 네트워킹(dio/retrofit) 관련 패키지를 하나하나 추가하는 게 번거로울 때
- cleanwash 계열 프로젝트에서 UI/구조 컨벤션을 통일하고 싶을 때

## 버전 관리

이 패키지는 [Semantic Versioning](https://semver.org/lang/ko/)을 따릅니다.

- `MAJOR`: 기존 사용 방식과 호환되지 않는 변경(포함된 패키지의 breaking change 반영 등)
- `MINOR`: 하위 호환을 유지하며 새 패키지 추가/기능 추가
- `PATCH`: 버그 수정, 포함된 패키지의 마이너 버전 업데이트

버전별 변경 사항은 [CHANGELOG.md](CHANGELOG.md)를 참고하세요.

## Additional information

- 저장소: https://github.com/cleanwash/flutter_basic_kit_library
- 이슈/버그 제보: [GitHub Issues](https://github.com/cleanwash/flutter_basic_kit_library/issues)
