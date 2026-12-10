export function createAuthRepository(prisma) {
  return {
    findAccountByEmail(email) {
      return prisma.account.findUnique({
        where: { email },
        select: {
          id: true,
          email: true,
          passwordHash: true,
          status: true,
          emailVerifiedAt: true,
        },
      });
    },

    createSession(data) {
      return prisma.accountSession.create({ data });
    },

    async findActiveSessionByTokenHash(tokenHash, now) {
      const session = await prisma.accountSession.findUnique({
        where: { tokenHash },
        select: {
          id: true,
          accountId: true,
          expiresAt: true,
          revokedAt: true,
          account: {
            select: {
              id: true,
              email: true,
              status: true,
              emailVerifiedAt: true,
            },
          },
        },
      });

      if (
        !session ||
        session.revokedAt !== null ||
        session.expiresAt <= now
      ) {
        return null;
      }

      const updated = await prisma.accountSession.updateMany({
        where: {
          id: session.id,
          revokedAt: null,
          expiresAt: { gt: now },
        },
        data: { lastUsedAt: now },
      });

      return updated.count === 1 ? session : null;
    },

    revokeSessionByTokenHash(tokenHash, revokedAt) {
      return prisma.accountSession.updateMany({
        where: { tokenHash, revokedAt: null },
        data: { revokedAt },
      });
    },
  };
}
