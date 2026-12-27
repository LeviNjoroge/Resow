#!/usr/bin/env bash
# Checks a finished APK and prints the block that puts it on the website: apk_block.sh FILE VERSION
set -euo pipefail
file=$1 version=$2
tools=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
bytes=$(wc -c < "$file")
[ "$bytes" -le $((25 * 1024 * 1024)) ] || { echo "Over 25 MiB, which Cloudflare refuses" >&2; exit 1; }
certs=$("$tools/apksigner" verify --print-certs "$file" 2>/dev/null)
! grep -q 'CN=Android Debug' <<< "$certs" || { echo "Signed with a debug key" >&2; exit 1; }
about=$("$tools/aapt2" dump badging "$file")
grep -q "^package: name='tech.lensor.resow' .*versionName='$version'" <<< "$about" || { echo "Not Resow $version" >&2; exit 1; }
signer=$(sed -n 's/^Signer #1 certificate SHA-256 digest: //p' <<< "$certs" | tr a-f A-F | sed 's/../&:/g; s/:$//')
[ ${#signer} = 95 ] || { echo "No signature found" >&2; exit 1; }
cat <<X
  apk: {
    version: '$version', bytes: $bytes,
    sha256: '$(sha256sum "$file" | cut -d' ' -f1)',
    signer: '$signer',
    from: 'https://github.com/LeviNjoroge/Resow/releases/download/android-$version/resow-$version.apk',
  },
X
