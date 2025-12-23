# Justfile for building Pandoc RPM

set positional-arguments := true

# Variables
VERSION := "3.8.3"
ARCH := "x86_64"
RELEASE := "1"
PKG_DIR := "pandoc-" + VERSION
RPM_NAME := "pandoc-" + VERSION + "-" + RELEASE + "." + ARCH + ".rpm"

# Default recipe: build the rpm
#default: fetch extract config build
default: fetch extract verify recompress render config build

# Fetch the tar ball
fetch:
    wget https://github.com/jgm/pandoc/releases/download/{{ VERSION }}/pandoc-{{ VERSION }}-linux-amd64.tar.gz

# Verify sha256 sum
verify:
    sha256sum pandoc-{{ VERSION }}-linux-amd64.tar.gz | cut -d' ' -f1

# Extract the tar ball
extract:
    tar -xzf pandoc-{{ VERSION }}-linux-amd64.tar.gz

# Recompress man pages
recompress:
    gunzip -c {{ PKG_DIR }}/share/man/man1/pandoc.1.gz | bzip2 > {{ PKG_DIR }}/share/man/man1/pandoc.1.bz2

# Create changelog.yaml using jinja2 template
render:
    jinja2 changelog.j2 -D current_date=$(date +%Y-%m-%d) > changelog.yaml

# Copy config files
config:
    cp nfpm.yaml changelog.yaml {{ PKG_DIR }}

# Build the RPM
build:
    cd {{ PKG_DIR }} && nfpm package --packager rpm --target ../{{ RPM_NAME }}
 
# Display changelog
changelog:
    rpm -qp --changelog {{ RPM_NAME }} # Only works on RPM based distros

# Clean up
clean:
    rm -rf {{ PKG_DIR }} *.tar.gz *.rpm
