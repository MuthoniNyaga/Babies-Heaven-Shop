<?php
require 'config.php';
$rows = $pdo->query("SELECT * FROM products ORDER BY id DESC")->fetchAll();
foreach ($rows as &$r) { $r['price'] = (float)$r['price']; $r['id'] = (int)$r['id']; }
respond(true, "ok", ["products" => $rows]);
