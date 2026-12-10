#!/bin/bash
set -euo pipefail

repo=san1011/dandanfit-booking-test
filename=dandanfit-pilot.apk
package=kr.dandanfit.booking.pilot
signer=38f6e0fc79eddbd90b251249184fc723a45a3c5153842adb8f423b3bd2dcf2e6
apk=${1:?Usage: publish.sh signed.apk}

certificate=$(apksigner verify --print-certs "$apk" | sed -n 's/^Signer #1 certificate SHA-256 digest: //p')
if [[ "$certificate" != "$signer" ]]; then
  echo "테스트 앱 서명이 일치하지 않습니다." >&2
  exit 1
fi
metadata=$(aapt dump badging "$apk" | sed -n '/^package: /p')
field() { sed -n "s/.* $1='\([^']*\)'.*/\1/p" <<< "$metadata"; }
code=$(field versionCode)
version=$(field versionName)
if [[ "$(field name)" != "$package" || ! "$code" =~ ^[1-9][0-9]*$ || -z "$version" ]]; then
  echo "예약 테스트 APK의 패키지명과 버전 코드를 확인하세요." >&2
  exit 1
fi
tag="android-$code"
newest=$(gh api --paginate "repos/$repo/releases?per_page=100" --jq '.[] | select(.draft==false) | .tag_name' | sed -n 's/^android-\([0-9][0-9]*\)$/\1/p' | sort -nr | sed -n '1p')
if (( code <= ${newest:-0} )); then
  echo "배포한 버전 코드보다 큰 값이 필요합니다 (최종 $newest)." >&2
  exit 1
fi

scratch=$(mktemp -d)
trap 'rm -f "$scratch/$filename" "$scratch/check/$filename"; rmdir "$scratch/check" "$scratch" 2>/dev/null || true' EXIT
cp "$apk" "$scratch/$filename"
mkdir "$scratch/check"
if ! gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  gh release create "$tag" --repo "$repo" --target main --draft --title "단단핏 예약 테스트 $version (빌드 $code)" --notes "갤럭시탭 설치용 APK · 버전 $version · 빌드 $code"
fi
[[ "$(gh release view "$tag" --repo "$repo" --json isDraft --jq '.isDraft')" == true ]]
gh release upload "$tag" "$scratch/$filename" --repo "$repo" --clobber
gh release download "$tag" --repo "$repo" --pattern "$filename" --dir "$scratch/check"
cmp "$scratch/$filename" "$scratch/check/$filename"
gh release edit "$tag" --repo "$repo" --draft=false --latest
