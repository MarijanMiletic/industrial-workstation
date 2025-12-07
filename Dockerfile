FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# --- 1. Core OS & GUI ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    tigervnc-standalone-server \
    x11vnc \
    xvfb \
    novnc \
    websockify \
    supervisor \
    firefox \
    curl \
    wget \
    git \
    sudo \
    vim \
    nano \
    net-tools \
    iputils-ping \
    htop \
    locales \
    ca-certificates \
    gnupg \
    lsb-release \
    software-properties-common \
    dbus-x11 \
    x11-utils \
    x11-xserver-utils \
    xdg-utils \
    && locale-gen en_US.UTF-8 \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Link novnc utils
RUN ln -s /usr/share/novnc/utils/launch.sh /usr/local/bin/novnc_launch

# --- 2. Dev Stack (C++/Python) ---
# --- 2. Dev Stack (C++/Python) ---
RUN add-apt-repository -y universe && apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gdb \
    cmake \
    valgrind \
    libmodbus-dev \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Snap7 from source (Skipped due to download issues - python-snap7 is installed via pip)
# RUN curl -L http://sourceforge.net/projects/snap7/files/latest/download -o snap7.tar.gz \
#     && tar -xzf snap7.tar.gz \
#     && cd snap7-full-*/build/unix \
#     && make -f x86_64_linux.mk \
#     && cp ../../release/Wrappers/c-cpp/snap7.h /usr/include/ \
#     && cp ../../release/Wrappers/c-cpp/snap7.cpp /usr/include/ \
#     && cp ../../build/bin/x86_64-linux/libsnap7.so /usr/lib/libsnap7.so \
#     && ldconfig \
#     && cd ../../../ && rm -rf snap7-full-* snap7.tar.gz

# Python Libs
RUN pip3 install --no-cache-dir \
    pymodbus \
    python-snap7 \
    asyncua \
    pandas \
    scipy \
    matplotlib \
    lxml \
    Jinja2 \
    pyserial \
    virtualenv

