PORTNAME=	parishbsd-backgrounds
DISTVERSION=	1.0.5
CATEGORIES=	x11-themes
NO_BUILD=	yes
NO_ARCH=	yes

MAINTAINER=	ellucky08@gmail.com
COMMENT=	ParishBSD desktop artwork: wallpapers, licenses
WWW=		https://eliaslucky.codeberg.page/

# PH-CUSTOM - Perfect Hue wallpapers, custom grant, ParishBSD-only.
LICENSE=	PH-CUSTOM
LICENSE_NAME_PH-CUSTOM=Perfect Hue Wallpaper License
LICENSE_FILE_PH-CUSTOM=${FILESDIR}/LICENSES/perfect-hue-wallpaper-license.txt
# PH grant prohibits selling/sublicensing the artwork; mirroring and
# packaging are explicitly permitted ("packages, releases, mirrors").
LICENSE_PERMS_PH-CUSTOM=dist-mirror pkg-mirror auto-accept

MASTER_SITES=	# none
DISTFILES=	# none
EXTRACT_ONLY=	# none

do-install:
	@${MKDIR} ${STAGEDIR}${PREFIX}/share/backgrounds/parishbsd
	${INSTALL_DATA} ${FILESDIR}/wallpapers/*.png \
		${STAGEDIR}${PREFIX}/share/backgrounds/parishbsd/

	@${MKDIR} ${STAGEDIR}${PREFIX}/share/doc/parishbsd/LICENSES
	${INSTALL_DATA} ${FILESDIR}/CREDITS \
		${STAGEDIR}${PREFIX}/share/doc/parishbsd/CREDITS
	${INSTALL_DATA} ${FILESDIR}/LICENSES/perfect-hue-wallpaper-license.txt \
		${STAGEDIR}${PREFIX}/share/doc/parishbsd/LICENSES/

.include <bsd.port.mk>
