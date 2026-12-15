PORTNAME=	parishbsd-base
DISTVERSION=	15.1.0
CATEGORIES=	sysutils
NO_BUILD=	yes
NO_ARCH=	yes

MAINTAINER=	ellucky08@gmail.com
COMMENT=	ParishBSD base release files
WWW=		https://eliaslucky.codeberg.page/

LICENSE=	GPLv3
LICENSE_FILE=	${FILESDIR}/LICENSE

MASTER_SITES=	# none
DISTFILES=	# none
EXTRACT_ONLY=	# none

FREEBSD_BASE?=	15.1-RELEASE
SUB_FILES=	os-release
SUB_LIST=	DISTVERSION=${DISTVERSION} \
		FREEBSD_BASE=${FREEBSD_BASE}

do-install:
	${MKDIR} ${STAGEDIR}/etc
	${INSTALL_DATA} ${WRKDIR}/os-release \
		${STAGEDIR}/etc/os-release
	@${ECHO_CMD} "${DISTVERSION}" > ${STAGEDIR}/etc/parishbsd-release
	${INSTALL_DATA} ${FILESDIR}/motd.template \
		${STAGEDIR}/etc/motd.template
	${INSTALL_DATA} ${FILESDIR}/issue \
		${STAGEDIR}/etc/issue

.include <bsd.port.mk>