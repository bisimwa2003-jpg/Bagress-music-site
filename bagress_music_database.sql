-- ============================================================
--  BASE DE DONNÉES : BAGRESS MUSIC
--  Compatible : MySQL 5.7+ / MariaDB (XAMPP)
--  Créé pour : Site officiel Bagress Music - Uvira, RDC
--  Label : BMP – Best Music Power
-- ============================================================

CREATE DATABASE IF NOT EXISTS `bagress_music`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `bagress_music`;

-- ============================================================
-- 1. UTILISATEURS
-- ============================================================
CREATE TABLE `users` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `nom`           VARCHAR(100)    NOT NULL,
  `contact`       VARCHAR(150)    NOT NULL COMMENT 'Numéro ou Gmail',
  `pays`          VARCHAR(100)    DEFAULT NULL,
  `photo_url`     TEXT            DEFAULT NULL COMMENT 'URL ou base64 de la photo de profil',
  `role`          ENUM('fan','artiste','admin') NOT NULL DEFAULT 'fan',
  `is_active`     TINYINT(1)      NOT NULL DEFAULT 1,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_contact` (`contact`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
COMMENT='Fans et artistes inscrits sur le site';

-- ============================================================
-- 2. ARTISTES (membres de Bagress Music)
-- ============================================================
CREATE TABLE `artistes` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `user_id`       INT UNSIGNED    NOT NULL,
  `prenom`        VARCHAR(100)    NOT NULL,
  `nom_famille`   VARCHAR(100)    NOT NULL,
  `surnom`        VARCHAR(100)    DEFAULT NULL,
  `role_groupe`   VARCHAR(100)    DEFAULT 'Artiste',
  `bio`           TEXT            DEFAULT NULL,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. NUMEROS ARTISTE (numéros autorisés = Bagress Music)
-- ============================================================
CREATE TABLE `artiste_numeros` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `numero`        VARCHAR(30)     NOT NULL COMMENT 'Numéro sans espaces ni +',
  `nom_affiche`   VARCHAR(100)    NOT NULL DEFAULT 'Bagress Music',
  `is_active`     TINYINT(1)      NOT NULL DEFAULT 1,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_numero` (`numero`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. CHANSONS
-- ============================================================
CREATE TABLE `chansons` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `titre`         VARCHAR(200)    NOT NULL,
  `featuring`     VARCHAR(200)    DEFAULT NULL,
  `annee`         YEAR            NOT NULL,
  `categorie`     ENUM('debut','ft','gospel','2024','2025','2026') NOT NULL DEFAULT 'debut',
  `label`         VARCHAR(100)    DEFAULT 'Officiel',
  `youtube_id`    VARCHAR(20)     NOT NULL COMMENT 'ID YouTube (partie après ?v=)',
  `youtube_url`   VARCHAR(300)    GENERATED ALWAYS AS (CONCAT('https://www.youtube.com/watch?v=', `youtube_id`)) STORED,
  `nb_vues`       INT UNSIGNED    NOT NULL DEFAULT 0,
  `nb_likes`      INT UNSIGNED    NOT NULL DEFAULT 0,
  `ordre`         INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT 'Ordre d\'affichage',
  `is_active`     TINYINT(1)      NOT NULL DEFAULT 1,
  `is_featured`   TINYINT(1)      NOT NULL DEFAULT 0 COMMENT 'Chanson phare sur accueil',
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_annee` (`annee`),
  KEY `idx_categorie` (`categorie`),
  KEY `idx_featured` (`is_featured`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. LIKES SUR LES CHANSONS
-- ============================================================
CREATE TABLE `chanson_likes` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `chanson_id`    INT UNSIGNED    NOT NULL,
  `user_id`       INT UNSIGNED    DEFAULT NULL COMMENT 'NULL si visiteur anonyme',
  `ip_address`    VARCHAR(45)     DEFAULT NULL,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_user_like` (`chanson_id`, `user_id`),
  FOREIGN KEY (`chanson_id`) REFERENCES `chansons`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user_id`)    REFERENCES `users`(`id`)    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. MESSAGES DE DISCUSSION (chat fans)
-- ============================================================
CREATE TABLE `messages` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `user_id`       INT UNSIGNED    DEFAULT NULL COMMENT 'NULL = message automatique',
  `nom_affiche`   VARCHAR(100)    NOT NULL DEFAULT 'Visiteur',
  `is_artiste`    TINYINT(1)      NOT NULL DEFAULT 0,
  `contenu`       TEXT            NOT NULL,
  `couleur_avatar` VARCHAR(10)    DEFAULT '#F5C242',
  `photo_url`     TEXT            DEFAULT NULL,
  `is_auto`       TINYINT(1)      NOT NULL DEFAULT 0 COMMENT 'Message automatique du système',
  `is_deleted`    TINYINT(1)      NOT NULL DEFAULT 0,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_created` (`created_at`),
  KEY `idx_artiste` (`is_artiste`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. TROPHÉES ET DISTINCTIONS
-- ============================================================
CREATE TABLE `trophees` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `nom`           VARCHAR(200)    NOT NULL,
  `organisation`  VARCHAR(200)    NOT NULL,
  `categorie`     VARCHAR(200)    DEFAULT NULL COMMENT 'Ex: Meilleur Groupe Musical',
  `type`          ENUM('trophee','brevet','prix') NOT NULL DEFAULT 'trophee',
  `annee`         YEAR            NOT NULL,
  `photo_url`     TEXT            DEFAULT NULL,
  `description`   TEXT            DEFAULT NULL,
  `ordre`         INT UNSIGNED    NOT NULL DEFAULT 0,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. RÉSEAUX SOCIAUX / LIENS
-- ============================================================
CREATE TABLE `liens_sociaux` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `plateforme`    VARCHAR(50)     NOT NULL,
  `url`           TEXT            NOT NULL,
  `handle`        VARCHAR(100)    DEFAULT NULL,
  `emoji`         VARCHAR(10)     DEFAULT NULL,
  `is_active`     TINYINT(1)      NOT NULL DEFAULT 1,
  `ordre`         INT UNSIGNED    NOT NULL DEFAULT 0,
  `updated_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. ÉQUIPE / MANAGEMENT
-- ============================================================
CREATE TABLE `equipe` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `nom`           VARCHAR(100)    NOT NULL,
  `role`          VARCHAR(100)    NOT NULL COMMENT 'Ex: Manager, DJ, Label',
  `categorie`     ENUM('artiste','manager','dj','label','producteur') NOT NULL DEFAULT 'manager',
  `photo_url`     TEXT            DEFAULT NULL,
  `ordre`         INT UNSIGNED    NOT NULL DEFAULT 0,
  `is_active`     TINYINT(1)      NOT NULL DEFAULT 1,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. NOTIFICATIONS (pour les artistes)
-- ============================================================
CREATE TABLE `notifications` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `destinataire`  VARCHAR(30)     NOT NULL COMMENT 'Numéro artiste destinataire',
  `type`          ENUM('nouveau_message','nouveau_fan','nouveau_like') NOT NULL,
  `contenu`       TEXT            NOT NULL,
  `is_lu`         TINYINT(1)      NOT NULL DEFAULT 0,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_dest` (`destinataire`),
  KEY `idx_lu`   (`is_lu`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. VISITES DU SITE (statistiques)
-- ============================================================
CREATE TABLE `visites` (
  `id`            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
  `user_id`       INT UNSIGNED    DEFAULT NULL,
  `page`          VARCHAR(50)     NOT NULL DEFAULT 'accueil',
  `ip_address`    VARCHAR(45)     DEFAULT NULL,
  `pays_visiteur` VARCHAR(100)    DEFAULT NULL,
  `created_at`    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_page` (`page`),
  KEY `idx_date` (`created_at`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- DONNÉES INITIALES
-- ============================================================

-- Numéros artiste autorisés (Bagress Music)
INSERT INTO `artiste_numeros` (`numero`, `nom_affiche`) VALUES
  ('971662095',    'Bagress Music'),
  ('979209514',    'Bagress Music'),
  ('972371911',    'Bagress Music'),
  ('243971662095', 'Bagress Music'),
  ('243979209514', 'Bagress Music'),
  ('243972371911', 'Bagress Music');

-- Compte artiste principal
INSERT INTO `users` (`nom`, `contact`, `pays`, `role`) VALUES
  ('Bagress Music', '972371911', 'Uvira, Sud-Kivu, RDC', 'artiste');

-- Membres artistes
INSERT INTO `artistes` (`user_id`, `prenom`, `nom_famille`, `surnom`, `role_groupe`, `bio`) VALUES
  (1, 'Victoire',     'Basubi', 'Victoire',     'Grand frère · Voix principale', 'Grand frère du duo Bagress Music, fondé en 2023 à Uvira, RDC.'),
  (1, 'Wabulakombe',  'Basubi', 'Wabulakombe',  'Petit frère · Voix',            'Petit frère du duo Bagress Music, fondé en 2023 à Uvira, RDC.');

-- 18 chansons
INSERT INTO `chansons` (`titre`, `featuring`, `annee`, `categorie`, `label`, `youtube_id`, `ordre`, `is_featured`) VALUES
  ('Narudi',              NULL,                       2023, 'debut',  'Officiel',        'dhkRlfNT_rc',  1,  0),
  ('Swahiba',             NULL,                       2023, 'debut',  'Officiel',        'NQkJBkZlDTg',  2,  1),
  ('Good Sees',           NULL,                       2023, 'debut',  'Officiel',        'dGIcP3fwgJ4',  3,  0),
  ('Je l''aime',          NULL,                       2023, 'debut',  'Officiel',        '9QA8zLIYYrw',  4,  0),
  ('Weekend',             NULL,                       2023, 'debut',  'Officiel',        'lv7N8iFHqDU',  5,  0),
  ('Delilah',             'Xender Swedi',             2023, 'ft',     'Feat.',           'aL0tDoi3qXU',  6,  0),
  ('Thanks',              NULL,                       2024, '2024',   'Officiel',        'J64sUnMMtZo',  7,  1),
  ('Kazi',                'Jaz B',                    2023, 'ft',     'Feat.',           '79GHfVvwI8U',  8,  0),
  ('Dreams',              'Babjay Ishedey',           2024, 'ft',     'Officiel Vidéo',  '3Uy4mKob2_0',  9,  1),
  ('Mama Wa Kambo',       NULL,                       2024, '2024',   'Officiel Audio',  'nagdRiz00zM',  10, 0),
  ('Pipi',                'Brackson Mukadabra',       2024, 'ft',     'Officiel Vidéo',  '4F5jOC9kQSE',  11, 1),
  ('Awata Amini',         NULL,                       2025, '2025',   'Post-Trophée',    'zZgTSquBPAc',  12, 1),
  ('Parfois',             NULL,                       2025, '2025',   'Post-Trophée',    'E3uWebQBhAE',  13, 1),
  ('Joto',                NULL,                       2025, '2025',   'Post-Trophée',    '82NO1c9Kfsg',  14, 0),
  ('Spirituel',           NULL,                       2025, '2025',   'Post-Trophée',    'u-sb63ssN5A',  15, 0),
  ('Happy Birthday Sugar',NULL,                       2025, '2025',   'Post-Trophée',    '4uQ2g0jWUkg',  16, 0),
  ('Damu Ya Yesu',        NULL,                       2025, 'gospel', 'Gospel',          'q2ZEeTBXmk4',  17, 0),
  ('Briana',              'Junior Jeda',              2025, 'ft',     'Officiel Vidéo',  'Uk4f21VpCC0',  18, 0);

-- Trophées et distinctions
INSERT INTO `trophees` (`nom`, `organisation`, `categorie`, `type`, `annee`, `description`, `ordre`) VALUES
  ('1er Trophée',        'Lukula Music Awards', NULL,                      'trophee', 2024, 'Premier trophée officiel de Bagress Music aux Lukula Music Awards.',           1),
  ('2ème Trophée',       'Show Ndule Awards',   'Meilleur Groupe Musical', 'trophee', 2024, 'Trophée Meilleur Groupe Musical décerné par les Show Ndule Awards.',           2),
  ('Brevet de Mérite #1','Officiel',            NULL,                      'brevet',  2024, 'Première distinction honorifique officielle.',                                3),
  ('Brevet de Mérite #2','Officiel',            NULL,                      'brevet',  2024, 'Deuxième distinction honorifique officielle.',                                4),
  ('Brevet de Mérite #3','Officiel',            NULL,                      'brevet',  2024, 'Troisième distinction honorifique officielle.',                               5);

-- Équipe & management
INSERT INTO `equipe` (`nom`, `role`, `categorie`, `ordre`) VALUES
  ('Victoire Basubi',    'Artiste · Grand frère',      'artiste',    1),
  ('Wabulakombe Basubi', 'Artiste · Petit frère',      'artiste',    2),
  ('Sugar',              'Manager principal',           'manager',    3),
  ('Leketa',             'Manager',                    'manager',    4),
  ('Lemo Pro',           'Manager',                    'manager',    5),
  ('Rash',               'Manager',                    'manager',    6),
  ('Thoofan Boy',        'Manager',                    'manager',    7),
  ('Bon Noir',           'Manager',                    'manager',    8),
  ('Pecos',              'Manager',                    'manager',    9),
  ('DJ Mamba Afela',     'DJ Officiel & Manager',      'dj',         10),
  ('PR Le Quartial',     'Organisateur BMP Label',     'label',      11);

-- Réseaux sociaux
INSERT INTO `liens_sociaux` (`plateforme`, `url`, `handle`, `emoji`, `ordre`) VALUES
  ('YouTube',   'https://www.youtube.com/@Bagress_music',                                                      '@Bagress_music',   '▶️', 1),
  ('Facebook',  'https://www.facebook.com/share/14ikdWwZQJP/?mibextid=wwXIfr',                                'Page officielle',  '📘', 2),
  ('Instagram', 'https://www.instagram.com/bagress_music?igsh=cXI3MTZvMDNna3dh',                              '@bagress_music',   '📸', 3),
  ('TikTok',    'https://www.tiktok.com/@bagressmusic?_r=1&_t=ZS-96a3zWi35Eq',                                '@bagressmusic',    '🎵', 4),
  ('WhatsApp',  'https://wa.me/972371911',                                                                     '+972 371 911',     '💬', 5);

-- Message de bienvenue automatique
INSERT INTO `messages` (`user_id`, `nom_affiche`, `is_artiste`, `contenu`, `is_auto`) VALUES
  (1, 'Bagress Music', 1, 'Bienvenu sur notre espace officiel ! Laissez vos messages, on vous répond 🙏🎵', 1);

-- ============================================================
-- VUES UTILES
-- ============================================================

-- Vue : Chansons avec nombre de likes
CREATE OR REPLACE VIEW `v_chansons_likes` AS
SELECT
  c.id, c.titre, c.featuring, c.annee, c.categorie, c.label,
  c.youtube_id, c.youtube_url, c.is_featured,
  COUNT(cl.id) AS total_likes
FROM `chansons` c
LEFT JOIN `chanson_likes` cl ON cl.chanson_id = c.id
WHERE c.is_active = 1
GROUP BY c.id
ORDER BY c.ordre;

-- Vue : Messages de discussion (non supprimés)
CREATE OR REPLACE VIEW `v_messages_actifs` AS
SELECT
  m.id, m.nom_affiche, m.is_artiste, m.contenu,
  m.couleur_avatar, m.photo_url, m.is_auto, m.created_at,
  u.pays AS user_pays
FROM `messages` m
LEFT JOIN `users` u ON u.id = m.user_id
WHERE m.is_deleted = 0
ORDER BY m.created_at ASC;

-- Vue : Statistiques du site
CREATE OR REPLACE VIEW `v_stats` AS
SELECT
  (SELECT COUNT(*) FROM `users` WHERE role = 'fan')    AS total_fans,
  (SELECT COUNT(*) FROM `chansons` WHERE is_active=1)  AS total_chansons,
  (SELECT COUNT(*) FROM `messages` WHERE is_deleted=0) AS total_messages,
  (SELECT COUNT(*) FROM `trophees` WHERE type='trophee') AS total_trophees,
  (SELECT COUNT(*) FROM `trophees` WHERE type='brevet')  AS total_brevets,
  (SELECT COUNT(*) FROM `visites`)                      AS total_visites;

-- ============================================================
-- FIN DE LA BASE DE DONNÉES
-- ============================================================
