<?php
include 'config.php';

$data = json_decode(file_get_contents("php://input"), true);

if (!isset($data['username']) || !isset($data['password'])) {
    sendResponse(["status" => "error", "message" => "Username and password required"], 400);
}

$username = $data['username'];
$password = $data['password'];

try {
    $stmt = $pdo->prepare("SELECT * FROM users WHERE username = ?");
    $stmt->execute([$username]);
    $user = $stmt->fetch();

    if ($user && $password === $user['password']) {
        // In production, use password_verify and JWT tokens
        sendResponse([
            "status" => "success",
            "message" => "Login successful",
            "data" => [
                "id" => $user['id'],
                "username" => $user['username'],
                "name" => $user['name']
            ]
        ]);
    } else {
        sendResponse(["status" => "error", "message" => "Invalid username or password"], 401);
    }
} catch (PDOException $e) {
    sendResponse(["status" => "error", "message" => "Database error: " . $e->getMessage()], 500);
}
?>
