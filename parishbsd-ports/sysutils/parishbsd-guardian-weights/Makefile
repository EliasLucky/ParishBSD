PORTNAME=	parishbsd-guardian-weights
DISTVERSION=	1.0.5
CATEGORIES=	sysutils
NO_BUILD=	yes
NO_ARCH=	yes

MAINTAINER=	ellucky08@gmail.com
COMMENT=	Signed detection model for ParishBSD Guardian
WWW=		https://eliaslucky.codeberg.page/

LICENSE=	GPLv3
LICENSE_FILE=	${FILESDIR}/LICENSE

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/share/parishbsd-guardian/weights
	${INSTALL_DATA} ${FILESDIR}/model.bin \
		${STAGEDIR}${PREFIX}/share/parishbsd-guardian/weights/model.bin

.include <bsd.port.mk>