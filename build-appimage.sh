#!/bin/sh
# Build on Linux for the current architecture. See README for prerequisites.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$root"
python=${PYTHON:-python3}
tool=${APPIMAGETOOL:-appimagetool}
command -v "$tool" >/dev/null 2>&1 || { echo "Install appimagetool or set APPIMAGETOOL to its path." >&2; exit 1; }
"$python" -c 'import PyInstaller, zstandard, tkinter' 2>/dev/null || {
    echo "Python needs tkinter, PyInstaller and zstandard. See README.md for setup." >&2
    exit 1
}

appdir="$root/build/GameFormatConverter.AppDir"
mkdir -p "$appdir/usr/bin" "$root/dist"
"$python" -m PyInstaller --noconfirm --clean --onedir --name game-format-converter \
    --distpath "$appdir/usr/bin" --workpath "$root/build/pyinstaller" \
    --specpath "$root/build" --hidden-import zstandard.backend_c "$root/CHD_Manager.pyw"
cp "$root/assets/game-format-converter.png" "$appdir/game-format-converter.png"
cp "$root/LICENSE" "$root/THIRD_PARTY_NOTICES.txt" "$appdir/"
cat > "$appdir/game-format-converter.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Game Format Converter
Comment=Convert game disc images and files
Exec=game-format-converter %F
Icon=game-format-converter
Categories=Utility;
Terminal=false
EOF
cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
exec "$(dirname "$(readlink -f "$0")")/usr/bin/game-format-converter/game-format-converter" "$@"
EOF
chmod +x "$appdir/AppRun"
version=$("$python" -c 'import re; print(re.search(r"^APP_VER = \"([^\"]+)\"", open("CHD_Manager.pyw", encoding="utf-8").read(), re.M).group(1))')
arch=$(uname -m)
output="$root/dist/Game-Format-Converter-$version-$arch.AppImage"
ARCH="$arch" APPIMAGE_EXTRACT_AND_RUN=1 "$tool" "$appdir" "$output"
chmod +x "$output"
echo "Built $output"
