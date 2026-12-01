-- Run this in phpMyAdmin (Import tab or SQL tab)
CREATE DATABASE IF NOT EXISTS babies_heaven CHARACTER SET utf8mb4;
USE babies_heaven;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  category VARCHAR(50) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  description TEXT NOT NULL,
  image VARCHAR(255) NOT NULL,   -- 'assets/images/x.jpg' for bundled images, or 'uploads/x.jpg' for admin uploads
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status ENUM('pending','shipped','return_requested','returned') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NULL,
  product_name VARCHAR(100) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  quantity INT NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
);

-- Sample products (put matching images in the Flutter assets/images folder)
INSERT INTO products (name, category, price, description, image) VALUES
('Comfort Baby Stroller', 'Strollers', 12500.00, 'Lightweight foldable stroller with a 3-position reclining seat and sun canopy. How it works: release the side latch to fold it flat, lock the wheel brakes when parked and use the 5-point harness to keep your baby secure.', 'assets/images/stroller.jpg'),
('Splash Bathing Station', 'Bathing Stations', 8900.00, 'A bathtub with a stand, drain hose and built-in changing tray. How it works: fill the tub, bathe your baby on the soft cradle, then drain through the hose and use the tray for dressing.', 'assets/images/bathing_station.jpg'),
('Welcome Baby Receiving Set', 'Receiving Sets', 6500.00, 'A 10-piece set with blankets, onesies, caps, mittens and booties for newborns. How it works: use the soft items for the first weeks at home; all pieces are machine washable.', 'assets/images/receiving_set.jpg'),
('SafeRide Car Seat', 'Car Seats', 15800.00, 'Rear and front facing car seat for 0-4 years. How it works: fix it with the car seat belt or ISOFIX, adjust the headrest to your child height and buckle the 5-point harness.', 'assets/images/car_seat.jpg'),
('Happy Meal Feeding Chair', 'Feeding Chairs', 7200.00, 'Adjustable high chair with removable tray and wipe-clean seat. How it works: set the height and recline, clip in the tray and strap your baby in during meals.', 'assets/images/feeding_chair.jpg'),
('Mini Cruiser Electric Car', 'Electric Cars', 22500.00, 'Rechargeable ride-on electric car with remote control, lights and music. How it works: charge for 8 hours, press the pedal to drive, or let a parent steer with the remote.', 'assets/images/electric_car.jpg');
