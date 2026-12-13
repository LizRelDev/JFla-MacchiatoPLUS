#!/usr/bin/env bash
# --- BUILD IDENTITY - Versi B JFla-MacchiatoPLUS+ ---
export KBUILD_BUILD_USER="LizRelDev&Kaguyaasama"
export KBUILD_BUILD_HOST="By_GengKapak"
export KBUILD_BUILD_TIMESTAMP=$(date -u "+%a %b %d %H:%M:%S UTC %Y")

# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2018 Raphiel Rollerscaperers (raphielscape)
# Copyright (C) 2018 Rama Bondan Prakoso (rama982)
# Android Kernel Build Script

# Add Depedency
#apt-get -y install bc build-essential zip curl libstdc++6 git default-jre default-jdk wget nano python-is-python3 gcc clang libssl-dev rsync flex bison && pip3 install telegram-send

# Clean Before Build
make mrproper

# Main environtment
KERNEL_DIR=$PWD
KERN_IMG=$KERNEL_DIR/out/arch/arm64/boot/Image.gz-dtb
ZIP_DIR=$KERNEL_DIR/AnyKernel3
CONFIG=onc_defconfig
CROSS_COMPILE="aarch64-linux-android-"
CROSS_COMPILE_ARM32="arm-linux-androideabi-"
PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${HOME}/newbin:${KERNEL_DIR}/proton-clang/bin:${KERNEL_DIR}/stock/bin:${KERNEL_DIR}/stock_32/bin"

# Export
export ARCH=arm64
export HOSTCC="gcc -B/usr/bin/"
export HOSTCXX="g++ -B/usr/bin/"
export HOSTLD="/usr/bin/ld"
export HOSTAR="/usr/bin/ar"
export CROSS_COMPILE
export CROSS_COMPILE_ARM32

# Build start
START=$(date +%s)
make O=out $CONFIG
make -j$(nproc --all) O=out \
                      ARCH=arm64 \
                      CC=clang \
KCFLAGS="-Wno-error=strict-prototypes -Wno-strict-prototypes -Wno-error=enum-conversion -Wno-enum-conversion -Wno-error=implicit-function-declaration" \
                      CLANG_TRIPLE=aarch64-linux-gnu- \
CROSS_COMPILE=aarch64-linux-android- \
                      CROSS_COMPILE_ARM32=arm-linux-androideabi-

if ! [ -a $KERN_IMG ]; then
    echo "Build error!"
    exit 1
fi

cd $ZIP_DIR
make clean &>/dev/null
cd ..

# For MIUI Build
# Credit Adek Maulana <adek@techdro.id>
OUTDIR="$KERNEL_DIR/out/"
VENDOR_MODULEDIR="$KERNEL_DIR/AnyKernel3/modules/vendor/lib/modules"
STRIP="$KERNEL_DIR/stock/bin/$(echo "$(find "$KERNEL_DIR/stock/bin" -type f -name "aarch64-*-gcc")" | awk -F '/' '{print $NF}' |\
            sed -e 's/gcc/strip/')"
for MODULES in $(find "${OUTDIR}" -name '*.ko'); do
    "${STRIP}" --strip-unneeded --strip-debug "${MODULES}"
    "${OUTDIR}"/scripts/sign-file sha512 \
            "${OUTDIR}/certs/signing_key.pem" \
            "${OUTDIR}/certs/signing_key.x509" \
            "${MODULES}"
    find "${OUTDIR}" -name '*.ko' -exec cp {} "${VENDOR_MODULEDIR}" \;
done
echo -e "\n(i) Done moving modules"

cd $ZIP_DIR
cp $KERN_IMG zImage
make normal &>/dev/null
echo "Flashable zip generated under $ZIP_DIR."
echo "Please Wait ... Pushing ZIP Kernel to Telegram ..."

# Push to Telegram
END=$(date -u +%s)
DURATION=$(( END - START ))

cd $KERNEL_DIR/AnyKernel3
mv "$(echo JFla-MacchiatoPLUS+*.zip)" "$KERNEL_DIR"
cd $KERNEL_DIR


# --- PUSH TO BOT VIA CURL ---
COMMIT=$(git log --pretty=format:"%h: %s" -1)
DURATION=${DURATION:-0}
echo "(i) Pushing ZIP to Telegram Bot..."
ZIP_FILE=$(ls -t JFla-MacchiatoPLUS+*.zip | head -n 1)
if [ -n "$ZIP_FILE" ] && [ -f "$ZIP_FILE" ]; then
  curl -s -F chat_id="$CHAT_ID" -F document=@"$ZIP_FILE" -F caption="[*BUILDING*] JFla-MacchiatoPLUS+ | $COMMIT | $KBUILD_BUILD_TIMESTAMP | Duration: ${DURATION}s | By @LizRelDev & @Kaguyaasama" "https://api.telegram.org/bot${BOT_TOKEN}/sendDocument" | head -c 500
  echo ""
  echo "(i) ZIP tetap disimpan di: $PWD/$ZIP_FILE - TIDAK DIHAPUS"
else
  echo "(!) ZIP tidak ketemu, skip push Telegram"
fi
echo -e "\n(!) Done Push to Telegram"
# Build end
