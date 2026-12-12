#!/usr/bin/env bash
cd "$(dirname "$0")/.viewer"

# 1. Detect Real Python (filter out WindowsApps dummy stub)
PYTHON_BIN=""

if command -v py > /dev/null 2>&1 && py -c "import sys" > /dev/null 2>&1; then
  PYTHON_BIN="py"
elif command -v python3 > /dev/null 2>&1 && python3 -c "import sys" > /dev/null 2>&1; then
  PYTHON_BIN="python3"
elif command -v python > /dev/null 2>&1 && python -c "import sys" > /dev/null 2>&1; then
  PYTHON_BIN="python"
else
  # Direct scan in Windows AppData (for Git Bash on Windows)
  for cand in "$LOCALAPPDATA/Python/pythoncore"*/python.exe "$LOCALAPPDATA/Programs/Python/Python"*/python.exe /c/Python*/python.exe; do
    if [ -f "$cand" ]; then
      PYTHON_BIN="$cand"
      break
    fi
  done
fi

if [ -z "$PYTHON_BIN" ]; then
  echo ""
  echo "======================================================================"
  echo "[CodeMemory Error] Real Python was not found in PATH."
  echo "Windows is intercepting with the dummy Microsoft Store shortcut."
  echo ""
  echo "HOW TO FIX:"
  echo "1. In Windows: Settings -> Apps -> Advanced app settings -> App execution aliases"
  echo "   Turn OFF 'python.exe' and 'python3.exe'."
  echo "2. Re-open terminal or reinstall Python with '[x] Add python.exe to PATH'."
  echo "======================================================================"
  echo ""
  read -p "Press Enter to exit..."
  exit 1
fi

# 2. Check and auto-install mkdocs-material (force pure-Python mode)
export PYYAML_FORCE_LIBYAML=0
if ! "$PYTHON_BIN" -m mkdocs --version &> /dev/null; then
  echo "[CodeMemory] 'mkdocs-material' is not installed."
  echo "[CodeMemory] Installing documentation dependencies automatically via pip..."
  "$PYTHON_BIN" -m pip uninstall -y pyyaml-pure > /dev/null 2>&1
  "$PYTHON_BIN" -m pip install mkdocs-material
fi

# 3. Sync notes (also writes port.txt + dev_addr from codememory.config.json) and launch viewer
"$PYTHON_BIN" sync.py
PORT=8000
if [ -f port.txt ]; then PORT=$(cat port.txt); fi
if command -v xdg-open > /dev/null; then
  xdg-open "http://localhost:$PORT" &
elif command -v open > /dev/null; then
  open "http://localhost:$PORT" &
elif command -v start > /dev/null; then
  start "http://localhost:$PORT" &
fi
"$PYTHON_BIN" -m mkdocs serve
if [ $? -ne 0 ]; then
  echo ""
  echo "[CodeMemory] Viewer encountered an error and stopped."
  read -p "Press Enter to exit..."
fi
