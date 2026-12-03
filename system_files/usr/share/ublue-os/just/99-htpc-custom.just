# Custom HTPC helpers for i5-14400F + RX 9070 + LG C5

# Formatta e monta un SSD NVMe in Btrfs per la libreria Steam
setup-games-nvme:
    sudo /usr/local/bin/setup-games-nvme

# Verifica rapida stato GPU RX 9070, kernel, Wi-Fi/BT e mount giochi
check-htpc:
    @echo "=== Kernel & Boot Args ==="
    @uname -r
    @cat /proc/cmdline
    @echo ""
    @echo "=== GPU (RX 9070) ==="
    @lspci -nn | grep -iE "vga|display|amd"
    @echo ""
    @echo "=== Rete & Bluetooth ==="
    @lspci -nn | grep -iE "network|ethernet"
    @lsusb | grep -i bluetooth || true
    @echo ""
    @echo "=== Dischi & Mount ==="
    @df -h / /var/home /var/mnt/* 2>/dev/null || df -h /
