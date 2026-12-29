const bcrypt = require('bcrypt');
const env = require('../config/env');
const prisma = require('../lib/prisma'); // ⚠️ vérifie ce chemin (voir note plus bas)

/**
 * Insère le compte staff défini par les variables Render s'il n'existe pas.
 * Idempotent : un redeploy sur une DB déjà peuplée ne fait rien,
 * sauf si ADMIN_FORCE_RESET=1 (réinitialise alors le mot de passe).
 */
async function seedAdmin() {
  const email = (env.admin.email || '').trim().toLowerCase();
  const password = env.admin.password;

  // Aucune variable → on ignore silencieusement (ex: instance prod)
  if (!email || !password) {
    console.log('⏭️  ADMIN_EMAIL / ADMIN_PASSWORD non définis — seed admin ignoré');
    return;
  }

  // L'enum Prisma ne contient que CUSTOMER et STAFF → on sécurise
  const role = env.admin.role === 'STAFF' ? 'STAFF' : 'CUSTOMER';
  const name = env.admin.name || 'Admin';

  try {
    const existing = await prisma.user.findUnique({ where: { email } });

    if (existing) {
      if (env.admin.forceReset) {
        const passwordHash = await bcrypt.hash(password, 10);
        await prisma.user.update({
          where: { email },
          data: { passwordHash, role, name },
        });
        console.log(`🔄 Mot de passe admin réinitialisé depuis les env : ${email}`);
      } else {
        console.log(`✅ Compte admin déjà présent : ${email}`);
      }
      return;
    }

    const passwordHash = await bcrypt.hash(password, 10);

    // ⚠️ On ne passe PAS l'id : Prisma le génère via @default(cuid()).
    //    referralCode est NOT NULL + UNIQUE → on le fournit.
    await prisma.user.create({
      data: {
        role,
        name,
        email,
        passwordHash,
        phone: '',
        loyaltyPoints: 0,
        walletBalance: 0,
        referralCode: `REF_${Math.random().toString(36).slice(2, 10).toUpperCase()}`,
        favoriteProductIds: [],
      },
    });

    console.log(`🚀 Compte admin créé : ${email} (role=${role})`);
  } catch (err) {
    // Ne JAMAIS faire crasher le serveur à cause du seed
    console.error('⚠️ Seed admin échoué :', err.message);
  }
}

module.exports = { seedAdmin };
