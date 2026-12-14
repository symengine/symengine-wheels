#!/bin/bash

mkdir -p dist
cd dist

version=$1
version_post=$2

if [[ "$1" == "" ]]; then
    echo "Usage: down_them_all.sh <version>"
    exit 1
fi

# The wheels built by CI: one per config in .ci_support/.
declare -a wheel_abis=(
	"cp311-abi3"
	"cp314-cp314t")

declare -a wheel_platforms=(
	"macosx_11_0_x86_64"
	"macosx_11_0_arm64"
	"manylinux2014_x86_64.manylinux_2_17_x86_64"
	"manylinux2014_aarch64.manylinux_2_17_aarch64"
	"manylinux2014_ppc64le.manylinux_2_17_ppc64le"
	"win_amd64")

url=https://github.com/symengine/symengine-wheels/releases/download/v${version}${version_post}
missing=()

for abi in "${wheel_abis[@]}"
do
  for platform in "${wheel_platforms[@]}"
  do
    f=symengine-${version}-${abi}-${platform}.whl
    curl -fL -O ${url}/${f} || missing+=("${f}")
  done
done

f=symengine-${version}.tar.gz
curl -fL -O ${url}/${f} || missing+=("${f}")

if [[ ${#missing[@]} -gt 0 ]]; then
    echo "Missing from the v${version}${version_post} release:"
    printf '  %s\n' "${missing[@]}"
    exit 1
fi
