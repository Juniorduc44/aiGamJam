#!/usr/bin/env bash
# Debian 13 amd64, existing NVIDIA kernel driver. No root or package installation.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
root=$PWD/.verification
dest=$root/graphics
version=620.85.02
[[ $(dpkg --print-architecture) == amd64 && $(cat /etc/debian_version) == 13* ]] || { echo 'Expected Debian 13 amd64'; exit 2; }
[[ $(nvidia-smi -i 0 --query-gpu=driver_version --format=csv,noheader) == "$version" ]] || { echo "Expected NVIDIA $version"; exit 2; }
[[ ! -e "$dest" ]] || { echo "Preserving existing runtime: $dest"; exit 2; }
mkdir -p "$root"
stage=$(mktemp -d "$root/build.XXXXXXXX")
echo "Private staging directory $stage"
cd "$stage"
mkdir -p runtime/{lib,x11} lists/partial
fetch() {
    curl --proto '=https' --proto-redir '=https' -fsSL --max-time 600 --retry 2 "$1" -o "$2"
    echo "$3  $2" | sha256sum -c -
}
fetch "https://download.nvidia.com/XFree86/Linux-x86_64/$version/NVIDIA-Linux-x86_64-$version-no-compat32.run" driver.run 71fb23fadfbfd219d6eab943fe1f8576605278ab88256bb4e4fdb2d34ef4a81e
sh driver.run --extract-only --target runtime/nvidia
fetch https://github.com/VirtualGL/virtualgl/releases/download/3.1.5/virtualgl_3.1.5_amd64.deb vgl.deb df3f7788ce41b182a47c0d298e5cd6d2d63579522cb41825970b7726e825485e
dpkg-deb -x vgl.deb runtime/vgl
echo 'deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] https://deb.debian.org/debian trixie main' > sources.list
cat > apt.conf <<CONFIG
Dir::Etc::sourcelist "$stage/sources.list";
Dir::Etc::sourceparts "-";
Dir::State::lists "$stage/lists";
Dir::Cache "$stage";
Acquire::Languages "none";
#clear APT::Update::Post-Invoke;
#clear APT::Update::Post-Invoke-Success;
CONFIG
apt-get -c "$stage/apt.conf" update
apt-get -c "$stage/apt.conf" download xvfb xserver-common x11-xkb-utils xkb-data xdotool xauth \
    libxdo3 libx11-6 libx11-xcb1 libxau6 libxcb1 libxdmcp6 libxext6 libxfont2 libfontenc1 \
    libxi6 libxfixes3 libxrender1 libxrandr2 libxinerama1 libxcursor1 libxtst6 libxkbfile1 \
    libxkbcommon0 libunwind8 libpixman-1-0
for file in *.deb; do
    if [[ "$file" != vgl.deb ]]; then dpkg-deb -x "$file" runtime/x11; fi
done
cd runtime
for file in nvidia/lib*nvidia*.so."$version"; do ln -s "../$file" "lib/${file#nvidia/}"; done
for api in GLX EGL; do ln -s "lib${api}_nvidia.so.$version" "lib/lib${api}_nvidia.so.0"; done
# Debian's Xvfb looks for xkbcomp in /usr/bin. Relocate just that directory
# in a private copy, run only from the extracted package root.
python3 - <<'PY'
from pathlib import Path
src = Path('x11/usr/bin/Xvfb').read_bytes()
if src.count(b'/usr/bin\0') != 1:
    raise SystemExit('Review Xvfb compiler path before using this package version')
Path('x11/Xvfb').write_bytes(src.replace(b'/usr/bin\0', b'usr/bin\0\0'))
PY
chmod 700 x11/Xvfb
cd "$stage"
mv -T runtime "$dest"
echo "Runtime at $dest. Run bash _tools/gpu_lab.sh input before use."
