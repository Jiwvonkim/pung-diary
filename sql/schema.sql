CREATE DATABASE IF NOT EXISTS webdb
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE webdb;

CREATE TABLE IF NOT EXISTS users (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(50)  NOT NULL UNIQUE,
  password   CHAR(64)     NOT NULL,
  nickname   VARCHAR(50)  NOT NULL,
  lang       VARCHAR(5)   NOT NULL DEFAULT 'ko',
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS capsules (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  owner_id    INT          NOT NULL,
  kind        VARCHAR(10)  NOT NULL DEFAULT 'capsule',
  title       VARCHAR(200) NOT NULL,
  content     TEXT,
  open_at     DATETIME     NOT NULL,
  share_token VARCHAR(64)  NULL UNIQUE,
  opened_at   DATETIME     NULL,
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_capsules_owner FOREIGN KEY (owner_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS capsule_files (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  capsule_id    INT          NOT NULL,
  original_name VARCHAR(255) NOT NULL,
  saved_name    VARCHAR(255) NOT NULL,
  file_size     BIGINT       NOT NULL DEFAULT 0,
  CONSTRAINT fk_files_capsule FOREIGN KEY (capsule_id)
    REFERENCES capsules(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS comments (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  capsule_id INT          NOT NULL,
  user_id    INT          NOT NULL,
  content    VARCHAR(500) NOT NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_comments_capsule FOREIGN KEY (capsule_id)
    REFERENCES capsules(id) ON DELETE CASCADE,
  CONSTRAINT fk_comments_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS capsule_recipients (
  capsule_id INT NOT NULL,
  user_id    INT NOT NULL,
  PRIMARY KEY (capsule_id, user_id),
  CONSTRAINT fk_recipients_capsule FOREIGN KEY (capsule_id)
    REFERENCES capsules(id) ON DELETE CASCADE,
  CONSTRAINT fk_recipients_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS capsule_reactions (
  capsule_id INT         NOT NULL,
  user_id    INT         NOT NULL,
  reaction   VARCHAR(10) NOT NULL,
  created_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (capsule_id, user_id),
  CONSTRAINT fk_reactions_capsule FOREIGN KEY (capsule_id)
    REFERENCES capsules(id) ON DELETE CASCADE,
  CONSTRAINT fk_reactions_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS capsule_members (
  capsule_id INT      NOT NULL,
  user_id    INT      NOT NULL,
  note       TEXT     NULL,
  noted_at   DATETIME NULL,
  PRIMARY KEY (capsule_id, user_id),
  CONSTRAINT fk_members_capsule FOREIGN KEY (capsule_id)
    REFERENCES capsules(id) ON DELETE CASCADE,
  CONSTRAINT fk_members_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
