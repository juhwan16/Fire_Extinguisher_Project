# Smart Extinguisher Project — Integrated Baseline

Flutter 클라이언트와 Node.js 서버를 한 저장소에 둔 **소화기 관리 앱 초기 통합 버전**입니다.

## Scope

- 로그인 화면에서 시작하는 Flutter 앱
- HTTP 통신과 로그인 토큰 저장을 위한 의존성 구성
- Bluetooth, 권한 요청, 이미지 선택을 위한 모바일 패키지 구성
- Express, MongoDB, JWT, Multer 기반 서버 코드 포함

## Tech stack

- Flutter / Dart
- Node.js / Express
- MongoDB / Mongoose
- JWT, bcrypt, Multer
- flutter_blue_plus, image_picker, shared_preferences

## Run locally

Flutter 앱과 서버는 각각 의존성을 설치해 실행합니다.

```bash
flutter pub get
flutter run
```

```bash
npm install
node server.js
```

The server requires local environment values for MongoDB and JWT configuration.

## Repository relationship

This is an early integrated baseline. The later mobile-focused snapshots are kept separately in [smart_extinguisher_app](https://github.com/juhwan16/smart_extinguisher_app) and [forApk](https://github.com/juhwan16/forApk). They are retained as project history rather than silently merged or deleted.

## Status

Prototype / learning project. Before deployment, complete the backend resource handlers, validate Bluetooth permissions on physical devices, and keep all credentials outside Git.
