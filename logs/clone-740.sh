set -e
if [ -e /opt/linux-perpetua-740 ]; then echo EXISTS; ls -ld /opt/linux-perpetua-740; exit 3; fi
git clone --depth 1 --single-branch --branch perpetua/v7.4 https://github.com/denialwm/linux-perpetua.git /opt/linux-perpetua-740
git -C /opt/linux-perpetua-740 log -1 --format='%H %ad %s' --date=iso
du -sh /opt/linux-perpetua-740