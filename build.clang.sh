#!/usr/bin/env bash
# --- BUILD IDENTITY - Versi B JFla-MacchiatoPLUS+ ---
export KBUILD_BUILD_USER="LizRelDev X kaguyaasama "
export KBUILD_BUILD_HOST="GengKapak"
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
PATH="${KERNEL_DIR}/clang/bin:${HOME}/newbin:${KERNEL_DIR}/stock/bin:${KERNEL_DIR}/stock_32/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

# Export
export ARCH=arm64
# Catatan: HOSTCC/HOSTCXX harus dikirim sebagai argumen make (command line),
# karena Makefile kernel punya "HOSTCC = gcc" yang menimpa nilai export.
# Tanpa ini, host tool ikut memakai linker ARM dari clang/bin dan gagal.
HOSTCC="gcc -B/usr/bin/"
HOSTCXX="g++ -B/usr/bin/"
HOSTLD="/usr/bin/ld"
HOSTAR="/usr/bin/ar"
export CROSS_COMPILE
export CROSS_COMPILE_ARM32

# Build start
START=$(date +%s)
make O=out HOSTCC="$HOSTCC" HOSTCXX="$HOSTCXX" $CONFIG
make -j$(nproc --all) O=out \
                      ARCH=arm64 \
                      CC=clang \
                      HOSTCC="$HOSTCC" \
                      HOSTCXX="$HOSTCXX" \
KCFLAGS="-Wno-error=strict-prototypes -Wno-strict-prototypes -Wno-error=enum-conversion -Wno-enum-conversion -Wno-error=implicit-function-declaration" \
                      CLANG_TRIPLE=aarch64-linux-gnu- \
CROSS_COMPILE=aarch64-linux-android- \
                      CROSS_COMPILE_ARM32=arm-linux-androideabi-

if ! [ -a $KERN_IMG ]; then
    echo "Build error!"
    exit 1
fi

# For MIUI Build
# Credit Adek Maulana <adek@techdro.id>
OUTDIR="$KERNEL_DIR/out/"
VENDOR_MODULEDIR="$KERNEL_DIR/AnyKernel3/modules/vendor/lib/modules"
mkdir -p "$VENDOR_MODULEDIR"
STRIP="$KERNEL_DIR/stock/bin/$(echo "$(find "$KERNEL_DIR/stock/bin" -type f -name "aarch64-*-gcc")" | awk -F '/' '{print $NF}' |\
            sed -e 's/gcc/strip/')"
for MODULES in $(find "${OUTDIR}" -name '*.ko'); do
    "${STRIP}" --strip-unneeded --strip-debug "${MODULES}"
    "${OUTDIR}"/scripts/sign-file sha512 \
            "${OUTDIR}/certs/signing_key.pem" \
            "${OUTDIR}/certs/signing_key.x509" \
            "${MODULES}"
    cp "${MODULES}" "${VENDOR_MODULEDIR}"
done
echo -e "\n(i) Done moving modules"

cd $ZIP_DIR
cp $KERN_IMG zImage
if [ -f "$KERNEL_DIR/out/arch/arm64/boot/dtbo.img" ]; then
    cp "$KERNEL_DIR/out/arch/arm64/boot/dtbo.img" dtbo.img
fi
# AnyKernel3 tidak punya Makefile, jadi zip dibuat langsung dengan `zip`.
# Struktur wajib: anykernel.sh, tools/, META-INF/ ada di root zip.
ZIP_NAME="JFla-MacchiatoPLUS-Onclite-$(date +%Y%m%d-%H%M).zip"
rm -f "$ZIP_DIR"/JFla-MacchiatoPLUS-Onclite-*.zip
zip -r9 "$ZIP_NAME" * -x "*.zip" -x ".git/*" -x "README.md" >/dev/null
if ! unzip -t "$ZIP_NAME" >/dev/null; then
    echo "Zip test failed!"
    exit 1
fi
echo "Zip test OK: $ZIP_DIR/$ZIP_NAME"
echo "Flashable zip generated under $ZIP_DIR."
echo "Please Wait ... Pushing ZIP Kernel to Telegram ..."

# Push to Telegram
END=$(date -u +%s)
DURATION=$(( END - START ))

mv "$ZIP_NAME" "$KERNEL_DIR"
cd $KERNEL_DIR


# --- PUSH TO BOT VIA CURL ---
COMMIT=$(git log --pretty=format:"%h: %s" -1)
DURATION=${DURATION:-0}
echo "(i) Pushing ZIP to Telegram Bot..."
ZIP_FILE=$(ls -t JFla-MacchiatoPLUS-Onclite-*.zip | head -n 1)
if [ -n "$ZIP_FILE" ] && [ -f "$ZIP_FILE" ]; then
  curl -s -F chat_id="$CHAT_ID" -F document=@"$ZIP_FILE" -F caption="[*BUILDING*] JFla-MacchiatoPLUS+ | $COMMIT | $KBUILD_BUILD_TIMESTAMP | Duration: ${DURATION}s | By @LizRelDev & @Kaguyaasama" "https://api.telegram.org/bot${BOT_TOKEN}/sendDocument" | head -c 500
  echo ""
  echo "(i) ZIP tetap disimpan di: $PWD/$ZIP_FILE - TIDAK DIHAPUS"
else
  echo "(!) ZIP tidak ketemu, skip push Telegram"
fi
echo -e "\n(!) Done Push to Telegram"
# Build end
