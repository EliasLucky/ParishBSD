PORTNAME=	parishbsd-update
DISTVERSION=	1.0.0
CATEGORIES=	sysutils
MASTER_SITES=	https://codeberg.org/EliasLucky/parishbsd-about/releases/download/v${DISTVERSION}/
DISTNAME=	parishbsd-update-v${DISTVERSION}

MAINTAINER=	ellucky08@gmail.com
COMMENT=	ParishBSD host OS updater, upgrade wizard, and Boot Environment manager
WWW=		https://eliaslucky.codeberg.page/
LICENSE=	GPLv3
LICENSE_FILE=	${WRKSRC}/LICENSE

LIB_DEPENDS=	libQt6Core.so:devel/qt6-base \
		libQt6Widgets.so:devel/qt6-base \
		libQt6Network.so:devel/qt6-base

RUN_DEPENDS=	polkit>0:sysutils/polkit \
		libnotify>0:devel/libnotify \
		desktop-file-utils>0:deskutils/desktop-file-utils

USES=		cmake compiler:c++20-lang pkgconfig qt:6
USE_QT=		base tools
USE_RC_SUBR=	parishbsd_upgrade_finish
CMAKE_ARGS=	-DCMAKE_BUILD_TYPE=Release

DATADIR=	${PREFIX}/share/parishbsd-update

post-install:
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parish-update       ${STAGEDIR}${PREFIX}/bin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-check     ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-status    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-install   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-upgrade   ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-be        ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-verify    ${STAGEDIR}${PREFIX}/sbin/
	${INSTALL_SCRIPT} ${WRKSRC}/cli/parishupd-reboot    ${STAGEDIR}${PREFIX}/sbin/

	${MKDIR} ${STAGEDIR}${PREFIX}/libexec/parishbsd-update
	${INSTALL_SCRIPT} ${WRKSRC}/libexec/parishbsd-update/common.sh \
		${STAGEDIR}${PREFIX}/libexec/parishbsd-update/

	${MKDIR} ${STAGEDIR}${PREFIX}/share/polkit-1/actions
	${INSTALL_DATA} ${FILESDIR}/org.parishbsd.parishupdate.policy \
		${STAGEDIR}${PREFIX}/share/polkit-1/actions/

	${MKDIR} ${STAGEDIR}${PREFIX}/share/applications
	${INSTALL_DATA} ${WRKSRC}/resources/parish-update-gui.desktop \
		${STAGEDIR}${PREFIX}/share/applications/

	${MKDIR} ${STAGEDIR}${PREFIX}/etc/xdg/autostart
	${INSTALL_DATA} ${WRKSRC}/resources/parish-update-tray.desktop \
		${STAGEDIR}${PREFIX}/etc/xdg/autostart/

	${MKDIR} ${STAGEDIR}${PREFIX}/share/icons/hicolor/scalable/apps
	${INSTALL_DATA} ${WRKSRC}/resources/parishbsd-update.svg \
		${STAGEDIR}${PREFIX}/share/icons/hicolor/scalable/apps/

	${MKDIR} ${STAGEDIR}/var/db/parishbsd/host-config-backups

.include <bsd.port.mk>
