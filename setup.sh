#!/bin/bash
set -e

# 1. Create Workspace
mkdir -p ~/esp32_dev && cd ~/esp32_dev
export DEV_HOME=$HOME/esp32_dev

echo "--- Installing System Dependencies ---"
sudo apt-get update
sudo apt-get install -y git curl libfuse2  # libfuse2 is required for AppImages on Ubuntu

echo "--- Downloading Neovim (AppImage) ---"
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage
chmod u+x nvim-linux-x86_64.appimage
mkdir -p ./bin
mv nvim-linux-x86_64.appimage ./bin/nvim

echo "--- Setting up MicroPython Environment ---"
# Use system python to create a venv for tools
python3 -m venv ./venv
source ./venv/bin/activate
pip install --upgrade pip
pip install esptool mpremote pynvim

echo "--- Downloading ESP32-C6 Firmware ---"
mkdir -p ./firmware
# Replace this URL with the latest ESP32_GENERIC_C6 firmware link from micropython.org
curl -L https://micropython.org/resources/firmware/ESP32_GENERIC_C6-20260406-v1.28.0.bin -o ./firmware/esp32c6.bin


echo "--- Cloning Your Neovim Config ---"
mkdir -p ./config
git clone https://github.com/ActionHDYT/nvim-config.git ./config/nvim

echo "--- Pre-installing Neovim Plugins ---"
# Headless plugin sync (works if using lazy.nvim)
XDG_CONFIG_HOME=$DEV_HOME/config ./bin/nvim --headless "+Lazy! sync" +qa

echo "--- Creating Shortcut ---"
cat <<EOF > start_dev.sh
#!/bin/bash
source $DEV_HOME/venv/bin/activate
export XDG_CONFIG_HOME=$DEV_HOME/config
export PATH="$DEV_ROOT/bin:\$PATH"
nvim .
EOF
chmod +x start_dev.sh

echo "------------------------------------------------"
echo "SETUP COMPLETE!"
echo "Connect your ESP32-C6 and run: ./start_dev.sh"
echo "To flash: esptool.py --chip esp32c6 write_flash 0 firmware/esp32c6.bin"
echo "------------------------------------------------"
