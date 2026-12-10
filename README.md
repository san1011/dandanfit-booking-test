# 단단핏 예약 테스트 앱

갤럭시탭에서 아래 링크를 열면 최신 APK를 받습니다. 다음 테스트 때도 같은 링크를 사용하세요.

**[최신 테스트 APK 다운로드](https://github.com/san1011/dandanfit-booking-test/releases/latest/download/dandanfit-pilot.apk)**

처음에는 내려받은 파일을 열어 **설치**를 누릅니다. 이미 설치되어 있다면 같은 방식으로 파일을 열어 **업데이트**를 누릅니다. 테스트 계정은 별도로 전달합니다.

## 새 버전 배포

같은 Android 패키지명과 테스트 서명 키로 빌드하고 `versionCode`를 올립니다. GitHub CLI에 배포 권한이 있는 계정으로 로그인하고, Android SDK Build Tools의 `aapt`와 `apksigner`를 PATH에 추가한 후 다음 명령을 실행합니다.

```sh
./publish.sh /path/to/signed.apk
```

스크립트는 패키지명, 서명, 버전 코드를 확인하고 초안에 올린 APK를 다시 받아 비교합니다. 검증한 릴리스를 최신으로 지정하면 위 링크가 새 APK로 연결됩니다.
