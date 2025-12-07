#!/bin/bash
set -e

# Fix permissions for engineer user directories if they are mounted volumes
echo "Fixing permissions for /home/engineer..."
chown -R engineer:engineer /home/engineer/workspace
chown -R engineer:engineer /home/engineer/.node-red
chown -R engineer:engineer /home/engineer/.config

# Set VNC password if provided (optional, currently using nopw in supervisord for simplicity in host mode, 
# but good to have logic here if we switch to password auth)
if [ -n "$VNC_PASSWORD" ]; then
    mkdir -p /home/engineer/.vnc
    x11vnc -storepasswd "$VNC_PASSWORD" /home/engineer/.vnc/passwd
    chown -R engineer:engineer /home/engineer/.vnc
    chmod 0600 /home/engineer/.vnc/passwd
fi

# Clean up any stale locks
rm -f /tmp/.X1-lock
rm -f /tmp/.X11-unix/X1

echo "Starting Supervisord..."
exec /usr/bin/supervisord -c /etc/supervisord.conf
