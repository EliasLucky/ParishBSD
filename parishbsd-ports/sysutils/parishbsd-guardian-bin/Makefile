PORTNAME=parishbsd-guardian
DISTVERSION=1.0.5
PKGNAMESUFFIX=-bin
CATEGORIES=sysutils
MASTER_SITES=https://codeberg.org/EliasLucky/parishbsd-guardian/releases/download/v${DISTVERSION}/
DISTNAME=parishbsd-guardian-v${DISTVERSION}

MAINTAINER=ellucky08@gmail.com
COMMENT=ParishBSD integrity monitor and containment tools
WWW=https://eliaslucky.codeberg.page/

LICENSE=GPLv3
LICENSE_FILE=${WRKSRC}/LICENSE

USES=cmake compiler:c++17-lang ncurses:port
USE_RC_SUBR=parish_guardian

CMAKE_ARGS=-DCMAKE_BUILD_TYPE=Release
CMAKE_ARGS+=-DCMAKE_CXX_FLAGS="${CXXFLAGS} -Wall -Wextra"

post-install:
	${MKDIR} ${STAGEDIR}/var/parishbsd

.include <bsd.port.mk>