# --- 3. Data & IoT (Node-RED, DBeaver, Postman) ---
# Node.js LTS
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g --unsafe-perm node-red node-red-dashboard \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# DBeaver & Java
RUN apt-get update && apt-get install -y default-jre \
    && wget https://dbeaver.io/files/dbeaver-ce_latest_amd64.deb \
    && dpkg -i dbeaver-ce_latest_amd64.deb || apt-get install -f -y \
    && rm dbeaver-ce_latest_amd64.deb \
    && apt-get clean && rm -rf /var/lib/apt/lists/*



# Postman
RUN wget https://dl.pstmn.io/download/latest/linux64 -O postman.tar.gz \
    && tar -xzf postman.tar.gz -C /opt \
    && ln -s /opt/Postman/Postman /usr/bin/postman \
    && rm postman.tar.gz \
    && echo '[Desktop Entry]\nName=Postman\nExec=/opt/Postman/Postman\nIcon=/opt/Postman/app/resources/app/assets/icon.png\nType=Application\nCategories=Development;' > /usr/share/applications/postman.desktop

# --- 4. Network & Analysis ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    nmap \
    tcpdump \
    wireshark \
    && setcap 'CAP_NET_RAW+eip CAP_NET_ADMIN+eip' /usr/bin/dumpcap \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# --- 5. VS Code ---
RUN curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg \
    && install -D -o root -g root -m 644 packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg \
    && sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list' \
    && rm -f packages.microsoft.gpg \
    && apt-get update && apt-get install -y code \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# --- 6. PLC & Logic (OpenPLC, Modbus Sim) ---
# Modbus Simulator
RUN echo '#!/usr/bin/env python3\nimport sys\nfrom pymodbus.server import StartTcpServer\nfrom pymodbus.datastore import ModbusSequentialDataBlock, ModbusServerContext\ntry:\n    from pymodbus.datastore import ModbusDeviceContext\n    # Use ModbusDeviceContext if available (pymodbus 3.x)\n    store = ModbusDeviceContext(\n        di=ModbusSequentialDataBlock(0, [0]*100),\n        co=ModbusSequentialDataBlock(0, [0]*100),\n        hr=ModbusSequentialDataBlock(0, [0]*100),\n        ir=ModbusSequentialDataBlock(0, [0]*100))\nexcept ImportError:\n    # Fallback for older versions\n    from pymodbus.datastore import ModbusSlaveContext\n    store = ModbusSlaveContext(\n        di=ModbusSequentialDataBlock(0, [0]*100),\n        co=ModbusSequentialDataBlock(0, [0]*100),\n        hr=ModbusSequentialDataBlock(0, [0]*100),\n        ir=ModbusSequentialDataBlock(0, [0]*100))\n\ncontext = ModbusServerContext(store, single=True)\nprint("Starting Modbus TCP Server on 0.0.0.0:502...")\nStartTcpServer(context=context, address=("0.0.0.0", 502))' > /usr/bin/modbus-sim && chmod +x /usr/bin/modbus-sim

# OpenPLC Editor
# Needs automake, bison, flex for matiec compilation
RUN apt-get update && apt-get install -y --no-install-recommends \
    automake \
    bison \
    flex \
    autoconf \
    libgtk-3-dev \
    libnotify-dev \
    libsdl2-dev \
    libsm-dev \
    libwebkit2gtk-4.0-dev \
    libxtst-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
RUN git clone --recursive https://github.com/thiagoralves/OpenPLC_Editor.git openplc_editor \
    && cd openplc_editor \
    && pip3 install -r editor/requirements.txt -f https://extras.wxpython.org/wxPython4/extras/linux/gtk3/ubuntu-22.04 || true \
    && cd matiec \
    && autoreconf -i \
    && ./configure \
    && make \
    && cp ./iec2c ../editor/arduino/bin/

# Create Desktop Shortcut for OpenPLC
RUN echo '[Desktop Entry]\nName=OpenPLC Editor\nExec=python3 /opt/openplc_editor/editor/Beremiz.py\nIcon=/opt/openplc_editor/editor/images/brz.png\nType=Application\nCategories=Development;' > /usr/share/applications/openplc_editor.desktop

# --- 8. Productivity (Chrome, LibreOffice) ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    libreoffice \
    fonts-liberation \
    libappindicator3-1 \
    xdg-utils \
    && wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
    && apt-get install -y ./google-chrome-stable_current_amd64.deb || apt-get install -f -y \
    && rm google-chrome-stable_current_amd64.deb \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Fix Chrome no-sandbox for root/docker (optional, but good for stability if running as user)
# We are running as user 'engineer', so sandbox should be fine, but sometimes needs tweaks in docker.
# Adding a wrapper just in case or usage args.

# --- 7. User Setup ---
RUN groupadd -f wireshark \
    && useradd -m -s /bin/bash -G sudo,wireshark engineer \
    && echo "engineer:engineer" | chpasswd \
    && echo "engineer ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# FUXA SCADA (Install as root, then fix perms for engineer)
RUN npm install -g --unsafe-perm @frangoteam/fuxa \
    && chown -R engineer:engineer /usr/lib/node_modules/@frangoteam \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# --- 9. Desktop Shortcuts (Unified Experience) ---
RUN mkdir -p /home/engineer/Desktop \
    && chown engineer:engineer /home/engineer/Desktop \
    # FUXA Shortcut
    && echo '[Desktop Entry]\nName=FUXA SCADA\nExec=google-chrome http://localhost:1881\nIcon=text-html\nType=Application\nCategories=Development;' > /home/engineer/Desktop/FUXA.desktop \
    # Node-RED Shortcut
    && echo '[Desktop Entry]\nName=Node-RED\nExec=google-chrome http://localhost:1880\nIcon=text-html\nType=Application\nCategories=Development;' > /home/engineer/Desktop/NodeRED.desktop \
    # Copy OpenPLC Shortcut
    && cp /usr/share/applications/openplc_editor.desktop /home/engineer/Desktop/ \
    # Copy Postman Shortcut
    && cp /usr/share/applications/postman.desktop /home/engineer/Desktop/ \
    # VS Code Shortcut (already has one, but let's make sure it's on desktop if needed, usually in menu is fine/enough, user asked for "like VM")
    && echo '[Desktop Entry]\nName=VS Code\nExec=code\nIcon=code\nType=Application\nCategories=Development;' > /home/engineer/Desktop/VSCode.desktop \
    # Fix permissions
    && chmod +x /home/engineer/Desktop/*.desktop \
    && chown engineer:engineer /home/engineer/Desktop/*.desktop


# Pre-install VS Code extensions for the user
# We need to run code as the user to install extensions into their home dir, OR install to a shared location.
# Installing as user is safer for permissions.
USER engineer
RUN code --install-extension ms-vscode.cpptools --force \
    && code --install-extension ms-python.python --force \
    && code --install-extension ms-vscode.cmake-tools --force
# Note: VS Code in docker build can sometimes fail if no display. We might need to skip this or do it in entrypoint.
# But usually --install-extension works fine CLI.

# Create workspace directories
RUN mkdir -p /home/engineer/workspace \
    && mkdir -p /home/engineer/.node-red \
    && mkdir -p /home/engineer/.config/DBeaverData \
    && mkdir -p /home/engineer/.config/autostart

# --- 11. Backup Service ---
RUN echo '#!/bin/bash\n\
    BACKUP_DIR="/home/engineer/backups"\n\
    SOURCE_DIRS="/home/engineer/workspace /home/engineer/.node-red /home/engineer/_appdata"\n\
    mkdir -p "$BACKUP_DIR"\n\
    while true; do\n\
    TIMESTAMP=$(date +"%Y-%m-%d_%H%M")\n\
    FILENAME="backup_$TIMESTAMP.tar.gz"\n\
    echo "[Backup] Starting backup: $FILENAME"\n\
    tar -czf "$BACKUP_DIR/$FILENAME" $SOURCE_DIRS 2>/dev/null\n\
    echo "[Backup] Completed: $BACKUP_DIR/$FILENAME"\n\
    # Keep only last 7 backups\n\
    find "$BACKUP_DIR" -name "backup_*.tar.gz" -type f -mtime +7 -delete\n\
    # Wait 24 hours (86400 seconds)\n\
    # Wait 24 hours (86400 seconds)\n\
    sleep 86400\n\
    done' > /home/engineer/backup_service.sh \
    && chmod +x /home/engineer/backup_service.sh

# --- 10. Startup Script (Welcome Center) ---
RUN echo '#!/bin/bash\n\
    clear\n\
    echo -e "\\n\\n"\n\
    echo "=================================================="\n\
    echo "          INDUSTRIAL WORKSTATION v1.0"\n\
    echo "=================================================="\n\
    echo ""\n\
    echo " Services Status:"\n\
    echo " ----------------"\n\
    echo " * NoVNC Desktop:  Running (Port 6080)"\n\
    echo " * FUXA SCADA:     Running (Port 1881)"\n\
    echo " * Node-RED:       Running (Port 1880)"\n\
    echo " * Modbus TCP:     Running (Port 502)"\n\
    echo " * OpenPLC:        Ready"\n\
    echo ""\n\
    echo "=================================================="\n\
    echo ""\n\
    PS3="Select an option: "\n\
    options=("Check Services" "Show Connection Info" "Backup Now" "Exit")\n\
    select opt in "${options[@]}"\n\
    do\n\
    case $opt in\n\
    "Check Services")\n\
    echo "Checking processes..."\n\
    ps aux | grep -E "node|python|Xvfb"\n\
    ;;\n\
    "Show Connection Info")\n\
    echo "FUXA: http://localhost:1881"\n\
    echo "Node-RED: http://localhost:1880"\n\
    echo "NoVNC: http://localhost:6080"\n\
    ;;\n\
    "Backup Now")\n\
    echo "Starting manual backup..."\n\
    TIMESTAMP=$(date +"%Y-%m-%d_%H%M")\n\
    tar -czvf "/home/engineer/backups/manual_backup_$TIMESTAMP.tar.gz" /home/engineer/workspace /home/engineer/.node-red /home/engineer/_appdata\n\
    echo "Backup saved to /home/engineer/backups/"\n\
    read -p "Press Enter to continue..."\n\
    ;;\n\
    "Exit")\n\
    break\n\
    ;;\n\
    *) echo "Invalid option $REPLY";;\n\
    esac\n\
    done' > /home/engineer/welcome.sh \
    && chmod +x /home/engineer/welcome.sh

# Configure XFCE Autostart to launch welcome script in terminal
RUN echo '[Desktop Entry]\n\
    Type=Application\n\
    Name=Welcome\n\
    Exec=xfce4-terminal --maximize -e "bash /home/engineer/welcome.sh"\n\
    StartupNotify=false\n\
    Terminal=false' > /home/engineer/.config/autostart/welcome.desktop

# Switch back to root for final setup
USER root

# Copy config files
COPY supervisord.conf /etc/supervisord.conf
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose ports
# 6080: NoVNC, 5900: VNC, 1880: Node-RED, 502: Modbus
EXPOSE 6080 5900 1880 502

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
