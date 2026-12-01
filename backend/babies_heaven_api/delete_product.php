<?php
require 'config.php';
$d = body();
require_admin($pdo, $d['admin_id'] ?? 0);
$s = $pdo->prepare("DELETE FROM products WHERE id = ?");
$s->execute([(int)($d['product_id'] ?? 0)]);
respond(true, "Product deleted");
