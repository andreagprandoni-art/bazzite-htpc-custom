FROM ghcr.io/ublue-os/bazzite-deck:stable

LABEL org.opencontainers.image.title="Bazzite HTPC Custom (i5-14400F + RX 9070)"
LABEL org.opencontainers.image.description="Custom immutable SteamOS-like Bazzite Deck image tuned for Intel 14400F, AMD RX 9070, LG C5 4K TV, and 8BitDo/Xbox controllers."

# Copy hardware-specific system configuration and helper scripts
COPY system_files/ /

# Ensure custom helper scripts are executable
RUN chmod +x /usr/local/bin/setup-games-nvme

# Install LACT for AMD RX 9070 fan curve / power limit / undervolt control
RUN dnf5 -y copr enable ilyaz/LACT && \
    dnf5 -y install lact && \
    dnf5 -y copr disable ilyaz/LACT && \
    systemctl enable lactd && \
    dnf5 clean all

# Validate bootc container structure
RUN bootc container lint
