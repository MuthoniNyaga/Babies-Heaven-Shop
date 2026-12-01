<?php
// Admin adds a product. Sent as multipart/form-data (image optional).
require 'config.php';
$d = $_POST;
require_admin($pdo, $d['admin_id'] ?? 0);

$name = trim($d['name'] ?? '');
$category = trim($d['category'] ?? '');
$price = (float)($d['price'] ?? 0);
$desc = trim($d['description'] ?? '');
if ($name === '' || $category === '' || $price <= 0 || $desc === '') {
    respond(false, "Fill all product fields");
}

$image = 'assets/images/placeholder.jpg';
if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
    $ext = strtolower(pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) { respond(false, "Image must be jpg, png or webp"); }
    if (!is_dir(__DIR__ . '/uploads')) { mkdir(__DIR__ . '/uploads', 0777, true); }
    $file = uniqid('p_') . '.' . $ext;
    move_uploaded_file($_FILES['image']['tmp_name'], __DIR__ . '/uploads/' . $file);
    $image = 'uploads/' . $file;
}

$i = $pdo->prepare("INSERT INTO products (name,category,price,description,image) VALUES (?,?,?,?,?)");
$i->execute([$name, $category, $price, $desc, $image]);
respond(true, "Product added");
