<?php
require 'config.php';
$d = body();
$username = trim($d['username'] ?? '');
$email = trim($d['email'] ?? '');
$password = $d['password'] ?? '';
$role = ($d['role'] ?? 'user') === 'admin' ? 'admin' : 'user';

if ($username === '' || $email === '' || strlen($password) < 6) {
    respond(false, "Fill all fields (password at least 6 characters)");
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) { respond(false, "Invalid email"); }

if ($role === 'admin') {
    $c = $pdo->query("SELECT COUNT(*) AS c FROM users WHERE role='admin'")->fetch();
    if ((int)$c['c'] >= 1) { respond(false, "An admin account already exists"); }
}

$s = $pdo->prepare("SELECT id FROM users WHERE username = ? OR email = ?");
$s->execute([$username, $email]);
if ($s->fetch()) { respond(false, "Username or email already taken"); }

$hash = password_hash($password, PASSWORD_DEFAULT);
$i = $pdo->prepare("INSERT INTO users (username,email,password,role) VALUES (?,?,?,?)");
$i->execute([$username, $email, $hash, $role]);
$id = (int)$pdo->lastInsertId();

respond(true, "Account created", ["user" => [
    "id" => $id, "username" => $username, "email" => $email, "role" => $role
]]);
