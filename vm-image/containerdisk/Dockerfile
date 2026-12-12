# KubeVirt containerDisk: a container image whose only content is the VM disk at
# /disk/<file>. virt-launcher reads it as the VM's (read-only, copy-on-write) root disk.
# 107 is the qemu user inside virt-launcher, which must be able to read the file. No
# --chmod: it would also apply to the /disk directory COPY creates (r--r--r--, so 107
# couldn't enter it). Nothing runs from this image, so the default root user doesn't matter.
FROM scratch
COPY --chown=107:107 disk.qcow2 /disk/disk.qcow2
