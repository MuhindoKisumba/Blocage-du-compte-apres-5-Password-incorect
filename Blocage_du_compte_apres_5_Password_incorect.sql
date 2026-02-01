-- TABLE DE SUIVI DES TENTATIVES

CREATE TABLE IF NOT EXISTS login_attempts (
    username TEXT PRIMARY KEY,
    failed_attempts INT DEFAULT 0,
    last_failed TIMESTAMP,
    locked BOOLEAN DEFAULT FALSE
);

-- TABLE UTILISATEURS (exemple)

CREATE TABLE IF NOT EXISTS app_users (
    username TEXT PRIMARY KEY,
    password TEXT NOT NULL, -- stocker hashés en pratique!
    locked BOOLEAN DEFAULT FALSE
);

-- FONCTION DE CONNEXION

CREATE OR REPLACE FUNCTION check_login(p_username TEXT, p_password TEXT)
RETURNS TEXT AS $$
DECLARE
    u_record app_users%ROWTYPE;
    attempts login_attempts%ROWTYPE;
BEGIN
    -- Vérifier si l'utilisateur existe
    SELECT * INTO u_record FROM app_users WHERE username = p_username;
    IF NOT FOUND THEN
        RETURN 'Utilisateur inconnu';
    END IF;

    -- Vérifier si l'utilisateur est verrouillé
    SELECT * INTO attempts FROM login_attempts WHERE username = p_username;
    IF FOUND AND attempts.locked THEN
        RETURN 'Compte verrouillé';
    END IF;

    -- Vérifier le mot de passe (ici en clair, mais à remplacer par hash)
    IF u_record.password = p_password THEN
        -- Réinitialiser les tentatives après succès
        DELETE FROM login_attempts WHERE username = p_username;
        RETURN 'Connexion réussie';
    ELSE
        -- Incrémenter le nombre d'échecs
        IF NOT FOUND THEN
            INSERT INTO login_attempts(username, failed_attempts, last_failed, locked)
            VALUES (p_username, 1, now(), FALSE);
        ELSE
            UPDATE login_attempts
            SET failed_attempts = failed_attempts + 1,
                last_failed = now(),
                locked = CASE WHEN failed_attempts + 1 >= 5 THEN TRUE ELSE FALSE END
            WHERE username = p_username;
        END IF;
        RETURN 'Mot de passe incorrect';
    END IF;
END;
$$ LANGUAGE plpgsql;

