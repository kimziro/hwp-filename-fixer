<div align="center">
  <img src="Assets/AppIcon/HWPFilenameFixer_1024.png" width="160" alt="HWP Filename Fixer 아이콘">
  <h1>HWP Filename Fixer</h1>
  <p>깨진 한글 HWP/HWPX 파일명을 복구하는 macOS 메뉴 막대 앱</p>
  <p>
    <a href="README.md">English</a>
    ·
    <a href="https://github.com/kimziro/hwp-filename-fixer/releases/latest">다운로드</a>
  </p>
</div>

## 어떤 문제를 해결하나요?

운영체제, 클라우드 저장소, 압축 프로그램 사이에서 파일을 옮기다 보면
한글 파일명이 자음과 모음으로 분리되는 경우가 있습니다.

```text
ㄱㅗㅏㅈㅔ.hwp  ->  과제.hwp
ㅇㅗㅣㄴㅉㅗㄱ.hwpx  ->  왼쪽.hwpx
```

HWP Filename Fixer는 사용자가 직접 선택한 폴더를 감시하고 `.hwp`,
`.hwpx` 일반 파일의 이름을 복구합니다. 문서 내용은 수정하지 않습니다.

## 주요 기능

- 여러 폴더 동시 감시
- 분리되거나 섞여 있는 한글 자모 복구
- 기본값은 수정 전 확인
- 선택 가능한 자동 수정
- 최근 변경 되돌리기
- 하위 폴더 검사
- 메뉴 막대 상주 및 로그인 시 자동 실행
- 같은 이름의 파일이 있을 때 충돌 방지
- 통계 수집, 광고, 네트워크 통신 없음

## 지원 환경

- macOS 26 이상
- Apple Silicon Mac
- 앱 화면은 한국어로 제공됩니다

현재 바이너리는 macOS 27.0 beta에서 테스트했습니다.

## 설치 방법

1. [Releases](https://github.com/kimziro/hwp-filename-fixer/releases)에서
   `HWP-Filename-Fixer-v2.0.0.zip`을 다운로드합니다.
2. 압축을 풀고 `HWP Filename Fixer.app`을 `응용 프로그램` 폴더로 옮깁니다.
3. 앱을 마우스 오른쪽 버튼으로 클릭하고 **열기**를 선택합니다.
4. 감시할 폴더를 추가하고 자동 감시를 켭니다.

이 배포본은 ad-hoc 코드 서명되어 있으며 Apple 공증을 받지 않았습니다.
앱 실행을 시도한 뒤에도 Gatekeeper가 차단한다면:

1. **시스템 설정**을 엽니다.
2. **개인정보 보호 및 보안**의 아래쪽 **보안** 항목으로 이동합니다.
3. HWP Filename Fixer 차단 메시지 옆의 **그래도 열기**를 누릅니다.
4. 다시 **열기**를 누르고 요청하면 Mac 로그인 암호를 입력합니다.

Gatekeeper나 SIP를 시스템 전체에서 비활성화하지 마세요. 자세한 내용은
[Apple 공식 안내](https://support.apple.com/ko-kr/guide/mac-help/mh40616/mac)를
참고하세요.

## 개인정보 보호

앱은 Mac 내부에서만 작동하며 네트워크 통신 코드가 없습니다. macOS 폴더
선택 창에서 사용자가 직접 지정한 폴더에만 접근합니다.

폴더 접근 유지와 되돌리기 기능을 위해 다음 정보를 Mac 내부에 저장합니다.

- 앱 환경설정의 security-scoped 폴더 북마크
- `~/Library/Application Support/HWP Filename Fixer/history.json`에 최근
  원본 및 변경 파일 경로

파일명, 경로, 문서 내용, 계정 정보는 외부로 전송되지 않습니다.

설정과 기록을 완전히 삭제하려면:

```bash
rm -rf "$HOME/Library/Application Support/HWP Filename Fixer"
defaults delete io.github.kimziro.HWPFilenameFixer
```

## 빌드

UI 앱 빌드에는 전체 Xcode 설치가 필요합니다.

```bash
./scripts/run_tests.command
./scripts/build_app.command
```

SwiftUI, AppKit, Foundation, ServiceManagement만 사용하며 외부 의존성은
없습니다.

## 파일 검증

각 릴리스의 `SHA256SUMS.txt`를 다음과 같이 확인할 수 있습니다.

```bash
shasum -a 256 -c SHA256SUMS.txt
```

## 라이선스

[MIT](LICENSE)
