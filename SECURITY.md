# 보안 안내

## 데이터 접근

HWP Filename Fixer에는 네트워크 통신 코드가 없습니다. macOS 폴더 선택
창에서 사용자가 직접 선택한 폴더에만 접근하며, 일반 `.hwp`, `.hwpx`
파일의 이름만 변경합니다. 문서 내용은 수정하지 않습니다.

앱은 지속적인 폴더 접근을 위한 security-scoped 북마크를 환경설정에
저장하고, 되돌리기 기능을 위한 최근 파일 경로를 다음 위치에 저장합니다.

```text
~/Library/Application Support/HWP Filename Fixer/history.json
```

## 취약점 제보

공개 GitHub 이슈에 개인 파일명, 실제 로컬 경로, 문서 또는 개인정보가
포함된 화면 캡처를 첨부하지 마세요. 재현할 때는 임의의 예시 파일명을
사용해 주세요.

## 배포 파일 서명

현재 바이너리는 ad-hoc 코드 서명되어 있으며 Apple 공증을 받지
않았습니다. 앱을 열기 전에 릴리스에 포함된 `SHA256SUMS.txt`로 배포 ZIP을
검증하세요.
