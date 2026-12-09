PKG_CODE="SSTbison"
VERSION="3.8.2"
URL="https://ftpmirror.gnu.org/gnu/bison/bison-3.8.2.tar.xz"
SHA256="9bba0214ccf7f1079c5d59210045227bcf619519840ebfa80cd3849cff5a5bf2"

build_bison() {
    banner "Building: bison ${VERSION}"
    local dest="${STAGING}/bison"
    rm -rf "$dest" "${WORK}/bison-${VERSION}"

    download "${URL}" "${SOURCES}/bison-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/bison-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/bison-${VERSION}.tar.xz"

    # All shared cache entries (gl_cv_have_uselocale=no,
    # gl_cv_func_working_mktime/strerror=yes, ac_cv_func_uselocale=no,
    # gt_cv_func_uselocale_works=no) come from sst-config.cache via
    # std_cross_build.  Nothing bison-specific to override.
    std_cross_build bison "${WORK}/bison-${VERSION}" "$dest" \
        --disable-nls

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/bison"
}
