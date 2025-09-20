DROP DATABASE IF EXISTS digital_art_marketplace;
CREATE DATABASE digital_art_marketplace;
USE digital_art_marketplace;

-- Artist
CREATE TABLE Artist (
  artist_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  specialty VARCHAR(60),
  portfolio_link VARCHAR(255),
  location VARCHAR(80)
) ENGINE=InnoDB;

-- Client
CREATE TABLE Client (
  client_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  join_date DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB;

-- Commission
CREATE TABLE Commission (
  commission_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  client_id BIGINT NOT NULL,
  artist_id BIGINT NOT NULL,
  request_date DATE NOT NULL,
  deadline DATE,
  description TEXT NOT NULL,
  status ENUM('Pending','In Progress','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
  CONSTRAINT fk_commission_client FOREIGN KEY (client_id) REFERENCES Client(client_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_commission_artist FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Payment
CREATE TABLE Payment (
  payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  commission_id BIGINT NOT NULL UNIQUE,
  amount DECIMAL(9,2) NOT NULL,
  payment_date DATE,
  method ENUM('PayPal','Card','Crypto','Other') NOT NULL DEFAULT 'Card',
  status ENUM('Pending','Completed','Refunded') NOT NULL DEFAULT 'Pending',
  CONSTRAINT fk_payment_commission FOREIGN KEY (commission_id) REFERENCES Commission(commission_id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Artwork
CREATE TABLE Artwork (
  artwork_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  artist_id BIGINT NOT NULL,
  commission_id BIGINT NULL,
  title VARCHAR(120) NOT NULL,
  subject VARCHAR(80),
  style VARCHAR(40),
  medium VARCHAR(40),
  size VARCHAR(40),
  is_framed BOOLEAN DEFAULT FALSE,
  is_original BOOLEAN DEFAULT TRUE,
  reproduction_type VARCHAR(40),
  price DECIMAL(8,2) NOT NULL,
  delivery_days SMALLINT,
  file_link VARCHAR(255),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_artwork_artist FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_artwork_commission FOREIGN KEY (commission_id) REFERENCES Commission(commission_id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- DeliveryVersion (weak entity)
CREATE TABLE DeliveryVersion (
  commission_id BIGINT NOT NULL,
  version_no INT NOT NULL,
  file_link VARCHAR(255),
  notes VARCHAR(255),
  delivered_at DATETIME,
  PRIMARY KEY (commission_id, version_no),
  CONSTRAINT fk_version_commission FOREIGN KEY (commission_id) REFERENCES Commission(commission_id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ========================
-- Insert Seed Data
-- ========================
INSERT INTO Artist (name,email,specialty,portfolio_link,location) VALUES
('Avery Luna','avery.luna@example.com','Illustration','https://portfolio.com/avery','New York'),
('Blake Chen','blake.chen@example.com','Concept Art','https://portfolio.com/blake','Los Angeles');

INSERT INTO Client (name,email,join_date) VALUES
('Carmen Diaz','carmen@example.com',CURRENT_DATE),
('Diego Ruiz','diego@example.com',CURRENT_DATE);

INSERT INTO Commission (client_id,artist_id,request_date,deadline,description,status) VALUES
(1,1,CURRENT_DATE,DATE_ADD(CURRENT_DATE,INTERVAL 10 DAY),'Bust portrait, warm palette','In Progress'),
(2,2,CURRENT_DATE,DATE_ADD(CURRENT_DATE,INTERVAL 14 DAY),'Sci-fi landscape, layered PSD','Pending');

INSERT INTO Payment (commission_id,amount,payment_date,method,status) VALUES
(1,150.00,CURRENT_DATE,'Card','Completed'),
(2,200.00,NULL,'Card','Pending');

INSERT INTO Artwork (artist_id,commission_id,title,subject,style,medium,size,is_framed,is_original,price,delivery_days,file_link) VALUES
(1,NULL,'Impressionist Seascape','Seascape','Impressionist','Oil','24x36',0,1,450.00,7,NULL),
(1,1,'Carmen Bust v1','Portrait','Illustration','Digital','3000x4000px',0,1,0.00,5,'https://files.example.com/carmen_bust_v1.png');

INSERT INTO DeliveryVersion (commission_id,version_no,file_link,notes,delivered_at) VALUES
(1,1,'https://files.example.com/carmen_v1.png','First draft',NOW()),
(1,2,'https://files.example.com/carmen_final.png','Final',NOW());

-- ========================
-- Test Queries
-- ========================
-- Commissions with client + artist
SELECT c.commission_id, cl.name AS client, ar.name AS artist, c.status, c.deadline
FROM Commission c
JOIN Client cl ON cl.client_id = c.client_id
JOIN Artist ar ON ar.artist_id = c.artist_id
ORDER BY c.commission_id;

-- Payments
SELECT * FROM Payment;

-- Artworks
SELECT * FROM Artwork;

-- Delivery versions for commission 1
SELECT * FROM DeliveryVersion WHERE commission_id = 1;

