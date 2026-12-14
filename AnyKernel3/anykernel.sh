### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
properties() { '
kernel.string=JFla_Macchiato+ by LizRelDev
do.devicecheck=1
do.modules=1
do.cleanup=1
do.cleanupdmg=0
device.name1=onclite
device.name2=onc
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; }
block=/dev/block/bootdevice/by-name/boot;
is_slot_device=0;
ramdisk_compression=auto;
patch_vbmeta_flag=auto;
. tools/ak3-core.sh;
dump_boot;
write_boot;
if [ -f "$home/dtbo.img" ]; then
  dtbo_block=/dev/block/bootdevice/by-name/dtbo;
  if [ -f "$dtbo_block" ] || [ -L "$dtbo_block" ]; then
    ui_print " ";
    ui_print "Flashing dtbo.img...";
    dd if="$home/dtbo.img" of="$dtbo_block" 2>/dev/null;
    ui_print "dtbo.img flashed!";
  fi;
fi;
ui_print " ";
ui_print "----------------------------------------";
ui_print "  JFla_Macchiato+ Installed!";
ui_print "  Device: Redmi 7 (onclite)";
ui_print "  By: LizRelDev";
ui_print "  For: Custom ROM / AOSP";
ui_print "----------------------------------------";
ui_print " ";
ui_print "Reboot & Enjoy!";
