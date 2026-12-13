#!/usr/bin/env bash
# Made by Abdimajid. Builds a fresh Ubuntu 26.04 VM in VirtualBox on an Apple
# Silicon Mac for the ML ticket helper rebuild. Run it in Terminal on the Mac:
#   bash make-vm.sh
# Needs: VirtualBox. Nothing else to install.
set -eu

VM=inet4031-vm2
DIR="$HOME/VirtualBox VMs/$VM-files"
IMG_URL="https://cloud-images.ubuntu.com/releases/26.04/release/ubuntu-26.04-server-cloudimg-arm64.tar.gz"
HERE="$(cd "$(dirname "$0")" && pwd)"

if VBoxManage showvminfo "$VM" >/dev/null 2>&1; then
  echo "A VM named $VM already exists. Delete it in VirtualBox first, or change VM= at the top."
  exit 1
fi
mkdir -p "$DIR/seed"
cd "$DIR"

echo "Downloading the Ubuntu cloud image..."
curl -fL -o cloud.tar.gz "$IMG_URL"
mkdir -p unpack
tar -xzf cloud.tar.gz -C unpack
RAW="$(find unpack -name '*.img' | head -1)"
[ -n "$RAW" ] || { echo "No .img file inside the download."; exit 1; }
rm -f disk.vdi
if [ "$(head -c 3 "$RAW")" = "QFI" ]; then
  VBoxManage clonemedium disk "$RAW" disk.vdi --format VDI
else
  VBoxManage convertfromraw "$RAW" disk.vdi --format VDI
fi
rm -rf unpack cloud.tar.gz
VBoxManage modifymedium disk disk.vdi --resize 30720

echo
echo "Type the password for abdimajid716 (it is hashed here, never stored in plain text):"
HASH="$(openssl passwd -6)"
sed "s|PASSWORD_HASH|$HASH|" "$HERE/user-data.yaml" > seed/user-data
printf 'instance-id: %s-%s\nlocal-hostname: %s\n' "$VM" "$(date +%s)" "$VM" > seed/meta-data
rm -f seed.iso
hdiutil makehybrid -o seed.iso seed -iso -joliet -default-volume-name cidata

VBoxManage createvm --name "$VM" --ostype Ubuntu_arm64 --register
VBoxManage modifyvm "$VM" --firmware efi --memory 4096 --cpus 4 --graphicscontroller qemuramfb \
  --nic1 nat --natpf1 "ssh,tcp,127.0.0.1,2222,,22" --natpf1 "ml,tcp,127.0.0.1,9290,,9290"
VBoxManage storagectl "$VM" --name SATA --add sata --portcount 2
VBoxManage storageattach "$VM" --storagectl SATA --port 0 --type hdd --medium "$DIR/disk.vdi"
VBoxManage storageattach "$VM" --storagectl SATA --port 1 --type dvddrive --medium "$DIR/seed.iso"
VBoxManage startvm "$VM"

echo
echo "Started $VM. First boot installs k3s, Docker, Helm, OpenTofu and gh (about 5-10 minutes)."
echo "Log in at the VM window as abdimajid716, or from Terminal: ssh -p 2222 abdimajid716@127.0.0.1"
echo "Setup is finished when ~/SETUP-DONE exists."
