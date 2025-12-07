# Basepoint Workstation Walkthrough

## Overview
This walkthrough allows you to verify the **Basepoint Workstation** setup. The workstation provides a Dockerized Ubuntu 22.04 environment with XFCE Desktop, VNC/NoVNC access, and a suite of industrial automation tools (OpenPLC, Node-RED, Modbus tools, C++/Python dev stack).

## Prerequisites
-   Docker and Docker Compose installed on the host.
-   Host OS: Linux (recommended for `network_mode: host` and USB/hardware access).

## Build and Start
Run the following structure in your project directory:
```bash
docker compose up -d --build
```
This forces a build of the 'fat' image (this may take 5-10 minutes initially due to compiling `matiec` and `open62541` from reference).

## Verification Steps

### 1. Access the Desktop (GUI)
-   **Web Access (NoVNC)**: Open [http://localhost:6080](http://localhost:6080) in your browser. You should see the XFCE desktop.
-   **VNC Client**: Connect to `localhost:5900` using a VNC viewer (no password by default, or check `entrypoint.sh` logic).

### 2. Verify Services
-   **Node-RED**: Open [http://localhost:1880](http://localhost:1880). You should see the Node-RED editor.
-   **Modbus Simulator**:
    Open a terminal inside the container (or via VNC) and run:
    ```bash
    modbus-sim
    ```
    This starts a Modbus TCP server on port 502 (listening on 0.0.0.0). You can test connectivity using `pymodbus.console` or another client.

### 3. Verify OpenPLC Editor
-   Launch **OpenPLC Editor** from the Applications menu (Development category) or the desktop shortcut.
-   Alternatively, run from terminal:
    ```bash
    python3 /opt/openplc_editor/editor/Beremiz.py
    ```

### 4. Verify Development Stack
-   **VS Code**: Open a terminal and run `code`. (Note: Running as root/sudo requires `--no-sandbox --user-data-dir` args, but as `engineer` user it should work natively if configured with correct permissions).
-   **C++/Python Libs**:
    In a python shell, try importing industrial libs:
    ```python
    import pymodbus
    import snap7
    import asyncua
    print("Imports successful")
    ```

### 5. Network Analysis
-   **Wireshark**: Available in the menu or via `wireshark` command. Since the container runs with `network_mode: host` and `privileged: true`, it can capture host traffic.

## Troubleshooting
-   **XFCE/NoVNC Exiting**: If the desktop doesn't appear, check logs with `docker compose logs`. Ensure port 6080 is free on the host.
-   **Permissions**: The `entrypoint.sh` automatically fixes ownership of `/home/engineer` volumes on start.

## Configuration Files
-   **Dockerfile**: Defines the multi-stage build and dependency installation.
-   **supervisord.conf**: Manages the lifecycle of Xvfb, XFCE, VNC, and Node-RED.
-   **docker-compose.yml**: Orchestrates the container with host networking and volume persistence.
