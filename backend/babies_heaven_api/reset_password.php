<?php
require 'config.php';

header_remove('Content-Type');
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-store');
header('Referrer-Policy: no-referrer');
header("Content-Security-Policy: default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'");

function render_page($title, $message, $token = null, $error = false) {
    $safeTitle = htmlspecialchars($title, ENT_QUOTES, 'UTF-8');
    $safeMessage = htmlspecialchars($message, ENT_QUOTES, 'UTF-8');
    $safeToken = $token === null ? '' : htmlspecialchars($token, ENT_QUOTES, 'UTF-8');
    $messageColor = $error ? '#a12652' : '#4a4468';
    echo "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">"
        . "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">"
        . "<title>$safeTitle</title><style>"
        . "body{font-family:Arial,sans-serif;background:#f8f1f8;color:#4a4468;"
        . "margin:0;min-height:100vh;display:grid;place-items:center;padding:24px;box-sizing:border-box}"
        . "main{background:white;border:1px solid #f8b4ce;border-radius:20px;padding:32px;"
        . "width:100%;max-width:420px;box-sizing:border-box}h1{font-size:24px;margin-top:0}"
        . "p{line-height:1.5;color:$messageColor}label{display:block;margin:16px 0 6px}"
        . "input{box-sizing:border-box;width:100%;padding:12px;border:1px solid #f8b4ce;"
        . "border-radius:10px;font-size:16px}button{width:100%;margin-top:22px;padding:14px;"
        . "border:0;border-radius:24px;background:#f47fa6;color:white;font-size:16px;font-weight:bold}"
        . "</style></head><body><main><h1>$safeTitle</h1><p>$safeMessage</p>";
    if ($token !== null) {
        echo "<form method=\"post\" action=\"reset_password.php\">"
            . "<input type=\"hidden\" name=\"token\" value=\"$safeToken\">"
            . "<label for=\"password\">New password</label>"
            . "<input id=\"password\" name=\"password\" type=\"password\" minlength=\"6\" required autocomplete=\"new-password\">"
            . "<label for=\"confirm_password\">Confirm new password</label>"
            . "<input id=\"confirm_password\" name=\"confirm_password\" type=\"password\" minlength=\"6\" required autocomplete=\"new-password\">"
            . "<button type=\"submit\">Update password</button></form>";
    }
    echo "</main></body></html>";
}

function valid_token($token) {
    return is_string($token) && preg_match('/\A[a-f0-9]{64}\z/i', $token) === 1;
}

function token_exists($pdo, $token) {
    $s = $pdo->prepare(
        "SELECT user_id FROM password_reset_tokens
         WHERE token_hash = ? AND expires_at > NOW()"
    );
    $s->execute([hash('sha256', $token)]);
    return (bool)$s->fetch();
}

$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'GET') {
    $token = $_GET['token'] ?? '';
    if (!valid_token($token) || !token_exists($pdo, $token)) {
        http_response_code(400);
        render_page("Reset link expired", "Request a new password reset link and try again.", null, true);
        exit;
    }
    render_page("Choose a new password", "Enter a new password for your account.", $token);
    exit;
}

if ($method !== 'POST') {
    http_response_code(405);
    render_page("Request not supported", "Open the reset link from your email to continue.", null, true);
    exit;
}

$token = $_POST['token'] ?? '';
$password = $_POST['password'] ?? '';
$confirmPassword = $_POST['confirm_password'] ?? '';
if (!valid_token($token) || !token_exists($pdo, $token)) {
    http_response_code(400);
    render_page("Reset link expired", "Request a new password reset link and try again.", null, true);
    exit;
}
if (!is_string($password) || strlen($password) < 6) {
    render_page("Choose a new password", "Password must be at least 6 characters.", $token, true);
    exit;
}
if (!is_string($confirmPassword) || $password !== $confirmPassword) {
    render_page("Choose a new password", "The passwords do not match.", $token, true);
    exit;
}

try {
    $pdo->beginTransaction();
    $s = $pdo->prepare(
        "SELECT user_id FROM password_reset_tokens
         WHERE token_hash = ? AND expires_at > NOW() FOR UPDATE"
    );
    $s->execute([hash('sha256', $token)]);
    $reset = $s->fetch();
    if (!$reset) {
        $pdo->rollBack();
        http_response_code(400);
        render_page("Reset link expired", "Request a new password reset link and try again.", null, true);
        exit;
    }

    $update = $pdo->prepare("UPDATE users SET password = ? WHERE id = ?");
    $update->execute([password_hash($password, PASSWORD_DEFAULT), (int)$reset['user_id']]);
    $delete = $pdo->prepare("DELETE FROM password_reset_tokens WHERE user_id = ?");
    $delete->execute([(int)$reset['user_id']]);
    $pdo->commit();
    render_page("Password updated", "Your password has been changed. You can now sign in with it.");
} catch (Throwable $e) {
    if ($pdo->inTransaction()) { $pdo->rollBack(); }
    error_log("Password reset failed: " . $e->getMessage());
    http_response_code(500);
    render_page("Unable to update password", "Please try again later or request a new reset link.", null, true);
}
