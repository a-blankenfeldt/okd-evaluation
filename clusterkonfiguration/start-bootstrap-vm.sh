#!/bin/bash

set -e

echo "OKD Bootstrap VM..."
echo "Allocating 12GB RAM, 4 vCPU and attaching to interface br0 with MAC 52:54:00:aa:bb:cc"

sudo virt-install \
	--name okd-bootstrap \
	--memory 12228 \
	--vcpus 4 \
	--os-variant centos-stream9 \
	--disk size=50,format=qcow2 \
	--network bridge=br0,mac=52:54:00:aa:bb:cc \
	--pxe \
	--boot network,hd,useserial=on \
	--graphics none \
	--serial pty \
	--console pty,target_type=serial \
	--events on_reboot=destroy \
	--noautoconsole

echo "VM created successfully. Initial OS installation running..."
echo "Waiting for the installation phase to complete and the VM to safely power down..."

while [ "$(sudo virsh domstate okd-bootstrap)" == "running" ]; do
	sleep 10
done

echo "OS installation complete. VM is shut down."
echo "Modifying boot order to remove network boot..."

sudo virt-xml okd-bootstrap --edit --boot hd

echo "Boot order updated. Restarting VM for cluster install..."

sudo virsh start okd-bootstrap

echo "Bootstrap phase started!"

