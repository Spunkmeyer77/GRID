#!/bin/bash
# Packs a Release build into dist/GRID-<version>-Linux-x86_64.tar.gz (with an install script)
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(sed -nE 's/^project\(GRID VERSION ([0-9.]+)\).*/\1/p' CMakeLists.txt)
ART="${ART:-build/GRID_artefacts/Release}"
NAME="GRID-$VERSION-Linux-$(uname -m)"
STAGE="dist/$NAME"

rm -rf "$STAGE" && mkdir -p "$STAGE"
cp -R "$ART/VST3/GRID.vst3"   "$STAGE/"
cp -R "$ART/LV2/GRID.lv2"     "$STAGE/"

cat > "$STAGE/install.sh" <<'EOS'
#!/bin/bash
# Installs GRID for the current user (no root needed).
set -e
cd "$(dirname "$0")"
mkdir -p ~/.vst3 ~/.lv2
rm -rf ~/.vst3/"GRID.vst3" ~/.lv2/"GRID.lv2"
rm -rf ~/.vst3/"TRoss Seq.vst3" ~/.lv2/"TRoss Seq.lv2"   # old name
cp -R "GRID.vst3" ~/.vst3/
cp -R "GRID.lv2"  ~/.lv2/
echo "Installed: ~/.vst3/GRID.vst3, ~/.lv2/GRID.lv2"
echo "Rescan plug-ins in your DAW (Bitwig, Reaper, Ardour...)."
EOS

cat > "$STAGE/uninstall.sh" <<'EOS'
#!/bin/bash
rm -rf ~/.vst3/"GRID.vst3" ~/.lv2/"GRID.lv2"
echo "GRID removed."
EOS
chmod +x "$STAGE/install.sh" "$STAGE/uninstall.sh"

cat > "$STAGE/README.txt" <<EOS
GRID $VERSION - 16-step MIDI drum sequencer - Transistor Labs 2026

Install:    ./install.sh      (VST3 -> ~/.vst3, LV2 -> ~/.lv2)
Uninstall:  ./uninstall.sh
Needs: ALSA, X11, FreeType (standard on desktop distributions).
EOS

tar -C dist -czf "dist/$NAME.tar.gz" "$NAME"
rm -rf "$STAGE"
echo "==> Done: dist/$NAME.tar.gz"
