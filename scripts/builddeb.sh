#!/usr/bin/env bash
set -e
set -x

script_dir=$(dirname "$0")
cd ${script_dir}/..

conda_env_name=""

deb_root="debian"

rm -rf debian/opt/pixi/ip-workspace/.pixi/
if [[ ! -f pixi ]]; then
just dwn
fi
just install_locked_env_all

# calculate installedsize before creating DEBIAN subdir as this
# is meta data that is not installed on the final system
sync  # if sync is not run the `du -s` gives wrong output
installedsize=`du -s ${deb_root}/ | awk '{print $1}'`

# generate debian/DEBIAN/md5sums
${script_dir}/generate_dpkg_md5sums.sh ${deb_root}

# package debian package
BUILD_NUMBER=$1
version=$(grep version debian/opt/pixi/ip-workspace/pixi.toml | tr -d ' ' | tr -d '"' | cut -d= -f2)
package="pkg-pixi-environment-for-image-processing"
maintainer="mis-tools <https://github.com/mis-tools/pkg-pixi-environment-for-t2flair-image-processing/issues>"
arch="all"

#date=`date -u +%Y%m%d`
#echo "date=$date"

#gitrev=`git rev-parse HEAD | cut -b 1-8`
gitrevfull=`git rev-parse HEAD`
gitrevnum=`git log --oneline | wc -l | tr -d ' '`
#echo "gitrev=$gitrev"

buildtimestamp=`date -u +%Y%m%d-%H%M%S`
hostname=`hostname`
echo "build machine=${hostname}"
echo "build time=${buildtimestamp}"
echo "gitrevfull=$gitrevfull"
echo "gitrevnum=$gitrevnum"

debian_revision="${gitrevnum}"
upstream_version="${version}"
echo "upstream_version=$upstream_version"
echo "debian_revision=$debian_revision"

packageversion="${upstream_version}-git${debian_revision}"
packagename="${package}_${packageversion}_${arch}"
echo "packagename=$packagename"
packagefile="${packagename}.deb"
echo "packagefile=$packagefile"

description="build machine=${hostname}, build time=${buildtimestamp}, git revision=${gitrevfull}"
if [ ! -z ${BUILD_NUMBER} ]; then
    echo "build number=${BUILD_NUMBER}"
    description="$description, build number=${BUILD_NUMBER}"
fi

mkdir -p ${deb_root}/DEBIAN/
#for format see: https://www.debian.org/doc/debian-policy/ch-controlfields.html
cat > ${deb_root}/DEBIAN/control << EOF |
Section: science
Priority: extra
Maintainer: $maintainer
Version: $packageversion
Package: $package
Architecture: $arch
Installed-Size: $installedsize
Description: $description
EOF

echo "Creating .deb file: $packagefile"
rm -f ${package}_*.deb
fakeroot dpkg-deb -Zxz --build ${deb_root} $packagefile

echo "Package info"
dpkg -I $packagefile
