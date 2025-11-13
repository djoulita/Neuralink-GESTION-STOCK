-- ===== CRÉATION DE LA BASE DE DONNÉES =====
CREATE DATABASE IF NOT EXISTS neuralink_gestion;
USE neuralink_gestion;

-- ===== TABLE EMPLOYÉS =====
CREATE TABLE employees (
    id VARCHAR(20) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    poste VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    date_embauche TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut ENUM('Actif', 'Inactif', 'Congé') DEFAULT 'Actif',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_nom (nom),
    INDEX idx_poste (poste)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE CLIENTS =====
CREATE TABLE clients (
    id VARCHAR(20) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    type_client ENUM('Particulier', 'Entreprise', 'Gouvernement') DEFAULT 'Particulier',
    statut ENUM('Actif', 'Inactif', 'Suspendu') DEFAULT 'Actif',
    date_inscription TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_nom (nom),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE CATÉGORIES PRODUITS =====
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE PRODUITS / STOCK =====
CREATE TABLE products (
    id VARCHAR(20) PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    description TEXT,
    category_id INT NOT NULL,
    prix_unitaire DECIMAL(10, 2) NOT NULL,
    quantite_stock INT DEFAULT 0,
    seuil_minimum INT DEFAULT 5,
    quantite_incoming INT DEFAULT 0,
    date_livraison_attendue DATE,
    image_url VARCHAR(255),
    statut ENUM('Disponible', 'En rupture', 'En attente') DEFAULT 'Disponible',
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    INDEX idx_nom (nom),
    INDEX idx_category (category_id),
    INDEX idx_quantite (quantite_stock)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE COMMANDES =====
CREATE TABLE orders (
    id VARCHAR(20) PRIMARY KEY,
    client_id VARCHAR(20) NOT NULL,
    date_commande DATETIME DEFAULT CURRENT_TIMESTAMP,
    date_livraison_prevue DATE,
    date_livraison_effective DATE,
    statut ENUM('En attente', 'En cours', 'Livrée', 'Annulée') DEFAULT 'En attente',
    montant_total DECIMAL(12, 2) NOT NULL DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
    INDEX idx_client (client_id),
    INDEX idx_statut (statut),
    INDEX idx_date (date_commande)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE DÉTAILS COMMANDES (LIGNE ITEMS) =====
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    quantite INT NOT NULL,
    prix_unitaire DECIMAL(10, 2) NOT NULL,
    montant_ligne DECIMAL(12, 2) GENERATED ALWAYS AS (quantite * prix_unitaire) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_order (order_id),
    INDEX idx_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE MOUVEMENTS DE STOCK =====
CREATE TABLE stock_movements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    type_mouvement ENUM('Entrée', 'Sortie', 'Correction', 'Livraison') DEFAULT 'Entrée',
    quantite INT NOT NULL,
    raison TEXT,
    employee_id VARCHAR(20),
    date_mouvement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    INDEX idx_product (product_id),
    INDEX idx_date (date_mouvement)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE LIVRAISONS FOURNISSEURS =====
CREATE TABLE supplier_deliveries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL,
    quantite_commandee INT NOT NULL,
    quantite_recue INT DEFAULT 0,
    date_commande DATE,
    date_livraison_prevue DATE,
    date_livraison_effective DATE,
    statut ENUM('En attente', 'Partiellement reçue', 'Complètement reçue', 'Annulée') DEFAULT 'En attente',
    reference_fournisseur VARCHAR(100),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_product (product_id),
    INDEX idx_statut (statut)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE UTILISATEURS (LOGIN) =====
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(20) UNIQUE,
    username VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(150) UNIQUE,
    role ENUM('Admin', 'Manager', 'Gestionnaire Stock', 'Commercial', 'Utilisateur') DEFAULT 'Utilisateur',
    statut ENUM('Actif', 'Inactif') DEFAULT 'Actif',
    dernier_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE LOGS AUDIT =====
CREATE TABLE audit_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100),
    entity_type VARCHAR(50),
    entity_id VARCHAR(50),
    ancien_valeur TEXT,
    nouveau_valeur TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_timestamp (timestamp),
    INDEX idx_entity (entity_type, entity_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== TABLE NOTIFICATIONS =====
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    type ENUM('Stock Faible', 'Commande', 'Livraison', 'Alerte', 'Info') DEFAULT 'Info',
    titre VARCHAR(200),
    message TEXT,
    lue BOOLEAN DEFAULT FALSE,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_lue (lue)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===== INSERTION DONNÉES FICTIVES =====

-- Catégories
INSERT INTO categories (nom, description) VALUES
('Implant Oculaire', 'Implants visuels avancés avec filtres spectraux'),
('Neuro-Interface', 'Interfaces neurales directes pour connexion cérébrale'),
('Prothèse', 'Membres bioniques et prothèses augmentées'),
('Module MEM', 'Modules de mémoire et stockage neuronal'),
('Accessoire', 'Accessoires et composants compatibles');

-- Employés
INSERT INTO employees (id, nom, prenom, poste, email, phone, address, statut) VALUES
('NL-2025-001', 'Dupont', 'Jean', 'Directeur', 'jean.dupont@neuralink.com', '+33 6 12 34 56 78', '123 Rue de la Tech, 75000 Paris', 'Actif'),
('NL-2025-002', 'Martin', 'Marie', 'Développeur', 'marie.martin@neuralink.com', '+33 6 23 45 67 89', '456 Avenue Innovation, 75001 Paris', 'Actif'),
('NL-2025-003', 'Bernard', 'Pierre', 'Ingénieur', 'pierre.bernard@neuralink.com', '+33 6 34 56 78 90', '789 Boulevard Futur, 75002 Paris', 'Actif'),
('NL-2025-004', 'Moreau', 'Sophie', 'Gestionnaire Stock', 'sophie.moreau@neuralink.com', '+33 6 45 67 89 01', '101 Rue Logistique, 75003 Paris', 'Actif'),
('NL-2025-005', 'Laurent', 'Thomas', 'Commercial', 'thomas.laurent@neuralink.com', '+33 6 56 78 90 12', '202 Avenue Ventes, 75004 Paris', 'Actif'),
('NL-2025-006', 'Petit', 'Lisa', 'Ressources Humaines', 'lisa.petit@neuralink.com', '+33 6 67 89 01 23', '303 Rue Talents, 75005 Paris', 'Actif');

-- Produits
INSERT INTO products (id, nom, description, category_id, prix_unitaire, quantite_stock, seuil_minimum, quantite_incoming, date_livraison_attendue, statut) VALUES
('IMPL-0001', 'Implant Oculaire X-1', 'Vision augmentée, filtre spectre complet, zoom optique 20x', 1, 1299.99, 8, 5, 0, NULL, 'Disponible'),
('IMPL-0002', 'Neuro-Interface NerveLink V', 'Connexion synaptique directe, latence <2ms, bande passante 1Gbps', 2, 2499.00, 2, 4, 10, '2025-11-20', 'En attente'),
('IMPL-0003', 'Prothèse Membra X-Arm', 'Force augmentée x3, moteurs servo haute précision, retour haptique', 3, 4999.00, 0, 2, 5, '2025-12-02', 'En rupture'),
('IMPL-0004', 'Module Mémoire 128TB', 'Stockage neuronal rapide NV-Neuro, vitesse 10TB/s', 4, 1599.99, 30, 10, 0, NULL, 'Disponible'),
('IMPL-0005', 'Capteur Cortical Mini', 'Capteur implantable minimal-invasive, détection neuronale avancée', 5, 399.00, 4, 6, 20, '2025-11-25', 'En attente'),
('IMPL-0006', 'Implant Audition 3D', 'Rendu audio 3D spatial, réduction bruit adaptative IA', 1, 999.00, 12, 5, 0, NULL, 'Disponible');

-- Clients
INSERT INTO clients (id, nom, prenom, email, phone, address, type_client, statut) VALUES
('C-2001', 'Durand', 'Lucas', 'lucas.durand@neuralink.com', '+33 6 01 02 03 04', '12 Rue des Lumières, 75001 Paris', 'Particulier', 'Actif'),
('C-2002', 'Lemoine', 'Chloé', 'chloe.lemoine@neuralink.com', '+33 6 05 06 07 08', '4 Avenue Nova, 69002 Lyon', 'Particulier', 'Actif'),
('C-2003', 'Morel', 'Antoine', 'antoine.morel@neuralink.com', '+33 6 09 08 07 06', '58 Bd Futuriste, 13001 Marseille', 'Entreprise', 'Actif'),
('C-2004', 'Nguyen', 'Linh', 'linh.nguyen@neuralink.com', '+33 6 12 12 12 12', '3 Impasse Tech, 31000 Toulouse', 'Particulier', 'Actif'),
('C-2005', 'Petit', 'Emma', 'emma.petit@neuralink.com', '+33 6 21 21 21 21', '7 Rue Synapse, 67000 Strasbourg', 'Entreprise', 'Actif'),
('C-2006', 'Gauthier', 'Théo', 'theo.gauthier@neuralink.com', '+33 6 31 31 31 31', '22 Quai Digital, 44000 Nantes', 'Gouvernement', 'Actif'),
('C-2007', 'Roux', 'Julie', 'julie.roux@neuralink.com', '+33 6 41 41 41 41', '90 Allée Nano, 59000 Lille', 'Particulier', 'Actif'),
('C-2008', 'Fernandez', 'Sam', 'sam.fernandez@neuralink.com', '+33 6 51 51 51 51', '15 Place AI, 34000 Montpellier', 'Entreprise', 'Actif'),
('C-2009', 'Marchand', 'Nora', 'nora.marchand@neuralink.com', '+33 6 61 61 61 61', '1 Rue du Pixel, 21000 Dijon', 'Particulier', 'Actif'),
('C-2010', 'Blanc', 'Victor', 'victor.blanc@neuralink.com', '+33 6 71 71 71 71', '34 Rue Quantique, 44000 Nantes', 'Entreprier', 'Actif'),
('C-2011', 'Faure', 'Inès', 'ines.faure@neuralink.com', '+33 6 81 81 81 81', '66 Rue Neural, 06000 Nice', 'Particulier', 'Actif'),
('C-2012', 'Pires', 'Marco', 'marco.pires@neuralink.com', '+33 6 91 91 91 91', '200 Boulevard Techno, 69003 Lyon', 'Entreprise', 'Actif'),
('C-2013', 'Leclerc', 'Sophie', 'sophie.leclerc@neuralink.com', '+33 6 15 15 15 15', '8 Rue Cortex, 75010 Paris', 'Gouvernement', 'Actif'),
('C-2014', 'Besson', 'Lucas', 'lucas.besson@neuralink.com', '+33 6 16 16 16 16', '77 Avenue Robot, 31000 Toulouse', 'Particulier', 'Actif');

-- Commandes
INSERT INTO orders (id, client_id, date_commande, date_livraison_prevue, statut, montant_total) VALUES
('ORD-1001', 'C-2001', '2025-10-10', '2025-10-20', 'Livrée', 1299.99),
('ORD-1002', 'C-2002', '2025-11-05', '2025-11-15', 'En cours', 2499.00),
('ORD-1003', 'C-2004', '2025-09-20', '2025-10-05', 'Livrée', 3199.98),
('ORD-1004', 'C-2006', '2025-11-02', '2025-11-25', 'En attente', 4999.00),
('ORD-1005', 'C-2008', '2025-11-12', '2025-11-22', 'En cours', 1596.00),
('ORD-1006', 'C-2010', '2025-10-30', '2025-11-10', 'Livrée', 1998.00),
('ORD-1007', 'C-2012', '2025-11-15', '2025-11-28', 'En attente', 7497.00);

-- Détails Commandes
INSERT INTO order_items (order_id, product_id, quantite, prix_unitaire) VALUES
('ORD-1001', 'IMPL-0001', 1, 1299.99),
('ORD-1002', 'IMPL-0002', 1, 2499.00),
('ORD-1003', 'IMPL-0004', 2, 1599.99),
('ORD-1004', 'IMPL-0003', 1, 4999.00),
('ORD-1005', 'IMPL-0005', 4, 399.00),
('ORD-1006', 'IMPL-0006', 2, 999.00),
('ORD-1007', 'IMPL-0002', 3, 2499.00);

-- Utilisateurs
INSERT INTO users (employee_id, username, password, email, role, statut) VALUES
('NL-2025-001', 'admin_dupont', SHA2('password123', 256), 'jean.dupont@neuralink.com', 'Admin', 'Actif'),
('NL-2025-004', 'stock_moreau', SHA2('password123', 256), 'sophie.moreau@neuralink.com', 'Gestionnaire Stock', 'Actif'),
('NL-2025-005', 'commercial_laurent', SHA2('password123', 256), 'thomas.laurent@neuralink.com', 'Commercial', 'Actif');

-- ===== VUES UTILES =====

-- Vue : Stock faible
CREATE VIEW vw_stock_faible AS
SELECT id, nom, quantite_stock, seuil_minimum, quantite_incoming, date_livraison_attendue
FROM products
WHERE quantite_stock <= seuil_minimum
ORDER BY quantite_stock ASC;

-- Vue : Chiffre d'affaires par client
CREATE VIEW vw_ca_clients AS
SELECT 
    c.id,
    c.nom,
    c.prenom,
    COUNT(o.id) as nb_commandes,
    SUM(o.montant_total) as ca_total,
    MAX(o.date_commande) as derniere_commande
FROM clients c
LEFT JOIN orders o ON c.id = o.client_id
GROUP BY c.id, c.nom, c.prenom
ORDER BY ca_total DESC;

-- Vue : Produits les plus vendus
CREATE VIEW vw_produits_top_ventes AS
SELECT 
    p.id,
    p.nom,
    SUM(oi.quantite) as quantite_vendue,
    SUM(oi.montant_ligne) as montant_total,
    COUNT(DISTINCT oi.order_id) as nb_commandes
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.nom
ORDER BY quantite_vendue DESC;

-- Vue : Commandes en retard
CREATE VIEW vw_commandes_retard AS
SELECT 
    o.id,
    o.client_id,
    c.nom,
    c.prenom,
    o.date_livraison_prevue,
    DATEDIFF(CURDATE(), o.date_livraison_prevue) as jours_retard
FROM orders o
JOIN clients c ON o.client_id = c.id
WHERE o.statut != 'Livrée' AND o.date_livraison_prevue < CURDATE();

-- ===== TRIGGERS =====

-- Trigger : Mise à jour automatique du montant total commande
DELIMITER $$
CREATE TRIGGER tr_update_order_total AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders 
    SET montant_total = (SELECT SUM(montant_ligne) FROM order_items WHERE order_id = NEW.order_id)
    WHERE id = NEW.order_id;
END $$
DELIMITER ;

-- Trigger : Log audit pour modifications produits
DELIMITER $$
CREATE TRIGGER tr_audit_product_update AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF OLD.quantite_stock != NEW.quantite_stock THEN
        INSERT INTO stock_movements (product_id, type_mouvement, quantite, raison)
        VALUES (NEW.id, 'Correction', (NEW.quantite_stock - OLD.quantite_stock), 'Mise à jour manuelle');
    END IF;
END $$
DELIMITER ;

-- ===== PROCÉDURES STOCKÉES =====

-- Procédure : Créer une commande complète
DELIMITER $$
CREATE PROCEDURE sp_create_order(
    IN p_order_id VARCHAR(20),
    IN p_client_id VARCHAR(20),
    IN p_date_commande DATETIME
)
BEGIN
    INSERT INTO orders (id, client_id, date_commande, statut, montant_total)
    VALUES (p_order_id, p_client_id, p_date_commande, 'En attente', 0);
END $$
DELIMITER ;

-- Procédure : Vérifier et alerter stock faible
DELIMITER $$
CREATE PROCEDURE sp_check_low_stock()
BEGIN
    DECLARE product_id VARCHAR(20);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET @done = 1;
    
    DECLARE cursor_products CURSOR FOR 
        SELECT id FROM products WHERE quantite_stock <= seuil_minimum;
    
    SET @done = 0;
    OPEN cursor_products;
    
    read_loop: LOOP
        FETCH cursor_products INTO product_id;
        IF @done THEN LEAVE read_loop; END IF;
        
        INSERT INTO notifications (type, titre, message, lue)
        VALUES ('Stock Faible', CONCAT('Alerte stock: ', product_id), 'Stock faible détecté', FALSE);
    END LOOP;
    
    CLOSE cursor_products;
END $$
DELIMITER ;
