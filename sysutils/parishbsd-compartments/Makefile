PORTNAME=	parishbsd-compartments
DISTVERSIONPREFIX=	v
DISTVERSION=	1.2.0
CATEGORIES=	sysutils

MAINTAINER=	ellucky08@gmail.com
COMMENT=	ParishBSD compartment manager (GUI and CLI)
WWW=		https://github.com/EliasLucky/parishbsd-container-manager
LICENSE=	GPLv3
LICENSE_FILE=	${WRKSRC}/LICENSE

USE_GITHUB=	yes
GH_ACCOUNT=	EliasLucky
GH_PROJECT=	parishbsd-container-manager

LIB_DEPENDS=	libQt6Core.so:devel/qt6-base \
		libQt6Widgets.so:devel/qt6-base \
		libQt6Network.so:devel/qt6-base

RUN_DEPENDS=	polkit>0:sysutils/polkit \
		desktop-file-utils>0:deskutils/desktop-file-utils \
		fusefs-exfat>0:sysutils/fusefs-exfat \
		fusefs-ntfs>0:sysutils/fusefs-ntfs \
		libnotify>0:devel/libnotify

USES=		cmake compiler:c++20-lang ncurses pkgconfig qt:6
USE_QT=		base tools
USE_RC_SUBR=	parish_compartments parishbsd_firstboot
CMAKE_ARGS=	-DCMAKE_BUILD_TYPE=Release

DATADIR=	${PREFIX}/share/parishbsd

# --------------------------------------------------------------------
# post-install: shell scripts, data directories, polkit policy, .desktop
# (Compiled C++ targets parish-compartments, parish-firstboot-gui,
#  parish-template-build, parish-template-wizard,
#  parish-compartment-dialog, parish-file-inspect, xpra-sup,
#  resources/applications.catalog, and VERSION are installed by CMake.)
# --------------------------------------------------------------------

post-install:
	# --- Dispatcher & first-boot CLI (in bin/) ---
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl        ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-firstboot ${STAGEDIR}${PREFIX}/bin/

	# --- Per-verb privileged scripts (in sbin/) ---
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-list               ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-show               ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-start              ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-stop               ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-restart            ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-create             ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-destroy            ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-lock               ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-unlock             ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-console            ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-set-risk           ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-audio              ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-exchange           ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-xpra-start         ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-xpra-stop          ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-schedules          ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-schedule-lock      ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-unschedule-lock    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-host-info          ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-upgrade            ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-recover            ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-jail-run              ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-app-create-launcher   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-install       ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-install-file  ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-remove        ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-remove-custom ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-upgrade       ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-apps-list          ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-usb-attach         ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-usb-detach         ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-create    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-list      ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-show      ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-kill      ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-destroy   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-scrub     ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-hide      ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-unhide    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-rename    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-reset     ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-upgrade   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishctl-template-recover   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishbsd-firstboot-worker   ${STAGEDIR}${PREFIX}/sbin/

	# --- User-facing & backend scripts (in bin/) ---
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-apps                  ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-app-launch            ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-audio                 ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-usb                   ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-xpra                  ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-detect-installer      ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-exchange              ${STAGEDIR}${PREFIX}/bin/

	# --- Lifecycle & compartment upgrade scripts (in libexec/parishbsd/) ---
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/parishbsd
	(cd ${WRKSRC}/scripts && \
		${COPYTREE_BIN} . ${STAGEDIR}${PREFIX}/libexec/parishbsd)
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-compartment-upgrade \
		${STAGEDIR}${PREFIX}/libexec/parishbsd/

	# --- Shared libraries (in libexec/parishbsd/lib/) ---
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/parishbsd/lib
	(cd ${WRKSRC}/libexec/parishbsd/lib && \
		${COPYTREE_SHARE} . ${STAGEDIR}${PREFIX}/libexec/parishbsd/lib)

	# --- Templates (in share/parishbsd/templates/) ---
	${MKDIR} ${STAGEDIR}${DATADIR}/templates
	(cd ${WRKSRC}/templates && \
		${COPYTREE_SHARE} . ${STAGEDIR}${DATADIR}/templates)

	# --- Host-side state, log & cache directories ---
	${MKDIR} ${STAGEDIR}/var/db/parishbsd/templates \
		${STAGEDIR}/var/db/parishbsd/launchers \
		${STAGEDIR}/var/db/parishbsd/risk \
		${STAGEDIR}/var/db/parishbsd/audio \
		${STAGEDIR}/var/db/parishbsd/trust \
		${STAGEDIR}/var/db/parishbsd/upgrade-state \
		${STAGEDIR}/var/log/parishbsd \
		${STAGEDIR}/var/cache/parishbsd

	# --- Polkit policy (in share/polkit-1/actions/) ---
	${MKDIR} ${STAGEDIR}${PREFIX}/share/polkit-1/actions
	${INSTALL_DATA} ${FILESDIR}/org.parishbsd.parishcompartments.policy \
		${STAGEDIR}${PREFIX}/share/polkit-1/actions/

	# --- Desktop entries (application menu & first-boot autostart) ---
	${MKDIR} ${STAGEDIR}${PREFIX}/share/applications
	${INSTALL_DATA} ${FILESDIR}/parish-compartments.desktop \
		${STAGEDIR}${PREFIX}/share/applications/
	${MKDIR} ${STAGEDIR}${PREFIX}/etc/xdg/autostart
	${INSTALL_DATA} ${WRKSRC}/resources/parishbsd-firstboot.desktop \
		${STAGEDIR}${PREFIX}/etc/xdg/autostart/

	# --- Icons and pixmap ---
	${MKDIR} ${STAGEDIR}${PREFIX}/share/pixmaps
	${INSTALL_DATA} ${WRKSRC}/resources/parishbsd.png \
		${STAGEDIR}${PREFIX}/share/pixmaps/

	${MKDIR} ${STAGEDIR}${PREFIX}/share/icons/hicolor/scalable/apps
	${INSTALL_DATA} ${WRKSRC}/resources/icons/parishbsd.svg \
		${STAGEDIR}${PREFIX}/share/icons/hicolor/scalable/apps/

	# --- Template build data ---
	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/parishbsd/templates
	${INSTALL_DATA} ${WRKSRC}/libexec/parishbsd/templates/clusters.tsv \
		${STAGEDIR}${PREFIX}/libexec/parishbsd/templates/

	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/parishbsd/templates/provision.d
	(cd ${WRKSRC}/libexec/parishbsd/templates/provision.d && \
		${COPYTREE_BIN} . ${STAGEDIR}${PREFIX}/libexec/parishbsd/templates/provision.d)

.include <bsd.port.mk>
