#!/usr/bin/env bash
# Made by Abdimajid. Replaces inet4031-vm2's disk with one built from the
# standard Ubuntu cloud image, for when the VM says "No bootable option".
# Run in Terminal on the Mac: bash fix-disk.sh
set -eu
VM=inet4031-vm2
DIR="$HOME/VirtualBox VMs/$VM-files"
URL="https://cloud-images.ubuntu.com/releases/26.04/release/ubuntu-26.04-server-cloudimg-arm64.img"
cd "$DIR"

VBoxManage controlvm "$VM" poweroff 2>/dev/null || true
sleep 3
VBoxManage storageattach "$VM" --storagectl SATA --port 0 --type hdd --medium none || true
VBoxManage closemedium disk "$DIR/disk.vdi" --delete 2>/dev/null || rm -f disk.vdi

echo "Downloading the Ubuntu cloud image..."
curl -fL -o cloud.img "$URL"

if command -v qemu-img >/dev/null; then
  qemu-img convert -O vdi cloud.img disk.vdi
elif VBoxManage clonemedium disk cloud.img disk.vdi --format VDI; then
  :
else
  echo "VirtualBox could not read the image, so installing qemu-img with conda..."
  conda install -y -c conda-forge qemu
  qemu-img convert -O vdi cloud.img disk.vdi
fi
rm -f cloud.img

VBoxManage modifymedium disk disk.vdi --resize 30720
VBoxManage storageattach "$VM" --storagectl SATA --port 0 --type hdd --medium "$DIR/disk.vdi"
VBoxManage startvm "$VM"
echo "Started $VM. Give the first boot 5-10 minutes, then log in as abdimajid716."
