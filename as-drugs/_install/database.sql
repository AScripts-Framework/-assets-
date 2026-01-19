-- AS-Drugs Database Schema
-- This file contains the database structure for the as-drugs resource

-- Drug sales log table (optional - for tracking)
CREATE TABLE IF NOT EXISTS `drug_sales` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `seller_identifier` varchar(60) NOT NULL,
  `seller_name` varchar(100) NOT NULL,
  `buyer_identifier` varchar(60) DEFAULT NULL,
  `buyer_name` varchar(100) DEFAULT NULL,
  `drug_type` varchar(50) NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 1,
  `price` int(11) NOT NULL,
  `sale_type` enum('player','npc') NOT NULL DEFAULT 'npc',
  `zone` varchar(50) DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `seller_identifier` (`seller_identifier`),
  KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Drug crafting log table (optional - for tracking)
CREATE TABLE IF NOT EXISTS `drug_crafting` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_identifier` varchar(60) NOT NULL,
  `player_name` varchar(100) NOT NULL,
  `lab_type` varchar(50) NOT NULL,
  `drug_crafted` varchar(50) NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 1,
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `player_identifier` (`player_identifier`),
  KEY `timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Player drug statistics (optional - for leaderboards/stats)
CREATE TABLE IF NOT EXISTS `player_drug_stats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `total_sales` int(11) NOT NULL DEFAULT 0,
  `total_earnings` int(11) NOT NULL DEFAULT 0,
  `total_crafted` int(11) NOT NULL DEFAULT 0,
  `total_arrests` int(11) NOT NULL DEFAULT 0,
  `most_sold_drug` varchar(50) DEFAULT NULL,
  `last_sale` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Drug dealer inventory (if you want persistent dealer stock)
CREATE TABLE IF NOT EXISTS `dealer_inventory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dealer_id` varchar(50) NOT NULL,
  `item_name` varchar(50) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT 100,
  `price` int(11) NOT NULL,
  `last_restock` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `dealer_item` (`dealer_id`,`item_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default dealer inventory
INSERT INTO `dealer_inventory` (`dealer_id`, `item_name`, `stock`, `price`) VALUES
('street_dealer', 'weed_seed', 100, 25),
('street_dealer', 'lsd_paper', 100, 50),
('chemical_supplier', 'coca_leaf', 100, 50),
('chemical_supplier', 'pseudoephedrine', 100, 75),
('chemical_supplier', 'chemical', 100, 100);
