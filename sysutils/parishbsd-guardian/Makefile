PORTNAME=	parishbsd-guardian
DISTVERSION=	1.0.5
CATEGORIES=	sysutils
NO_BUILD=	yes
NO_ARCH=	yes
MASTER_SITES=	# none
DISTFILES=	# none
EXTRACT_ONLY=	# none

MAINTAINER=	ellucky08@gmail.com
COMMENT=	ParishBSD integrity monitor and containment tools (meta-package)
WWW=		https://eliaslucky.codeberg.page/

RUN_DEPENDS=	parishbsd-guardian-bin>=${DISTVERSION}:sysutils/parishbsd-guardian-bin \
		parishbsd-guardian-weights>=${DISTVERSION}:sysutils/parishbsd-guardian-weights

do-install:
	# Meta-package. The binaries are in parishbsd-guardian-bin;
	# the signed model file is in parishbsd-guardian-weights.

.include <bsd.port.mk>